import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/models/settings/app_language.dart';
import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/domain/models/settings/task_preferences.dart';
import 'package:pomodoist/ui/settings/view_models/settings_view_model.dart';
import 'package:pomodoist/data/repositories/projects/project_repository_impl.dart';
import 'package:pomodoist/data/repositories/labels/label_repository_impl.dart';
import 'dart:async';
import 'dart:convert';

import 'package:app_account/app_account.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/domain/models/tasks/task_time.dart';
import 'package:pomodoist/data/repositories/notifications/local_notification_repository.dart';
import 'package:pomodoist/data/services/audio/focus_sound_player.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/data/services/local/preferences_service.dart';
import 'package:pomodoist/data/services/notifications/notification_scheduler.dart';
import 'package:pomodoist/domain/models/notifications/notification_copy.dart';
import 'package:pomodoist/ui/core/localization/app_locale.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/core/localization/notification_copy.dart';
import 'package:pomodoist/domain/models/account/account_overview.dart';
import 'package:pomodoist/domain/use_cases/account/pomodoist_retention.dart';
import 'package:pomodoist/data/services/local/outbox_service.dart';
import 'package:pomodoist/utils/clock.dart';
import 'package:pomodoist/utils/timer_engine.dart';
import 'package:pomodoist/domain/models/filters/filter_parser.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository_impl.dart';
import 'package:pomodoist/config/focus_dependencies.dart';
import 'package:pomodoist/domain/use_cases/quick_add/quick_add_use_case.dart';
import 'package:pomodoist/data/services/planning/task_decomposer.dart';
import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';
import 'package:pomodoist/data/repositories/achievements/achievement_repository_impl.dart';
import 'package:pomodoist/domain/models/productivity/achievement_models.dart';
import 'package:pomodoist/domain/models/productivity/productivity_models.dart';
import 'package:pomodoist/data/repositories/productivity/productivity_repository_impl.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository_impl.dart';
import 'package:pomodoist/data/repositories/local/kanban_transition_coordinator.dart';
import 'package:pomodoist/domain/models/tasks/task_focus_estimate.dart';
import 'package:pomodoist/domain/models/tasks/project_colors.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('timer engine', () {
    test('calculates remaining time from timestamps while running', () {
      final startedAt = DateTime.utc(2026, 4, 27, 10);
      final now = startedAt.add(const Duration(minutes: 7));

      final remaining = calculateRemaining(
        now: now,
        startedAt: startedAt,
        plannedSeconds: 25 * 60,
        pausedTotalSeconds: 0,
      );

      expect(remaining, const Duration(minutes: 18));
    });

    test('uses pausedAt instead of now while paused', () {
      final startedAt = DateTime.utc(2026, 4, 27, 10);
      final pausedAt = startedAt.add(const Duration(minutes: 5));
      final now = startedAt.add(const Duration(hours: 1));

      final remaining = calculateRemaining(
        now: now,
        startedAt: startedAt,
        plannedSeconds: 25 * 60,
        pausedTotalSeconds: 0,
        pausedAt: pausedAt,
      );

      expect(remaining, const Duration(minutes: 20));
    });
  });

  group('task schedule', () {
    test('moves a timed schedule without changing its local interval', () {
      const recurrence = TaskRecurrence(
        interval: 1,
        unit: TaskRecurrenceUnit.week,
        seriesId: 'weekly-review',
      );
      final schedule = TaskSchedule.timed(
        start: DateTime(2026, 9, 3, 18, 30),
        end: DateTime(2026, 9, 3, 19, 15),
        timeZone: 'Europe/Moscow',
        recurrence: recurrence,
      );

      final moved = schedule.moveToDate(DateTime(2026, 9, 4));

      expect(moved.start!.toLocal(), DateTime(2026, 9, 4, 18, 30));
      expect(moved.end!.toLocal(), DateTime(2026, 9, 4, 19, 15));
      expect(moved.duration, const Duration(minutes: 45));
      expect(moved.timeZone, 'Europe/Moscow');
      expect(moved.recurrence, recurrence);
    });

    test('moves an all-day schedule without making it timed', () {
      final moved = TaskSchedule.allDay(
        DateTime(2026, 9, 3),
        recurrenceSeriesId: 'detached-series',
      ).moveToDate(DateTime(2026, 9, 4, 18, 30));

      expect(moved.isAllDay, isTrue);
      expect(moved.date, DateTime(2026, 9, 4));
      expect(moved.recurrenceSeriesId, 'detached-series');
    });
  });

  group('quick add parser', () {
    test('extracts RU/EN task metadata and focus estimates', () {
      final parsed = const QuickAddParser().parse(
        'Написать sync engine завтра p1 #App @coding 4p',
        now: DateTime(2026, 4, 27, 12),
      );

      expect(parsed.content, 'Написать sync engine');
      expect(parsed.project, 'App');
      expect(parsed.labels, ['coding']);
      expect(parsed.priority, 1);
      expect(parsed.dueDate, DateTime(2026, 4, 28));
      expect(parsed.estimatedFocusIntervals, 4);
    });

    test('parses quoted project and label metadata', () {
      final parsed = const QuickAddParser().parse(
        'Prepare notes #"Product Launch" @"Deep Work"',
      );

      expect(parsed.content, 'Prepare notes');
      expect(parsed.project, 'Product Launch');
      expect(parsed.labels, ['Deep Work']);
    });

    test('supports focus words after a number', () {
      final parsed = const QuickAddParser().parse(
        'Написать статью @writing 3 фокуса',
      );

      expect(parsed.content, 'Написать статью');
      expect(parsed.labels, ['writing']);
      expect(parsed.estimatedFocusIntervals, 3);
    });

    test('parses timed calendar blocks', () {
      final parsed = const QuickAddParser().parse(
        'Планирование завтра 14:00 45m',
        now: DateTime(2026, 4, 27, 12),
      );

      expect(parsed.content, 'Планирование');
      expect(parsed.schedule, isNotNull);
      expect(parsed.schedule!.isTimed, isTrue);
      expect(parsed.schedule!.start!.toLocal().hour, 14);
      expect(parsed.schedule!.duration, const Duration(minutes: 45));
    });

    test('parses an exact timed range', () {
      final parsed = const QuickAddParser().parse(
        'Встреча 17:30-17:45',
        now: DateTime(2026, 4, 27, 12),
      );

      expect(parsed.content, 'Встреча');
      expect(parsed.schedule!.start!.toLocal(), DateTime(2026, 4, 27, 17, 30));
      expect(parsed.schedule!.end!.toLocal(), DateTime(2026, 4, 27, 17, 45));
    });

    test('parses an en-dash range that ends on the next day', () {
      final parsed = const QuickAddParser().parse(
        'Дежурство 23:45–00:15',
        now: DateTime(2026, 4, 27, 12),
      );

      expect(parsed.content, 'Дежурство');
      expect(parsed.schedule!.start!.toLocal(), DateTime(2026, 4, 27, 23, 45));
      expect(parsed.schedule!.end!.toLocal(), DateTime(2026, 4, 28, 0, 15));
    });

    test('uses 30 minutes for timed blocks without explicit duration', () {
      final parsed = const QuickAddParser().parse(
        'Созвон завтра 19:00',
        now: DateTime(2026, 4, 27, 12),
      );

      expect(parsed.content, 'Созвон');
      expect(parsed.schedule, isNotNull);
      expect(parsed.schedule!.duration, const Duration(minutes: 30));
    });

    test('uses default date for bare input without marking it explicit', () {
      final parsed = const QuickAddParser().parse(
        'Plan roadmap',
        now: DateTime(2026, 5, 1, 12),
        defaultDate: DateTime(2026, 5, 4, 18),
      );

      expect(parsed.dueDate, isNull);
      expect(parsed.schedule, TaskSchedule.allDay(DateTime(2026, 5, 4)));
    });

    test('uses default date for a time-only block', () {
      final parsed = const QuickAddParser().parse(
        'Plan roadmap 14:30 45m',
        now: DateTime(2026, 5, 1, 12),
        defaultDate: DateTime(2026, 5, 4, 18),
      );

      expect(parsed.dueDate, isNull);
      expect(parsed.schedule!.start!.toLocal(), DateTime(2026, 5, 4, 14, 30));
      expect(parsed.schedule!.duration, const Duration(minutes: 45));
    });

    test('explicit relative and ISO dates override the default date', () {
      final relative = const QuickAddParser().parse(
        'Plan roadmap tomorrow 14:30',
        now: DateTime(2026, 5, 1, 12),
        defaultDate: DateTime(2026, 5, 9),
      );
      final iso = const QuickAddParser().parse(
        'Plan roadmap 2026-05-06 11:30',
        now: DateTime(2026, 5, 1, 12),
        defaultDate: DateTime(2026, 5, 9),
      );

      expect(relative.dueDate, DateTime(2026, 5, 2));
      expect(relative.schedule!.start!.toLocal(), DateTime(2026, 5, 2, 14, 30));
      expect(iso.dueDate, DateTime(2026, 5, 6));
      expect(iso.schedule!.start!.toLocal(), DateTime(2026, 5, 6, 11, 30));
    });

    test('omitting default date preserves unscheduled and today behavior', () {
      final bare = const QuickAddParser().parse(
        'Plan roadmap',
        now: DateTime(2026, 5, 1, 12),
      );
      final timed = const QuickAddParser().parse(
        'Plan roadmap 14:30',
        now: DateTime(2026, 5, 1, 12),
      );

      expect(bare.dueDate, isNull);
      expect(bare.schedule, isNull);
      expect(timed.dueDate, isNull);
      expect(timed.schedule!.start!.toLocal(), DateTime(2026, 5, 1, 14, 30));
    });

    test('serializes recurrence and calculates next occurrences', () {
      const recurrence = TaskRecurrence(
        interval: 2,
        unit: TaskRecurrenceUnit.week,
        seriesId: 'series-1',
      );
      final schedule = TaskSchedule.timed(
        start: DateTime(2026, 5, 1, 10),
        end: DateTime(2026, 5, 1, 11),
        recurrence: recurrence,
      );
      final parsed = TaskSchedule.fromJsonString(schedule.toJsonString());

      expect(parsed!.recurrence, recurrence);
      expect(parsed.recurrenceSeriesId, isNull);
      expect(
        parsed.nextOccurrenceAfter(DateTime(2026, 5, 20, 12)).start!.toLocal(),
        DateTime(2026, 5, 29, 10),
      );
      expect(
        TaskSchedule.allDay(
          DateTime(2026, 1, 31),
          recurrence: const TaskRecurrence(
            interval: 1,
            unit: TaskRecurrenceUnit.month,
            seriesId: 'month-end',
          ),
        ).nextOccurrence().date,
        DateTime(2026, 2, 28),
      );

      final inactive = TaskSchedule.fromJsonString(
        TaskSchedule.allDay(
          DateTime(2026, 5, 1),
          recurrenceSeriesId: 'series-1',
        ).toJsonString(),
      );
      expect(inactive!.recurrence, isNull);
      expect(inactive.recurrenceSeriesId, 'series-1');
      expect(inactive.isRecurringOccurrence, isTrue);
    });

    test('parses localized today and tomorrow words', () {
      final today = DateTime(2026, 5, 1);
      final cases = [
        ('today', today),
        ('tomorrow', today.add(const Duration(days: 1))),
        ('сегодня', today),
        ('завтра', today.add(const Duration(days: 1))),
        ('Heute', today),
        ('Morgen', today.add(const Duration(days: 1))),
        ('Hoy', today),
        ('Mañana', today.add(const Duration(days: 1))),
        ("Aujourd'hui", today),
        ('Demain', today.add(const Duration(days: 1))),
        ('اليوم', today),
        ('غدا', today.add(const Duration(days: 1))),
        ('今天', today),
        ('明天', today.add(const Duration(days: 1))),
      ];

      for (final (word, expectedDate) in cases) {
        final parsed = const QuickAddParser().parse(
          'localized $word 10:30',
          now: DateTime(2026, 5, 1, 12),
        );

        expect(parsed.content, 'localized', reason: word);
        expect(parsed.schedule, isNotNull, reason: word);
        expect(parsed.schedule!.displayDate, expectedDate, reason: word);
        expect(parsed.schedule!.start!.toLocal().hour, 10, reason: word);
        expect(parsed.schedule!.start!.toLocal().minute, 30, reason: word);
      }
    });

    test('parses Russian voice-style quick add command', () {
      final parsed = const QuickAddParser().parse(
        'созвон завтра p1 #Work @calls 2p',
        now: DateTime(2026, 5, 1, 12),
      );

      expect(parsed.content, 'созвон');
      expect(parsed.dueDate, DateTime(2026, 5, 2));
      expect(parsed.priority, 1);
      expect(parsed.project, 'Work');
      expect(parsed.labels, ['calls']);
      expect(parsed.estimatedFocusIntervals, 2);
    });

    test('parses all quick-add priority tokens', () {
      for (final priority in [1, 2, 3, 4]) {
        final parsed = const QuickAddParser().parse('task p$priority');

        expect(parsed.content, 'task');
        expect(parsed.priority, priority);
      }
    });

    test('parses all bang priority aliases', () {
      for (final priority in [1, 2, 3, 4]) {
        final parsed = const QuickAddParser().parse('task !!$priority');

        expect(parsed.content, 'task');
        expect(parsed.priority, priority);
      }
    });

    test('uses the last valid priority token across both syntaxes', () {
      final parsed = const QuickAddParser().parse('task p1 !!3');

      expect(parsed.content, 'task');
      expect(parsed.priority, 3);
    });

    test('keeps invalid and attached bang priority forms as content', () {
      for (final input in ['task !!', 'task !!0', 'task !!5', 'task!!3']) {
        final parsed = const QuickAddParser().parse(input);

        expect(parsed.content, input, reason: input);
        expect(parsed.priority, isNull, reason: input);
      }
    });

    test('parses English voice-style timed block', () {
      final parsed = const QuickAddParser().parse(
        'review roadmap today 10:30 45m',
        now: DateTime(2026, 5, 1, 12),
      );

      expect(parsed.content, 'review roadmap');
      expect(parsed.schedule, isNotNull);
      expect(parsed.schedule!.start!.toLocal(), DateTime(2026, 5, 1, 10, 30));
      expect(parsed.schedule!.duration, const Duration(minutes: 45));
    });

    test('parses model ISO date timed block', () {
      final parsed = const QuickAddParser().parse(
        'Написать отчет 2026-05-06 11:30 2h',
        now: DateTime(2026, 5, 1, 12),
      );

      expect(parsed.content, 'Написать отчет');
      expect(parsed.schedule, isNotNull);
      expect(parsed.schedule!.start!.toLocal(), DateTime(2026, 5, 6, 11, 30));
      expect(parsed.schedule!.duration, const Duration(hours: 2));
    });

    test('parses English AM/PM in any case and strips it from the title', () {
      final parsed = const QuickAddParser().parse(
        'Call client 04/05/2027 at 5:30 p.M.',
        now: DateTime(2026, 7, 10, 12),
      );

      expect(parsed.content, 'Call client');
      expect(parsed.schedule!.start!.toLocal(), DateTime(2027, 5, 4, 17, 30));
    });

    test('treats a past numeric day/month date as the next occurrence', () {
      final parsed = const QuickAddParser().parse(
        'Plan review 04.05 9 AM',
        now: DateTime(2026, 7, 10, 12),
      );

      expect(parsed.content, 'Plan review');
      expect(parsed.schedule!.start!.toLocal(), DateTime(2027, 5, 4, 9));
    });

    test('converts noon, midnight, and AM/PM ranges correctly', () {
      final midnight = const QuickAddParser().parse(
        'Night shift 04/05/2027 12 AM',
        now: DateTime(2026, 7, 10, 12),
      );
      final noon = const QuickAddParser().parse(
        'Lunch 04/05/2027 12 PM',
        now: DateTime(2026, 7, 10, 12),
      );
      final range = const QuickAddParser().parse(
        'Workshop 04/05/2027 5 PM - 6:30 PM',
        now: DateTime(2026, 7, 10, 12),
      );

      expect(midnight.schedule!.start!.toLocal(), DateTime(2027, 5, 4));
      expect(noon.schedule!.start!.toLocal(), DateTime(2027, 5, 4, 12));
      expect(range.content, 'Workshop');
      expect(range.schedule!.start!.toLocal(), DateTime(2027, 5, 4, 17));
      expect(range.schedule!.end!.toLocal(), DateTime(2027, 5, 4, 18, 30));
    });

    test('parses representative localized written date and time forms', () {
      final cases = <({String input, String content, DateTime expected})>[
        (
          input: 'Созвон 4.05.2027 в 5 вечера',
          content: 'Созвон',
          expected: DateTime(2027, 5, 4, 17),
        ),
        (
          input: 'Anruf am 4.05.2027 um 5 Uhr nachmittags',
          content: 'Anruf',
          expected: DateTime(2027, 5, 4, 17),
        ),
        (
          input: 'Llamada el 4/05/2027 a las 5:30 p. m.',
          content: 'Llamada',
          expected: DateTime(2027, 5, 4, 17, 30),
        ),
        (
          input: 'Appel le 4 mai 2027 à 17h30',
          content: 'Appel',
          expected: DateTime(2027, 5, 4, 17, 30),
        ),
        (
          input: 'اتصال ٤/٥/٢٠٢٧ الساعة ٥:٣٠ م',
          content: 'اتصال',
          expected: DateTime(2027, 5, 4, 17, 30),
        ),
        (
          input: '通话 2027年5月4日 下午5点30分',
          content: '通话',
          expected: DateTime(2027, 5, 4, 17, 30),
        ),
      ];

      for (final item in cases) {
        final parsed = const QuickAddParser().parse(
          item.input,
          now: DateTime(2026, 7, 10, 12),
        );

        expect(parsed.content, item.content, reason: item.input);
        expect(parsed.schedule, isNotNull, reason: item.input);
        expect(
          parsed.schedule!.start!.toLocal(),
          item.expected,
          reason: item.input,
        );
      }
    });

    test('keeps invalid localized date and time text unscheduled', () {
      final parsed = const QuickAddParser().parse(
        'Call client 31/02/2027 at 13 PM',
        now: DateTime(2026, 7, 10, 12),
      );

      expect(parsed.content, 'Call client 31/02/2027 at 13 PM');
      expect(parsed.schedule, isNull);
    });
  });

  group('focus estimates', () {
    test('calculates timed task focus targets from presets', () {
      expect(
        estimateFocusIntervalsForDuration(
          duration: const Duration(hours: 1),
          preset: _testPreset(
            id: defaultPresetId,
            workMinutes: 25,
            shortBreakMinutes: 5,
            longBreakMinutes: 15,
          ),
        ),
        2,
      );
      expect(
        estimateFocusIntervalsForDuration(
          duration: const Duration(hours: 1),
          preset: _testPreset(
            id: deepWorkPresetId,
            workMinutes: 50,
            shortBreakMinutes: 10,
            longBreakMinutes: 25,
          ),
        ),
        1,
      );
      expect(
        estimateFocusIntervalsForDuration(
          duration: const Duration(hours: 1),
          preset: _testPreset(
            id: flowPresetId,
            workMinutes: 45,
            shortBreakMinutes: 8,
            longBreakMinutes: 20,
          ),
        ),
        1,
      );
    });

    test('keeps one focus minimum once work duration fits', () {
      final preset = _testPreset(
        id: defaultPresetId,
        workMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
      );

      expect(
        estimateFocusIntervalsForDuration(
          duration: const Duration(minutes: 25),
          preset: preset,
        ),
        1,
      );
      expect(
        estimateFocusIntervalsForDuration(
          duration: const Duration(minutes: 24),
          preset: preset,
        ),
        0,
      );
    });

    test('manual targets override timed blocks for every selected preset', () {
      for (final minutes in [25, 50]) {
        expect(
          estimateFocusIntervalsForTaskDuration(
            schedule: TaskSchedule.timed(
              start: DateTime(2026, 5, 1, 10),
              end: DateTime(2026, 5, 1, 11),
            ),
            durationSeconds: 3600,
            explicitEstimate: 3,
            isFocusEstimateManual: true,
            preset: _testPreset(
              id: defaultPresetId,
              workMinutes: minutes,
              shortBreakMinutes: 5,
              longBreakMinutes: 15,
            ),
          ),
          3,
        );
      }
    });

    test('timed schedule overrides stale stored estimates and duration', () {
      expect(
        estimateFocusIntervalsForTaskDuration(
          schedule: TaskSchedule.timed(
            start: DateTime.utc(2026, 5, 1, 10),
            end: DateTime.utc(2026, 5, 1, 11, 30),
          ),
          durationSeconds: 30 * 60,
          explicitEstimate: 1,
          preset: _testPreset(
            id: defaultPresetId,
            workMinutes: 25,
            shortBreakMinutes: 5,
            longBreakMinutes: 15,
          ),
        ),
        3,
      );
      expect(
        estimateFocusIntervalsForTaskDuration(
          schedule: TaskSchedule.timed(
            start: DateTime.utc(2026, 5, 1, 10),
            end: DateTime.utc(2026, 5, 1, 12),
          ),
          durationSeconds: 30 * 60,
          explicitEstimate: 1,
          preset: _testPreset(
            id: deepWorkPresetId,
            workMinutes: 50,
            shortBreakMinutes: 10,
            longBreakMinutes: 25,
          ),
        ),
        2,
      );
    });
  });

  group('task decomposer', () {
    test('decodes structured DeepSeek task JSON from chat response', () {
      final tasks = decodeDeepSeekTaskResponse({
        'choices': [
          {
            'message': {
              'content':
                  '```json\n{"tasks":[{"quickAdd":"Купить кофе today 09:00 30m","description":"Взять зерна для встречи"},{"text":"Позвонить врачу tomorrow"}]}\n```',
            },
          },
        ],
      });

      expect(tasks.map((task) => task.quickAdd), [
        'Купить кофе today 09:00 30m',
        'Позвонить врачу tomorrow',
      ]);
      expect(tasks.first.description, 'Взять зерна для встречи');
      expect(tasks.last.description, isNull);
    });

    test('keeps compatibility with legacy DeepSeek string task JSON', () {
      final tasks = decodeTaskJsonContent(
        '{"tasks":["Купить кофе today 09:00 30m","Позвонить врачу tomorrow"]}',
      );

      expect(tasks.map((task) => task.quickAdd), [
        'Купить кофе today 09:00 30m',
        'Позвонить врачу tomorrow',
      ]);
      expect(tasks.first.description, isNull);
      expect(tasks.last.description, isNull);
    });

    test('preserves model priority tokens inferred from spoken importance', () {
      final tasks = decodeTaskJsonContent(
        '{"tasks":[{"quickAdd":"Починить оплату p1"},{"quickAdd":"Подготовить отчет p2"},{"quickAdd":"Разобрать заметки p3"},{"quickAdd":"Почистить backlog p4"}]}',
      );

      expect(tasks.map((task) => task.quickAdd), [
        'Починить оплату p1',
        'Подготовить отчет p2',
        'Разобрать заметки p3',
        'Почистить backlog p4',
      ]);
    });

    test('decodes nested DeepSeek subtasks', () {
      final tasks = decodeTaskJsonContent(
        '{"tasks":[{"quickAdd":"Запустить проект #Work","subtasks":[{"quickAdd":"Написать бриф tomorrow","children":[{"quickAdd":"Собрать вводные @research"}]},{"text":"Согласовать бюджет p1"}]}]}',
      );

      expect(tasks.single.quickAdd, 'Запустить проект #Work');
      expect(tasks.single.subtasks.map((task) => task.quickAdd), [
        'Написать бриф tomorrow',
        'Согласовать бюджет p1',
      ]);
      expect(
        tasks.single.subtasks.first.subtasks.single.quickAdd,
        'Собрать вводные @research',
      );
    });
  });

  group('filter parser', () {
    test('parses focus predicates and boolean operators', () {
      final ast = FilterParser().parse('today & !focus:completed');

      expect(ast, isA<AndNode>());
      final and = ast as AndNode;
      expect(and.left, isA<PredicateNode>());
      expect(and.right, isA<NotNode>());
      expect((and.left as PredicateNode).predicate.name, 'today');
      expect(
        ((and.right as NotNode).node as PredicateNode).predicate.name,
        'focus',
      );
      expect(
        ((and.right as NotNode).node as PredicateNode).predicate.value,
        'completed',
      );
    });
  });

  group('achievements', () {
    test('retained completions count without task rows', () {
      final now = DateTime.utc(2026, 5, 1, 10);
      final items = evaluateAchievements(
        completions: [
          for (var index = 0; index < 5; index++)
            _achievementCompletion('completion-$index', now, taskId: 't$index'),
        ],
        intervals: const [],
      );

      expect(_achievementById(items, 'task_5').unlocked, isTrue);
    });

    test('milestones unlock at thresholds and ignore invalid intervals', () {
      final now = DateTime(2026, 5, 1, 10);
      final items = evaluateAchievements(
        completions: [
          for (var index = 0; index < 10; index++)
            _achievementCompletion('completion-$index', now, taskId: 't$index'),
        ],
        intervals: [
          for (var index = 0; index < 5; index++)
            _achievementInterval('work-$index', now),
          _achievementInterval('break', now, type: 'shortBreak'),
          _achievementInterval('stopped', now, status: 'stopped'),
          _achievementInterval('deleted', now, isDeleted: true),
        ],
      );

      expect(_achievementById(items, 'focus_5').unlocked, isTrue);
      expect(_achievementById(items, 'focus_10').unlocked, isFalse);
      expect(_achievementById(items, 'task_10').unlocked, isTrue);
      expect(_achievementById(items, 'task_25').unlocked, isFalse);
    });

    test('combo achievements unlock from local-day and linked task rules', () {
      final dayOne = DateTime(2026, 5, 1, 10);
      final dayTwo = DateTime(2026, 5, 2, 10);
      final dayThree = DateTime(2026, 5, 3, 10);
      final dayFour = DateTime(2026, 5, 4, 10);

      final items = evaluateAchievements(
        completions: [
          _achievementCompletion('day-one-task', dayOne, taskId: 'task-a'),
          for (var index = 0; index < 3; index++)
            _achievementCompletion(
              'day-two-task-$index',
              dayTwo,
              taskId: 'task-b-$index',
            ),
          _achievementCompletion(
            'linked-task',
            dayFour.add(const Duration(hours: 2)),
            taskId: 'linked',
          ),
        ],
        intervals: [
          _achievementInterval('day-one-work', dayOne),
          for (var index = 0; index < 3; index++)
            _achievementInterval('day-two-work-$index', dayTwo),
          for (var index = 0; index < 5; index++)
            _achievementInterval('day-three-work-$index', dayThree),
          _achievementInterval(
            'linked-work',
            dayFour,
            taskId: 'linked',
            completedAt: dayFour.add(const Duration(minutes: 25)),
          ),
        ],
      );

      expect(_achievementById(items, 'combo_day_not_wasted').unlocked, isTrue);
      expect(
        _achievementById(items, 'combo_focus_plus_check').unlocked,
        isTrue,
      );
      expect(_achievementById(items, 'combo_no_fuss').unlocked, isTrue);
      expect(_achievementById(items, 'combo_clean_entry').unlocked, isTrue);
      expect(
        _achievementById(items, 'combo_tomato_closed_question').unlocked,
        isTrue,
      );
    });

    test('no fuss combo requires zero stopped intervals that day', () {
      final day = DateTime(2026, 5, 1, 10);
      final items = evaluateAchievements(
        completions: const [],
        intervals: [
          for (var index = 0; index < 5; index++)
            _achievementInterval('work-$index', day),
          _achievementInterval('stopped', day, status: 'stopped'),
        ],
      );

      expect(_achievementById(items, 'combo_no_fuss').unlocked, isFalse);
    });

    test(
      'restored platform lists suppress previously announced milestones',
      () async {
        SharedPreferences.setMockInitialValues({
          achievementBaselinePreferenceKey: true,
          announcedAchievementsPreferenceKey: <Object?>['task_1'],
        });
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repository = DriftAchievementRepository(
          db,
          PreferencesService(SharedPreferences.getInstance),
        );
        final items = evaluateAchievements(
          completions: [_achievementCompletion('task', DateTime(2026, 5, 1))],
          intervals: const [],
        );
        expect(
          (await repository.takePendingAnnouncements(items)).getOrThrow(),
          isEmpty,
        );
      },
    );

    test('concurrent updates claim each announcement only once', () async {
      SharedPreferences.setMockInitialValues({
        achievementBaselinePreferenceKey: true,
      });
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = DriftAchievementRepository(
        db,
        PreferencesService(SharedPreferences.getInstance),
      );
      final items = evaluateAchievements(
        completions: [_achievementCompletion('task', DateTime(2026, 5, 1))],
        intervals: const [],
      );
      final results = await Future.wait([
        repository.takePendingAnnouncements(items),
        repository.takePendingAnnouncements(items),
      ]);
      expect(
        results.expand((result) => result.getOrThrow()).map((item) => item.id),
        ['task_1'],
      );
    });

    test(
      'old combos stay unlocked without being announced on a new day',
      () async {
        SharedPreferences.setMockInitialValues({
          achievementBaselinePreferenceKey: true,
          announcedAchievementsPreferenceKey: ['task_1', 'focus_1'],
        });
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repository = DriftAchievementRepository(
          db,
          PreferencesService(SharedPreferences.getInstance),
        );
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        final items = evaluateAchievements(
          completions: [_achievementCompletion('task', yesterday)],
          intervals: [_achievementInterval('work', yesterday)],
        );
        expect(
          _achievementById(items, 'combo_day_not_wasted').unlocked,
          isTrue,
        );
        expect(
          (await repository.takePendingAnnouncements(items)).getOrThrow(),
          isEmpty,
        );
      },
    );

    test(
      'daily combos survive restart and can be earned again the next local day',
      () async {
        SharedPreferences.setMockInitialValues({
          achievementBaselinePreferenceKey: true,
        });
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        DriftAchievementRepository repository() => DriftAchievementRepository(
          db,
          PreferencesService(SharedPreferences.getInstance),
        );
        final completions = <TaskCompletionRow>[];
        final intervals = <FocusIntervalRow>[];
        DateTime localize(DateTime value) =>
            value.toUtc().add(const Duration(hours: 3));
        for (var day = 1; day <= 2; day++) {
          // 21:30 UTC belongs to the following local day.
          final now = DateTime.utc(2026, 5, day, 21, 30);
          completions.add(_achievementCompletion('task-$day', now));
          intervals.add(_achievementInterval('work-$day', now));
          final items = evaluateAchievements(
            completions: completions,
            intervals: intervals,
            localize: localize,
            now: now,
          );
          final pending = (await repository().takePendingAnnouncements(
            items,
          )).getOrThrow();
          expect(pending.map((item) => item.id), [
            if (day == 1) ...['focus_1', 'task_1'],
            'combo_day_not_wasted',
          ]);
          expect(
            pending.last.announcementDay,
            day == 1 ? '2026-05-02' : '2026-05-03',
          );
          final prefs = await SharedPreferences.getInstance();
          SharedPreferences.setMockInitialValues({
            for (final key in prefs.getKeys())
              key: prefs.get(key) is List
                  ? List<Object?>.from(prefs.get(key) as List)
                  : prefs.get(key)!,
          });
          expect(
            (await repository().takePendingAnnouncements(items)).getOrThrow(),
            isEmpty,
          );
        }
      },
    );

    test(
      'legacy combo acknowledgements suppress migration-day repeats',
      () async {
        SharedPreferences.setMockInitialValues({
          achievementBaselinePreferenceKey: true,
          announcedAchievementsPreferenceKey: <Object?>[
            'task_1',
            'focus_1',
            'combo_day_not_wasted',
          ],
        });
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repository = DriftAchievementRepository(
          db,
          PreferencesService(SharedPreferences.getInstance),
        );
        for (var day = 1; day <= 2; day++) {
          final now = DateTime(2026, 5, day, 10);
          final items = evaluateAchievements(
            completions: [_achievementCompletion('task-$day', now)],
            intervals: [_achievementInterval('work-$day', now)],
            now: now,
          );
          final pending = (await repository.takePendingAnnouncements(
            items,
          )).getOrThrow();
          expect(
            pending.map((item) => item.id),
            day == 1 ? <String>[] : ['combo_day_not_wasted'],
          );
        }
      },
    );

    test(
      'prefs baseline suppresses old unlocks and future unlocks once',
      () async {
        SharedPreferences.setMockInitialValues({});
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repository = DriftAchievementRepository(
          db,
          PreferencesService(SharedPreferences.getInstance),
        );
        final now = DateTime(2026, 5, 1, 10);
        final baselineItems = evaluateAchievements(
          completions: [_achievementCompletion('old-task', now)],
          intervals: [_achievementInterval('old-work', now)],
        );

        final firstPending = await repository
            .takePendingAnnouncements(baselineItems)
            .then((result) => result.getOrThrow());

        expect(firstPending, isEmpty);

        final futureItems = evaluateAchievements(
          completions: [
            for (var index = 0; index < 5; index++)
              _achievementCompletion('task-$index', now, taskId: 't$index'),
          ],
          intervals: [_achievementInterval('old-work', now)],
        );

        final secondPending = await repository
            .takePendingAnnouncements(futureItems)
            .then((result) => result.getOrThrow());
        final thirdPending = await repository
            .takePendingAnnouncements(futureItems)
            .then((result) => result.getOrThrow());

        expect(secondPending.map((item) => item.id), ['task_5']);
        expect(thirdPending, isEmpty);
      },
    );
  });

  group('pomodoist task retention', () {
    test('local or account Pro disables task history cutoff', () {
      final now = DateTime.utc(2026, 7, 7);
      final freeOverview = PomodoistAccountOverview(
        profile: const PomodoistAccountProfile(id: 'free'),
        apps: [
          PomodoistAccountAppSummary(
            id: AccountAppId.pomodoist,
            displayName: 'Pomodoist',
          ),
        ],
        generatedAt: now,
      );
      final paidOverview = PomodoistAccountOverview(
        profile: const PomodoistAccountProfile(id: 'paid', isPro: true),
        apps: [
          PomodoistAccountAppSummary(
            id: AccountAppId.pomodoist,
            displayName: 'Pomodoist',
            entitlements: [
              PomodoistAccountEntitlement(
                appId: AccountAppId.pomodoist,
                entitlementId: 'pomodoist_plus',
                status: 'active',
                purchaseType: 'lifetime',
                source: 'revenuecat',
              ),
            ],
          ),
        ],
        generatedAt: now,
      );

      expect(
        pomodoistTaskHistoryCutoff(freeOverview, now: now),
        now.subtract(pomodoistFreeTaskHistoryRetention),
      );
      expect(pomodoistTaskHistoryCutoff(paidOverview, now: now), isNull);
      expect(
        activePomodoistPaidEntitlement(paidOverview, now: now)?.source,
        'revenuecat',
      );
      expect(
        pomodoistTaskHistoryCutoff(
          freeOverview,
          now: now,
          hasLocalPaidEntitlement: true,
        ),
        isNull,
      );
    });

    test('only active Pomodoist paid entitlements provide metadata', () {
      final now = DateTime.utc(2026, 7, 7);
      for (final fixture in [
        (
          appId: AccountAppId.pomodoist,
          status: 'active',
          purchaseType: 'lifetime',
          validUntil: null,
          expected: true,
        ),
        (
          appId: AccountAppId.pomodoist,
          status: 'active',
          purchaseType: 'subscription',
          validUntil: now.add(const Duration(days: 1)),
          expected: true,
        ),
        (
          appId: AccountAppId.pomodoist,
          status: 'expired',
          purchaseType: 'subscription',
          validUntil: now.subtract(const Duration(days: 1)),
          expected: false,
        ),
        (
          appId: AccountAppId.pomodoist,
          status: 'revoked',
          purchaseType: 'lifetime',
          validUntil: null,
          expected: false,
        ),
        (
          appId: AccountAppId.nottica,
          status: 'active',
          purchaseType: 'lifetime',
          validUntil: null,
          expected: false,
        ),
      ]) {
        final overview = PomodoistAccountOverview(
          profile: const PomodoistAccountProfile(id: 'user'),
          apps: [
            PomodoistAccountAppSummary(
              id: fixture.appId,
              displayName: fixture.appId,
              entitlements: [
                PomodoistAccountEntitlement(
                  appId: fixture.appId,
                  entitlementId: 'fixture',
                  status: fixture.status,
                  purchaseType: fixture.purchaseType,
                  source: 'manual',
                  validUntil: fixture.validUntil,
                ),
              ],
            ),
          ],
          generatedAt: now,
        );
        expect(
          activePomodoistPaidEntitlement(overview, now: now) != null,
          fixture.expected,
        );
      }
    });

    test('profile Pro is the canonical account fallback', () {
      final now = DateTime.utc(2026, 7, 7);
      final profilePro = PomodoistAccountOverview(
        profile: const PomodoistAccountProfile(id: 'pro', isPro: true),
        apps: const [],
        generatedAt: now,
      );
      final legacyEntitlementOnly = PomodoistAccountOverview(
        profile: const PomodoistAccountProfile(id: 'legacy'),
        apps: [
          PomodoistAccountAppSummary(
            id: AccountAppId.pomodoist,
            displayName: 'Pomodoist',
            entitlements: [
              PomodoistAccountEntitlement(
                appId: AccountAppId.pomodoist,
                entitlementId: 'legacy',
                status: 'active',
                purchaseType: 'lifetime',
                source: 'app_store',
              ),
            ],
          ),
        ],
        generatedAt: now,
      );

      expect(hasActivePomodoistPaidEntitlement(profilePro, now: now), isTrue);
      expect(
        hasActivePomodoistPaidEntitlement(legacyEntitlementOnly, now: now),
        isFalse,
      );
      expect(
        activePomodoistPaidEntitlement(legacyEntitlementOnly, now: now),
        isNotNull,
      );
    });
  });

  group('reengagement notifications', () {
    setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

    test('five Pomo messages rotate by local calendar day', () {
      final russian = lookupAppLocalizations(
        resolveAppLocale(AppLanguage.ru),
      ).notificationCopy;
      final titles = [
        for (var day = 1; day <= 6; day++)
          russian.returnMessageFor(DateTime(2026, 1, day, 20, 30)).title,
      ];

      expect(titles, [
        'Помо скучает',
        'Помо на связи',
        'Помо рядом',
        'Вечер с Помо',
        'Помо напоминает',
        'Помо скучает',
      ]);
      expect(
        russian.returnMessageFor(DateTime(2026, 1, 1)).body,
        'Если есть силы, заверши одну небольшую задачу',
      );
      final english = lookupAppLocalizations(
        resolveAppLocale(AppLanguage.en),
      ).notificationCopy;
      expect(
        english.returnMessageFor(DateTime(2026, 1, 1)).title,
        'Pomo misses you',
      );
      expect(
        english.returnMessageFor(DateTime(2026, 1, 1)).body,
        isNot(contains('focus')),
      );
    });

    test('preference defaults to enabled', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          notificationSchedulerProvider.overrideWithValue(
            _FakeReengagementNotificationScheduler(),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(reengagementNotificationsEnabledProvider), isTrue);

      await container.read(sharedPreferencesProvider.future);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(reengagementNotificationsEnabledProvider), isTrue);
    });

    test('disabled preference persists and cancels reminder', () async {
      SharedPreferences.setMockInitialValues({});
      final scheduler = _FakeReengagementNotificationScheduler();
      final container = ProviderContainer(
        overrides: [notificationSchedulerProvider.overrideWithValue(scheduler)],
      );
      addTearDown(container.dispose);

      await container
          .read(settingsViewModelProvider.notifier)
          .setReengagement(false);
      final prefs = await SharedPreferences.getInstance();

      expect(
        prefs.getBool(reengagementNotificationsEnabledPreferenceKey),
        isFalse,
      );
      expect(scheduler.cancelReengagementCount, 1);
    });

    test('a slot at or before the current time is skipped', () async {
      final scheduler = _FakeReengagementNotificationScheduler();
      await _notifications(scheduler, AppLanguage.en).syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 20, 30),
        hasProgressToday: false,
      );
      expect(scheduler.scheduledReengagementAt, DateTime(2026, 5, 5, 20, 30));
    });

    test('rotation covers seven weeks and repeats across the year', () async {
      final scheduler = _FakeReengagementNotificationScheduler();
      final notifications = _notifications(scheduler, AppLanguage.en);
      final weeks = [
        [DateTime(2026, 12, 28, 20, 30), DateTime(2027, 1, 1, 20, 30)],
        [DateTime(2027, 1, 5, 20, 30), DateTime(2027, 1, 9, 20, 30)],
        [DateTime(2027, 1, 13, 20, 30), DateTime(2027, 1, 17, 20, 30)],
        [DateTime(2027, 1, 18, 20, 30), DateTime(2027, 1, 21, 20, 30)],
        [DateTime(2027, 1, 26, 20, 30), DateTime(2027, 1, 29, 20, 30)],
        [DateTime(2027, 2, 3, 20, 30), DateTime(2027, 2, 6, 20, 30)],
        [DateTime(2027, 2, 11, 20, 30), DateTime(2027, 2, 14, 20, 30)],
        [DateTime(2027, 2, 15, 20, 30), DateTime(2027, 2, 19, 20, 30)],
      ];

      for (final (index, expected) in weeks.indexed) {
        await notifications.syncReengagementReminder(
          enabled: true,
          now: DateTime(2026, 12, 28 + index * 7, 19),
          hasProgressToday: false,
        );
        final nextMonday = DateTime(2026, 12, 28 + (index + 1) * 7);
        expect(
          scheduler.scheduledReengagementDates.where(
            (date) => date.isBefore(nextMonday),
          ),
          expected,
          reason: 'Week ${index + 1}',
        );
        if (index == 0) {
          expect(
            scheduler.scheduledReengagementDates.last,
            DateTime(2027, 1, 26, 20, 30),
          );
        }
      }
    });

    test(
      'a Thursday start survives disabling and recreating the app scope',
      () async {
        SharedPreferences.setMockInitialValues({});
        final scheduler = _FakeReengagementNotificationScheduler();
        ProviderContainer createContainer() => ProviderContainer(
          overrides: [
            notificationSchedulerProvider.overrideWithValue(scheduler),
          ],
        );
        final first = createContainer();
        addTearDown(first.dispose);
        final notifications = first.read(notificationRepositoryProvider);
        await notifications.syncReengagementReminder(
          enabled: true,
          now: DateTime(2026, 12, 31, 19),
          hasProgressToday: false,
        );
        expect(scheduler.scheduledReengagementDates.take(3), [
          DateTime(2027, 1, 1, 20, 30),
          DateTime(2027, 1, 5, 20, 30),
          DateTime(2027, 1, 9, 20, 30),
        ]);
        await notifications.cancelReengagementReminder();

        final restarted = createContainer();
        addTearDown(restarted.dispose);
        await restarted
            .read(notificationRepositoryProvider)
            .syncReengagementReminder(
              enabled: true,
              now: DateTime(2027, 1, 4, 19),
              hasProgressToday: false,
            );
        expect(scheduler.scheduledReengagementAt, DateTime(2027, 1, 5, 20, 30));
      },
    );

    test('startup waits for the saved disabled preference', () async {
      SharedPreferences.setMockInitialValues({
        reengagementNotificationsEnabledPreferenceKey: false,
      });
      final prefs = Completer<SharedPreferences?>();
      final scheduler = _FakeReengagementNotificationScheduler();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) => prefs.future),
          notificationSchedulerProvider.overrideWithValue(scheduler),
          productivitySummaryProvider.overrideWith(
            (ref) => Stream.value(
              ProductivitySummary(
                completedTasks: 0,
                completedFocusIntervals: 0,
                totalFocusSeconds: 0,
                plannedFocusIntervals: 0,
                openTasks: 0,
                allTimeCompletedTasks: 0,
                allTimeCompletedFocusIntervals: 0,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(reengagementNotificationCoordinatorProvider, (_, _) {});
      await container.read(productivitySummaryProvider.future);
      await container.pump();
      expect(scheduler.reengagementScheduleCount, 0);

      prefs.complete(await SharedPreferences.getInstance());
      await container.read(taskPreferencesRepositoryProvider).load();
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(scheduler.reengagementScheduleCount, 0);
      expect(scheduler.cancelReengagementCount, 1);
    });

    test('a saved opt-out clears the queue before any summary loads', () async {
      SharedPreferences.setMockInitialValues({
        reengagementNotificationsEnabledPreferenceKey: false,
      });
      final scheduler = _FakeReengagementNotificationScheduler();
      final container = ProviderContainer(
        overrides: [
          notificationSchedulerProvider.overrideWithValue(scheduler),
          productivitySummaryProvider.overrideWith(
            (ref) => const Stream<ProductivitySummary>.empty(),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(reengagementNotificationCoordinatorProvider, (_, _) {});
      await container.read(taskPreferencesRepositoryProvider).load();
      await Future<void>.delayed(Duration.zero);
      await container.pump();

      expect(scheduler.cancelReengagementCount, 1);
      expect(scheduler.reengagementScheduleCount, 0);
    });

    test(
      'coordinator schedules when enabled and cancels when disabled',
      () async {
        final scheduler = _FakeReengagementNotificationScheduler();
        final notifications = _notifications(scheduler, AppLanguage.en);

        await notifications.syncReengagementReminder(
          enabled: true,
          now: DateTime(2026, 5, 1, 19),
          hasProgressToday: false,
        );

        expect(scheduler.permissionRequestCount, 1);
        expect(scheduler.scheduledReengagementAt, DateTime(2026, 5, 1, 20, 30));
        expect(scheduler.scheduledReengagementTitle, contains('Pomo'));

        await notifications.syncReengagementReminder(
          enabled: false,
          now: DateTime(2026, 5, 1, 19),
          hasProgressToday: false,
        );

        expect(scheduler.cancelReengagementCount, 1);
      },
    );

    test('coordinator skips today after a completed task', () async {
      final scheduler = _FakeReengagementNotificationScheduler();
      final notifications = _notifications(scheduler, AppLanguage.ru);

      await notifications.syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 19),
        hasProgressToday: true,
      );

      expect(scheduler.scheduledReengagementAt, DateTime(2026, 5, 5, 20, 30));
      expect(scheduler.scheduledReengagementTitle, contains('Помо'));
    });

    test('focus alone does not suppress the evening reminder', () async {
      final scheduler = _FakeReengagementNotificationScheduler();
      await _notifications(scheduler, AppLanguage.en).syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 19),
        hasProgressToday: false,
      );
      expect(scheduler.scheduledReengagementAt, DateTime(2026, 5, 1, 20, 30));
    });

    test('completed task wins over an in-flight reminder update', () async {
      final scheduler = _FakeReengagementNotificationScheduler()
        ..firstScheduleGate = Completer<void>();
      final notifications = _notifications(scheduler, AppLanguage.en);
      final beforeCompletion = notifications.syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 19),
        hasProgressToday: false,
      );
      await Future<void>.delayed(Duration.zero);
      final afterCompletion = notifications.syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 19),
        hasProgressToday: true,
      );
      await Future<void>.delayed(Duration.zero);
      scheduler.firstScheduleGate!.complete();
      await Future.wait([beforeCompletion, afterCompletion]);

      expect(scheduler.scheduledReengagementAt, DateTime(2026, 5, 5, 20, 30));
    });

    test('turning reminders off wins over an in-flight update', () async {
      final scheduler = _FakeReengagementNotificationScheduler()
        ..firstScheduleGate = Completer<void>();
      final notifications = _notifications(scheduler, AppLanguage.en);
      final schedule = notifications.syncReengagementReminder(
        enabled: true,
        now: DateTime(2026, 5, 1, 19),
        hasProgressToday: false,
      );
      await Future<void>.delayed(Duration.zero);
      final cancel = notifications.cancelReengagementReminder();
      await Future<void>.delayed(Duration.zero);
      scheduler.firstScheduleGate!.complete();
      await Future.wait([schedule, cancel]);

      expect(scheduler.scheduledReengagementAt, isNull);
    });

    test(
      'task start sync schedules future timed tasks and cancels stale',
      () async {
        final scheduler = _FakeReengagementNotificationScheduler()
          ..pendingTaskStarts = {'stale-task', 'future-task'};
        final now = DateTime(2026, 5, 1, 9);

        await _notifications(
          scheduler,
          AppLanguage.en,
        ).syncTaskStartNotifications(
          tasks: [
            _notificationTask(
              id: 'future-task',
              content: 'Future',
              schedule: TaskSchedule.timed(
                start: DateTime(2026, 5, 1, 10),
                end: DateTime(2026, 5, 1, 11),
              ),
            ),
            _notificationTask(
              id: 'all-day-task',
              content: 'All day',
              schedule: TaskSchedule.allDay(DateTime(2026, 5, 1)),
            ),
            _notificationTask(
              id: 'past-task',
              content: 'Past',
              schedule: TaskSchedule.timed(
                start: DateTime(2026, 5, 1, 8),
                end: DateTime(2026, 5, 1, 9),
              ),
            ),
          ],
          now: now,
        );

        expect(scheduler.permissionRequestCount, 1);
        expect(
          scheduler.scheduledTaskStarts['future-task'],
          DateTime(2026, 5, 1, 10).toUtc(),
        );
        expect(scheduler.scheduledTaskStarts, isNot(contains('all-day-task')));
        expect(scheduler.scheduledTaskStarts, isNot(contains('past-task')));
        expect(scheduler.canceledTaskStarts, ['stale-task']);
      },
    );
  });

  group('quick add settings', () {
    test(
      'default timed block duration persists and ignores invalid values',
      () async {
        SharedPreferences.setMockInitialValues({
          quickAddDefaultTimedBlockMinutesPreferenceKey: 45,
        });
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(
          container.read(quickAddDefaultTimedBlockMinutesProvider),
          defaultQuickAddTimedBlockMinutes,
        );

        await container.read(sharedPreferencesProvider.future);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(quickAddDefaultTimedBlockMinutesProvider), 45);

        await container
            .read(taskPreferencesRepositoryProvider)
            .setQuickAddMinutes(90);
        final prefs = await SharedPreferences.getInstance();

        expect(prefs.getInt(quickAddDefaultTimedBlockMinutesPreferenceKey), 90);

        await container
            .read(taskPreferencesRepositoryProvider)
            .setQuickAddMinutes(maxQuickAddTimedBlockMinutes + 1);

        expect(container.read(quickAddDefaultTimedBlockMinutesProvider), 90);
        expect(prefs.getInt(quickAddDefaultTimedBlockMinutesPreferenceKey), 90);
      },
    );

    test('invalid stored default timed block duration falls back', () async {
      SharedPreferences.setMockInitialValues({
        quickAddDefaultTimedBlockMinutesPreferenceKey:
            maxQuickAddTimedBlockMinutes + 1,
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(sharedPreferencesProvider.future);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(quickAddDefaultTimedBlockMinutesProvider),
        defaultQuickAddTimedBlockMinutes,
      );
    });
  });

  group('task time display settings', () {
    test(
      'stored mode loads, persists, and unknown storage falls back',
      () async {
        SharedPreferences.setMockInitialValues({
          taskTimeDisplayModePreferenceKey: 'range',
        });
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(
          container.read(taskTimeDisplayModeProvider),
          TaskTimeDisplayMode.smart,
        );

        await container.read(sharedPreferencesProvider.future);
        await Future<void>.delayed(Duration.zero);

        expect(
          container.read(taskTimeDisplayModeProvider),
          TaskTimeDisplayMode.range,
        );

        await container
            .read(taskPreferencesRepositoryProvider)
            .setTimeDisplayMode(TaskTimeDisplayMode.startOnly);
        final prefs = await SharedPreferences.getInstance();

        expect(prefs.getString(taskTimeDisplayModePreferenceKey), 'startOnly');

        SharedPreferences.setMockInitialValues({
          taskTimeDisplayModePreferenceKey: 'invalid',
        });
        final fallbackContainer = ProviderContainer();
        addTearDown(fallbackContainer.dispose);
        await fallbackContainer.read(sharedPreferencesProvider.future);
        await Future<void>.delayed(Duration.zero);

        expect(
          fallbackContainer.read(taskTimeDisplayModeProvider),
          TaskTimeDisplayMode.smart,
        );
      },
    );

    test('task time consumers share the focus ticker', () async {
      expect(taskTimeTickerProvider, same(focusTickerProvider));

      final clock = FixedClock(DateTime.utc(2026, 7, 5, 14));
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(clock)],
      );
      addTearDown(container.dispose);
      final values = <DateTime>[];
      final subscription = container.listen(taskTimeTickerProvider, (_, next) {
        final value = next.value;
        if (value != null) {
          values.add(value);
        }
      });
      addTearDown(subscription.close);

      await Future<void>.delayed(Duration.zero);
      clock.value = DateTime.utc(2026, 7, 5, 14, 30);
      await Future<void>.delayed(const Duration(seconds: 1, milliseconds: 50));

      expect(values, contains(DateTime.utc(2026, 7, 5, 14)));
      expect(values, contains(DateTime.utc(2026, 7, 5, 14, 30)));
    });

    test('all-day task time state does not start the ticker', () async {
      var tickerListeners = 0;
      final ticker = StreamController<DateTime>(
        onListen: () => tickerListeners++,
      );
      addTearDown(() {
        ticker.close();
      });
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(FixedClock(DateTime(2026, 7, 5))),
          taskTimeTickerProvider.overrideWith((ref) => ticker.stream),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(
          taskTimeStateProvider(
            _notificationTask(
              id: 'all-day',
              content: 'All-day task',
              schedule: TaskSchedule.allDay(DateTime.utc(2026, 7, 5)),
            ),
          ),
        ),
        isNull,
      );
      await Future<void>.delayed(Duration.zero);

      expect(tickerListeners, 0);
    });

    test('task time state only notifies when its state changes', () async {
      var tickerListeners = 0;
      final ticker = StreamController<DateTime>(
        onListen: () => tickerListeners++,
      );
      addTearDown(() {
        ticker.close();
      });
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(
            FixedClock(DateTime.utc(2026, 7, 5, 13)),
          ),
          taskTimeTickerProvider.overrideWith((ref) => ticker.stream),
          activeFocusRunProvider.overrideWith((ref) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);
      final states = <TaskTimeState?>[];
      final task = _notificationTask(
        id: 'timed',
        content: 'Timed task',
        schedule: TaskSchedule.timed(
          start: DateTime.utc(2026, 7, 5, 14),
          end: DateTime.utc(2026, 7, 5, 14, 30),
        ),
      );
      final subscription = container.listen(
        taskTimeStateProvider(task),
        (_, next) => states.add(next),
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(tickerListeners, 1);
      ticker.add(DateTime.utc(2026, 7, 5, 13, 10));
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      ticker.add(DateTime.utc(2026, 7, 5, 14));
      await Future<void>.delayed(Duration.zero);
      await container.pump();

      expect(states, [TaskTimeState.future, TaskTimeState.current]);
    });
  });

  group('drift repositories', () {
    late AppDatabase db;
    late DriftOutboxService syncQueue;
    late DriftTaskRepository taskRepository;
    late DriftProjectRepository projectRepository;
    late DriftLabelRepository labelRepository;
    late DriftFocusRepository focusRepository;
    late KanbanTransitionCoordinator kanbanTransitions;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureSeedData();
      syncQueue = DriftOutboxService(db);
      kanbanTransitions = KanbanTransitionCoordinator(db, syncQueue);
      taskRepository = DriftTaskRepository(
        db,
        syncQueue,
        kanbanTransitions: kanbanTransitions,
      );
      projectRepository = DriftProjectRepository(db, syncQueue);
      labelRepository = DriftLabelRepository(db, syncQueue);
      focusRepository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        kanbanTransitions: kanbanTransitions,
      );
    });

    tearDown(() => db.close());

    test(
      'task query predicates preserve residual filtering and order',
      () async {
        final now = DateTime(2026, 9, 13, 12);
        final today = DateTime(2026, 9, 13);
        final tomorrow = today.add(const Duration(days: 1));
        final project = await projectRepository
            .createProject('Query project')
            .then((result) => result.getOrThrow());
        Future<String> seed(
          String title, {
          String status = 'open',
          String? projectId,
          String? due,
          bool deleted = false,
          int? dayOrder,
        }) async {
          final id = await taskRepository
              .createTask(CreateTaskInput(content: title, projectId: projectId))
              .then((result) => result.getOrThrow());
          await (db.update(db.tasks)..where((row) => row.id.equals(id))).write(
            TasksCompanion(
              status: Value(status),
              dueJson: Value(due),
              isDeleted: Value(deleted),
              dayOrder: Value(dayOrder),
            ),
          );
          return id;
        }

        final inbox = await seed('КУПИТЬ 100%_молоко', dayOrder: 1);
        final paused = await seed(
          'paused',
          status: 'paused',
          projectId: project,
          dayOrder: 2,
        );
        final malformed = await seed('malformed', due: '{invalid', dayOrder: 3);
        final dueToday = await seed(
          'today',
          due: TaskSchedule.allDay(today).toJsonString(),
          dayOrder: 4,
        );
        final dueTomorrow = await seed(
          'tomorrow',
          due: TaskSchedule.allDay(tomorrow).toJsonString(),
          dayOrder: 5,
        );
        final timed = await seed(
          'timed',
          due: TaskSchedule.timed(
            start: today.add(const Duration(minutes: 30)),
            end: today.add(const Duration(hours: 1)),
          ).toJsonString(),
          dayOrder: 6,
        );
        final completed = await seed('completed', status: 'completed');
        await seed('deleted', deleted: true);
        final cases = <(TaskQuery, List<String>)>[
          (
            TaskQuery(kind: TaskQueryKind.all, now: now),
            [inbox, paused, malformed, dueToday, dueTomorrow, timed],
          ),
          (TaskQuery(kind: TaskQueryKind.inbox, now: now), [inbox, malformed]),
          (
            TaskQuery(kind: TaskQueryKind.project, projectId: project),
            [paused],
          ),
          (const TaskQuery(kind: TaskQueryKind.project), []),
          (TaskQuery(kind: TaskQueryKind.today, now: now), [dueToday, timed]),
          (TaskQuery(kind: TaskQueryKind.upcoming, now: now), [dueTomorrow]),
          (TaskQuery(kind: TaskQueryKind.day, date: today), [dueToday, timed]),
          (const TaskQuery(kind: TaskQueryKind.completed), [completed]),
          (
            const TaskQuery(kind: TaskQueryKind.search, search: 'купить'),
            [inbox],
          ),
          (const TaskQuery(kind: TaskQueryKind.search, search: '%_'), [inbox]),
          (
            const TaskQuery(kind: TaskQueryKind.search, search: '  '),
            [inbox, paused, malformed, dueToday, dueTomorrow, timed],
          ),
        ];
        for (final (query, expected) in cases) {
          expect(
            (await taskRepository.watchTasks(query).first).map(
              (task) => task.id,
            ),
            expected,
            reason: '${query.kind}: ${query.search}',
          );
        }
      },
    );

    test('project icons persist, sync and survive unrelated edits', () async {
      final id = await projectRepository
          .createProject('Work')
          .then((result) => result.getOrThrow());
      await projectRepository
          .updateProject(id, const UpdateProjectPatch(icon: 'briefcase'))
          .then((result) => result.getOrThrow());
      await projectRepository
          .updateProject(id, const UpdateProjectPatch(name: 'Office'))
          .then((result) => result.getOrThrow());
      final project = await projectRepository
          .findByName('Office')
          .then((result) => result.getOrThrow());
      expect(project!.icon, 'briefcase');
      final row = await (db.select(
        db.projects,
      )..where((row) => row.id.equals(id))).getSingle();
      expect(ProjectRow.fromJson(row.toJson()).icon, 'briefcase');
      final commands = await syncQueue.watchPending().first;
      expect(
        jsonDecode(
          commands
              .where((command) => command.type == 'project.update')
              .first
              .payloadJson,
        )['icon'],
        'briefcase',
      );
      await expectLater(
        projectRepository
            .updateProject(id, const UpdateProjectPatch(icon: 'unknown'))
            .then((result) => result.getOrThrow()),
        throwsArgumentError,
      );
      expect(
        (await projectRepository
                .findByName('Office')
                .then((result) => result.getOrThrow()))!
            .icon,
        'briefcase',
      );
      await projectRepository
          .updateProject(id, const UpdateProjectPatch(icon: 'hash'))
          .then((result) => result.getOrThrow());
      expect(
        (await projectRepository
                .findByName('Office')
                .then((result) => result.getOrThrow()))!
            .icon,
        'hash',
      );
    });

    test('quick add creates project, task, label, and sync commands', () async {
      final service = QuickAddUseCase(
        parser: const QuickAddParser(),
        taskRepository: taskRepository,
        projectRepository: projectRepository,
      );

      final taskId = await service
          .createTask('Подготовить релиз today p1 #Work @coding 4p')
          .then((result) => result.getOrThrow());
      final task = await taskRepository.watchTask(taskId).first;
      final commands = await syncQueue.watchPending().first;

      expect(task, isNotNull);
      expect(task!.content, 'Подготовить релиз');
      expect(task.priority, 1);
      expect(task.estimatedFocusIntervals, 4);
      expect(task.isFocusEstimateManual, isTrue);
      expect(commands.map((command) => command.type), contains('task.create'));
      expect(
        commands.map((command) => command.type),
        contains('project.create'),
      );
      expect(commands.map((command) => command.type), contains('label.create'));
    });

    test(
      'task updates append labels without duplicating their relations',
      () async {
        final existingLabelId = await labelRepository
            .createLabel('existing')
            .then((result) => result.getOrThrow());
        final taskId = await taskRepository
            .createTask(CreateTaskInput(content: 'Task with edited labels'))
            .then((result) => result.getOrThrow());

        final patch = UpdateTaskPatch(labelNames: ['existing', 'new']);
        await taskRepository
            .updateTask(taskId, patch)
            .then((result) => result.getOrThrow());
        await taskRepository
            .updateTask(taskId, patch)
            .then((result) => result.getOrThrow());

        final labels = await db.select(db.labels).get();
        final taskLabels = await (db.select(
          db.taskLabels,
        )..where((row) => row.taskId.equals(taskId))).get();
        final userTaskLabels = taskLabels
            .where((row) => row.kind == labelKindUser)
            .toList();

        expect(labels.where((label) => label.name == 'new'), hasLength(1));
        expect(userTaskLabels.map((row) => row.labelId).toSet(), {
          existingLabelId,
          labels.singleWhere((label) => label.name == 'new').id,
        });
        expect(userTaskLabels, hasLength(2));
      },
    );

    test('duplicates a selected branch once with fresh open state', () async {
      final schedule = TaskSchedule.allDay(
        DateTime(2026, 8, 25),
        recurrence: const TaskRecurrence(
          interval: 1,
          unit: TaskRecurrenceUnit.week,
          seriesId: 'source-series',
        ),
      );
      final rootId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Duplicate root',
              isFocusEstimateManual: true,
              description: 'Copied description',
              sectionId: 'section-1',
              priority: 1,
              schedule: schedule,
              deadline: DateTime(2026, 8, 30),
              durationSeconds: 3600,
              estimatedFocusIntervals: 3,
              labelNames: const ['copied'],
              kanbanStatusId: kanbanStatusTodoId,
            ),
          )
          .then((result) => result.getOrThrow());
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(content: 'Duplicate child', parentId: rootId),
          )
          .then((result) => result.getOrThrow());
      await taskRepository
          .completeTask(rootId)
          .then((result) => result.getOrThrow());

      final duplicateIds = await taskRepository
          .duplicateTasks({rootId, childId}, includeSubtasks: true)
          .then((result) => result.getOrThrow());

      expect(duplicateIds, hasLength(2));
      final copies = [
        for (final id in duplicateIds)
          (await taskRepository.watchTask(id).first)!,
      ];
      final rootCopy = copies.singleWhere(
        (task) => task.content == 'Duplicate root',
      );
      final childCopy = copies.singleWhere(
        (task) => task.content == 'Duplicate child',
      );
      expect(rootCopy.description, 'Copied description');
      expect(rootCopy.priority, 1);
      expect(rootCopy.sectionId, 'section-1');
      expect(rootCopy.deadlineJson, isNotNull);
      expect(rootCopy.durationSeconds, 3600);
      expect(rootCopy.estimatedFocusIntervals, 3);
      expect(rootCopy.isFocusEstimateManual, isTrue);
      expect(rootCopy.isCompleted, isFalse);
      expect(rootCopy.completedFocusIntervals, 0);
      expect(rootCopy.totalFocusSeconds, 0);
      expect(rootCopy.schedule!.recurrence!.seriesId, isNot('source-series'));
      expect(childCopy.parentId, rootCopy.id);
      expect(rootCopy.orderKey.compareTo(childCopy.orderKey), lessThan(0));

      final copiedRelations = await (db.select(
        db.taskLabels,
      )..where((row) => row.taskId.equals(rootCopy.id))).get();
      expect(
        copiedRelations.where((row) => row.kind == labelKindUser),
        hasLength(1),
      );
      expect(
        copiedRelations
            .singleWhere((row) => row.kind == labelKindKanbanStatus)
            .labelId,
        kanbanStatusTodoId,
      );
    });

    test(
      'duplicates only explicitly selected tasks without descendants',
      () async {
        final rootId = await taskRepository
            .createTask(CreateTaskInput(content: 'Selected root'))
            .then((result) => result.getOrThrow());
        await taskRepository
            .createTask(
              CreateTaskInput(content: 'Unselected child', parentId: rootId),
            )
            .then((result) => result.getOrThrow());

        final duplicateIds = await taskRepository
            .duplicateTasks({rootId}, includeSubtasks: false)
            .then((result) => result.getOrThrow());

        expect(duplicateIds, hasLength(1));
        final copy = await taskRepository.watchTask(duplicateIds.single).first;
        expect(copy!.content, 'Selected root');
        expect(copy.parentId, isNull);
        final allTasks = await taskRepository
            .watchTasks(const TaskQuery.all())
            .first;
        expect(
          allTasks.where((task) => task.content == 'Unselected child'),
          hasLength(1),
        );
      },
    );

    test('projects assign update and sync palette colors', () async {
      final automaticId = await projectRepository
          .createProject('Automatic')
          .then((result) => result.getOrThrow());
      final explicitId = await projectRepository
          .createProject('Explicit', color: projectColorPalette[4])
          .then((result) => result.getOrThrow());

      var projects = await projectRepository.watchProjects().first;
      final automatic = projects.singleWhere(
        (project) => project.id == automaticId,
      );
      final explicit = projects.singleWhere(
        (project) => project.id == explicitId,
      );
      expect(automatic.color, projectColorPalette.first);
      expect(explicit.color, projectColorPalette[4]);

      await projectRepository
          .updateProject(
            automaticId,
            UpdateProjectPatch(color: projectColorPalette[7], isFavorite: true),
          )
          .then((result) => result.getOrThrow());

      projects = await projectRepository.watchProjects().first;
      final updated = projects.singleWhere(
        (project) => project.id == automaticId,
      );
      expect(updated.color, projectColorPalette[7]);
      expect(updated.isFavorite, isTrue);

      final commands = await syncQueue.watchPending().first;
      final payload = _payloadFor(commands, 'project.update', automaticId);
      expect(payload['color'], projectColorPalette[7]);
      expect(payload['isFavorite'], isTrue);
      await expectLater(
        projectRepository
            .updateProject(
              inboxProjectId,
              UpdateProjectPatch(color: projectColorPalette[1]),
            )
            .then((result) => result.getOrThrow()),
        throwsArgumentError,
      );
    });

    test('project creation reuses Cyrillic names case-insensitively', () async {
      final projectId = await projectRepository
          .createProject('Работа')
          .then((result) => result.getOrThrow());

      expect(
        await projectRepository
            .createProject('Работа')
            .then((result) => result.getOrThrow()),
        projectId,
      );
      expect(
        await projectRepository
            .createProject('работа')
            .then((result) => result.getOrThrow()),
        projectId,
      );

      final projects = await projectRepository.watchProjects().first;
      expect(
        projects.where((project) => project.id != inboxProjectId),
        hasLength(1),
      );
      final commands = await syncQueue.watchPending().first;
      expect(
        commands.where((command) => command.type == 'project.create'),
        hasLength(1),
      );
    });

    test('project rename trims the name and syncs it', () async {
      final projectId = await projectRepository
          .createProject('Original')
          .then((result) => result.getOrThrow());

      await projectRepository
          .updateProject(
            projectId,
            const UpdateProjectPatch(name: '  Renamed  '),
          )
          .then((result) => result.getOrThrow());

      final projects = await projectRepository.watchProjects().first;
      expect(
        projects.singleWhere((project) => project.id == projectId).name,
        'Renamed',
      );
      final commands = await syncQueue.watchPending().first;
      expect(
        _payloadFor(commands, 'project.update', projectId)['name'],
        'Renamed',
      );
    });

    test(
      'project rename rejects duplicates without queuing an update',
      () async {
        final projectId = await projectRepository
            .createProject('Original')
            .then((result) => result.getOrThrow());
        await projectRepository
            .createProject('Existing')
            .then((result) => result.getOrThrow());
        final pendingBefore = await syncQueue.watchPending().first;

        await expectLater(
          projectRepository
              .updateProject(
                projectId,
                const UpdateProjectPatch(name: ' existing '),
              )
              .then((result) => result.getOrThrow()),
          throwsArgumentError,
        );

        final projects = await projectRepository.watchProjects().first;
        expect(
          projects.singleWhere((project) => project.id == projectId).name,
          'Original',
        );
        expect(
          (await syncQueue.watchPending().first).length,
          pendingBefore.length,
        );
      },
    );

    test('places a task branch on the timeline atomically', () async {
      final targetProjectId = await projectRepository
          .createProject('Target')
          .then((result) => result.getOrThrow());
      final externalParentId = await taskRepository
          .createTask(CreateTaskInput(content: 'External parent'))
          .then((result) => result.getOrThrow());
      final rootId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Move root',
              parentId: externalParentId,
              sectionId: 'old-root-section',
              schedule: TaskSchedule.allDay(DateTime(2026, 7, 9)),
            ),
          )
          .then((result) => result.getOrThrow());
      final childSchedule = TaskSchedule.timed(
        start: DateTime(2026, 7, 9, 8),
        end: DateTime(2026, 7, 9, 8, 30),
      );
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Move child',
              parentId: rootId,
              sectionId: 'old-child-section',
              schedule: childSchedule,
            ),
          )
          .then((result) => result.getOrThrow());
      final targetSchedule = TaskSchedule.timed(
        start: DateTime(2026, 7, 9, 14),
        end: DateTime(2026, 7, 9, 14, 45),
      );

      await taskRepository
          .placeTaskOnTimeline(
            rootId,
            schedule: targetSchedule,
            projectId: targetProjectId,
          )
          .then((result) => result.getOrThrow());

      final root = await taskRepository.watchTask(rootId).first;
      final child = await taskRepository.watchTask(childId).first;
      expect(root!.projectId, targetProjectId);
      expect(root.sectionId, isNull);
      expect(root.parentId, isNull);
      expect(root.schedule, targetSchedule);
      expect(child!.projectId, targetProjectId);
      expect(child.sectionId, isNull);
      expect(child.parentId, rootId);
      expect(child.schedule, childSchedule);

      final commands = await syncQueue.watchPending().first;
      expect(
        commands
            .where((command) => command.type == 'task.move')
            .map((command) => command.clientId),
        containsAll([rootId, childId]),
      );
      expect(
        commands.where(
          (command) =>
              command.type == 'task.update' && command.clientId == rootId,
        ),
        isNotEmpty,
      );
    });

    test(
      'timeline placement keeps a parent already in the target project',
      () async {
        final targetProjectId = await projectRepository
            .createProject('Target')
            .then((result) => result.getOrThrow());
        final targetParentId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Target parent',
                projectId: targetProjectId,
              ),
            )
            .then((result) => result.getOrThrow());
        final rootId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Move root',
                parentId: targetParentId,
                schedule: TaskSchedule.allDay(DateTime(2026, 7, 9)),
              ),
            )
            .then((result) => result.getOrThrow());
        final targetSchedule = TaskSchedule.timed(
          start: DateTime(2026, 7, 9, 14),
          end: DateTime(2026, 7, 9, 14, 30),
        );

        await taskRepository
            .placeTaskOnTimeline(
              rootId,
              schedule: targetSchedule,
              projectId: targetProjectId,
            )
            .then((result) => result.getOrThrow());

        final root = await taskRepository.watchTask(rootId).first;
        expect(root!.parentId, targetParentId);
        expect(root.projectId, targetProjectId);
        expect(root.schedule, targetSchedule);
      },
    );

    test(
      'quick add default priority yields to explicit priority token',
      () async {
        final service = QuickAddUseCase(
          parser: const QuickAddParser(),
          taskRepository: taskRepository,
          projectRepository: projectRepository,
        );

        final defaultPriorityId = await service
            .createTask('Default matrix task', priority: 2)
            .then((result) => result.getOrThrow());
        final explicitPriorityId = await service
            .createTask('Explicit matrix task p1', priority: 3)
            .then((result) => result.getOrThrow());
        final aliasPriorityId = await service
            .createTask('Alias matrix task !!3', priority: 2)
            .then((result) => result.getOrThrow());

        final defaultPriority = await taskRepository
            .watchTask(defaultPriorityId)
            .first;
        final explicitPriority = await taskRepository
            .watchTask(explicitPriorityId)
            .first;
        final aliasPriority = await taskRepository
            .watchTask(aliasPriorityId)
            .first;

        expect(defaultPriority!.priority, 2);
        expect(explicitPriority!.priority, 1);
        expect(aliasPriority!.content, 'Alias matrix task');
        expect(aliasPriority.priority, 3);
      },
    );

    test('quick add default schedule yields to explicit schedule', () async {
      final service = QuickAddUseCase(
        parser: const QuickAddParser(),
        taskRepository: taskRepository,
        projectRepository: projectRepository,
      );
      final defaultSchedule = TaskSchedule.timed(
        start: DateTime(2026, 5, 4, 10),
        end: DateTime(2026, 5, 4, 10, 30),
      );

      final defaultScheduleId = await service
          .createTask(
            'Timeline default slot task',
            defaultSchedule: defaultSchedule,
          )
          .then((result) => result.getOrThrow());
      final explicitScheduleId = await service
          .createTask(
            'Timeline explicit task today 18:00',
            defaultSchedule: defaultSchedule,
          )
          .then((result) => result.getOrThrow());

      final defaultTask = await taskRepository
          .watchTask(defaultScheduleId)
          .first;
      final explicitTask = await taskRepository
          .watchTask(explicitScheduleId)
          .first;

      expect(defaultTask!.schedule!.start!.toLocal(), DateTime(2026, 5, 4, 10));
      expect(defaultTask.schedule!.duration, const Duration(minutes: 30));
      expect(explicitTask!.schedule!.start!.toLocal().hour, 18);
      expect(explicitTask.schedule!.start!.toLocal().minute, 0);
    });

    test(
      'quick add forwards default date through both creation APIs',
      () async {
        final service = QuickAddUseCase(
          parser: const QuickAddParser(),
          taskRepository: taskRepository,
          projectRepository: projectRepository,
        );
        final defaultDate = DateTime(2026, 5, 5, 18);

        final allDayId = await service
            .createTask('Contextual all-day task', defaultDate: defaultDate)
            .then((result) => result.getOrThrow());
        final timedContext = await service
            .createTaskWithContext(
              'Contextual timed task 09:15',
              defaultDate: defaultDate,
            )
            .then((result) => result.getOrThrow());

        final allDay = await taskRepository.watchTask(allDayId).first;
        final timed = await taskRepository.watchTask(timedContext.id).first;
        expect(allDay!.schedule!.isAllDay, isTrue);
        expect(allDay.schedule!.displayDate, DateTime(2026, 5, 5));
        expect(timed!.schedule!.start!.toLocal(), DateTime(2026, 5, 5, 9, 15));
      },
    );

    test(
      'quick add schedule precedence is explicit then date then schedule',
      () async {
        final service = QuickAddUseCase(
          parser: const QuickAddParser(),
          taskRepository: taskRepository,
          projectRepository: projectRepository,
        );
        final defaultSchedule = TaskSchedule.timed(
          start: DateTime(2026, 5, 4, 10),
          end: DateTime(2026, 5, 4, 10, 30),
        );
        final defaultDate = DateTime(2026, 5, 5);

        final scheduleOnlyId = await service
            .createTask(
              'Default schedule task',
              defaultSchedule: defaultSchedule,
            )
            .then((result) => result.getOrThrow());
        final contextualId = await service
            .createTask(
              'Contextual date task',
              defaultDate: defaultDate,
              defaultSchedule: defaultSchedule,
            )
            .then((result) => result.getOrThrow());
        final explicitId = await service
            .createTask(
              'Explicit date task 2026-05-06 11:00',
              defaultDate: defaultDate,
              defaultSchedule: defaultSchedule,
            )
            .then((result) => result.getOrThrow());

        final scheduleOnly = await taskRepository
            .watchTask(scheduleOnlyId)
            .first;
        final contextual = await taskRepository.watchTask(contextualId).first;
        final explicit = await taskRepository.watchTask(explicitId).first;
        expect(scheduleOnly!.schedule, defaultSchedule);
        expect(contextual!.schedule!.isAllDay, isTrue);
        expect(contextual.schedule!.displayDate, defaultDate);
        expect(explicit!.schedule!.start!.toLocal(), DateTime(2026, 5, 6, 11));
      },
    );

    test(
      'deleting a project moves its tasks to inbox and syncs delete',
      () async {
        final projectId = await projectRepository
            .createProject('Delete me')
            .then((result) => result.getOrThrow());
        final taskId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Move me',
                projectId: projectId,
                sectionId: 'section-1',
              ),
            )
            .then((result) => result.getOrThrow());

        await projectRepository
            .deleteProject(projectId)
            .then((result) => result.getOrThrow());

        final projects = await projectRepository.watchProjects().first;
        final task = await taskRepository.watchTask(taskId).first;
        final commands = await syncQueue.watchPending().first;
        final movePayload = _payloadFor(commands, 'task.move', taskId);

        expect(
          projects.map((project) => project.id),
          isNot(contains(projectId)),
        );
        expect(task!.projectId, inboxProjectId);
        expect(task.sectionId, isNull);
        expect(movePayload['projectId'], inboxProjectId);
        expect(movePayload['sectionId'], isNull);
        expect(
          commands.where((command) => command.type == 'project.delete'),
          isNotEmpty,
        );
        final replacementProjectId = await projectRepository
            .createProject('Delete me')
            .then((result) => result.getOrThrow());
        expect(replacementProjectId, isNot(projectId));
      },
    );

    test('deleting a label hides it and syncs delete', () async {
      final labelId = await labelRepository
          .createLabel('obsolete')
          .then((result) => result.getOrThrow());

      await labelRepository
          .deleteLabel(labelId)
          .then((result) => result.getOrThrow());

      final labels = await labelRepository.watchLabels().first;
      final commands = await syncQueue.watchPending().first;

      expect(labels.map((label) => label.id), isNot(contains(labelId)));
      expect(
        commands.where((command) => command.type == 'label.delete'),
        isNotEmpty,
      );
      final replacementLabelId = await labelRepository
          .createLabel('obsolete')
          .then((result) => result.getOrThrow());
      expect(replacementLabelId, isNot(labelId));
    });

    test('quick add estimates timed tasks from the focus preset', () async {
      final service = QuickAddUseCase(
        parser: const QuickAddParser(),
        taskRepository: taskRepository,
        projectRepository: projectRepository,
        focusPreset: _testPreset(
          id: defaultPresetId,
          workMinutes: 25,
          shortBreakMinutes: 5,
          longBreakMinutes: 15,
        ),
      );

      final taskId = await service
          .createTask('Планирование today 10:00 1h')
          .then((result) => result.getOrThrow());
      final task = await taskRepository.watchTask(taskId).first;

      expect(task!.durationSeconds, 60 * 60);
      expect(task.estimatedFocusIntervals, 2);
    });

    test('quick add uses default timed block duration', () async {
      final service = QuickAddUseCase(
        parser: const QuickAddParser(
          defaultTimedBlockDuration: Duration(minutes: 45),
        ),
        taskRepository: taskRepository,
        projectRepository: projectRepository,
      );

      final taskId = await service
          .createTask('Планирование today 10:00')
          .then((result) => result.getOrThrow());
      final task = await taskRepository.watchTask(taskId).first;

      expect(task!.durationSeconds, 45 * 60);
    });

    test(
      'changing a timed schedule updates stored and queued duration',
      () async {
        final taskId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Resize block',
                schedule: TaskSchedule.timed(
                  start: DateTime.utc(2026, 5, 1, 10),
                  end: DateTime.utc(2026, 5, 1, 10, 30),
                ),
              ),
            )
            .then((result) => result.getOrThrow());

        await taskRepository
            .updateTask(
              taskId,
              UpdateTaskPatch(
                schedule: TaskSchedule.timed(
                  start: DateTime.utc(2026, 5, 1, 10),
                  end: DateTime.utc(2026, 5, 1, 11, 30),
                ),
              ),
            )
            .then((result) => result.getOrThrow());

        final task = await taskRepository.watchTask(taskId).first;
        final commands = await syncQueue.watchPending().first;
        final payload = _payloadFor(commands, 'task.update', taskId);
        expect(task!.durationSeconds, 90 * 60);
        expect(payload['durationSeconds'], 90 * 60);
      },
    );

    test(
      'quick add can create subtasks with inherited project and section',
      () async {
        final service = QuickAddUseCase(
          parser: const QuickAddParser(),
          taskRepository: taskRepository,
          projectRepository: projectRepository,
        );

        final childId = await service
            .createTask(
              'Написать бриф tomorrow p1 @research',
              parentId: 'parent-1',
              projectId: 'project-1',
              sectionId: 'section-1',
            )
            .then((result) => result.getOrThrow());
        final explicitProjectId = await service
            .createTask(
              'Заказать мерч #Marketing',
              parentId: 'parent-1',
              projectId: 'project-1',
              sectionId: 'section-1',
            )
            .then((result) => result.getOrThrow());

        final child = await taskRepository.watchTask(childId).first;
        final explicitProject = await taskRepository
            .watchTask(explicitProjectId)
            .first;

        expect(child!.parentId, 'parent-1');
        expect(child.projectId, 'project-1');
        expect(child.sectionId, 'section-1');
        expect(child.priority, 1);
        expect(child.dueDate, isNotNull);
        expect(explicitProject!.parentId, 'parent-1');
        expect(explicitProject.projectId, isNot('project-1'));
        expect(explicitProject.sectionId, isNull);
      },
    );

    test('task descriptions create update sync and clear', () async {
      final taskId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Task with comment',
              description: 'Initial comment',
            ),
          )
          .then((result) => result.getOrThrow());

      var task = await taskRepository.watchTask(taskId).first;
      expect(task!.description, 'Initial comment');

      await taskRepository
          .updateTask(
            taskId,
            UpdateTaskPatch(
              description: 'Updated comment',
              updateDescription: true,
            ),
          )
          .then((result) => result.getOrThrow());
      task = await taskRepository.watchTask(taskId).first;
      expect(task!.description, 'Updated comment');

      await taskRepository
          .updateTask(taskId, UpdateTaskPatch(updateDescription: true))
          .then((result) => result.getOrThrow());
      task = await taskRepository.watchTask(taskId).first;
      expect(task!.description, isNull);

      final commands = await syncQueue.watchPending().first;
      final createPayload = _payloadFor(commands, 'task.create', taskId);
      final updatePayloads = commands
          .where(
            (command) =>
                command.type == 'task.update' && command.clientId == taskId,
          )
          .map(
            (command) => Map<String, Object?>.from(
              jsonDecode(command.payloadJson) as Map,
            ),
          )
          .toList();

      expect(createPayload['description'], 'Initial comment');
      expect(updatePayloads.first['description'], 'Updated comment');
      expect(updatePayloads.last.containsKey('description'), isTrue);
      expect(updatePayloads.last['description'], isNull);
    });

    test(
      'moves tasks into parents and keeps subtree project in sync',
      () async {
        final projectId = await projectRepository
            .createProject('Work')
            .then((result) => result.getOrThrow());
        final parentId = await taskRepository
            .createTask(CreateTaskInput(content: 'Parent task'))
            .then((result) => result.getOrThrow());
        final childId = await taskRepository
            .createTask(CreateTaskInput(content: 'Child task'))
            .then((result) => result.getOrThrow());
        final grandchildId = await taskRepository
            .createTask(
              CreateTaskInput(content: 'Grandchild task', parentId: childId),
            )
            .then((result) => result.getOrThrow());

        await taskRepository
            .moveTask(
              childId,
              projectId: projectId,
              clearSectionId: true,
              parentId: parentId,
              orderKey: '999',
            )
            .then((result) => result.getOrThrow());

        final child = await taskRepository.watchTask(childId).first;
        final grandchild = await taskRepository.watchTask(grandchildId).first;
        final commands = await syncQueue.watchPending().first;

        expect(child!.parentId, parentId);
        expect(child.projectId, projectId);
        expect(child.orderKey, '999');
        expect(grandchild!.parentId, childId);
        expect(grandchild.projectId, projectId);
        expect(
          commands
              .where((command) => command.type == 'task.move')
              .map((command) => command.clientId),
          containsAll([childId, grandchildId]),
        );
        await expectLater(
          taskRepository
              .moveTask(parentId, parentId: grandchildId)
              .then((result) => result.getOrThrow()),
          throwsArgumentError,
        );
      },
    );

    test('updates collapse state and cascades completion lifecycle', () async {
      final parentId = await taskRepository
          .createTask(CreateTaskInput(content: 'Parent lifecycle'))
          .then((result) => result.getOrThrow());
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(content: 'Child lifecycle', parentId: parentId),
          )
          .then((result) => result.getOrThrow());
      final grandchildId = await taskRepository
          .createTask(
            CreateTaskInput(content: 'Grandchild lifecycle', parentId: childId),
          )
          .then((result) => result.getOrThrow());

      await taskRepository
          .updateTask(parentId, UpdateTaskPatch(isCollapsed: true))
          .then((result) => result.getOrThrow());
      expect(
        (await taskRepository.watchTask(parentId).first)!.isCollapsed,
        true,
      );

      await taskRepository
          .completeTask(parentId)
          .then((result) => result.getOrThrow());
      expect(
        (await taskRepository.watchTask(parentId).first)!.isCompleted,
        true,
      );
      expect(
        (await taskRepository.watchTask(childId).first)!.isCompleted,
        true,
      );
      expect(
        (await taskRepository.watchTask(grandchildId).first)!.isCompleted,
        true,
      );

      await taskRepository
          .uncompleteTask(parentId)
          .then((result) => result.getOrThrow());
      expect(
        (await taskRepository.watchTask(parentId).first)!.isCompleted,
        false,
      );
      expect(
        (await taskRepository.watchTask(childId).first)!.isCompleted,
        false,
      );
      expect(
        (await taskRepository.watchTask(grandchildId).first)!.isCompleted,
        false,
      );

      await taskRepository
          .deleteTask(parentId)
          .then((result) => result.getOrThrow());
      final openIds =
          (await taskRepository.watchTasks(const TaskQuery.all()).first).map(
            (task) => task.id,
          );
      expect(openIds, isNot(contains(parentId)));
      expect(openIds, isNot(contains(childId)));
      expect(openIds, isNot(contains(grandchildId)));
    });

    test('delete returns the exact subtree and Undo restores it', () async {
      final parentId = await taskRepository
          .createTask(CreateTaskInput(content: 'Undo parent'))
          .then((result) => result.getOrThrow());
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(content: 'Undo child', parentId: parentId),
          )
          .then((result) => result.getOrThrow());
      await db.delete(db.syncCommands).go();

      final batch = await taskRepository
          .deleteTask(parentId)
          .then((result) => result.getOrThrow());

      expect(batch.taskIds, {parentId, childId});
      expect(batch.undoUntil.isAfter(DateTime.now().toUtc()), isTrue);
      final deletes = await syncQueue.watchPending().first;
      expect(deletes.map((command) => command.clientId).toSet(), batch.taskIds);
      expect(
        deletes.map((command) => command.availableAt?.toUtc()),
        everyElement(batch.undoUntil),
      );

      expect(
        await taskRepository
            .restoreDeletedTasks(batch)
            .then((result) => result.getOrThrow()),
        isTrue,
      );
      expect(
        (await taskRepository.watchTask(parentId).first)!.isDeleted,
        false,
      );
      expect((await taskRepository.watchTask(childId).first)!.isDeleted, false);
      expect(await syncQueue.watchPending().first, isEmpty);
    });

    test('Undo survives repository restart and expires honestly', () async {
      final taskId = await taskRepository
          .createTask(CreateTaskInput(content: 'Persistent Undo'))
          .then((result) => result.getOrThrow());
      await db.delete(db.syncCommands).go();
      final batch = await taskRepository
          .deleteTask(taskId)
          .then((result) => result.getOrThrow());
      final restartedRepository = DriftTaskRepository(db, syncQueue);

      expect(
        await restartedRepository
            .restoreDeletedTasks(batch)
            .then((result) => result.getOrThrow()),
        isTrue,
      );

      final secondBatch = await restartedRepository
          .deleteTask(taskId)
          .then((result) => result.getOrThrow());
      expect(
        await restartedRepository
            .restoreDeletedTasks(
              DeletedTaskBatch(
                taskIds: secondBatch.taskIds,
                undoUntil: DateTime.now().toUtc().subtract(
                  const Duration(seconds: 1),
                ),
              ),
            )
            .then((result) => result.getOrThrow()),
        isFalse,
      );
    });

    test('day query returns only open tasks scheduled for that date', () async {
      final selectedDay = DateTime(2026, 5, 4);
      final allDayId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'All-day selected',
              schedule: TaskSchedule.allDay(selectedDay),
            ),
          )
          .then((result) => result.getOrThrow());
      final timedId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Timed selected',
              schedule: TaskSchedule.timed(
                start: DateTime(2026, 5, 4, 10),
                end: DateTime(2026, 5, 4, 11),
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final otherDayId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Other day',
              schedule: TaskSchedule.allDay(
                selectedDay.add(const Duration(days: 1)),
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final completedId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Completed selected',
              schedule: TaskSchedule.allDay(selectedDay),
            ),
          )
          .then((result) => result.getOrThrow());
      final deletedId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Deleted selected',
              schedule: TaskSchedule.allDay(selectedDay),
            ),
          )
          .then((result) => result.getOrThrow());

      await taskRepository
          .completeTask(completedId)
          .then((result) => result.getOrThrow());
      await taskRepository
          .deleteTask(deletedId)
          .then((result) => result.getOrThrow());

      final tasks = await taskRepository
          .watchTasks(TaskQuery.day(selectedDay))
          .first;

      final taskIds = tasks.map((task) => task.id);
      expect(taskIds, hasLength(2));
      expect(taskIds, containsAll([allDayId, timedId]));
      expect(taskIds, isNot(contains(otherDayId)));
      expect(taskIds, isNot(contains(completedId)));
      expect(taskIds, isNot(contains(deletedId)));
    });

    test('materializes due recurring task subtree once', () async {
      final rootId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Daily root',
              estimatedFocusIntervals: 3,
              isFocusEstimateManual: true,
              labelNames: const ['habit'],
              schedule: TaskSchedule.timed(
                start: DateTime(2026, 7, 1, 10),
                end: DateTime(2026, 7, 1, 11),
                recurrence: const TaskRecurrence(
                  interval: 1,
                  unit: TaskRecurrenceUnit.day,
                  seriesId: 'daily-series',
                ),
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Daily child',
              parentId: rootId,
              labelNames: const ['child'],
              schedule: TaskSchedule.allDay(DateTime(2026, 7, 1)),
            ),
          )
          .then((result) => result.getOrThrow());

      await taskRepository
          .materializeDueRecurringTasks(now: DateTime(2026, 7, 2, 9))
          .then((result) => result.getOrThrow());

      final oldRoot = await taskRepository.watchTask(rootId).first;
      final oldChild = await taskRepository.watchTask(childId).first;
      final tasks = await taskRepository
          .watchTasks(const TaskQuery.all())
          .first;
      final newRoot = tasks.singleWhere(
        (task) => task.content == 'Daily root' && task.id != rootId,
      );
      final newChild = tasks.singleWhere(
        (task) => task.content == 'Daily child' && task.id != childId,
      );

      expect(oldRoot!.schedule!.recurrence, isNull);
      expect(oldRoot.schedule!.recurrenceSeriesId, 'daily-series');
      expect(oldChild!.parentId, rootId);
      expect(newRoot.schedule!.recurrence, isNotNull);
      expect(newRoot.isFocusEstimateManual, isTrue);
      expect(newRoot.estimatedFocusIntervals, 3);
      expect(newRoot.schedule!.start!.toLocal(), DateTime(2026, 7, 2, 10));
      expect(newChild.parentId, newRoot.id);
      expect(newChild.schedule!.displayDate, DateTime(2026, 7, 2));
      expect(newChild.schedule!.recurrence, isNull);

      final copiedLabels = await (db.select(
        db.taskLabels,
      )..where((label) => label.taskId.isIn([newRoot.id, newChild.id]))).get();
      expect(
        copiedLabels.where((row) => row.kind == labelKindUser),
        hasLength(2),
      );
      expect(
        copiedLabels.where((row) => row.kind == labelKindKanbanStatus),
        hasLength(2),
      );

      await taskRepository
          .materializeDueRecurringTasks(now: DateTime(2026, 7, 2, 9))
          .then((result) => result.getOrThrow());
      expect(
        await (db.select(
          db.tasks,
        )..where((task) => task.isDeleted.equals(false))).get(),
        hasLength(4),
      );
    });

    test(
      'completed future recurring task materializes after its date',
      () async {
        final taskId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Completed early',
                schedule: TaskSchedule.allDay(
                  DateTime(2026, 7, 5),
                  recurrence: const TaskRecurrence(
                    interval: 1,
                    unit: TaskRecurrenceUnit.day,
                    seriesId: 'early-series',
                  ),
                ),
              ),
            )
            .then((result) => result.getOrThrow());
        await taskRepository
            .completeTask(taskId)
            .then((result) => result.getOrThrow());

        await taskRepository
            .materializeDueRecurringTasks(now: DateTime(2026, 7, 1, 9))
            .then((result) => result.getOrThrow());

        final tasks = await taskRepository
            .watchTasks(const TaskQuery.all())
            .first;
        final next = tasks.singleWhere(
          (task) => task.content == 'Completed early',
        );

        expect(next.schedule!.displayDate, DateTime(2026, 7, 6));
        expect(next.schedule!.recurrence, isNotNull);
        expect(
          (await taskRepository.watchTask(taskId).first)!.schedule!.recurrence,
          isNull,
        );
      },
    );

    test('delete only recurring occurrence creates next copy first', () async {
      final taskId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Delete one',
              schedule: TaskSchedule.allDay(
                DateTime(2030, 1, 1),
                recurrence: const TaskRecurrence(
                  interval: 1,
                  unit: TaskRecurrenceUnit.day,
                  seriesId: 'delete-one-series',
                ),
              ),
            ),
          )
          .then((result) => result.getOrThrow());

      await taskRepository
          .deleteRecurringOccurrence(taskId, includeFollowing: false)
          .then((result) => result.getOrThrow());

      expect((await taskRepository.watchTask(taskId).first)!.isDeleted, isTrue);
      final tasks = await taskRepository
          .watchTasks(const TaskQuery.all())
          .first;
      final next = tasks.singleWhere((task) => task.content == 'Delete one');
      expect(next.id, isNot(taskId));
      expect(next.schedule!.displayDate, DateTime(2030, 1, 2));
      expect(next.schedule!.recurrence, isNotNull);
    });

    test('Undo recurring deletion removes its speculative next copy', () async {
      final taskId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Undo recurring',
              schedule: TaskSchedule.allDay(
                DateTime(2030, 1, 1),
                recurrence: const TaskRecurrence(
                  interval: 1,
                  unit: TaskRecurrenceUnit.day,
                  seriesId: 'undo-recurring-series',
                ),
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      await db.delete(db.syncCommands).go();

      final batch = await taskRepository
          .deleteRecurringOccurrence(taskId, includeFollowing: false)
          .then((result) => result.getOrThrow());
      expect(
        await taskRepository
            .restoreDeletedTasks(batch)
            .then((result) => result.getOrThrow()),
        isTrue,
      );

      final matches =
          (await taskRepository.watchTasks(const TaskQuery.all()).first)
              .where((task) => task.content == 'Undo recurring')
              .toList();
      expect(matches.map((task) => task.id), [taskId]);
      expect(matches.single.schedule!.recurrence, isNotNull);
      expect(await syncQueue.watchPending().first, isEmpty);
    });

    test('delete following recurring occurrences keeps earlier ones', () async {
      final previousId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Previous occurrence',
              schedule: TaskSchedule.allDay(
                DateTime(2029, 12, 31),
                recurrenceSeriesId: 'delete-following-series',
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final selectedId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Selected occurrence',
              schedule: TaskSchedule.allDay(
                DateTime(2030, 1, 1),
                recurrenceSeriesId: 'delete-following-series',
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final futureId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Future occurrence',
              schedule: TaskSchedule.allDay(
                DateTime(2030, 1, 2),
                recurrence: const TaskRecurrence(
                  interval: 1,
                  unit: TaskRecurrenceUnit.day,
                  seriesId: 'delete-following-series',
                ),
              ),
            ),
          )
          .then((result) => result.getOrThrow());
      final childId = await taskRepository
          .createTask(
            CreateTaskInput(content: 'Future child', parentId: futureId),
          )
          .then((result) => result.getOrThrow());
      await taskRepository
          .completeTask(futureId)
          .then((result) => result.getOrThrow());

      await taskRepository
          .deleteRecurringOccurrence(selectedId, includeFollowing: true)
          .then((result) => result.getOrThrow());

      expect(
        (await taskRepository.watchTask(previousId).first)!.isDeleted,
        isFalse,
      );
      expect(
        (await taskRepository.watchTask(selectedId).first)!.isDeleted,
        isTrue,
      );
      expect(
        (await taskRepository.watchTask(futureId).first)!.isDeleted,
        isTrue,
      );
      expect(
        (await taskRepository.watchTask(childId).first)!.isDeleted,
        isTrue,
      );

      await taskRepository
          .deleteRecurringOccurrence(selectedId, includeFollowing: true)
          .then((result) => result.getOrThrow());
      expect(
        (await taskRepository.watchTask(previousId).first)!.isDeleted,
        isFalse,
      );
    });

    test('focus interval completion updates task focus aggregates', () async {
      final taskId = await taskRepository
          .createTask(
            CreateTaskInput(
              content: 'Write sync engine',
              estimatedFocusIntervals: 2,
            ),
          )
          .then((result) => result.getOrThrow());

      await focusRepository
          .startRun(StartFocusRunInput(taskId: taskId, targetWorkIntervals: 2))
          .then((result) => result.getOrThrow());
      await focusRepository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );
      final task = await taskRepository.watchTask(taskId).first;
      final activeInterval = await focusRepository.watchActiveInterval().first;

      expect(task!.completedFocusIntervals, 1);
      expect(activeInterval, isNotNull);
      expect(activeInterval!.type, 'shortBreak');
      expect(activeInterval.status, 'ready');
    });

    test(
      'active focus watchers ignore newer orphaned rows and stay paired',
      () async {
        final now = DateTime.utc(2026, 7, 11, 9);

        await db
            .into(db.focusRuns)
            .insert(
              FocusRunsCompanion.insert(
                id: 'coherent-run',
                userId: localUserId,
                presetId: defaultPresetId,
                status: 'active',
                startedAt: now,
                targetWorkIntervals: 1,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await db
            .into(db.focusIntervals)
            .insert(
              FocusIntervalsCompanion.insert(
                id: 'coherent-interval',
                runId: 'coherent-run',
                type: 'work',
                status: 'running',
                plannedSeconds: 25 * 60,
                startedAt: now,
                sequenceNumber: 1,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await db
            .into(db.focusRuns)
            .insert(
              FocusRunsCompanion.insert(
                id: 'orphan-run',
                userId: localUserId,
                presetId: defaultPresetId,
                status: 'active',
                startedAt: now.add(const Duration(minutes: 1)),
                targetWorkIntervals: 1,
                createdAt: now,
                updatedAt: now,
              ),
            );
        await db
            .into(db.focusIntervals)
            .insert(
              FocusIntervalsCompanion.insert(
                id: 'orphan-interval',
                runId: 'missing-run',
                type: 'work',
                status: 'running',
                plannedSeconds: 25 * 60,
                startedAt: now.add(const Duration(minutes: 2)),
                sequenceNumber: 1,
                createdAt: now,
                updatedAt: now,
              ),
            );

        final run = await focusRepository.watchActiveRun().first;
        final interval = await focusRepository.watchActiveInterval().first;

        expect(run?.id, 'coherent-run');
        expect(interval?.id, 'coherent-interval');
        expect(interval?.runId, run?.id);
      },
    );

    test('active focus watchers return null for partial state', () async {
      final now = DateTime.utc(2026, 7, 11, 9);
      await db
          .into(db.focusRuns)
          .insert(
            FocusRunsCompanion.insert(
              id: 'orphan-run',
              userId: localUserId,
              presetId: defaultPresetId,
              status: 'active',
              startedAt: now,
              targetWorkIntervals: 1,
              createdAt: now,
              updatedAt: now,
            ),
          );

      expect(await focusRepository.watchActiveRun().first, isNull);
      expect(await focusRepository.watchActiveInterval().first, isNull);
    });

    test(
      'focus run intervals are ordered by sequence and exclude deleted rows',
      () async {
        final now = DateTime.utc(2026, 5, 1, 10);

        Future<void> insertInterval(
          String id,
          int sequenceNumber, {
          bool isDeleted = false,
        }) {
          return db
              .into(db.focusIntervals)
              .insert(
                FocusIntervalsCompanion.insert(
                  id: id,
                  runId: 'ordered-run',
                  type: 'work',
                  status: 'completed',
                  plannedSeconds: 25 * 60,
                  startedAt: now,
                  sequenceNumber: sequenceNumber,
                  createdAt: now,
                  updatedAt: now,
                  isDeleted: Value(isDeleted),
                ),
              );
        }

        await insertInterval('sequence-3', 3);
        await insertInterval('sequence-1', 1);
        await insertInterval('sequence-2', 2);
        await insertInterval('deleted-sequence-0', 0, isDeleted: true);

        final intervals = await focusRepository
            .watchIntervalsForRun('ordered-run')
            .first;
        final container = ProviderContainer(
          overrides: [
            focusRepositoryProvider.overrideWithValue(focusRepository),
          ],
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          focusIntervalsForRunProvider('ordered-run'),
          (_, _) {},
        );
        addTearDown(subscription.close);
        final providedIntervals = await container.read(
          focusIntervalsForRunProvider('ordered-run').future,
        );

        expect(intervals.map((interval) => interval.id), [
          'sequence-1',
          'sequence-2',
          'sequence-3',
        ]);
        expect(providedIntervals.map((interval) => interval.id), [
          'sequence-1',
          'sequence-2',
          'sequence-3',
        ]);
      },
    );

    test(
      'linked Focus start moves the task to configured focus status',
      () async {
        final taskId = await taskRepository
            .createTask(CreateTaskInput(content: 'Focus this task'))
            .then((result) => result.getOrThrow());
        await db
            .update(db.kanbanSettings)
            .write(
              const KanbanSettingsCompanion(
                focusStatusLabelId: Value(kanbanStatusTodoId),
              ),
            );
        await db.delete(db.syncCommands).go();

        await focusRepository
            .startRun(
              StartFocusRunInput(taskId: taskId),
              now: DateTime.utc(2026, 7, 10, 9),
            )
            .then((result) => result.getOrThrow());

        final assignment =
            (await (db.select(
              db.taskLabels,
            )..where((row) => row.taskId.equals(taskId))).get()).singleWhere(
              (row) => row.kind == labelKindKanbanStatus,
            );
        expect(assignment.labelId, kanbanStatusTodoId);
        final commands = await syncQueue.watchPending().first;
        expect(commands.map((command) => command.type), [
          'task.kanbanStatus.set',
        ]);
      },
    );

    test('completed linked Focus rejection preserves the active run', () async {
      final activeRunId = await focusRepository
          .startRun(
            const StartFocusRunInput(),
            now: DateTime.utc(2026, 7, 10, 8),
          )
          .then((result) => result.getOrThrow());
      final completedTaskId = await taskRepository
          .createTask(CreateTaskInput(content: 'Already complete'))
          .then((result) => result.getOrThrow());
      await taskRepository
          .completeTask(completedTaskId)
          .then((result) => result.getOrThrow());

      await expectLater(
        focusRepository
            .startRun(
              StartFocusRunInput(taskId: completedTaskId),
              now: DateTime.utc(2026, 7, 10, 9),
            )
            .then((result) => result.getOrThrow()),
        throwsStateError,
      );

      final activeRun = await focusRepository.watchActiveRun().first;
      expect(activeRun?.id, activeRunId);
      expect(
        (await taskRepository.watchTask(completedTaskId).first)?.isCompleted,
        isTrue,
      );
    });
    test('productivity summary includes all-time achievements', () async {
      final repository = DriftProductivityRepository(db);
      final now = DateTime.utc(2026, 5, 1, 10);

      await db
          .into(db.taskCompletions)
          .insert(
            TaskCompletionsCompanion.insert(
              id: 'completion-1',
              taskId: 'task-1',
              userId: localUserId,
              completedAt: now,
              createdAt: now,
            ),
          );
      await db
          .into(db.taskCompletions)
          .insert(
            TaskCompletionsCompanion.insert(
              id: 'completion-2',
              taskId: 'task-2',
              userId: localUserId,
              completedAt: now.add(const Duration(days: 1)),
              createdAt: now,
            ),
          );

      Future<void> insertInterval(
        String id, {
        required String type,
        required String status,
        bool isDeleted = false,
      }) {
        return db
            .into(db.focusIntervals)
            .insert(
              FocusIntervalsCompanion.insert(
                id: id,
                runId: 'run-$id',
                type: type,
                status: status,
                plannedSeconds: 1500,
                startedAt: now,
                completedAt: Value(status == 'completed' ? now : null),
                sequenceNumber: 1,
                createdAt: now,
                updatedAt: now,
                isDeleted: Value(isDeleted),
              ),
            );
      }

      await insertInterval('work-1', type: 'work', status: 'completed');
      await insertInterval('work-2', type: 'work', status: 'completed');
      await insertInterval('break-1', type: 'shortBreak', status: 'completed');
      await insertInterval('stopped-1', type: 'work', status: 'stopped');
      await insertInterval(
        'deleted-1',
        type: 'work',
        status: 'completed',
        isDeleted: true,
      );

      final summary = await repository.watchTodaySummary().first;

      expect(summary.allTimeCompletedTasks, 2);
      expect(summary.allTimeCompletedFocusIntervals, 2);
    });

    test('productivity summary includes last seven days stats', () async {
      final repository = DriftProductivityRepository(db);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final outsideWindow = today.subtract(const Duration(days: 7));

      DateTime noonUtc(DateTime day) {
        return DateTime(day.year, day.month, day.day, 12).toUtc();
      }

      Future<void> insertCompletion(String id, DateTime day) {
        final completedAt = noonUtc(day);
        return db
            .into(db.taskCompletions)
            .insert(
              TaskCompletionsCompanion.insert(
                id: id,
                taskId: 'task-$id',
                userId: localUserId,
                completedAt: completedAt,
                createdAt: completedAt,
              ),
            );
      }

      Future<void> insertInterval(
        String id,
        DateTime day, {
        String type = 'work',
        String status = 'completed',
        bool isDeleted = false,
        int pausedSeconds = 0,
      }) {
        final startedAt = noonUtc(day);
        final completedAt = startedAt.add(const Duration(minutes: 25));
        return db
            .into(db.focusIntervals)
            .insert(
              FocusIntervalsCompanion.insert(
                id: id,
                runId: 'run-$id',
                type: type,
                status: status,
                plannedSeconds: 1500,
                startedAt: startedAt,
                completedAt: Value(status == 'completed' ? completedAt : null),
                pausedTotalSeconds: Value(pausedSeconds),
                sequenceNumber: 1,
                createdAt: startedAt,
                updatedAt: startedAt,
                isDeleted: Value(isDeleted),
              ),
            );
      }

      await insertCompletion('today-1', today);
      await insertCompletion('yesterday-1', yesterday);
      await insertCompletion('yesterday-2', yesterday);
      await insertCompletion('outside-1', outsideWindow);
      await insertInterval('today-work', today);
      await insertInterval('yesterday-work', yesterday, pausedSeconds: 60);
      await insertInterval('break', yesterday, type: 'shortBreak');
      await insertInterval('stopped', yesterday, status: 'stopped');
      await insertInterval('deleted', yesterday, isDeleted: true);
      await insertInterval('outside-work', outsideWindow);

      final summary = await repository.watchTodaySummary().first;
      final yesterdaySummary = summary.lastSevenDays[5];
      final todaySummary = summary.lastSevenDays.last;

      expect(summary.lastSevenDays, hasLength(7));
      expect(todaySummary.localDate, today);
      expect(todaySummary.completedTasks, 1);
      expect(todaySummary.completedFocusIntervals, 1);
      expect(todaySummary.totalFocusSeconds, 1500);
      expect(yesterdaySummary.localDate, yesterday);
      expect(yesterdaySummary.completedTasks, 2);
      expect(yesterdaySummary.completedFocusIntervals, 1);
      expect(yesterdaySummary.totalFocusSeconds, 1440);
    });

    test(
      'final work interval still creates a break before completing run',
      () async {
        await focusRepository
            .startRun(
              const StartFocusRunInput(
                presetId: defaultPresetId,
                targetWorkIntervals: 1,
              ),
            )
            .then((result) => result.getOrThrow());

        await focusRepository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );

        var run = await focusRepository.watchActiveRun().first;
        var interval = await focusRepository.watchActiveInterval().first;
        expect(run, isNotNull);
        expect(run!.completedWorkIntervals, 1);
        expect(interval, isNotNull);
        expect(interval!.type, 'shortBreak');
        expect(interval.status, 'ready');

        await focusRepository.startReadyInterval().then(
          (result) => result.getOrThrow(),
        );
        await focusRepository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );

        run = await focusRepository.watchActiveRun().first;
        interval = await focusRepository.watchActiveInterval().first;
        expect(run, isNull);
        expect(interval, isNull);
      },
    );

    test(
      'final completed break publishes linked run completion details',
      () async {
        final completions = <FocusRunCompletionEvent>[];
        final repository = DriftFocusRepository(
          db,
          syncQueue,
          _NoopNotificationScheduler(),
          kanbanTransitions: kanbanTransitions,
          onRunCompleted: completions.add,
        );
        final taskId = await taskRepository
            .createTask(CreateTaskInput(content: 'Ship celebration'))
            .then((result) => result.getOrThrow());
        final completedAt = DateTime.utc(2026, 8, 19, 12);
        final runId = await repository
            .startRun(
              StartFocusRunInput(
                taskId: taskId,
                presetId: defaultPresetId,
                targetWorkIntervals: 1,
              ),
            )
            .then((result) => result.getOrThrow());

        await repository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        expect(completions, isEmpty);

        await repository.startReadyInterval().then(
          (result) => result.getOrThrow(),
        );
        await repository
            .completeActiveInterval(now: completedAt)
            .then((result) => result.getOrThrow());
        await repository
            .completeActiveInterval(now: completedAt)
            .then((result) => result.getOrThrow());

        expect(completions, hasLength(1));
        expect(completions.single.runId, runId);
        expect(completions.single.taskId, taskId);
        expect(completions.single.taskTitle, 'Ship celebration');
        expect(completions.single.completedWorkIntervals, 1);
        expect(completions.single.targetWorkIntervals, 1);
        expect(completions.single.completedAt, completedAt);
      },
    );

    test('completion callback failures do not fail a committed run', () async {
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        onRunCompleted: (_) => throw StateError('presentation failed'),
      );
      await repository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 1,
            ),
          )
          .then((result) => result.getOrThrow());
      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );
      await repository.startReadyInterval().then(
        (result) => result.getOrThrow(),
      );

      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      expect(await repository.watchActiveRun().first, isNull);
      expect(await repository.watchActiveInterval().first, isNull);
    });

    test(
      'focus sync queue stays empty until the whole run completes',
      () async {
        final runId = await focusRepository
            .startRun(
              const StartFocusRunInput(
                presetId: defaultPresetId,
                targetWorkIntervals: 1,
              ),
            )
            .then((result) => result.getOrThrow());
        await focusRepository.pauseActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await focusRepository.resumeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await focusRepository
            .logDistraction(runId: runId, note: 'Ping')
            .then((result) => result.getOrThrow());
        await focusRepository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await focusRepository.startReadyInterval().then(
          (result) => result.getOrThrow(),
        );

        var focusCommands = (await syncQueue.watchPending().first)
            .where((command) => command.type.startsWith('focus.'))
            .toList();
        expect(focusCommands, isEmpty);

        await focusRepository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );

        focusCommands = (await syncQueue.watchPending().first)
            .where((command) => command.type.startsWith('focus.'))
            .toList();
        expect(focusCommands.map((command) => command.type), [
          'focus.run.complete',
        ]);
        expect(focusCommands.single.clientId, runId);
      },
    );

    test('stopping focus queues only one terminal run command', () async {
      final runId = await focusRepository
          .startRun(const StartFocusRunInput(targetWorkIntervals: 2))
          .then((result) => result.getOrThrow());
      await focusRepository.pauseActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      await focusRepository
          .stopActiveRun(reason: StopFocusReason.stopped)
          .then((result) => result.getOrThrow());

      final focusCommands = (await syncQueue.watchPending().first)
          .where((command) => command.type.startsWith('focus.'))
          .toList();
      expect(focusCommands.map((command) => command.type), ['focus.run.stop']);
      expect(focusCommands.single.clientId, runId);
    });

    test('stopping or interrupting never publishes completion', () async {
      final completions = <FocusRunCompletionEvent>[];
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        onRunCompleted: completions.add,
      );

      for (final reason in StopFocusReason.values) {
        await repository
            .startRun(const StartFocusRunInput(targetWorkIntervals: 1))
            .then((result) => result.getOrThrow());
        await repository
            .stopActiveRun(reason: reason)
            .then((result) => result.getOrThrow());
      }

      expect(completions, isEmpty);
    });

    test(
      'focus run target follows explicit task and cadence precedence',
      () async {
        final cadencePresetId = await focusRepository
            .createPreset(
              const CreateFocusPresetInput(
                name: 'Three-step cadence',
                workSeconds: 25 * 60,
                shortBreakSeconds: 5 * 60,
                longBreakSeconds: 15 * 60,
                intervalsBeforeLongBreak: 3,
              ),
            )
            .then((result) => result.getOrThrow());
        final estimatedTaskId = await taskRepository
            .createTask(
              CreateTaskInput(
                content: 'Estimated focus task',
                estimatedFocusIntervals: 5,
              ),
            )
            .then((result) => result.getOrThrow());
        final unestimatedTaskId = await taskRepository
            .createTask(CreateTaskInput(content: 'Unestimated focus task'))
            .then((result) => result.getOrThrow());

        Future<void> expectTarget(
          StartFocusRunInput input,
          int expected,
        ) async {
          await focusRepository
              .startRun(input)
              .then((result) => result.getOrThrow());
          expect(
            (await focusRepository.watchActiveRun().first)!.targetWorkIntervals,
            expected,
          );
        }

        await expectTarget(
          StartFocusRunInput(
            taskId: estimatedTaskId,
            presetId: cadencePresetId,
            targetWorkIntervals: 2,
          ),
          2,
        );
        await expectTarget(
          StartFocusRunInput(
            taskId: estimatedTaskId,
            presetId: cadencePresetId,
          ),
          5,
        );
        await expectTarget(
          StartFocusRunInput(
            taskId: unestimatedTaskId,
            presetId: cadencePresetId,
          ),
          1,
        );
        await expectTarget(StartFocusRunInput(presetId: cadencePresetId), 3);
      },
    );

    test('starts a run with the selected preset', () async {
      await focusRepository
          .startRun(
            const StartFocusRunInput(
              presetId: deepWorkPresetId,
              targetWorkIntervals: 2,
            ),
          )
          .then((result) => result.getOrThrow());

      final run = await focusRepository.watchActiveRun().first;
      final interval = await focusRepository.watchActiveInterval().first;

      expect(run!.presetId, deepWorkPresetId);
      expect(interval!.plannedSeconds, 50 * 60);
      expect(interval.status, 'running');
    });

    test('switches active run preset for future intervals only', () async {
      await focusRepository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 2,
            ),
          )
          .then((result) => result.getOrThrow());

      await focusRepository
          .changeActiveRunPreset(deepWorkPresetId)
          .then((result) => result.getOrThrow());
      var interval = await focusRepository.watchActiveInterval().first;
      expect(interval!.plannedSeconds, 25 * 60);

      await focusRepository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );
      interval = await focusRepository.watchActiveInterval().first;

      expect(interval!.type, 'shortBreak');
      expect(interval.plannedSeconds, 10 * 60);
      expect(interval.status, 'ready');
    });

    test(
      'edited presets affect future intervals without rewriting current one',
      () async {
        final presets = await focusRepository.watchPresets().first;
        final deepWork = presets.firstWhere(
          (preset) => preset.id == deepWorkPresetId,
        );
        await focusRepository
            .startRun(
              const StartFocusRunInput(
                presetId: deepWorkPresetId,
                targetWorkIntervals: 2,
              ),
            )
            .then((result) => result.getOrThrow());

        await focusRepository
            .updatePreset(
              deepWorkPresetId,
              UpdateFocusPresetInput(
                name: deepWork.name,
                workSeconds: 40 * 60,
                shortBreakSeconds: 11 * 60,
                longBreakSeconds: deepWork.longBreakSeconds,
                intervalsBeforeLongBreak: deepWork.intervalsBeforeLongBreak,
                autoStartBreaks: deepWork.autoStartBreaks,
                autoStartWork: deepWork.autoStartWork,
                allowPause: deepWork.allowPause,
                strictMode: deepWork.strictMode,
              ),
            )
            .then((result) => result.getOrThrow());

        var interval = await focusRepository.watchActiveInterval().first;
        expect(interval!.plannedSeconds, 50 * 60);

        await focusRepository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        interval = await focusRepository.watchActiveInterval().first;

        expect(interval!.type, 'shortBreak');
        expect(interval.plannedSeconds, 11 * 60);
      },
    );

    test('ready intervals wait when auto-start is disabled', () async {
      await focusRepository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 2,
            ),
          )
          .then((result) => result.getOrThrow());
      await focusRepository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      var interval = await focusRepository.watchActiveInterval().first;
      expect(interval!.status, 'ready');
      expect(interval.plannedSeconds, 5 * 60);

      await focusRepository.startReadyInterval().then(
        (result) => result.getOrThrow(),
      );
      interval = await focusRepository.watchActiveInterval().first;
      expect(interval!.status, 'running');
    });

    test('allowPause false blocks pausing', () async {
      final presetId = await focusRepository
          .createPreset(
            const CreateFocusPresetInput(
              name: 'No Pause',
              workSeconds: 25 * 60,
              shortBreakSeconds: 5 * 60,
              longBreakSeconds: 15 * 60,
              intervalsBeforeLongBreak: 4,
              allowPause: false,
            ),
          )
          .then((result) => result.getOrThrow());

      await focusRepository
          .startRun(
            StartFocusRunInput(presetId: presetId, targetWorkIntervals: 2),
          )
          .then((result) => result.getOrThrow());
      await focusRepository.pauseActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      final interval = await focusRepository.watchActiveInterval().first;
      expect(interval!.status, 'running');
    });

    test('pause active interval marks interval and run paused', () async {
      await focusRepository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 2,
            ),
          )
          .then((result) => result.getOrThrow());

      await focusRepository.pauseActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      final interval = await focusRepository.watchActiveInterval().first;
      final run = await focusRepository.watchActiveRun().first;
      expect(interval!.status, 'paused');
      expect(interval.pausedAt, isNotNull);
      expect(run!.status, 'paused');
    });

    test(
      'focus repository emits sounds only for successful state changes',
      () async {
        final sounds = _RecordingFocusSoundPlayer();
        final repository = DriftFocusRepository(
          db,
          syncQueue,
          _NoopNotificationScheduler(),
          soundPlayer: sounds,
        );

        await repository.pauseActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await repository.resumeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await repository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        expect(sounds.cues, isEmpty);

        await repository
            .startRun(
              const StartFocusRunInput(
                presetId: defaultPresetId,
                targetWorkIntervals: 2,
              ),
            )
            .then((result) => result.getOrThrow());
        await repository.pauseActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await repository.resumeActiveInterval().then(
          (result) => result.getOrThrow(),
        );
        await repository.completeActiveInterval().then(
          (result) => result.getOrThrow(),
        );

        expect(sounds.cues, [
          FocusSoundCue.start,
          FocusSoundCue.pause,
          FocusSoundCue.resume,
          FocusSoundCue.complete,
        ]);
      },
    );

    test(
      'skipping work leaves it uncredited and starts a short break',
      () async {
        final notifications = _RecordingNotificationScheduler();
        final sounds = _RecordingFocusSoundPlayer();
        final repository = DriftFocusRepository(
          db,
          syncQueue,
          notifications,
          soundPlayer: sounds,
        );
        final presetId = await repository
            .createPreset(
              const CreateFocusPresetInput(
                name: 'Auto breaks',
                workSeconds: 25 * 60,
                shortBreakSeconds: 5 * 60,
                longBreakSeconds: 15 * 60,
                intervalsBeforeLongBreak: 1,
                autoStartBreaks: true,
              ),
            )
            .then((result) => result.getOrThrow());
        final runId = await repository
            .startRun(
              StartFocusRunInput(presetId: presetId, targetWorkIntervals: 1),
            )
            .then((result) => result.getOrThrow());
        notifications.scheduledBodies.clear();

        await repository.skipActiveInterval().then(
          (result) => result.getOrThrow(),
        );

        final run = await repository.watchActiveRun().first;
        final intervals = await repository.watchIntervalsForRun(runId).first;
        expect(run, isNotNull);
        expect(run!.completedWorkIntervals, 0);
        expect(intervals.map((interval) => interval.type), [
          'work',
          'shortBreak',
        ]);
        expect(intervals.map((interval) => interval.status), [
          'skipped',
          'running',
        ]);
        expect(notifications.focusCancelCount, 1);
        expect(notifications.scheduledBodies, ['Break completed']);
        expect(sounds.cues, [FocusSoundCue.start]);
      },
    );

    test('skipping a break starts the next work interval', () async {
      final notifications = _RecordingNotificationScheduler();
      final sounds = _RecordingFocusSoundPlayer();
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        notifications,
        soundPlayer: sounds,
      );
      final presetId = await repository
          .createPreset(
            const CreateFocusPresetInput(
              name: 'Auto work',
              workSeconds: 25 * 60,
              shortBreakSeconds: 5 * 60,
              longBreakSeconds: 15 * 60,
              intervalsBeforeLongBreak: 4,
              autoStartWork: true,
            ),
          )
          .then((result) => result.getOrThrow());
      final runId = await repository
          .startRun(
            StartFocusRunInput(presetId: presetId, targetWorkIntervals: 2),
          )
          .then((result) => result.getOrThrow());
      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );
      notifications.scheduledBodies.clear();

      await repository.skipActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      final run = await repository.watchActiveRun().first;
      final intervals = await repository.watchIntervalsForRun(runId).first;
      expect(run, isNotNull);
      expect(run!.completedWorkIntervals, 1);
      expect(intervals.map((interval) => interval.type), [
        'work',
        'shortBreak',
        'work',
      ]);
      expect(intervals.map((interval) => interval.status), [
        'completed',
        'skipped',
        'running',
      ]);
      expect(notifications.scheduledBodies, ['Focus interval completed']);
      expect(sounds.cues, [FocusSoundCue.start, FocusSoundCue.complete]);
    });

    test('skipping the final break completes the focus run', () async {
      final runId = await focusRepository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 1,
            ),
          )
          .then((result) => result.getOrThrow());
      await focusRepository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      await focusRepository.skipActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      expect(await focusRepository.watchActiveRun().first, isNull);
      expect(await focusRepository.watchActiveInterval().first, isNull);
      final storedRun = await (db.select(
        db.focusRuns,
      )..where((run) => run.id.equals(runId))).getSingle();
      final intervals = await focusRepository.watchIntervalsForRun(runId).first;
      expect(storedRun.status, 'completed');
      expect(storedRun.endedAt, isNotNull);
      expect(storedRun.completedWorkIntervals, 1);
      expect(intervals.map((interval) => interval.status), [
        'completed',
        'skipped',
      ]);
    });

    test('skipping the final break publishes run completion', () async {
      final completions = <FocusRunCompletionEvent>[];
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        onRunCompleted: completions.add,
      );
      final completedAt = DateTime.utc(2026, 8, 19, 13);
      final runId = await repository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 1,
            ),
          )
          .then((result) => result.getOrThrow());
      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      await repository
          .skipActiveInterval(now: completedAt)
          .then((result) => result.getOrThrow());
      await repository
          .skipActiveInterval(now: completedAt)
          .then((result) => result.getOrThrow());

      expect(completions, hasLength(1));
      expect(completions.single.runId, runId);
      expect(completions.single.taskId, isNull);
      expect(completions.single.taskTitle, isNull);
      expect(completions.single.completedWorkIntervals, 1);
      expect(completions.single.targetWorkIntervals, 1);
      expect(completions.single.completedAt, completedAt);
    });

    test('skipping the final break plays the completion sound', () async {
      final sounds = _RecordingFocusSoundPlayer();
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        soundPlayer: sounds,
      );
      await repository
          .startRun(
            const StartFocusRunInput(
              presetId: defaultPresetId,
              targetWorkIntervals: 1,
            ),
          )
          .then((result) => result.getOrThrow());
      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      await repository.skipActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      expect(sounds.cues, [
        FocusSoundCue.start,
        FocusSoundCue.complete,
        FocusSoundCue.complete,
      ]);
    });

    test('strict mode blocks skip and early completion', () async {
      final completions = <FocusRunCompletionEvent>[];
      final repository = DriftFocusRepository(
        db,
        syncQueue,
        _NoopNotificationScheduler(),
        onRunCompleted: completions.add,
      );
      final presetId = await focusRepository
          .createPreset(
            const CreateFocusPresetInput(
              name: 'Strict',
              workSeconds: 25 * 60,
              shortBreakSeconds: 5 * 60,
              longBreakSeconds: 15 * 60,
              intervalsBeforeLongBreak: 4,
              strictMode: true,
            ),
          )
          .then((result) => result.getOrThrow());

      final runId = await repository
          .startRun(
            StartFocusRunInput(presetId: presetId, targetWorkIntervals: 2),
          )
          .then((result) => result.getOrThrow());
      await repository.skipActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      var interval = await repository.watchActiveInterval().first;
      expect(interval!.status, 'running');
      expect(interval.type, 'work');
      expect(await repository.watchIntervalsForRun(runId).first, hasLength(1));

      await repository.completeActiveInterval().then(
        (result) => result.getOrThrow(),
      );

      interval = await repository.watchActiveInterval().first;
      expect(interval!.status, 'running');
      expect(interval.type, 'work');
      expect(completions, isEmpty);
    });
  });

  group('project colors', () {
    ProjectItem project(String id, {String? color}) => ProjectItem(
      id: id,
      userId: localUserId,
      name: id,
      color: color,
      orderKey: id,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

    test('uses stable palette fallback for projects without colors', () {
      final first = effectiveProjectColor(project('project-without-color'));
      final second = effectiveProjectColor(project('project-without-color'));

      expect(projectColorPalette, hasLength(14));
      expect(projectColorPalette, contains(first));
      expect(second, first);
      expect(
        effectiveProjectColor(project(inboxProjectId)),
        inboxProjectColorHex,
      );
    });

    test(
      'chooses the least used palette color with palette-order tie break',
      () {
        final projects = [
          project('one', color: projectColorPalette[0]),
          project('two', color: projectColorPalette[0]),
          project('three', color: projectColorPalette[1]),
        ];

        expect(nextProjectColor(projects), projectColorPalette[2]);
      },
    );
  });
}

