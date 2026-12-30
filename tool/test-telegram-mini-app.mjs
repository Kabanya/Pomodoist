// Run with Node 22+ and Playwright available (NODE_PATH may point to the bundled runtime).
import assert from 'node:assert/strict';
import { readFile, mkdir } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { validateCommand, TelegramError } from '../server/supabase/functions/pomodoist-telegram/commands.ts';
import { miniAppSource } from './web-companions.mjs';
import { createTelegramFixture, telegramStubSource } from './telegram-fixture.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const browser = await chromium.launch({ channel: 'chrome', headless: true });
const context = await browser.newContext({ viewport: { width: 390, height: 844 }, locale: 'ru-RU', timezoneId: 'Europe/Moscow' });
const page = await context.newPage();
const errors = [];
page.on('pageerror', error => errors.push(error.message));
page.setDefaultTimeout(8000);
const id = n => `11111111-1111-4111-8111-${String(n).padStart(12, '0')}`;
const future = '2099-12-31';
const fixture = createTelegramFixture();
const model = fixture.model;
const put = fixture.put;
const focus = () => fixture.focus;
const isLinked = () => fixture.linked;
let blockCompletion = false, unavailable = false, unlinkUnavailable = false, holdCommand, releaseCommand, dropReply;
let snapshotRequests = 0, unlinkRequests = 0;
const commands = [], receipts = new Set();
const images = new Map(), imageBytes = new Map();
let imagePermission = true, failUpload = false;
await context.addInitScript(telegramStubSource + `
  window.Telegram.WebApp.initDataUnsafe.user.language_code = new URLSearchParams(location.search).get('lang') || 'ru';
`);
async function serve(route) {
  const url = new URL(route.request().url());
  if (url.pathname.startsWith('/storage/v1/object/')) {
    const key = url.pathname.split('/').at(-1);
    const item = images.get(key);
    assert.ok(item);
    assert.equal(route.request().headers()['x-telegram-init-data'], undefined);
    if (route.request().method() === 'PUT') {
      if (failUpload) return route.fulfill({ status: 503, body: '' });
      assert.equal(route.request().headers()['x-upsert'], 'false');
      const buffer = route.request().postDataBuffer();
      assert.equal(buffer.length, item.bytes);
      imageBytes.set(key, buffer);
      return route.fulfill({ body: '{}' });
    }
    return route.fulfill({ contentType: item.contentType, body: imageBytes.get(key) });
  }
  if (url.hostname === 'telegram.org') return route.fulfill({ body: '', contentType: 'text/javascript' });
  if (url.pathname === '/config.js') return route.fulfill({ contentType: 'text/javascript', body: 'window.pomodoistRuntimeConfig = {environment: "staging", supabaseUrl: "https://mini.example", supabaseAnonKey:"fixture"};' });
  if (url.pathname.startsWith('/telegram/')) {
    const file = url.pathname.split('/').at(-1) || 'index.html';
    return route.fulfill({ body: await readFile(miniAppSource(file)), contentType: file.endsWith('.js') ? 'text/javascript' : file.endsWith('.css') ? 'text/css' : 'text/html' });
  }
  if (!url.pathname.endsWith('/pomodoist-telegram')) return route.fulfill({ status: 404, body: '' });
  const body = route.request().postDataJSON();
  assert.equal(body.apiVersion, 1);
  if (body.action === 'image') {
    const { action, taskId, uploadId, attachmentId, contentType, bytes, name } = body.image;
    assert.ok(fixture.linked && model.tasks.has(taskId));
    const respond = data => route.fulfill({ json: { ok: true, data } });
    if (action === 'capabilities') return respond({ canUpload: imagePermission, reason: imagePermission ? null : 'pro_required',
      maxFileBytes: 20000000, images: [...images.values()].filter(i => i.taskId === taskId && i.finished) });
    if (action === 'reserveUpload') {
      assert.ok(imagePermission);
      images.set(uploadId, { id: uploadId, taskId, name, bytes, contentType });
    } else if (action === 'finishUpload') {
      assert.ok(imageBytes.has(uploadId));
      images.get(uploadId).finished = true;
      return respond({});
    } else assert.equal(action, 'download');
    return respond({ url: 'https://mini.example/storage/v1/object/test/' + (uploadId || attachmentId) });
  }
  if (blockCompletion && body.command?.type === 'task.complete') {
    return route.fulfill({ status: 409, json: { ok: false, code: 'task_blocked' } });
  }
  if (unavailable) return route.fulfill({ status: 503, json: { ok: false, code: 'request_failed' } });
  try {
    if (body.action === 'unlink_account') {
      unlinkRequests++;
      if (unlinkUnavailable) return route.fulfill({ status: 503, json: { ok: false, code: 'request_failed' } });
    }
    if (body.action === 'command') {
      commands.push(body.command);
      validateCommand(body.command);
      receipts.add(body.command.id);
    } else if (body.action !== 'unlink_account') snapshotRequests++;
    const result = fixture.respond(body);
    if (result.ok !== true) return route.fulfill({ status: result.status, json: { ok: false, code: result.code } });
    if (body.action === 'command') {
      if (dropReply === body.command.type) { dropReply = null; return route.abort('failed'); }
      if (holdCommand === body.command.type) { holdCommand = null; await new Promise(resolve => { releaseCommand = resolve; }); }
    }
    await route.fulfill({ json: { ok: true, data: result.data } });
  } catch (error) {
    if (!(error instanceof TelegramError)) throw error;
    await route.fulfill({ status: error.status, json: { ok: false, code: error.code } });
  }
}
await page.route('**/*', serve);
async function checkSharedFocus() {
  const view = await context.newPage();
  view.setDefaultTimeout(5000);
  view.on('pageerror', error => errors.push(error.message));
  // The phone clock is two hours ahead of the server.
  await view.clock.install({ time: new Date(Date.now() + 7200000) });
  const old = new Date(Date.now() - 86400000).toISOString();
  const focus = { revision: 12, run: { id: id(80), status: 'active' },
    interval: { id: id(81), status: 'ready', type: 'work', plannedSeconds: 1500, startedAt: old } };
  const sent = [];
  let release, snapshots = 0;
  await view.route('**/*', async route => {
    if (!route.request().url().endsWith('/pomodoist-telegram')) return serve(route);
    const { command } = route.request().postDataJSON();
    if (command) {
      sent.push(command.type);
      validateCommand(command);
      assert.equal(command.focusRevision, focus.revision);
      assert.equal(command.intervalId, focus.interval.id);
      if (command.type === 'focus.complete') {
        return route.fulfill({ status: 409, json: { ok: false, code: 'focus_changed' } });
      }
      assert.equal(command.type, 'focus.startReady');
      await new Promise(resolve => { release = resolve; });
      focus.revision++;
      Object.assign(focus.interval, { status: 'running', startedAt: new Date().toISOString() });
    } else snapshots++;
    const data = { ...fixture.snapshot({}), account: { linked: true }, focus };
    await route.fulfill({ json: { ok: true, data } });
  });
  const clock = view.locator('#focus-clock'), toggle = view.locator('#focus-toggle');
  const reload = async () => {
    await view.reload();
    await view.locator('#app:not([hidden])').waitFor();
  };
  await view.goto('https://mini.example/telegram/');
  await clock.waitFor();
  await view.clock.runFor(12000);
  assert.equal(await clock.textContent(), '25:00');
  assert.equal(await toggle.textContent(), 'Начать фокус');
  assert.deepEqual(sent, []);
  const request = view.waitForRequest('**/pomodoist-telegram');
  await toggle.evaluate(button => { button.click(); button.click(); });
  await request;
  assert.equal(await toggle.isDisabled(), true);
  assert.deepEqual(sent, ['focus.startReady']);
  release();
  await toggle.filter({ hasText: 'Пауза' }).waitFor();
  await view.clock.runFor(2100);
  assert.match(await clock.textContent(), /^24:5[6-9]$/);
  Object.assign(focus.interval, { status: 'paused', startedAt: old, pausedAt: new Date().toISOString() });
  await reload();
  await view.clock.runFor(8000);
  assert.equal(await clock.textContent(), '00:00');
  assert.equal(await toggle.textContent(), 'Продолжить');
  assert.deepEqual(sent, ['focus.startReady']);
  focus.interval.status = 'running';
  const before = snapshots;
  await reload();
  await view.waitForFunction(() => !localStorage.getItem('pomodoist.telegram.pending.v1'));
  await view.clock.runFor(12000);
  assert.equal(await clock.isVisible(), true);
  assert.equal(snapshots, before + 2); // Reload + one conflict reconciliation.
  assert.deepEqual(sent, ['focus.startReady', 'focus.complete']);
  focus.revision++;
  Object.assign(focus.interval, { id: id(82), type: 'shortBreak', status: 'ready', plannedSeconds: 300 });
  await view.evaluate(() => window.testTelegram.handlers.activated());
  await toggle.filter({ hasText: 'Начать перерыв' }).waitFor();
  await view.clock.runFor(8000);
  assert.equal(await clock.textContent(), '05:00');
  assert.deepEqual(sent, ['focus.startReady', 'focus.complete']);
  await view.close();
}
async function checkStartup() {
  // Start without an injected SDK, as in a fresh Telegram webview.
  const launch = await browser.newPage({ locale: 'en-US' });
  launch.setDefaultTimeout(4000);
  launch.on('pageerror', error => errors.push(error.message));
  const initData = new URLSearchParams({ user: JSON.stringify({ language_code: 'ru' }), hash: 'test+%&=' }).toString();
  const hash = new URLSearchParams({ tgWebAppData: initData, tgWebAppVersion: '9.0', tgWebAppPlatform: 'macos' });
  await launch.addInitScript(() => {
    window.events = [];
    window.TelegramWebviewProxy = { postEvent(name) { window.events.push(name); } };
  });
  const requests = [];
  let sdk, unblock;
  const blocked = new Promise(resolve => { unblock = resolve; });
  await launch.route('**/*', async route => {
    const url = new URL(route.request().url());
    if (url.pathname === '/telegram/core.js') await blocked;
    if (url.hostname === 'telegram.org') { sdk = route; return; }
    if (url.pathname.endsWith('/pomodoist-telegram')) requests.push(route.request().headers()['x-telegram-init-data']);
    return serve(route);
  });
  await launch.goto('https://mini.example/telegram/#' + hash, { waitUntil: 'commit' });
  await launch.waitForFunction(() => window.events.includes('web_app_ready'));
  assert.equal(await launch.locator('#boot').isVisible(), true);
  assert.deepEqual(requests, []);
  unblock();
  await launch.locator('#app:not([hidden])').waitFor();
  assert.equal(await launch.evaluate(() => document.readyState), 'complete');
  assert.equal(await launch.locator('html').getAttribute('lang'), 'ru');
  assert.deepEqual(requests, [initData]);
  assert.equal(await launch.evaluate(() => window.events.filter(e => e === 'web_app_ready').length), 1);
  await sdk.fulfill({ contentType: 'text/javascript', body: telegramStubSource.replace("'signed-fixture'", JSON.stringify(initData)) });
  await launch.waitForFunction(() => window.testTelegram?.handlers.themeChanged !== undefined);
  assert.deepEqual(requests, [initData]);
  await launch.goto('https://mini.example/telegram/?outside', { waitUntil: 'commit' });
  await launch.locator('#outside:not([hidden])').waitFor();
  assert.deepEqual(requests, [initData]);
  await launch.close();
}
const nav = view => page.locator(`.navigation [data-view="${view}"]`).click();
const waitView = async name => { await page.locator('#inbox-title').filter({ hasText: name }).waitFor(); await page.waitForFunction(() => !document.querySelector('#empty').textContent.includes('Загрузка')); };
const task = n => page.locator(`[data-task="${id(n)}"]`);
const closeTask = () => page.locator('#close-task').click();
const synced = () => page.waitForFunction(() => !localStorage.getItem('pomodoist.telegram.pending.v1'));
const output = process.env.TELEGRAM_SCREENSHOT_DIR;
try {
  await checkStartup();
  await checkSharedFocus();
  await page.goto('https://mini.example/telegram/');
  await page.locator('#app:not([hidden])').waitFor();
  assert.equal(await page.title(), 'Pomodoist-Stg');
  assert.equal(await page.locator('.topbar .eyebrow').textContent(), 'Pomodoist-Stg');
  assert.deepEqual(await page.locator('.navigation [data-view]').evaluateAll(items => items.map(item => item.dataset.view)), ['inbox', 'today', 'upcoming', 'all', 'focus']);
  assert.equal(await page.locator('#sign-out').getAttribute('hidden'), '');
  await waitView('Сегодня');
  assert.equal(await page.locator('#week button').count(), 7);
  const today = await page.locator('#week [aria-current=date]').getAttribute('data-day');
  assert.equal(await page.locator('#week [aria-pressed=true]').getAttribute('data-day'), today);
  assert.equal(await page.locator('.appointment').count(), 1);
  await page.locator('#layout-toggle').click();
  assert.equal(await page.locator('.appointment').count(), 0);
  assert.ok(await task(1).isVisible());
  await page.locator('#layout-toggle').click();
  await page.locator('#week-next').click();
  await page.locator('#empty').filter({ hasText: 'Здесь пока нет задач' }).waitFor();
  const selected = await page.locator('#week [aria-pressed=true]').getAttribute('data-day');
  assert.equal(Date.parse(selected) - Date.parse(today), 7 * 86400000);
  await page.locator('#week-prev').click();
  await waitView('Сегодня');
  await nav('inbox'); await waitView('Входящие');
  assert.equal(await page.locator('.task').count(), 6);
  const initialSnapshots = snapshotRequests;
  await page.waitForTimeout(5500);
  assert.equal(snapshotRequests, initialSnapshots);
  if (output) {
    await mkdir(output, { recursive: true });
    for (const theme of ['light', 'dark']) {
      await page.evaluate(theme => { window.Telegram.WebApp.colorScheme = theme; window.testTelegram.handlers.themeChanged(); }, theme);
      await page.screenshot({ path: `${output}/inbox-${theme}.png`, fullPage: true });
    }
    await page.evaluate(() => { window.Telegram.WebApp.colorScheme = 'light'; window.testTelegram.handlers.themeChanged(); });
  }
  await page.locator('#next-page').click();
  await page.waitForFunction(() => document.querySelector('#page-number').textContent === '2 / 2');
  await page.locator('#task-list:not([hidden])').waitFor();
  assert.equal(await page.locator('.task').count(), 2);
  await nav('upcoming'); await waitView('Предстоящее');
  assert.equal(await page.locator('.task-title').textContent(), 'Задача проекта');
  await nav('today'); await waitView('Сегодня');
  await task(1).click(); await page.locator('#edit-title:enabled').waitFor();
  assert.match(await page.locator('#image-status').textContent(), /привяжите аккаунт/);
  await page.locator('#edit-title').fill('Улучшить Telegram Mini App');
  await page.locator('#edit-note').fill('Карточка задачи, расписание и приоритет');
  await page.locator('#edit-priority').selectOption('2');
  await page.locator('#edit-date').fill(future);
  await page.locator('#save-task').click();
  await page.locator('#task-dialog').waitFor({ state: 'hidden' });
  await synced();
  assert.equal(model.tasks.get(id(1)).description, 'Карточка задачи, расписание и приоритет');
  assert.equal(model.tasks.get(id(1)).priority, 2);
  assert.equal(await page.locator('.task').count(), 0);
  await nav('upcoming'); await waitView('Предстоящее');
  assert.equal(await page.locator('.task').count(), 2);
  await page.locator(`[data-complete="${id(1)}"]`).click(); await synced();
  assert.equal(await task(1).count(), 0);
  await page.locator('#undo-button').click(); await synced();
  assert.equal(await task(1).count(), 1);
  holdCommand = 'task.complete';
  await page.locator(`[data-complete="${id(1)}"]`).click();
  await page.waitForFunction(() => !!localStorage.getItem('pomodoist.telegram.pending.v1'));
  await nav('today'); await waitView('Сегодня');
  releaseCommand(); await synced();
  assert.equal(await page.locator('#inbox-title').textContent(), 'Сегодня');
  await nav('inbox'); await waitView('Входящие');
  await task(2).click(); await page.locator('#edit-title:enabled').waitFor();
  await page.locator('#edit-note').fill('Черновик сохранён');
  await closeTask();
  await task(2).click(); await page.locator('#edit-title:enabled').waitFor();
  assert.equal(await page.locator('#edit-note').inputValue(), 'Черновик сохранён');
  put({ ...model.tasks.get(id(2)), content: 'Изменено на другом устройстве' });
  await page.locator('#save-task').click();
  await page.locator('#detail-error').filter({ hasText: 'изменилась' }).waitFor();
  assert.equal(await page.locator('#edit-note').inputValue(), 'Черновик сохранён');
  await page.locator('#refresh-task').click();
  await page.waitForFunction(() => document.querySelector('#edit-title').value === 'Изменено на другом устройстве');
  await page.locator('#save-task').click(); await page.locator('#task-dialog').waitFor({ state: 'hidden' });
  assert.equal(model.tasks.get(id(2)).content, 'Изменено на другом устройстве');
  assert.equal(model.tasks.get(id(2)).description, 'Черновик сохранён');
  await task(2).click(); await page.locator('#edit-title:enabled').waitFor();
  await page.locator('#start-focus').click(); await waitView('Фокус'); await synced();
  await page.locator('#focus-toggle').click(); await synced();
  assert.equal(focus().interval.status, 'paused');
  assert.ok(await page.evaluate(() => window.testTelegram.haptics.length > 0));
  await page.reload(); await page.locator('#app:not([hidden])').waitFor();
  assert.equal(await page.locator('#focus-toggle').textContent(), 'Продолжить');
  await page.locator('#focus-toggle').click(); await synced();
  assert.equal(focus().interval.status, 'running');
  await page.locator('#focus-stop').click(); await synced();
  assert.equal(focus(), null);
  await nav('focus'); await page.locator('#focus-empty:not([hidden])').waitFor();
  const taskCount = model.tasks.size;
  dropReply = 'focus.start';
  await page.locator('#focus-start').click();
  await page.locator('#toast:not([hidden])').waitFor();
  assert.equal(focus().run.taskId, null);
  const standaloneRunId = focus().run.id;
  await page.reload(); await page.locator('#app:not([hidden])').waitFor(); await synced();
  assert.equal(focus().run.id, standaloneRunId);
  assert.equal(focus().run.taskId, null);
  assert.equal(model.tasks.size, taskCount);
  assert.equal(await page.locator('#focus-task').textContent(), 'Фокус');
  await page.locator('#focus-toggle').click(); await synced();
  assert.equal(focus().interval.status, 'paused');
  await page.reload(); await page.locator('#app:not([hidden])').waitFor();
  assert.equal(await page.locator('#focus-toggle').textContent(), 'Продолжить');
  await page.locator('#focus-toggle').click(); await synced();
  assert.equal(focus().interval.status, 'running');
  await page.locator('#focus-stop').click(); await synced();
  assert.equal(focus(), null);
  await nav('inbox'); await waitView('Входящие');
  await task(3).click(); await page.locator('#edit-title:enabled').waitFor();
  await page.locator('#delete-task').click();
  assert.equal(model.tasks.get(id(3)).isDeleted, undefined);
  await page.locator('#cancel-delete').click();
  assert.equal(model.tasks.get(id(3)).isDeleted, undefined);
  await page.locator('#delete-task').click(); await page.locator('#confirm-delete').click();
  await page.locator('#task-dialog').waitFor({ state: 'hidden' }); await synced();
  assert.equal(model.tasks.get(id(3)).isDeleted, true);
  unavailable = true;
  await page.locator('#task-input').fill('Без сети'); await page.locator('#add-button').click();
  await page.locator('#sync-status').filter({ hasText: 'Ожидаем' }).waitFor();
  const pending = JSON.parse(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.pending.v1')));
  await page.reload(); await page.locator('#error:not([hidden])').waitFor();
  unavailable = false;
  await page.locator('#retry-button').click(); await page.locator('#app:not([hidden])').waitFor(); await synced();
  assert.equal([...model.tasks.values()].filter(t => t.content === 'Без сети').length, 1);
  assert.ok(receipts.has(pending[0].id));
  await nav('inbox'); await waitView('Входящие');
  dropReply = 'task.create';
  await page.locator('#task-input').fill('Ответ потерян после сохранения'); await page.locator('#add-button').click();
  await page.locator('#toast:not([hidden])').waitFor();
  assert.ok(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.pending.v1')));
  await page.reload(); await page.locator('#app:not([hidden])').waitFor(); await synced();
  assert.equal([...model.tasks.values()].filter(t => t.content === 'Ответ потерян после сохранения').length, 1);
  await page.locator('#account-button').click(); await page.locator('#link-account').click();
  await page.waitForFunction(() => window.testTelegram.links.length > 0);
  assert.match(await page.evaluate(() => window.testTelegram.links.at(-1)), /telegram-account-link/);
  fixture.linked = true;
  await page.locator('#close-settings').click(); await page.locator('#refresh-button').click();
  await page.waitForFunction(() => document.querySelector('#link-account').hidden);
  assert.equal(await page.locator('#sign-out').getAttribute('hidden'), null);
  await nav('inbox'); await waitView('Входящие');
  await task(2).click(); await page.locator('#attach-images:enabled').waitFor();
  const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=', 'base64');
  const file = { name: 'Файл.png', mimeType: 'image/png', buffer: png };
  const picker = page.locator('#image-files');
  await picker.setInputFiles({ ...file, mimeType: 'image/svg+xml', name: 'bad.svg' });
  await page.locator('#image-status').filter({ hasText: '20 МБ' }).waitFor();
  assert.equal(images.size, 0);
  failUpload = true;
  await picker.setInputFiles(file);
  await page.locator('#image-status').filter({ hasText: 'Не удалось' }).waitFor();
  assert.equal(imageBytes.size, 0);
  failUpload = false;
  await picker.setInputFiles([file, { ...file, name: 'very-long-'.repeat(12) + '.png' }]);
  await page.locator('.task-image img').nth(1).waitFor();
  assert.equal(imageBytes.size, 2);
  await page.locator('.task-image').first().click();
  await page.locator('#image-preview[open] img').waitFor();
  assert.equal(await page.locator('#image-name').textContent(), file.name);
  await page.evaluate(() => window.Telegram.WebApp.BackButton.click());
  await page.locator('#image-preview').waitFor({ state: 'hidden' });
  assert.ok(await page.locator('#task-dialog').isVisible());
  await closeTask();
  imagePermission = false;
  await task(2).click();
  await page.locator('#image-status').filter({ hasText: 'Pomodoist Pro' }).waitFor();
  assert.ok(await page.locator('#attach-images').isDisabled());
  assert.equal(await page.locator('.task-image').count(), 2);
  await closeTask();
  imagePermission = true;
  for (const theme of ['light', 'dark']) {
    await page.evaluate(theme => { window.Telegram.WebApp.colorScheme = theme; window.testTelegram.handlers.themeChanged(); }, theme);
    assert.equal(await page.locator('html').getAttribute('data-theme'), theme);
    await nav('focus'); await page.locator('#focus-empty:not([hidden])').waitFor();
    for (const width of [320, 390]) {
      await page.setViewportSize({ width, height: 844 });
      assert.equal(await page.locator('#focus-start').isVisible(), true);
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    }
    if (output) await page.screenshot({ path: `${output}/focus-ready-${theme}.png`, fullPage: true });
    await nav('inbox'); await waitView('Входящие');
    if (output) await page.screenshot({ path: `${output}/mini-app-${theme}.png`, fullPage: true });
    await task(2).click(); await page.locator('#edit-title:enabled').waitFor();
    assert.ok(await page.locator('#task-dialog').evaluate(el => el.scrollWidth <= el.clientWidth));
    if (output) await page.screenshot({ path: `${output}/task-${theme}.png` });
    await page.evaluate(() => window.Telegram.WebApp.BackButton.click());
    await page.locator('#task-dialog').waitFor({ state: 'hidden' });
  }
  await nav('today'); await waitView('Сегодня');
  await page.locator('#day-add').click();
  await page.locator('#task-input').fill('Отчёт P1 2п');
  assert.match(await page.locator('#quick-preview').innerText(), /P1 · Фокус × 2/);
  await page.locator('#task-input').press('Enter'); await synced();
  const report = [...model.tasks.values()].find(t => t.content === 'Отчёт');
  assert.equal(report.priority, 1);
  assert.equal(report.estimatedFocusIntervals, 2);
  assert.equal(JSON.parse(report.dueJson).date, new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Moscow' }).format(new Date()));
  const row = page.locator(`[data-task="${report.id}"]`);
  assert.match(await row.innerText(), /Фокус 0\/2/);
  await row.click();
  await page.locator('#edit-estimate:enabled').waitFor();
  assert.equal(await page.locator('#edit-estimate').inputValue(), '2');
  await page.locator('#edit-estimate').fill('3');
  await page.locator('#save-task').click();
  await page.locator('#task-dialog').waitFor({ state: 'hidden' }); await synced();
  assert.match(await row.innerText(), /Фокус 0\/3/);
  await page.locator('#week-next').click();
  await page.locator('#empty').filter({ hasText: 'Здесь пока нет задач' }).waitFor();
  await page.locator('#day-add').click();
  await page.locator('#task-input').fill('Тренировка 2п');
  await page.locator('#add-time').fill('01:15');
  await page.waitForFunction(() => localStorage.getItem('pomodoist.telegram.draft-schedule.v1')?.endsWith('T01:15'));
  await page.reload();
  await page.locator('#add-time:visible').waitFor();
  assert.equal(await page.locator('#week [aria-pressed=true]').getAttribute('data-day'), selected);
  assert.equal(await page.locator('#add-time').inputValue(), '01:15');
  assert.equal(await page.locator('#task-input').inputValue(), 'Тренировка 2п');
  await page.locator('#add-button').click(); await synced();
  const timed = [...model.tasks.values()].find(t => t.content === 'Тренировка');
  assert.equal(timed.durationSeconds, 3000);
  assert.equal(JSON.parse(timed.dueJson).start, new Date(Date.parse(selected + 'T01:15:00+03:00')).toISOString());
  assert.equal(await page.locator('.task .slot').textContent(), '01:15');
  assert.equal(await page.locator('.now').count(), 0);
  assert.equal(await page.locator('#week .occupied[aria-pressed=true]').count(), 1);
  await page.locator(`[data-task="${timed.id}"]`).click();
  await page.locator('#edit-time:enabled').waitFor();
  assert.equal(await page.locator('#edit-time').inputValue(), '01:15');
  await page.locator('#edit-time').fill('17:00');
  await page.locator('#save-task').click();
  await page.locator('#task-dialog').waitFor({ state: 'hidden' }); await synced();
  assert.equal(await page.locator('.task .slot').textContent(), '17:00');
  assert.equal(model.tasks.get(timed.id).durationSeconds, 3000);
  await page.locator('#week button[aria-pressed=false]').first().click();
  await page.locator('#empty').filter({ hasText: 'Здесь пока нет задач' }).waitFor();
  await page.locator('#week .occupied').click();
  await page.locator('.appointment').waitFor();
  await page.locator(`[data-complete="${timed.id}"]`).click(); await synced();
  assert.equal(await page.locator('#week .occupied').count(), 0);
  await page.locator('#undo-button').click(); await synced();
  assert.equal(await page.locator('#week .occupied').count(), 1);
  await nav('all'); await waitView('Поиск');
  const search = page.locator('#search-input');
  await search.fill('ЧЕРНОВИК'); await waitView('Поиск');
  assert.equal(await page.locator('.task-title').textContent(), 'Изменено на другом устройстве');
  await search.fill('отчёт'); await waitView('Поиск');
  assert.equal(await page.locator('.task').count(), 1);
  const check = page.locator(`[data-complete="${report.id}"]`);
  blockCompletion = true;
  await check.click(); await synced();
  await page.locator('#toast-text').filter({ hasText: 'заблокирована' }).waitFor();
  assert.equal(await check.isChecked(), false);
  blockCompletion = false;
  await check.click(); await synced();
  assert.equal(await row.count(), 0);
  const filter = async view => {
    await page.locator(`#search-panel [data-view="${view}"]`).click();
    await waitView('Поиск');
    assert.equal(await search.inputValue(), 'отчёт');
  };
  await filter('completed');
  assert.equal(await check.isChecked(), true);
  await check.click(); await synced();
  assert.equal(await row.count(), 0);
  await filter('any');
  assert.equal(await check.isChecked(), false);
  await check.click(); await synced();
  assert.equal(await check.isChecked(), true);
  await page.evaluate(() => window.Telegram.WebApp.BackButton.click());
  await waitView('Сегодня');
  assert.equal(await search.inputValue(), '');
  await nav('inbox'); await waitView('Входящие');
  await page.evaluate(() => {
    localStorage.setItem('pomodoist.telegram.draft.v1', 'Сохранить черновик');
    localStorage.setItem('pomodoist.telegram.task-draft.v1.fixture', 'detail');
    window.testTelegram.confirmResult = false;
  });
  await page.locator('#account-button').click();
  await page.locator('#sign-out').click();
  assert.equal(isLinked(), true);
  assert.equal(unlinkRequests, 0);
  assert.equal(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.draft.v1')), 'Сохранить черновик');
  await page.evaluate(() => { window.testTelegram.confirmResult = true; });
  unlinkUnavailable = true;
  await page.locator('#sign-out').click();
  await page.locator('#account-error:not([hidden])').waitFor();
  assert.equal(isLinked(), true);
  assert.equal(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.task-draft.v1.fixture')), 'detail');
  await page.locator('#close-settings').click();
  unavailable = true;
  await page.locator('#task-input').fill('Discard on logout'); await page.locator('#add-button').click();
  await page.locator('#sync-status').filter({ hasText: 'Ожидаем' }).waitFor();
  unavailable = false;
  await page.evaluate(() => localStorage.setItem('pomodoist.telegram.draft.v1', 'Удалить черновик'));
  await page.locator('#account-button').click();
  await page.locator('#sign-out:enabled').waitFor();
  unlinkUnavailable = false;
  await page.locator('#sign-out').click();
  await page.locator('#settings-dialog').waitFor({ state: 'hidden' });
  assert.equal(isLinked(), false);
  assert.equal(await page.locator('.task').count(), 0);
  assert.equal(await page.locator('#inbox-title').textContent(), 'Сегодня');
  assert.equal(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.draft.v1')), null);
  assert.equal(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.pending.v1')), null);
  assert.equal(await page.evaluate(() => localStorage.getItem('pomodoist.telegram.task-draft.v1.fixture')), null);
  // The five bottom tabs and three status filters must fit narrow webviews,
  // including long localized labels and RTL. Use the same signed fixture.
  await page.setViewportSize({ width: 320, height: 640 });
  for (const language of ['en', 'ru', 'de', 'es', 'fr', 'pt-BR', 'ja', 'ko', 'zh', 'ar']) {
    await page.goto('https://mini.example/telegram/?lang=' + language);
    await page.locator('#app:not([hidden])').waitFor();
    assert.equal(await page.locator('html').getAttribute('lang'), language);
    assert.equal(await page.locator('html').getAttribute('dir'), language === 'ar' ? 'rtl' : 'ltr');
    assert.ok(await page.evaluate(() => [document.documentElement, ...document.querySelectorAll(
      '#week, #week button, #week-header',
    )].every(el => el.scrollWidth <= el.clientWidth + 1)), language);
    await nav('all');
    await page.locator('#search-panel:not([hidden])').waitFor();
    assert.ok(await page.evaluate(() => [document.documentElement, ...document.querySelectorAll(
      '.navigation, .navigation button, .filters, .filters button',
    )].every(el => el.scrollWidth <= el.clientWidth + 1)), language);
  }
  assert.deepEqual(errors, []);
  console.log('Mini App browser checks passed: delayed modules and SDK, shared Focus, task images, task lifecycle, Quick Add, search, blocking, drafts, conflicts, focus, replay, linking, logout, polling, themes, mobile layout.');
} finally { await browser.close(); }
