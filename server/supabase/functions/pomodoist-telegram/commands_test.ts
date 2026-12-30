import assert from 'node:assert/strict';
import { validateCommand, taskOperations, taskPage, snapshotOptions, stableUuid } from './commands.ts';
const test = Deno.test;
const id = '11111111-1111-4111-8111-111111111111';
const child = '22222222-2222-4222-8222-222222222222';
const commandId = '33333333-3333-4333-8333-333333333333';
const now = new Date('2026-09-07T10:00:00Z');
function state(rows: Record<string, unknown>[] = []) {
  return { tasks: new Map(rows.map(row => [String(row.id), row])), projects: new Map(),
    focusRuns: new Map(), focusIntervals: new Map(), entities: rows.map(row => ({ entityType: 'task', entityId: String(row.id), serverRevision: 7, data: row })) };
}
const task = { id, content: 'Read', description: 'Keep me', status: 'open', projectId: 'inbox', updatedAt: '2026-09-06T00:00:00Z' };
function command(type: string, extra: Record<string, unknown> = {}) { return { type, id: commandId, taskId: id, ...extra }; }
test('Focus can start without a task but still rejects invalid tasks and concurrent sessions', () => {
  for (const taskId of [undefined, null]) {
    const start = command('focus.start', { taskId });
    assert.equal(taskOperations(state(), start, now), null);
    const active = state();
    active.focusRuns.set('run', { id: 'run', taskId: null, status: 'active' });
    assert.throws(() => taskOperations(active, start, now), /focus_already_active/);
  }
  for (const taskId of ['', false, 42, 'invalid']) {
    assert.throws(() => validateCommand(command('focus.start', { taskId })), /invalid_task_id/);
  }
  assert.throws(() => taskOperations(state(), command('focus.start'), now), /task_not_found/);
  assert.throws(() => taskOperations(state([{ ...task, status: 'completed' }]), command('focus.start'), now), /task_not_found/);
  assert.throws(() => validateCommand(command('task.complete', { taskId: null })), /invalid_task_id/);
});
test('update is a captured patch, not a stale full row', () => {
  const [op] = taskOperations(state([task]), command('task.update', { patch: { content: 'Edited' } }), now)!;
  assert.equal(op.payload.content, 'Edited'); assert.equal(op.payload.schemaVersion, 1);
  assert.equal('description' in op.payload, false); assert.equal(op.opId, commandId);
});
test('delete tombstones the entire subtree atomically with stable receipt ids', () => {
  const rows = [task, { ...task, id: child, parentId: id }];
  const a = taskOperations(state(rows), command('task.delete'), now)!;
  const b = taskOperations(state(rows), command('task.delete'), now)!;
  assert.deepEqual(a, b); assert.equal(a.length, 2); assert.ok(a.every(op => op.operation === 'delete'));
});
test('completion includes descendants and completion receipts without copying unrelated fields', () => {
  const ops = taskOperations(state([task, { ...task, id: child, parentId: id }]), command('task.complete'), now)!;
  assert.equal(ops.length, 4); assert.equal(ops.filter(op => op.entityType === 'task_completion').length, 2);
  assert.equal(ops[0].payload.status, 'completed'); assert.equal('content' in ops[0].payload, false);
});
test('already completed tasks are no-ops', () => assert.deepEqual(taskOperations(state([{ ...task, status: 'completed' }]), command('task.complete'), now), []));
test('cross-account and deleted task ids cannot be mutated', () => {
  assert.throws(() => taskOperations(state([]), command('task.update', { patch: { content: 'x' } }), now), /task_not_found/);
  assert.throws(() => taskOperations(state([{ ...task, isDeleted: true }]), command('task.delete'), now), /task_not_found/);
});
test('stale revisions cannot overwrite a newer edit', () => assert.throws(() => taskOperations(state([task]), command('task.update', { expectedRevision: 6, patch: { content: 'x' } }), now), /task_changed/));
test('rejects ownership, structure and unsupported patch fields', () => {
  for (const patch of [{ userId: 'other' }, { projectId: 'other' }, { content: '' }, { priority: 9 }, { content: 'x'.repeat(2001) }])
    assert.throws(() => validateCommand(command('task.update', { patch })));
});
test('validates real calendar dates and timed durations', () => {
  for (const due of [{ type: 'allDay', date: '2026-02-30' }, { type: 'timed', start: '2026-09-07T10:00:00Z', end: '2026-09-07T09:00:00Z' }])
    assert.throws(() => validateCommand(command('task.update', { patch: { dueJson: JSON.stringify(due) } })));
});
test('timed creation requires a complete interval without a competing all-day date', () => {
  const start = '2026-09-07T10:00:00Z', end = '2026-09-07T10:25:00Z';
  const create = (fields: Record<string, unknown>) => validateCommand(command('task.create', { content: 'Test', ...fields }));
  create({ start, end });
  for (const fields of [{ start }, { end }, { start, end: start }, { start: end, end: start },
    { start, end, date: '2026-09-07' }, { start: 'invalid', end }]) {
    assert.throws(() => create(fields), /invalid_task_schedule/);
  }
});
test('schedule edits update duration and preserve recurrence metadata', () => {
  const recurrence = { unit: 'week', interval: 1, weekdays: [1, 3, 5], seriesId: id };
  const ops = taskOperations(state([{ ...task, dueJson: JSON.stringify({ type: 'allDay', date: '2026-09-07', recurrence }) }]), command('task.update', { patch: { dueJson: JSON.stringify({ type: 'allDay', date: '2026-09-08' }) } }), now)!;
  assert.deepEqual(JSON.parse(String(ops[0].payload.dueJson)).recurrence, recurrence); assert.equal(ops[0].payload.durationSeconds, null);
});
test('recurring deletion is rejected instead of silently ending a series', () => assert.throws(() => taskOperations(state([{ ...task, dueJson: JSON.stringify({ type: 'allDay', date: '2026-09-07', recurrence: {} }) }]), command('task.delete'), now), /recurring_task_requires_app/));
test('rejects batches larger than the existing RPC limit without partial deletion', () => {
  const rows = [task, ...Array.from({ length: 50 }, (_, n) => ({ ...task, id: `child${n}`, parentId: id }))];
  assert.throws(() => taskOperations(state(rows), command('task.delete'), now), /task_batch_too_large/);
});
test('cannot delete a task associated with active Focus', () => {
  const s = state([task]); s.focusRuns.set('run', { id: 'run', taskId: id, status: 'active' });
  assert.throws(() => taskOperations(s, command('task.delete'), now), /task_has_active_focus/);
});
test('Today includes overdue and respects the requested IANA timezone', () => {
  const s = state([{ ...task, dueJson: JSON.stringify({ type: 'timed', start: '2026-09-07T23:30:00Z', end: '2026-09-08T00:00:00Z' }) }]);
  assert.equal(taskPage(s, new Date('2026-09-07T20:00:00Z'), { view: 'today', timeZone: 'Europe/Helsinki' }).total, 0);
  assert.equal(taskPage(s, new Date('2026-09-08T04:00:00Z'), { view: 'today', timeZone: 'Europe/Helsinki' }).total, 1);
});
test('calendar orders local times before paging, includes only open week markers and keeps overdue on Today', () => {
  const timed = (hour: number) => ({ ...task, id: String(hour), orderKey: String(20 - hour),
    dueJson: JSON.stringify({ type: 'timed', start: `2026-09-07T${hour}:00:00Z` }) });
  const dated = (id: string, date: string) => ({ ...task, id, dueJson: JSON.stringify({ type: 'allDay', date }) });
  const model = state([
    ...[15, 13, 16, 11, 12, 14, 10, 23].map(timed), dated('old', '2026-09-06'),
    dated('all-day', '2026-09-07'), { ...dated('done', '2026-09-08'), status: 'completed' },
    { ...dated('hidden', '2026-09-08'), projectId: 'archived' }, dated('later', '2026-09-14'),
  ]);
  model.projects.set('archived', { isArchived: true });
  const options = { view: 'today', day: '2026-09-07', timeZone: 'Europe/Helsinki' };
  const first = taskPage(model, now, options);
  assert.deepEqual(first.tasks.map(t => t.id), ['10', '11', '12', '13', '14', '15']);
  assert.equal(first.calendar?.hasMoreTimed, true);
  assert.equal(first.calendar?.counts['2026-09-07'], 8);
  assert.equal(first.calendar?.counts['2026-09-08'], 1);
  assert.equal(first.calendar?.counts['2026-09-14'], undefined);
  const last = taskPage(model, now, { ...options, page: 1 });
  assert.equal(last.calendar?.previousStart, Date.parse('2026-09-07T15:00:00Z'));
  assert.deepEqual(last.tasks.map(t => t.id), ['16', 'all-day', 'old']);
  assert.deepEqual(taskPage(model, now, { ...options, day: '2026-09-08' }).tasks.map(t => t.id), ['23']);
  assert.equal(taskPage(model, now, { ...options, day: '2026-09-05' }).total, 0);
  for (const day of ['2026-02-29', '0000-01-01', 'bad', 42]) assert.throws(() => snapshotOptions({ ...options, day }), /invalid_day/);
  assert.throws(() => snapshotOptions({ ...options, view: 'inbox' }), /invalid_day/);
});
test('task lists are paginated and hide archived projects', () => {
  const s = state(Array.from({ length: 15 }, (_, n) => ({ ...task, id: String(n) })));
  assert.equal(taskPage(s, now, { view: 'inbox', page: 1 }).tasks.length, 6);
  assert.equal(taskPage(s, now, { view: 'inbox', page: 99 }).page, 2);
  s.projects.set('inbox', { isArchived: true }); assert.equal(taskPage(s, now, {}).total, 0);
});
test('snapshot parameters fail closed on invalid zones and page numbers', () => {
  assert.throws(() => snapshotOptions({ timeZone: 'Not/AZone' }));
  assert.throws(() => snapshotOptions({ page: -1 }));
  assert.throws(() => snapshotOptions({ view: 'everything-secret' }));
});
test('All tasks includes undated project tasks, keeps pagination and hides unavailable tasks', () => {
  const rows = Array.from({ length: 8 }, (_, n) => ({ ...task, id: String(n), projectId: 'work' }));
  const s = state([...rows,
    { ...task, id: 'done', status: 'completed' },
    { ...task, id: 'deleted', isDeleted: true },
    { ...task, id: 'archived', projectId: 'archived' },
    { ...task, id: 'deleted-project', projectId: 'deleted-project' },
  ]);
  s.projects.set('archived', { isArchived: true });
  s.projects.set('deleted-project', { isDeleted: true });
  assert.deepEqual(snapshotOptions({ view: 'all', page: 1 }), { view: 'all', page: 1 });
  const result = taskPage(s, now, { view: 'all', page: 1 });
  assert.equal(result.total, 8); assert.equal(result.pages, 2); assert.equal(result.tasks.length, 2);
  assert.ok(result.tasks.every(row => row.projectId === 'work'));
  assert.equal(taskPage(s, now, { view: 'inbox' }).total, 0);
  assert.equal(taskPage(s, now, { view: 'today' }).total, 0);
  assert.equal(taskPage(s, now, { view: 'upcoming' }).total, 0);
  assert.equal(taskPage(s, now, { view: 'completed' }).total, 1);
});
test('stable action ids are valid deterministic UUIDs', async () => {
  const a = await stableUuid('telegram:42:100'); assert.equal(a, await stableUuid('telegram:42:100'));
  assert.notEqual(a, await stableUuid('telegram:43:100'));
  assert.match(a, /^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/);
});