AchievementItem _achievementById(List<AchievementItem> items, String id) {
  return items.firstWhere((item) => item.id == id);
}

TaskCompletionRow _achievementCompletion(
  String id,
  DateTime completedAt, {
  String taskId = 'task',
}) {
  return TaskCompletionRow(
    id: id,
    taskId: taskId,
    userId: localUserId,
    completedAt: completedAt,
    createdAt: completedAt,
  );
}

FocusIntervalRow _achievementInterval(
  String id,
  DateTime startedAt, {
  String? taskId,
  String type = 'work',
  String status = 'completed',
  DateTime? completedAt,
  bool isDeleted = false,
}) {
  return FocusIntervalRow(
    id: id,
    runId: 'run-$id',
    taskId: taskId,
    type: type,
    status: status,
    plannedSeconds: 1500,
    startedAt: startedAt,
    pausedTotalSeconds: 0,
    completedAt:
        completedAt ??
        (status == 'completed'
            ? startedAt.add(const Duration(minutes: 25))
            : null),
    stoppedAt: status == 'stopped'
        ? startedAt.add(const Duration(minutes: 5))
        : null,
    sequenceNumber: 1,
    createdAt: startedAt,
    updatedAt: startedAt,
    isDeleted: isDeleted,
  );
}

TaskItem _notificationTask({
  required String id,
  required String content,
  required TaskSchedule schedule,
}) {
  final now = DateTime.utc(2026);
  return TaskItem(
    id: id,
    userId: localUserId,
    content: content,
    projectId: inboxProjectId,
    priority: 4,
    dueJson: schedule.toJsonString(),
    status: 'open',
    completedFocusIntervals: 0,
    totalFocusSeconds: 0,
    orderKey: id,
    isDeleted: false,
    createdAt: now,
    updatedAt: now,
  );
}

