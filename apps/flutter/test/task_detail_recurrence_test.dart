import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository_impl.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/data/services/local/outbox_service.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/tasks/widgets/task_detail_screen.dart';
import 'package:pomodoist/utils/clock.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(loadTestAppResources);

  testWidgets(
    'Repeat follows the daily series after the next task is created',
    (tester) async {
      final now = DateTime(2026, 12, 23, 12);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureSeedData();
      final repo = DriftTaskRepository(db, DriftOutboxService(db));
      final id = (await repo.createTask(
        CreateTaskInput(
          content: 'Daily task',
          schedule: TaskSchedule.allDay(now),
        ),
      )).getOrThrow();
      await tester.binding.setSurfaceSize(const Size(1100, 1700));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Future<void> openDetail() async {
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(body: TaskDetailScreen(taskId: id)),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              taskRepositoryProvider.overrideWithValue(repo),
              clockProvider.overrideWithValue(FixedClock(now)),
              taskTimeTickerProvider.overrideWith((ref) => Stream.value(now)),
            ],
            child: MaterialApp.router(
              builder: testAppBuilder,
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> closeDetail() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Future<void> scan() async {
        (await repo.materializeDueRecurringTasks(
          now: now.add(const Duration(seconds: 15)),
        )).getOrThrow();
        await tester.pumpAndSettle();
      }

      Future<TaskItem> onlyUpcomingTask() async {
        final upcoming = repo
            .watchTasks(TaskQuery(kind: TaskQueryKind.upcoming, now: now))
            .first;
        await tester.pumpAndSettle();
        return (await upcoming).single;
      }

      final save = find.byKey(const Key('task-recurrence-save-button'));
      await openDetail();
      expect(find.text('Never'), findsOneWidget);
      await tap(find.text('Repeat'));
      await tap(save);
      expect(find.text('every day'), findsOneWidget);
      await scan();
      expect(find.text('every day'), findsOneWidget);
      final next = await onlyUpcomingTask();
      expect(next.schedule!.date, DateTime(2026, 12, 24));
      expect(next.schedule!.recurrence!.unit, TaskRecurrenceUnit.day);

      await closeDetail();
      await openDetail();
      expect(find.text('every day'), findsOneWidget);
      await tap(find.text('Repeat'));
      await tap(save);
      await scan();
      expect((await onlyUpcomingTask()).id, next.id);

      await tester.enterText(
        find.byKey(const Key('task-recurrence-interval-input')),
        '2',
      );
      await tap(save);
      await scan();
      final edited = await onlyUpcomingTask();
      expect(edited.id, next.id);
      expect(
        edited.schedule!.recurrenceSeriesKey,
        next.schedule!.recurrenceSeriesKey,
      );
      expect(edited.schedule!.recurrence!.interval, 2);
      expect(find.text('every 2 days'), findsOneWidget);

      await tap(find.byKey(const Key('task-recurrence-clear-button')));
      expect(find.text('Never'), findsOneWidget);
      expect((await onlyUpcomingTask()).schedule!.recurrence, isNull);
      await closeDetail();
    },
  );
}