test('timed schedules reject normalized invalid calendar dates', () => {
  assert.throws(() => validateCommand({ type: 'task.update', id: commandId, taskId: id,
    patch: { dueJson: JSON.stringify({ type: 'timed', start: '2026-02-30T10:00:00Z', end: '2026-03-03T10:00:00Z' }) } }), /invalid_task_schedule/);
});

test('search filters before pagination, respects project visibility and keeps the selected status', () => {
  const s = state(Array.from({ length: 10 }, (_, n) => ({
    ...task, id: String(n), content: n === 9 ? 'Отчёт' : 'Read', description: n === 8 ? 'Отчёт' : null,
    status: n === 8 ? 'completed' : 'open', projectId: n === 7 ? 'private' : 'work',
  })));
  s.projects.set('private', { name: 'Отчёт', isArchived: true });
  s.projects.set('work', { name: 'Project' });
  assert.deepEqual(taskPage(s, now, { view: 'all', search: ' ОТЧЁТ ' }).tasks.map(t => t.id), ['9']);
  assert.deepEqual(taskPage(s, now, { view: 'completed', search: 'отчёт' }).tasks.map(t => t.id), ['8']);
  assert.equal(taskPage(s, now, { view: 'any', search: 'отчёт' }).total, 2);
  assert.equal(taskPage(s, now, { view: 'any', search: 'project', page: 1 }).tasks.length, 3);
  for (const search of [true, 'x'.repeat(201)]) assert.throws(() => snapshotOptions({ search }), /invalid_search/);
});

test('rejects invalid Quick Add metadata before writing', () => {
  for (const value of [{ date: '2027-02-29' }, { priority: '1' }, { priority: 0 },
    { estimatedFocusIntervals: 1000 }, { estimatedFocusIntervals: 1.5 }]) {
    assert.throws(() => validateCommand(command('task.create', { content: 'Test', ...value })));
  }
});

test('estimate edits derive the manual flag and leave completed work untouched', () => {
  const update = (patch: Record<string, unknown>) => taskOperations(
    state([{ ...task, completedFocusIntervals: 2 }]), command('task.update', { patch }), now,
  )![0].payload;
  assert.equal(update({ estimatedFocusIntervals: 3 }).isFocusEstimateManual, true);
  assert.equal(update({ estimatedFocusIntervals: null }).isFocusEstimateManual, false);
  assert.equal('completedFocusIntervals' in update({ estimatedFocusIntervals: 1 }), false);
  assert.throws(() => update({ estimatedFocusIntervals: 0 }), /invalid_task_estimate/);
  assert.throws(() => update({ isFocusEstimateManual: true }), /invalid_task_patch/);
});