LocalNotificationRepository _notifications(
  NotificationScheduler scheduler,
  AppLanguage language,
) {
  return LocalNotificationRepository(
    scheduler,
    () => lookupAppLocalizations(resolveAppLocale(language)).notificationCopy,
  );
}

class _FakeReengagementNotificationScheduler extends NotificationScheduler {
  int cancelReengagementCount = 0;
  int permissionRequestCount = 0;
  int reengagementScheduleCount = 0;
  Completer<void>? firstScheduleGate;
  List<DateTime> scheduledReengagementDates = const [];
  DateTime? get scheduledReengagementAt =>
      scheduledReengagementDates.firstOrNull;
  String? scheduledReengagementTitle;
  final scheduledTaskStarts = <String, DateTime>{};
  final canceledTaskStarts = <String>[];
  Set<String> pendingTaskStarts = const {};

  @override
  Future<void> requestNotificationPermissions() async {
    permissionRequestCount++;
  }

  @override
  Future<void> scheduleReengagementReminder({
    required List<DateTime> scheduledDates,
    required NotificationCopy copy,
  }) async {
    if (++reengagementScheduleCount == 1) {
      await firstScheduleGate?.future;
    }
    scheduledReengagementDates = scheduledDates;
    final firstAt = scheduledDates.firstOrNull;
    scheduledReengagementTitle = firstAt == null
        ? null
        : copy.returnMessageFor(firstAt).title;
  }

