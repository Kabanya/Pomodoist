import assert from 'node:assert/strict';
import { quickAdd, weekDates } from './quick-add.js';
import { copy } from './bot_ui.ts';
import { telegramCommandOps } from '../_shared/pomodoist_commands.ts';
import { pomodoistState } from '../_shared/pomodoist_state.ts';

const today = '2028-02-28';

Deno.test('calendar defaults do not shift explicit dates or relative Quick Add words', () => {
  const selected = '2028-03-03';
  assert.equal(quickAdd('Test', today, 'today', selected).date, selected);
  assert.equal(quickAdd('Test сегодня', today, 'today', selected).date, today);
  assert.equal(quickAdd('Test завтра', today, 'today', selected).date, '2028-02-29');
  assert.equal(quickAdd('Test 2028-04-04', today, 'today', selected).date, '2028-04-04');
  assert.deepEqual(weekDates('2027-01-03'), [
    '2026-12-28', '2026-12-29', '2026-12-30', '2026-12-31', '2027-01-01', '2027-01-02', '2027-01-03',
  ]);
});

Deno.test('all ten localized chat examples create the same scheduled Inbox task', () => {
  for (const language of ['en', 'ru', 'pt', 'ja', 'ko', 'de', 'es', 'fr', 'zh', 'ar']) {
    const example = copy(language).welcome.split('\n').at(-1)!;
    const fields = quickAdd(example, today);
    const [op] = telegramCommandOps(pomodoistState([]), {
      type: 'task.create', id: '11111111-1111-4111-8111-111111111111', ...fields,
    }, new Date('2028-03-02T00:00:00Z'));
    assert.equal(op.payload.content, example.split(' ')[0]);
    assert.equal(op.payload.projectId, 'inbox');
    assert.equal(op.payload.priority, 1);
    assert.equal(op.payload.isFocusEstimateManual, true);
    assert.equal(op.payload.estimatedFocusIntervals, 2);
    assert.deepEqual(JSON.parse(String(op.payload.dueJson)), { type: 'allDay', date: '2028-02-29' });
  }
});

Deno.test('Quick Add respects view defaults and retains unsupported or literal input', () => {
  assert.equal(quickAdd('Test', today).date, undefined);
  assert.equal(quickAdd('Test', today, 'today').date, today);
  assert.equal(quickAdd('Test', '2028-12-31', 'upcoming').date, '2029-01-01');
  assert.equal(quickAdd('Test 2028-03-03', today, 'today').date, '2028-03-03');
  for (const title of ['today', 'P2 2p', 'Test 2026-02-29', 'Test 1000п', 'keep  today\n@name #project']) {
    assert.equal(quickAdd(title, today).content, title);
  }
});
