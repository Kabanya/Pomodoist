import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';

TaskRecurrence weekly(List<int> days, {int interval = 1}) => TaskRecurrence(
  interval: interval,
  unit: TaskRecurrenceUnit.week,
  seriesId: 'week',
  weekdays: TaskWeekdays(days),
);

void main() {
  test('fast-forward matches calendar search for every weekday selection', () {
    final monday = DateTime.utc(2026, 12, 14);
    for (var mask = 1; mask < 128; mask++) {
      final days = [
        for (var day = 1; day <= 7; day++)
          if ((mask & (1 << (day - 1))) != 0) day,
      ];
      for (final interval in [1, 2, 5]) {
        final start = monday.add(Duration(days: days.first - 1));
        final schedule = TaskSchedule.allDay(
          DateTime(start.year, start.month, start.day),
          recurrence: weekly(days, interval: interval),
        );
        for (final elapsed in [0, 4, 6, 7, 12, 29, 10000]) {
          final now = start.add(Duration(days: elapsed));
          var expected = now.add(const Duration(days: 1));
          while (!days.contains(expected.weekday) ||
              expected.difference(monday).inDays ~/ 7 % interval != 0) {
            expected = expected.add(const Duration(days: 1));
          }
          final next = schedule.nextOccurrenceAfter(
            DateTime(now.year, now.month, now.day, 12),
          );
          expect(
            next.date,
            DateTime(expected.year, expected.month, expected.day),
            reason: 'days=$days interval=$interval elapsed=$elapsed',
          );
        }
      }
    }
  });

  test('workdays skip the weekend, holidays are ordinary weekdays', () {
    final friday = TaskSchedule.allDay(
      DateTime(2026, 12, 25),
      recurrence: weekly([1, 2, 3, 4, 5]),
    );
    expect(friday.nextOccurrence().date, DateTime(2026, 12, 28));
    expect(
      friday.nextOccurrenceAfter(DateTime(2026, 12, 31, 12)).date,
      DateTime(2027, 1, 1),
    );
    expect(
      friday
          .nextOccurrenceAfter(DateTime(2026, 12, 20), advanceFirst: true)
          .date,
      DateTime(2026, 12, 28),
    );
  });

  test('biweekly selections stay in the active ISO week before skipping', () {
    final monday = TaskSchedule.allDay(
      DateTime(2026, 12, 14),
      recurrence: weekly([4, 2], interval: 2),
    );
    final tuesday = monday.alignToWeekdays();
    expect(tuesday.date, DateTime(2026, 12, 15));
    expect(tuesday.alignToWeekdays(), same(tuesday));
    expect(tuesday.nextOccurrence().date, DateTime(2026, 12, 17));
    expect(
      tuesday.nextOccurrence().nextOccurrence().date,
      DateTime(2026, 12, 29),
    );
    expect(
      tuesday.nextOccurrenceAfter(DateTime(2027, 1, 7)).date,
      DateTime(2027, 1, 12),
    );
    expect(
      tuesday.moveToDate(DateTime(2026, 12, 16)).nextOccurrence().date,
      DateTime(2026, 12, 17),
    );
  });

  test('the first selected date anchors the biweekly cadence', () {
    final sunday = TaskSchedule.allDay(
      DateTime(2026, 12, 13),
      recurrence: weekly([2], interval: 2),
    );
    final first = sunday.alignToWeekdays();
    expect(first.date, DateTime(2026, 12, 15));
    expect(first.nextOccurrence().date, DateTime(2026, 12, 29));
  });

  test('new and old schedules round trip without changing legacy JSON', () {
    final schedule = TaskSchedule.allDay(
      DateTime(2026, 12, 14),
      recurrence: weekly([5, 1, 3]),
    );
    final restored = TaskSchedule.fromJsonString(schedule.toJsonString())!;
    expect(restored.recurrence, weekly([1, 3, 5]));
    expect(restored.recurrence, isNot(weekly([1, 3])));
    expect(restored.recurrence!.weekdays!.values, [1, 3, 5]);
    final legacy = schedule.withRecurrence(
      const TaskRecurrence(
        interval: 2,
        unit: TaskRecurrenceUnit.week,
        seriesId: 'old',
      ),
    );
    expect(legacy.toJsonString(), isNot(contains('weekdays')));
    expect(
      TaskSchedule.fromJsonString(legacy.toJsonString())!.nextOccurrence().date,
      DateTime(2026, 12, 28),
    );
  });

  test('invalid weekday lists cannot silently become weekly repeats', () {
    for (final days in [
      [],
      [0],
      [8],
      ['2'],
      [1, 1],
      '2',
    ]) {
      expect(
        TaskRecurrence.fromJson({
          ...weekly([2]).toJson(),
          'weekdays': days,
        }),
        isNull,
      );
    }
    expect(
      TaskRecurrence.fromJson({
        ...weekly([2]).toJson(),
        'unit': 'day',
      }),
      isNull,
    );
  });

  test('preserves duration and the local weekday across the DST weekend', () {
    // Friday 23:30 New York is Saturday UTC. Monday uses daylight time.
    final start = DateTime.utc(2026, 3, 7, 4, 30);
    final schedule = TaskSchedule.timed(
      start: start,
      end: start.add(const Duration(minutes: 90)),
      timeZone: 'America/New_York',
      recurrence: weekly([1, 5]),
    );
    expect(schedule.recurrenceStart.weekday, 5);
    expect(schedule.nextOccurrence().start, DateTime.utc(2026, 3, 10, 3, 30));
    expect(schedule.nextOccurrence().duration, schedule.duration);
  });
}
