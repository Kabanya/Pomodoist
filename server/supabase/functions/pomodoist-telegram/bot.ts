import { quickAdd } from './quick-add.js';
import { dayInZone, type JsonMap, object, stableUuid, TelegramError, validateCommand } from './commands.ts';
import { copy, launcher, type Screen } from './bot_ui.ts';
import { deterministicCommandUuid } from '../_shared/pomodoist_state.ts';
import type { TelegramIdentity, TelegramStore } from './pomodoist_telegram.ts';
export type TelegramApi = (method: string, body: JsonMap) => Promise<JsonMap>;
export type BotDeps = {
  secret: string; botToken: string; webAppUrl: string; timeZone?: string;
  store: TelegramStore; call: TelegramApi; fetcher?: typeof fetch; now?: () => Date;
};
export function isTelegramWebhookRequest(req: Request) {
  return new URL(req.url).pathname.endsWith('/webhook') || req.headers.has('X-Telegram-Bot-Api-Secret-Token');
}
class DeliveryError extends Error {
  constructor(readonly retryable: boolean, readonly cannotEdit = false) { super('telegram_delivery_failed'); }
}
export function createTelegramApi(botToken: string, fetcher: typeof fetch = fetch, apiBaseUrl = 'https://api.telegram.org'): TelegramApi {
  const base = new URL(apiBaseUrl);
  if (base.protocol !== 'https:' || base.hostname !== 'api.telegram.org' || base.pathname !== '/' || base.username || base.password || base.search || base.hash) {
    throw new Error('invalid_telegram_api_base_url');
  }
  return async (method, body) => {
    if (!['sendMessage', 'editMessageText', 'answerCallbackQuery', 'getFile'].includes(method)) throw new Error('unsupported_telegram_method');
    let response: Response;
    try {
      response = await fetcher(new URL(`/bot${botToken}/${method}`, base), { method: 'POST',
        headers: { 'content-type': 'application/json' }, body: JSON.stringify(body),
        signal: AbortSignal.timeout(method === 'answerCallbackQuery' ? 2000 : 10000), redirect: 'error' });
    } catch { throw new DeliveryError(true); }
    const data = object(await response.json().catch(() => null));
    if (!response.ok || data?.ok !== true) {
      const code = Number(data?.error_code ?? response.status);
      if (method === 'editMessageText' && code === 400 && String(data?.description).includes('message is not modified')) return {};
      throw new DeliveryError(code === 429 || code >= 500 || !data, method === 'editMessageText' && code === 400);
    }
    return object(data.result) ?? {};
  };
}
function equal(left: string, right: string) {
  if (left.length !== right.length) return false;
  let mismatch = 0; for (let i = 0; i < left.length; i++) mismatch |= left.charCodeAt(i) ^ right.charCodeAt(i);
  return mismatch === 0;
}
async function boundedJson(req: Request) {
  if (Number(req.headers.get('content-length') ?? 0) > 65536) throw new TelegramError('body_too_large', 413);
  const reader = req.body?.getReader(); if (!reader) throw new TelegramError('invalid_body');
  const chunks: Uint8Array[] = []; let size = 0;
  try {
    for (;;) {
      const { done, value } = await reader.read(); if (done) break;
      size += value.byteLength; if (size > 65536) { void reader.cancel(); throw new TelegramError('body_too_large', 413); }
      chunks.push(value);
    }
  } finally { reader.releaseLock(); }
  const all = new Uint8Array(size); let offset = 0;
  for (const chunk of chunks) { all.set(chunk, offset); offset += chunk.length; }
  try { const body = object(JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(all))); if (body) return body; }
  catch { /* Rejected below without logging content or credentials. */ }
  throw new TelegramError('invalid_body');
}
function safeId(value: unknown) { return typeof value === 'number' && Number.isSafeInteger(value) && value > 0 ? String(value) : null; }
function miniAppUrl(base: string) {
  const url = new URL('/telegram/', base);
  if (url.protocol !== 'https:' || url.username || url.password) throw new TelegramError('invalid_web_app_url', 503);
  return url.href;
}
async function attachPhoto(deps: BotDeps, account: TelegramIdentity, command: JsonMap, photo: JsonMap, now: Date) {
  if (!account.linked || !deps.store.image) throw new TelegramError('link_required', 403);
  const file = await deps.call('getFile', { file_id: photo.file_id });
  const path = String(file.file_path), bytes = Number(file.file_size ?? photo.file_size);
  if (!/^photos\/[a-zA-Z0-9_-]+\.jpe?g$/i.test(path) || !Number.isSafeInteger(bytes) || bytes < 1 || bytes > 20_000_000) {
    throw new TelegramError('invalid_image');
  }
  const taskId = deterministicCommandUuid(command)();
  const uploadId = await stableUuid('telegram-photo:' + command.id);
  const reservation = await deps.store.image(account, {
    action: 'reserveUpload', taskId, uploadId, name: 'photo.jpg', contentType: 'image/jpeg', bytes,
  }, now);
  if (reservation.finished) return;
  const fetcher = deps.fetcher ?? fetch;
  const signal = AbortSignal.timeout(20000);
  const source = await fetcher('https://api.telegram.org/file/bot' + deps.botToken + '/' + path, { redirect: 'error', signal });
  if (!source.ok || !source.body || Number(source.headers.get('content-length') ?? bytes) !== bytes) {
    await source.body?.cancel();
    throw new TelegramError('invalid_image');
  }
  const body = await source.arrayBuffer();
  if (body.byteLength !== bytes) throw new TelegramError('invalid_image');
  const upload = await fetcher(String(reservation.url), {
    method: 'PUT', body, headers: { 'content-type': 'image/jpeg', 'x-upsert': 'false' }, redirect: 'error', signal,
  });
  await upload.body?.cancel();
  // Telegram can redeliver after the PUT but before finishUpload. Storage
  // refuses overwrite and the RPC checks the existing object's size and type.
  if (!upload.ok && upload.status !== 409) throw new TelegramError('image_upload_failed');
  await deps.store.image(account, { action: 'finishUpload', taskId, uploadId }, now);
}

