import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/platform/android_focus_widget.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/data/repositories/focus/focus_preferences_repository.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository_impl.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository_impl.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/data/services/local/outbox_service.dart';
import 'package:pomodoist/data/services/notifications/notification_scheduler.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/models/settings/app_language.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/domain/use_cases/platform/android_focus_widget_use_case.dart';
import 'package:pomodoist/ui/core/localization/app_localizations_ru.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Notifications extends NotificationScheduler {
  @override
  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> cancelFocusNotification() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('launcher cannot count past zero while waiting for a refresh', () {
    const layouts = 'android/app/src/main/res/layout';
    for (final name in ['compact', 'focus', 'pomo', 'timer']) {
      final xml = File('$layouts/widget_$name.xml').readAsStringSync();
      expect(xml, isNot(contains('Chronometer')), reason: name);
    }
  });

  late AppDatabase db;
  late DriftFocusRepository focus;
  late DriftTaskRepository tasks;
  late AndroidFocusWidgetUseCase widget;
  final now = DateTime.utc(2026, 12, 12, 12);
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureSeedData();
    final queue = DriftOutboxService(db);
    focus = DriftFocusRepository(db, queue, _Notifications());
    tasks = DriftTaskRepository(db, queue);
    widget = AndroidFocusWidgetUseCase(focus, tasks, null);
  });
  test(
    'start, pause and resume use the same session and freeze remaining seconds',
    () async {
      final idle = await widget.read();
      expect(idle.command, 'start');
      final active = await widget.execute('start', now);
      expect(active.end?.toUtc(), now.add(const Duration(minutes: 25)));
      final duplicate = await widget.execute('start', now);
      expect(duplicate.run?.id, active.run?.id);
      final paused = await widget.execute(
        active.command!,
        now.add(const Duration(minutes: 2)),
      );
      expect(paused.end, isNull);
      expect(paused.seconds(now.add(const Duration(minutes: 8))), 1380);
      final resumed = await widget.execute(
        paused.command!,
        now.add(const Duration(minutes: 5)),
      );
      expect(resumed.end?.toUtc(), now.add(const Duration(minutes: 28)));
      expect(resumed.run?.id, active.run?.id);
    },
  );
  test('app-created task and localized controls reach the launcher', () async {
    final id = (await tasks.createTask(
      CreateTaskInput(content: 'Макет сайта'),
    )).getOrThrow();
    (await focus.startRun(
      StartFocusRunInput(taskId: id),
      now: now,
    )).getOrThrow();
    final active = await widget.read();
    final data = androidWidgetPayload(active, AppLocalizationsRu(), now);
    expect(data['title'], 'Макет сайта');
    expect(data['phase'], 'Фокус');
    expect(data['time'], '25:00');
    expect(data['end'], active.end!.millisecondsSinceEpoch);
    expect(data['label'], AppLocalizationsRu().pause);
  });
  test('an old launcher action cannot pause a replacement interval', () async {
    final active = await widget.execute('start', now);
    (await focus.startRun(const StartFocusRunInput(), now: now)).getOrThrow();
    final next = await widget.execute(active.command!, now);
    expect(next.run?.id, isNot(active.run?.id));
    expect(next.interval?.status, 'running');
  });

  test('late work and break updates stay at zero until refreshed', () async {
    final work = await widget.execute('start', now);
    final strings = AppLocalizationsRu();
    void checkDeadline(AndroidFocusSnapshot state) {
      final end = state.end!;
      expect(
        androidWidgetPayload(
          state,
          strings,
          end.subtract(const Duration(milliseconds: 1)),
        )['time'],
        '00:01',
      );
      for (final delay in [0, 61, 62, 3600]) {
        final late = end.add(Duration(seconds: delay));
        expect(androidWidgetPayload(state, strings, late)['time'], '00:00');
      }
    }

    checkDeadline(work);
    final ready = await widget.execute('refresh', work.end!);
    final rest = await widget.execute(ready.command!, work.end!);
    checkDeadline(rest);
    final late = rest.end!.add(const Duration(seconds: 62));
    final next = await widget.execute('refresh', late);
    expect(next.isBreak, isFalse);
    expect(next.seconds(late), 1500);
    expect(
      (await widget.execute('refresh', late)).interval?.id,
      next.interval?.id,
    );
  });

  test('expiry advances once and starts a ready break on tap', () async {
    final active = await widget.execute('start', now);
    final rest = await widget.execute('refresh', active.end!);
    expect(rest.isBreak, isTrue);
    expect(rest.ordinal, 1);
    expect(rest.command, 'begin:${rest.interval!.id}');
    expect(rest.seconds(active.end!), 300);
    final running = await widget.execute(rest.command!, active.end!);
    expect(running.interval!.id, rest.interval!.id);
    expect(running.end, isNotNull);
  });

  test(
    'selected preset can forbid pause and allow an hour-long session',
    () async {
      final id = (await focus.createPreset(
        const CreateFocusPresetInput(
          name: 'Reading',
          workSeconds: 3600,
          shortBreakSeconds: 300,
          longBreakSeconds: 900,
          intervalsBeforeLongBreak: 2,
          allowPause: false,
        ),
      )).getOrThrow();
      final actions = AndroidFocusWidgetUseCase(focus, tasks, id);
      final active = await actions.execute('start', now);
      expect(active.command, isNull);
      final data = androidWidgetPayload(active, AppLocalizationsRu(), now);
      expect(data['time'], '1:00:00');
      expect(data['label'], AppLocalizationsRu().focusPauseUnavailable);
      expect(
        (await actions.execute(
          'pause:${active.interval!.id}',
          now,
        )).interval?.status,
        'running',
      );
    },
  );

  test(
    'cold worker restores language, chosen preset and current interval across calls',
    () async {
      SharedPreferences.setMockInitialValues({
        lastFocusPresetIdPreferenceKey: deepWorkPresetId,
        appLanguagePreferenceKey: 'ru',
      });
      final initial = await runBackgroundWidgetCommand(db, 'refresh');
      expect(initial['time'], '50:00');
      expect(initial['phase'], 'Фокус');
      expect(initial['title'], 'Глубокая работа');
      const fdroid = bool.fromEnvironment('POMODOIST_FDROID');
      expect(
        initial['link'],
        fdroid ? 'pomodoist-fdroid://focus' : 'pomodoist://focus',
      );
      final active = await runBackgroundWidgetCommand(db, 'start');
      expect(active['end'], isA<int>());
      expect((active['protection'] as Map)['active'], true);
      final paused = await runBackgroundWidgetCommand(
        db,
        active['command'] as String,
      );
      expect(paused['end'], isNull);
      expect(paused['command'], startsWith('resume:'));
      expect((await widget.read()).interval?.status, 'paused');
    },
  );

  test(
    'active app publishes state changes without a per-second timer',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({});
      const channel = MethodChannel('pomodoist/android_focus_widget');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final idle = Completer<void>();
      final running = Completer<Map<Object?, Object?>>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        final data = call.arguments as Map<Object?, Object?>;
        if (data['command'] == 'start' && !idle.isCompleted) idle.complete();
        if (data['end'] != null && !running.isCompleted) running.complete(data);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final scope = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          focusRepositoryProvider.overrideWithValue(focus),
          taskRepositoryProvider.overrideWithValue(tasks),
        ],
      );
      addTearDown(scope.dispose);
      scope.listen(androidFocusWidgetProvider, (_, _) {});
      await idle.future.timeout(const Duration(seconds: 5));
      final current = await widget.execute('start', DateTime.now());
      final update = await running.future.timeout(const Duration(seconds: 5));
      expect(update['command'], current.command);
      expect(update['end'], current.end!.millisecondsSinceEpoch);
      expect(update.containsKey('protection'), isFalse);
    },
  );
}
