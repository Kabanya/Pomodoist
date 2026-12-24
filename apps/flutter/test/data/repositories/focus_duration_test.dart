import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository_impl.dart';
import 'package:pomodoist/data/repositories/productivity/productivity_repository_impl.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository_impl.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/data/services/local/outbox_service.dart';
import 'package:pomodoist/data/services/notifications/notification_scheduler.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart'
    show CreateTaskInput;
import 'package:pomodoist/domain/use_cases/focus/complete_expired_focus_interval_use_case.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('late focus completion', () {
    final start = DateTime.utc(2026, 12, 10, 9);
    final wake = start.add(const Duration(hours: 54));
    late AppDatabase db;
    late DriftFocusRepository focus;
    late DriftTaskRepository tasks;
    late String taskId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureSeedData();
      final queue = DriftOutboxService(db);
      focus = DriftFocusRepository(db, queue, _Notifications());
      tasks = DriftTaskRepository(db, queue);
      taskId = (await tasks.createTask(
        CreateTaskInput(content: 'Study'),
      )).getOrThrow();
    });

    test(
      'a 3-hour interval observed after 54 hours ends at its deadline',
      () async {
        final preset = (await focus.createPreset(
          const CreateFocusPresetInput(
            name: 'Three hours',
            workSeconds: 10800,
            shortBreakSeconds: 300,
            longBreakSeconds: 900,
            intervalsBeforeLongBreak: 4,
            autoStartBreaks: true,
          ),
        )).getOrThrow();
        (await focus.startRun(
          StartFocusRunInput(taskId: taskId, presetId: preset),
          now: start,
        )).getOrThrow();
        final interval = (await focus.watchActiveInterval().first)!;
        final expire = CompleteExpiredFocusIntervalUseCase(focus);
        await expire(interval, wake);
        await expire(interval, wake);
        final work = await (db.select(
          db.focusIntervals,
        )..where((i) => i.id.equals(interval.id))).getSingle();
        final event = await (db.select(
          db.focusEvents,
        )..where((e) => e.type.equals('intervalCompleted'))).getSingle();
        expect(work.completedAt?.toUtc(), start.add(const Duration(hours: 3)));
        expect(work.updatedAt.toUtc(), wake);
        expect(event.occurredAt, work.completedAt);
        expect(
          (await db.select(db.tasks).getSingle()).totalFocusSeconds,
          10800,
        );
        final next = (await focus.watchActiveInterval().first)!;
        expect(next.type, 'shortBreak');
        expect(next.startedAt.toUtc(), wake);
      },
    );

    test('expiry uses the extended plan plus pauses', () async {
      (await focus.startRun(
        StartFocusRunInput(taskId: taskId),
        now: start,
      )).getOrThrow();
      final initial = (await focus.watchActiveInterval().first)!;
      (await focus.adjustActiveIntervalDuration(
        initial.id,
        300,
        now: start,
      )).getOrThrow();
      (await focus.pauseActiveInterval(
        now: start.add(const Duration(minutes: 2)),
      )).getOrThrow();
      (await focus.resumeActiveInterval(
        now: start.add(const Duration(minutes: 7)),
      )).getOrThrow();
      await CompleteExpiredFocusIntervalUseCase(focus)(initial, wake);
      final work = await (db.select(
        db.focusIntervals,
      )..where((i) => i.id.equals(initial.id))).getSingle();
      expect(work.completedAt?.toUtc(), start.add(const Duration(minutes: 35)));
      expect((await db.select(db.tasks).getSingle()).totalFocusSeconds, 1800);
    });

    test(
      'manual finish during a long pause credits only active time',
      () async {
        (await focus.startRun(
          StartFocusRunInput(taskId: taskId),
          now: start,
        )).getOrThrow();
        (await focus.pauseActiveInterval(
          now: start.add(const Duration(minutes: 2)),
        )).getOrThrow();
        (await focus.completeActiveInterval(now: wake)).getOrThrow();
        final work = await (db.select(
          db.focusIntervals,
        )..where((i) => i.type.equals('work'))).getSingle();
        expect(work.completedAt?.toUtc(), wake);
        expect((await db.select(db.tasks).getSingle()).totalFocusSeconds, 120);
      },
    );

    test(
      'legacy overruns are bounded in reports and cached task totals',
      () async {
        await db
            .into(db.focusIntervals)
            .insert(
              FocusIntervalsCompanion.insert(
                id: 'legacy',
                runId: 'legacy-run',
                taskId: Value(taskId),
                type: 'work',
                status: 'completed',
                plannedSeconds: 1500,
                startedAt: start,
                completedAt: Value(wake),
                sequenceNumber: 1,
                createdAt: start,
                updatedAt: wake,
              ),
            );
        await db
            .update(db.tasks)
            .write(
              const TasksCompanion(
                completedFocusIntervals: Value(1),
                totalFocusSeconds: Value(194400),
              ),
            );
        final summary = evaluateProductivitySummary(
          reportDate: start.toLocal(),
          tasks: const [],
          completions: const [],
          intervals: await db.select(db.focusIntervals).get(),
        );
        expect(summary.totalFocusSeconds, 1500);
        expect(
          (await focus.watchDailyStats(start.toLocal()).first)
              .totalFocusSeconds,
          1500,
        );
        await db.ensureSeedData();
        expect((await db.select(db.tasks).getSingle()).totalFocusSeconds, 1500);
        (await tasks.updateFocusAggregates(taskId)).getOrThrow();
        expect((await db.select(db.tasks).getSingle()).totalFocusSeconds, 1500);
        expect(
          (await db.select(db.focusIntervals).getSingle()).completedAt?.toUtc(),
          wake,
        );
      },
    );
  });

  test(
    'adjustment preserves time and pause, and only changes this interval',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notifications = _Notifications();
      final repository = DriftFocusRepository(
        db,
        DriftOutboxService(db),
        notifications,
      );
      final start = DateTime.utc(2026, 11, 3, 10);
      await db.ensureSeedData();
      (await repository.startRun(
        const StartFocusRunInput(),
        now: start,
      )).getOrThrow();
      Future<FocusIntervalItem> current() async =>
          (await repository.watchActiveInterval().first)!;
      final original = await current();

      (await repository.adjustActiveIntervalDuration(
        original.id,
        300,
        now: start.add(const Duration(minutes: 1)),
      )).getOrThrow();
      expect((await current()).plannedSeconds, original.plannedSeconds + 300);
      expect((await current()).startedAt, original.startedAt);
      expect(
        notifications.deadline?.toUtc(),
        start.add(const Duration(minutes: 30)),
      );

      (await repository.completeActiveInterval(
        now: start.add(const Duration(minutes: 25)),
        expiredIntervalId: original.id,
      )).getOrThrow();
      expect((await current()).id, original.id);

      final pause = start.add(const Duration(minutes: 3));
      (await repository.pauseActiveInterval(now: pause)).getOrThrow();
      (await repository.adjustActiveIntervalDuration(
        original.id,
        -300,
        now: start.add(const Duration(minutes: 31)),
      )).getOrThrow();
      expect((await current()).plannedSeconds, original.plannedSeconds);
      expect((await current()).pausedAt?.toUtc(), pause);
      expect((await current()).status, 'paused');
      expect(notifications.deadline, isNull);

      final resume = start.add(const Duration(minutes: 32));
      (await repository.resumeActiveInterval(now: resume)).getOrThrow();
      expect(
        notifications.deadline?.toUtc(),
        resume.add(const Duration(minutes: 22)),
      );
      await expectLater(
        () async => (await repository.adjustActiveIntervalDuration(
          original.id,
          -300,
          now: resume.add(const Duration(minutes: 18)),
        )).getOrThrow(),
        throwsStateError,
      );
      (await repository.completeActiveInterval(now: resume)).getOrThrow();
      final next = await current();
      expect(next.id, isNot(original.id));
      expect(next.plannedSeconds, 300);
      await expectLater(
        () async => (await repository.adjustActiveIntervalDuration(
          original.id,
          300,
          now: resume,
        )).getOrThrow(),
        throwsStateError,
      );
      expect((await current()).plannedSeconds, 300);
    },
  );
}

class _Notifications extends NotificationScheduler {
  DateTime? deadline;

  @override
  Future<void> cancelFocusNotification() async => deadline = null;

  @override
  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String title,
    required String body,
  }) async => deadline = expectedEndAt;
}