/** Authenticated private-chat webhook. Mutations use existing account/RPC receipts. */
export async function handleTelegramWebhook(req: Request, deps: BotDeps) {
  if (req.method !== 'POST') return Response.json({ ok: false }, { status: 405 });
  if (!/^[A-Za-z0-9_-]{32,256}$/.test(deps.secret) || !/^\d+:[A-Za-z0-9_-]+$/.test(deps.botToken)) return Response.json({ ok: false, code: 'webhook_not_configured' }, { status: 503 });
  if (!equal(req.headers.get('X-Telegram-Bot-Api-Secret-Token') ?? '', deps.secret)) return Response.json({ ok: false }, { status: 403 });
  let update: JsonMap;
  try { update = await boundedJson(req); }
  catch (e) { return Response.json({ ok: false }, { status: e instanceof TelegramError ? e.status : 400 }); }
  if (!Number.isSafeInteger(update.update_id) || Number(update.update_id) < 0) return Response.json({ ok: false }, { status: 400 });
  const callback = object(update.callback_query), message = object(callback?.message ?? update.message);
  const from = object(callback?.from ?? message?.from), chat = object(message?.chat);
  const userId = safeId(from?.id), chatId = safeId(chat?.id), botId = deps.botToken.split(':')[0];
  if (!message || !from || !userId || userId !== chatId || chat?.type !== 'private' || from.is_bot === true ||
      callback && (String(object(message.from)?.id) !== botId || object(message.from)?.is_bot !== true)) return Response.json({ ok: true });
  const now = deps.now?.() ?? new Date(), t = copy(from.language_code);
  if (callback) {
    try { await deps.call('answerCallbackQuery', { callback_query_id: callback.id }); }
    catch { /* Expired acknowledgements must not prevent idempotent mutations. */ }
  }
  const respond = async (screen: Screen, forceNew = false) => {
    const body = { chat_id: Number(chatId), ...screen, link_preview_options: { is_disabled: true } };
    if (callback && !forceNew) {
      try { await deps.call('editMessageText', { ...body, message_id: message.message_id }); return; }
      catch (error) { if (!(error instanceof DeliveryError) || !error.cannotEdit) throw error; }
    }
    await deps.call('sendMessage', body);
  };
  try {
    const photo = !callback && Array.isArray(message.photo)
      ? message.photo.map(object).filter((p): p is JsonMap => typeof p?.file_id === 'string')
        .sort((a, b) => Number(b.width) * Number(b.height) - Number(a.width) * Number(a.height))[0]
      : null;
    const title = photo ? message.caption : message.text;
    const input = typeof title === 'string' ? title.trim() : '';
    const reply = object(message.reply_to_message);
    const oldPrompt = String(object(reply?.from)?.id) === botId &&
      object(reply?.from)?.is_bot === true && String(reply?.text ?? '').includes('#pomodoist ');
    if (callback || input.startsWith('/') || oldPrompt || !input) {
      await respond(launcher(t, miniAppUrl(deps.webAppUrl), photo ? t.photoHint : undefined));
    } else {
      if (input.length > 2000) throw new TelegramError('invalid_task_content');
      const sent = typeof message.date === 'number' ? message.date * 1000 : +now;
      const fields = quickAdd(input, dayInZone(sent, deps.timeZone ?? 'UTC'));
      const command = { type: 'task.create', ...fields,
        id: await stableUuid(`telegram:${botId}:${userId}:update:${update.update_id}`) };
      validateCommand(command);
      const account = await deps.store.identity(userId) ?? await deps.store.bootstrap(userId);
      await deps.store.command(account, command, now);
      const metadata = [fields.date, fields.priority && `P${fields.priority}`,
        fields.estimatedFocusIntervals && `🍅 × ${fields.estimatedFocusIntervals}`].filter(Boolean).join(' · ');
      let photoStatus = '';
      if (photo) {
        try {
          await attachPhoto(deps, account, command, photo, now);
          photoStatus = t.photoAdded;
        } catch (error) {
          photoStatus = error instanceof TelegramError && ['link_required', 'pro_required'].includes(error.code)
            ? t.photoPro : t.photoFailed;
        }
      }
      await respond(launcher(t, miniAppUrl(deps.webAppUrl), [t.added, metadata, photoStatus].filter(Boolean).join('\n')));
    }
    return Response.json({ ok: true });
  } catch (error) {
    if (error instanceof DeliveryError && !error.retryable) return Response.json({ ok: true });
    if (error instanceof TelegramError && error.status < 500) {
      try { await respond(launcher(t, miniAppUrl(deps.webAppUrl), error.code === 'invalid_task_content' ? t.invalid : t.error), true); return Response.json({ ok: true }); }
      catch { /* Retry only with the same mutation receipt id. */ }
    }
    return Response.json({ ok: false, code: 'retry_later' }, { status: 503 });
  }
}
