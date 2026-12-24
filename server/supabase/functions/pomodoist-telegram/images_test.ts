import assert from 'node:assert/strict';
import { taskImage } from './images.ts';

const account = { telegramUserId: '42', userId: 'account', clientId: 'client', linked: true };
const uploadId = crypto.randomUUID();
const file = { action: 'reserveUpload', uploadId, taskId: 'task', contentType: 'image/png', bytes: 42, name: 'photo.png' };
const settings = { enabled: true, publicUrl: 'https://api.example.com' };
Deno.test('image validation rejects guests, empty, oversized and active content before storage', async () => {
  const admin = {} as Parameters<typeof taskImage>[0];
  await assert.rejects(taskImage(admin, settings, { ...account, linked: false }, file), /link_required/);
  await assert.rejects(taskImage(admin, { enabled: false }, account, file), /storage_unavailable/);
  for (const bad of [{ contentType: 'image/svg+xml' }, { name: '../path' }, { bytes: 0 }, { bytes: 20_000_001 }, { action: 'deleteAttachment' }]) {
    await assert.rejects(taskImage(admin, settings, account, { ...file, ...bad }), /invalid_image/);
  }
});
Deno.test('upload and preview sign only the RPC path and strip client-controlled ownership', async () => {
  const path = 'files/server-path';
  const signed = { data: { signedUrl: 'https://internal.example/storage/v1/object/signed?token=test' } };
  const admin = {
    rpc(name: string, args: Record<string, unknown>) {
      assert.equal(name, 'pomodoist_telegram_images');
      assert.equal(args.p_expected_user_id, account.userId);
      assert.equal(args.p_client_id, account.clientId);
      assert.equal(args.p_telegram_user_id, '42');
      assert.ok(!('personalUserId' in (args.p_request as object)));
      assert.ok(!('objectPath' in (args.p_request as object)));
      return { data: { objectPath: path } };
    },
    storage: { from(bucket: string) {
      assert.equal(bucket, 'pomodoist-shared');
      return {
        createSignedUploadUrl(key: string, options: unknown) {
          assert.equal(key, path);
          assert.deepEqual(options, { upsert: false });
          return signed;
        },
        createSignedUrl(key: string, seconds: number) {
          assert.equal(key, path);
          assert.equal(seconds, 60);
          return signed;
        },
      };
    } },
  } as unknown as Parameters<typeof taskImage>[0];
  for (const request of [file, { action: 'download', taskId: 'task', attachmentId: uploadId }]) {
    const data = await taskImage(admin, settings, account, { ...request, personalUserId: 'other', objectPath: 'stolen' });
    assert.deepEqual(data, { url: 'https://api.example.com/storage/v1/object/signed?token=test' });
  }
});