  @override
  Future<void> cancelReengagementReminder() async {
    cancelReengagementCount++;
    scheduledReengagementDates = const [];
  }

  @override
  Future<void> scheduleTaskStart({
    required String taskId,
    required DateTime startAt,
    required String title,
    required String body,
  }) async {
    scheduledTaskStarts[taskId] = startAt;
  }

  @override
  Future<void> cancelTaskStart(String taskId) async {
    canceledTaskStarts.add(taskId);
  }

  @override
  Future<Set<String>> pendingTaskStartTaskIds() async {
    return pendingTaskStarts;
  }
}

FocusPresetItem _testPreset({
  required String id,
  required int workMinutes,
  required int shortBreakMinutes,
  required int longBreakMinutes,
}) {
  return FocusPresetItem(
    id: id,
    userId: localUserId,
    name: id,
    workSeconds: workMinutes * 60,
    shortBreakSeconds: shortBreakMinutes * 60,
    longBreakSeconds: longBreakMinutes * 60,
    intervalsBeforeLongBreak: 4,
    autoStartBreaks: false,
    autoStartWork: false,
    allowPause: true,
    strictMode: false,
    isDefault: id == defaultPresetId,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );
}

Map<String, Object?> _payloadFor(
  List<SyncCommandRow> commands,
  String type,
  String clientId,
) {
  final command = commands.firstWhere(
    (command) => command.type == type && command.clientId == clientId,
  );
  return Map<String, Object?>.from(jsonDecode(command.payloadJson) as Map);
}

class _NoopNotificationScheduler extends NotificationScheduler {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelFocusNotification() async {}

  @override
  Future<Set<String>> pendingTaskStartTaskIds() async => const {};

  @override
  Future<void> scheduleTaskStart({
    required String taskId,
    required DateTime startAt,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelTaskStart(String taskId) async {}
}

class _RecordingNotificationScheduler extends _NoopNotificationScheduler {
  final scheduledBodies = <String>[];
  int focusCancelCount = 0;

  @override
  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String title,
    required String body,
  }) async {
    scheduledBodies.add(body);
  }

  @override
  Future<void> cancelFocusNotification() async {
    focusCancelCount++;
  }
}

class _RecordingFocusSoundPlayer implements FocusSoundPlayer {
  final cues = <FocusSoundCue>[];

  @override
  Future<void> play(FocusSoundCue cue) async {
    cues.add(cue);
  }

  @override
  Future<void> dispose() async {}
}
