import assert from 'node:assert/strict';
import { pomodoistState } from '../_shared/pomodoist_state.ts';
import { telegramSnapshot } from '../_shared/pomodoist_snapshots.ts';
import { telegramCommandOps } from '../_shared/pomodoist_commands.ts';
import { createTelegramStore } from './store.ts';
import { taskOperations, validateCommand } from './commands.ts';

Deno.test('shared Focus exposes only control flags and sends revisioned commands through the mapped RPC', async () => {
  const now = new Date();
  const account = { telegramUserId: '42', userId: crypto.randomUUID(), clientId: crypto.randomUUID(), linked: true };
  const run = { id: crypto.randomUUID(), status: 'active' };
  const interval = { id: crypto.randomUUID(), runId: run.id, type: 'work', status: 'ready', plannedSeconds: 1500 };
  const live = { run, interval, revision: 8, preset: { allowPause: false, strictMode: true }, profileId: 'private' };
  const rows = [
    { entity_type: 'focus_run', entity_id: run.id, data: run },
    { entity_type: 'focus_interval', entity_id: interval.id, data: interval },
    { entity_type: 'focus_live', entity_id: 'current', data: live },
  ];
  const cmd = { id: crypto.randomUUID(), type: 'focus.startReady', runId: run.id, intervalId: interval.id, focusRevision: 8 };
  let requests = 0;
  const admin = {
    from(table: string) {
      const q = {
        select: () => q, eq: () => q, is: () => q, gt: () => q, order: () => q,
        in(_key: string, types: string[]) { assert.ok(types.includes('focus_live')); return q; },
        maybeSingle() { assert.equal(table, 'pomodoist_telegram_accounts'); return { data: account }; },
        limit() { assert.equal(table, 'sync_entities'); return { data: rows }; },
      };
      return q;
    },
    rpc(name: string, args: Record<string, unknown>) {
      assert.equal(name, 'pomodoist_telegram_focus');
      assert.deepEqual(args, { p_telegram_user_id: '42', p_client_id: account.clientId, p_expected_user_id: account.userId, p_command: cmd });
      requests++;
      if (requests > 1) return { data: { code: 'revision_conflict' } };
      interval.status = 'running';
      live.revision++;
      return { data: { code: null } };
    },
  };
  const store = createTelegramStore(admin as unknown as Parameters<typeof createTelegramStore>[0],
    'https://app.example.com', { telegramSnapshot, pomodoistState, telegramCommandOps });
  const result = await store.snapshot(account, now) as { focus: { revision: number; strictMode: boolean; allowPause: boolean } };
  assert.equal(result.focus.revision, 8);
  assert.equal(result.focus.strictMode, true);
  assert.equal(result.focus.allowPause, false);
  assert.ok(!JSON.stringify(result).includes('private'));
  for (const focusRevision of [undefined, -1, 0.1, '8']) {
    assert.throws(() => validateCommand({ ...cmd, focusRevision }), /invalid_focus_revision/);
  }
  await assert.rejects(() => store.command({ ...account, linked: false }, cmd, now), /focus_changed/);
  const updated = await store.command(account, cmd, now) as { focus: { revision: number; interval: { status: string } } };
  assert.equal(updated.focus.revision, 9);
  assert.equal(updated.focus.interval.status, 'running');
  await assert.rejects(() => store.command(account, cmd, now), /focus_changed/);
  assert.equal(requests, 2);
  assert.throws(() => taskOperations(pomodoistState(rows), { ...cmd, type: 'focus.stop', focusRevision: undefined }, now), /focus_changed/);
});
