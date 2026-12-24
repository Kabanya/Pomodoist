import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { type JsonMap, TelegramError, uuidPattern } from "./commands.ts";
import type { TelegramIdentity } from "./pomodoist_telegram.ts";

export type ImageSettings = { enabled: boolean; publicUrl?: string };
const bucket = "pomodoist-shared";
const raster = /^image\/(jpeg|png|gif|webp|avif|bmp)$/;

function imageRequest(input: JsonMap): JsonMap {
  const { action, taskId, uploadId, attachmentId, contentType, name, bytes } = input;
  if (typeof taskId !== "string" || !taskId.trim() || taskId.length > 200) throw new TelegramError("invalid_task_id");
  if (action === "capabilities") return { action, taskId };
  if (action === "download" && typeof attachmentId === "string" && uuidPattern.test(attachmentId)) {
    return { action, taskId, attachmentId };
  }
  if (typeof uploadId !== "string" || !uuidPattern.test(uploadId)) throw new TelegramError("invalid_image");
  if (action === "finishUpload") return { action, taskId, uploadId };
  if (action !== "reserveUpload" || typeof name !== "string" || !name.trim() || name.length > 255 ||
    /[\x00-\x1f\x7f/\\]/.test(name) || typeof contentType !== "string" || !raster.test(contentType) ||
    !Number.isSafeInteger(bytes) || Number(bytes) < 1 || Number(bytes) > 20_000_000) {
    throw new TelegramError("invalid_image");
  }
  return { action, taskId, uploadId, contentType, name, bytes };
}

export async function taskImage(admin: SupabaseClient, settings: ImageSettings, account: TelegramIdentity, input: JsonMap): Promise<JsonMap> {
  if (!account.linked) throw new TelegramError("link_required", 403);
  const request = imageRequest(input);
  if (!settings.enabled && request.action === "reserveUpload") throw new TelegramError("storage_unavailable", 503);
  const { data, error } = await admin.rpc("pomodoist_telegram_images", {
    p_telegram_user_id: account.telegramUserId, p_expected_user_id: account.userId,
    p_client_id: account.clientId, p_request: request,
  });
  if (error) {
    if (error.code === "54000") throw new TelegramError("quota_exceeded", 429);
    if (error.code === "42501") throw new TelegramError(error.message === "Pro subscription required" ? "pro_required" : "image_forbidden", 403);
    if (["22023", "22P02"].includes(error.code)) throw new TelegramError("invalid_image");
    throw new TelegramError("storage_unavailable", 503);
  }
  const { objectPath, ...safe } = data;
  if (request.action === "capabilities" && !settings.enabled) return { ...safe, canUpload: false, reason: "storage_unavailable" };
  if (request.action === "reserveUpload" && !safe.finished || request.action === "download") {
    const storage = admin.storage.from(bucket);
    const signed = request.action === "download"
      ? await storage.createSignedUrl(objectPath, 60)
      : await storage.createSignedUploadUrl(objectPath, { upsert: false });
    if (signed.error || !signed.data) throw new TelegramError("storage_unavailable", 503);
    const url = new URL(signed.data.signedUrl);
    const origin = settings.publicUrl ? new URL(settings.publicUrl).origin : url.origin;
    return { ...safe, url: origin + url.pathname + url.search };
  }
  return safe;
}
