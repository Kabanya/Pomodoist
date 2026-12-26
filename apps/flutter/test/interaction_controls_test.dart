import 'package:pomodoist/config/task_blocking_dependencies.dart';
import 'package:pomodoist/domain/models/tasks/task_blocking.dart';
import 'package:pomodoist/domain/models/settings/bottom_navigation_preferences.dart';
import 'package:pomodoist/domain/models/account/account_overview.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/data/repositories/focus/focus_preferences_repository.dart';
import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/domain/models/settings/task_preferences.dart';
import 'package:pomodoist/domain/models/calendar/calendar_models.dart';
import 'package:pomodoist/utils/result.dart';
import 'package:pomodoist/data/repositories/labels/label_repository.dart';
import 'package:pomodoist/data/repositories/projects/project_repository.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository.dart';
import 'package:pomodoist/data/repositories/achievements/achievement_repository.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show
        ShadButton,
        ShadIconButton,
        ShadContextMenuItem,
        ShadInput,
        ShadOption,
        LucideIcons;
import 'support/test_app.dart';
import 'dart:async';

import 'package:app_account/app_account.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/routing/router.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart'
    hide FocusDailyStats;
import 'package:pomodoist/utils/clock.dart';
import 'package:pomodoist/config/billing_store_dependencies.dart';
import 'package:pomodoist/ui/distractions/widgets/blocking_screen.dart';
import 'package:pomodoist/ui/focus/widgets/focus_screen.dart';
import 'package:pomodoist/domain/models/focus/focus_view_mode.dart';
import 'package:pomodoist/domain/use_cases/quick_add/quick_add_use_case.dart';
import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';
import 'package:pomodoist/domain/models/productivity/achievement_models.dart';
import 'package:pomodoist/domain/models/productivity/productivity_models.dart';
import 'package:pomodoist/ui/onboarding/widgets/onboarding_gate.dart';
import 'package:pomodoist/domain/models/tasks/project_colors.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/tasks/widgets/browse_screen.dart';
import 'package:pomodoist/ui/tasks/widgets/task_motion.dart';
import 'package:pomodoist/ui/core/widgets/app_date_time_picker.dart';
import 'package:pomodoist/ui/tasks/widgets/quick_add_bar.dart'
    show QuickAddBar, QuickAddComposer;
import 'package:pomodoist/ui/tasks/view_models/task_selection_view_model.dart';
import 'package:pomodoist/ui/tasks/widgets/task_selection_region.dart';
import 'package:pomodoist/data/repositories/calendar/google_calendar_repository.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(loadTestAppResources);
  setUp(() {
    SharedPreferences.setMockInitialValues({
      onboardingCompletedPreferenceKey: true,
      launchOfferStartedAtPreferenceKey: '2026-01-01T10:00:00.000Z',
    });
  });

  test('login redirect uses web origin only on web', () {
    final baseUri = Uri.parse('http://localhost:7357/today');

    expect(
      pomodoistLoginRedirectFor(isWeb: true, baseUri: baseUri),
      'http://localhost:7357/login-callback',
    );
    expect(
      pomodoistLoginRedirectFor(isWeb: false, baseUri: baseUri),
      'pomodoist://login-callback',
    );
  });

  test('web app guard preserves the requested local destination', () {
    final redirect = webAppRedirectFor(
      isWeb: true,
      signedIn: false,
      uri: Uri.parse('/projects?filter=work'),
    );

    expect(redirect, isNotNull);
    final redirectUri = Uri.parse(redirect!);
    expect(redirectUri.path, '/login');
    expect(redirectUri.queryParameters['returnTo'], '/projects?filter=work');
  });

  test('web app guard leaves native and signed-in routes alone', () {
    final uri = Uri.parse('/today');

    expect(webAppRedirectFor(isWeb: false, signedIn: false, uri: uri), isNull);
    expect(webAppRedirectFor(isWeb: true, signedIn: true, uri: uri), isNull);
  });

  test(
    'web app guard leaves signed-out native CAPTCHA challenge accessible',
    () {
      final challenge = Uri.parse(
        '/auth/challenge?returnTo=pomodoist%3A%2F%2Fcaptcha-callback'
        '#state=${'A' * 43}',
      );

      expect(
        webAppRedirectFor(isWeb: true, signedIn: false, uri: challenge),
        isNull,
      );
    },
  );

  test('web startup preserves only the CAPTCHA challenge fragment', () {
    final challenge = Uri.parse(
      'https://app-test.pomodoist.com/auth/challenge'
      '?returnTo=pomodoist%3A%2F%2Fcaptcha-callback#state=${'A' * 43}',
    );
    final authCallback = Uri.parse(
      'https://app-test.pomodoist.com/login-callback#access_token=SECRET',
    );

    expect(
      initialAppLocationFor(isWeb: true, baseUri: challenge),
      '/auth/challenge?returnTo=pomodoist%3A%2F%2Fcaptcha-callback'
      '#state=${'A' * 43}',
    );
    expect(
      initialAppLocationFor(isWeb: true, baseUri: authCallback),
      '/login-callback',
    );
  });

  test('web startup sanitizes auth callback errors and secrets', () {
    final callback = Uri.parse(
      'https://app-test.pomodoist.com/login-callback?returnTo=%2Fprojects'
      '&code=SECRET_CODE#error=access_denied'
      '&error_description=SECRET_DESCRIPTION&access_token=SECRET_TOKEN',
    );

    final location = initialAppLocationFor(isWeb: true, baseUri: callback);

    expect(
      location,
      '/login-callback?returnTo=%2Fprojects&authFailure=cancelled',
    );
    expect(location, isNot(contains('SECRET')));
    expect(location, isNot(contains('access_denied')));
  });

  testWidgets('task row opens detail and Back returns to the source list', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(
      find.byKey(const Key('task-completion-control-task-1')),
      findsOneWidget,
    );

    await tester.tap(find.text('Today task'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Focus history'), findsOneWidget);
    expect(
      find.byKey(const Key('task-completion-control-task-1')),
      findsNWidgets(2),
    );

    await _pumpFrames(tester);

    expect(find.text('Focus history'), findsOneWidget);
    expect(find.text('Today task'), findsAtLeastNWidgets(1));

    await tester.tap(find.byTooltip('Close'));
    await _pumpFrames(tester);

    expect(find.text('Today'), findsAtLeastNWidgets(1));
    expect(find.text('Focus history'), findsNothing);
    expect(find.text('Today task'), findsOneWidget);
  });

  testWidgets('direct task route Back falls back to Today', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/task/task-1');
    await _pumpFrames(tester);
    expect(find.text('Focus history'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await _pumpFrames(tester);

    expect(find.text('Today'), findsAtLeastNWidgets(1));
    expect(find.text('Focus history'), findsNothing);
  });

  testWidgets('auth callback deep link returns to settings', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('pomodoist://login-callback/?code=abc');
    await _pumpFrames(tester);
    expect(_routerUri(router), '/settings');

    router.go('/today');
    await _pumpFrames(tester);
    expect(_routerUri(router), '/today');

    router.go('/login-callback?code=abc');
    await _pumpFrames(tester);
    expect(_routerUri(router), '/settings');

    router.go('/login-callback?code=abc&returnTo=/today');
    await _pumpFrames(tester);
    expect(_routerUri(router), '/today');

    router.go('/login-callback?code=abc&returnTo=https://example.test');
    await _pumpFrames(tester);
    expect(_routerUri(router), '/settings');
  });

  testWidgets('auth callback failure returns to login without raw details', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go(
      '/login-callback?returnTo=%2Fprojects&error_code=otp_expired'
      '&error_description=SECRET_DESCRIPTION&token=SECRET_TOKEN',
    );
    await _pumpFrames(tester);

    final uri = router.routeInformationProvider.value.uri;
    expect(uri.path, '/login');
    expect(uri.queryParameters['returnTo'], '/projects');
    expect(uri.queryParameters['authFailure'], 'linkExpired');
    expect(uri.toString(), isNot(contains('SECRET')));
    expect(
      find.text('This sign-in link is invalid or expired. Request a new link.'),
      findsOneWidget,
    );
  });

  testWidgets('focus widget deep link opens the focus screen', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('pomodoist://focus');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/focus');
    expect(find.byType(FocusScreen), findsOneWidget);
  });

  testWidgets('login route redirects signed-in users to today', (tester) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      accountSignedIn: true,
    );

    router.go('/login');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/today');
  });

  testWidgets('login route returns signed-in users to their destination', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      accountSignedIn: true,
    );

    router.go('/login?returnTo=/projects');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/projects');
  });

  testWidgets('login route stays open for signed-out users', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/login');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/login');
    expect(find.text('Welcome back!'), findsOneWidget);
  });

  testWidgets('login remains available while app startup is pending', (
    tester,
  ) async {
    late GoRouter router;
    final startupCompleter = Completer<void>();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      startupCompleter: startupCompleter,
    );

    router.go('/login');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/login');
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.byKey(const Key('app-startup-loading')), findsNothing);
  });

  testWidgets('today waits for app startup to finish', (tester) async {
    final startupCompleter = Completer<void>();
    await _pumpApp(tester, startupCompleter: startupCompleter);

    expect(find.byKey(const Key('app-startup-loading')), findsOneWidget);
    expect(find.text('Preparing your tasks'), findsOneWidget);
  });

  testWidgets('register route redirects signed-in users to today', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      accountSignedIn: true,
    );

    router.go('/register');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/today');
  });

  testWidgets('register route shows form for signed-out users', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/register');
    await _pumpFrames(tester);

    expect(_routerUri(router), '/register');
    expect(find.byKey(const Key('register-email-field')), findsOneWidget);
    expect(find.byKey(const Key('register-password-field')), findsOneWidget);
    expect(find.byKey(const Key('register-submit-button')), findsOneWidget);
  });

  testWidgets('login links to register', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/login');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('login-register-link')));
    await _pumpFrames(tester);

    expect(_routerUri(router), '/register');
  });

  testWidgets('login passes its destination to register', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/login?returnTo=/projects');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('login-register-link')));
    await _pumpFrames(tester);

    expect(_routerUri(router), '/register?returnTo=%2Fprojects');
  });

  testWidgets('register links back to login', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/register');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('register-login-link')));
    await _pumpFrames(tester);

    expect(_routerUri(router), '/login');
  });

  testWidgets('register passes its destination back to login', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/register?returnTo=/projects');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('register-login-link')));
    await _pumpFrames(tester);

    expect(_routerUri(router), '/login?returnTo=%2Fprojects');
  });

  testWidgets('task list checkbox and focus action do not open detail', (
    tester,
  ) async {
    late GoRouter router;
    final platformCalls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final harness = await _pumpApp(
      tester,
      size: const Size(1280, 844),
      onRouter: (value) => router = value,
    );
    platformCalls.clear();

    await tester.tap(find.byKey(const Key('task-completion-control-task-1')));
    await _pumpFrames(tester);

    expect(harness.taskRepository.completedTaskIds, contains('task-1'));
    expect(find.text('Task completed'), findsOneWidget);
    _expectTaskCompletionSnackBar(tester);
    expect(find.text('Focus history'), findsNothing);
    expect(_hapticCalls(platformCalls), hasLength(1));

    await tester.tap(find.text('Undo'));
    await _pumpFrames(tester);
    expect(harness.taskRepository.uncompletedTaskIds, contains('task-1'));
    expect(_hapticCalls(platformCalls), hasLength(2));

    await _openTaskContextMenu(tester, 'Today task');
    await tester.ensureVisible(find.text('Start focus').last);
    await tester.tap(find.text('Start focus').last);
    await _pumpFrames(tester);

    expect(harness.focusRepository.startInputs, hasLength(1));
    expect(harness.focusRepository.startInputs.single.taskId, 'task-1');
    expect(_routerUri(router), '/focus');
    expect(find.text('Focus history'), findsNothing);
  });

  testWidgets('task row keeps comment and compact metadata', (tester) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'task-1',
          'Meta task',
          description: 'Compact comment',
          priority: 1,
          estimatedFocusIntervals: 2,
          completedFocusIntervals: 1,
          totalFocusSeconds: 51 * 60,
        ),
      ],
    );

    router.go('/inbox');
    await _pumpFrames(tester);

    expect(find.text('Compact comment'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('p1'), findsNothing);
    expect(find.text('1/2 focus'), findsNothing);
    expect(find.text('51m'), findsNothing);
  });

  testWidgets('narrow task row shows compact subtask progress below title', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task('parent-1', 'Parent task', orderKey: '1'),
        _task('open-child', 'Open child', parentId: 'parent-1', orderKey: '2'),
        _task(
          'done-child',
          'Done child',
          parentId: 'parent-1',
          status: 'completed',
          orderKey: '3',
        ),
        _task(
          'nested-open',
          'Nested open',
          parentId: 'open-child',
          orderKey: '4',
        ),
        _task('leaf-1', 'Leaf task', orderKey: '5'),
      ],
    );

    router.go('/inbox');
    await _pumpFrames(tester);

    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('0/0'), findsNothing);
    final parentProgress = find.descendant(
      of: find.byKey(const ValueKey('task-list-item-row-parent-1')),
      matching: find.byIcon(LucideIcons.gitBranch),
    );
    expect(parentProgress, findsOneWidget);
    expect(
      tester.getTopLeft(parentProgress).dy,
      greaterThan(tester.getTopLeft(find.text('Parent task')).dy),
    );
  });

  testWidgets(
    'task detail actions call repositories and delete navigates back',
    (tester) async {
      late GoRouter router;
      final harness = await _pumpApp(
        tester,
        onRouter: (value) => router = value,
      );

      router.go('/task/task-1');
      await _pumpFrames(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Start focus'));
      await _pumpFrames(tester);
      expect(harness.focusRepository.startInputs.single.taskId, 'task-1');

      await tester.tap(find.byTooltip('Mark complete'));
      await _pumpFrames(tester);
      expect(harness.taskRepository.completedTaskIds, contains('task-1'));
      expect(find.text('Task completed'), findsOneWidget);
      _expectTaskCompletionSnackBar(tester);

      await tester.tap(find.byTooltip('More').last);
      await _pumpFrames(tester);
      await tester.tap(find.widgetWithText(ShadContextMenuItem, 'Delete'));
      await _pumpFrames(tester);
      expect(harness.taskRepository.deletedTaskIds, contains('task-1'));
      expect(find.text('Task deleted'), findsOneWidget);
      expect(find.text('Today'), findsAtLeastNWidgets(1));
      expect(find.text('Focus history'), findsNothing);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await _pumpFrames(tester);
      expect(harness.taskRepository.restoredBatches.single.taskIds, {'task-1'});

      router.go('/task/done-1');
      await _pumpFrames(tester);
      await tester.tap(find.byTooltip('Mark open'));
      await _pumpFrames(tester);
      expect(harness.taskRepository.uncompletedTaskIds, contains('done-1'));
      expect(find.text('Task reopened'), findsOneWidget);
    },
  );

  testWidgets('recurring task detail delete can include following tasks', (
    tester,
  ) async {
    late GoRouter router;
    final today = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'repeat-1',
          'Repeating task',
          schedule: TaskSchedule.allDay(
            today,
            recurrence: const TaskRecurrence(
              interval: 1,
              unit: TaskRecurrenceUnit.week,
              seriesId: 'repeat-series',
            ),
          ),
        ),
      ],
    );

    router.go('/task/repeat-1');
    await _pumpFrames(tester);

    await tester.tap(find.byTooltip('More').last);
    await _pumpFrames(tester);
    await tester.tap(find.widgetWithText(ShadContextMenuItem, 'Delete'));
    await _pumpFrames(tester);

    expect(find.text('Delete recurring task?'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('delete-recurring-following-button')),
    );
    await _pumpFrames(tester);

    expect(harness.taskRepository.recurringDeleteTaskIds, ['repeat-1']);
    expect(harness.taskRepository.recurringDeleteIncludeFollowing, [true]);
    expect(find.text('Task deleted'), findsOneWidget);
    expect(find.text('Focus history'), findsNothing);
  });

  testWidgets(
    'task title tap inserts at the tapped character without replacing the title',
    (tester) async {
      late GoRouter router;
      const title = 'Plan launch';
      final harness = await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        tasks: [_task('task-1', title)],
      );
      router.go('/task/task-1');
      await _pumpFrames(tester);

      final paragraph = tester.renderObject<RenderParagraph>(
        find.byKey(const Key('task-title-display')),
      );
      final letter = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 5, extentOffset: 6),
          )
          .single
          .toRect();
      await tester.tapAt(
        paragraph.localToGlobal(
          letter.centerLeft + Offset(letter.width / 4, 0),
        ),
      );
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('task-title-editor')),
      );
      final value = field.controller!.value;
      expect(value.selection, const TextSelection.collapsed(offset: 5));
      tester.testTextInput.updateEditingValue(
        value.replaced(value.selection, 'the '),
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _pumpFrames(tester);
      expect(
        harness.taskRepository.updatePatches.single.content,
        'Plan the launch',
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('task detail title edits inline', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/task/task-1');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('task-title-display')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Renamed #Work завтра 10:30 45m',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);

    final patch = harness.taskRepository.updatePatches.single;
    final schedule = patch.schedule!;
    final tomorrow = DateTime(2026, 1, 2, 11).add(const Duration(days: 1));

    expect(patch.content, 'Renamed');
    expect(schedule.isTimed, isTrue);
    expect(schedule.start!.toLocal().year, tomorrow.year);
    expect(schedule.start!.toLocal().month, tomorrow.month);
    expect(schedule.start!.toLocal().day, tomorrow.day);
    expect(schedule.start!.toLocal().hour, 10);
    expect(schedule.start!.toLocal().minute, 30);
    expect(schedule.duration, const Duration(minutes: 45));
    expect(harness.taskRepository.movedProjectIds, ['project-1']);
    expect(find.byKey(const Key('task-title-editor')), findsNothing);
  });

  testWidgets('date-only title edit keeps the existing time range', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'timed-title',
          'Scheduled task',
          schedule: _scheduleAt(
            DateTime(2026, 9, 3),
            18,
            30,
            const Duration(minutes: 45),
          ),
        ),
      ],
    );

    router.go('/task/timed-title');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('task-title-display')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Renamed 2026-09-04',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);

    final patch = harness.taskRepository.updatePatches.single;
    expect(patch.content, 'Renamed');
    expect(patch.schedule!.start!.toLocal(), DateTime(2026, 9, 4, 18, 30));
    expect(patch.schedule!.end!.toLocal(), DateTime(2026, 9, 4, 19, 15));
    expect(patch.estimatedFocusIntervals, isNull);
  });

  testWidgets('task detail title edit applies quick-add metadata', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'task-1',
          'Scheduled task',
          schedule: TaskSchedule.allDay(DateTime(2026, 5, 5)),
        ),
      ],
    );

    router.go('/task/task-1');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('task-title-display')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Refined #W',
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('quick-add-suggestion-#Work')),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Refined #Work @c',
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('quick-add-suggestion-@coding')),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Refined #Work @coding 17:30-17:45',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);

    final patch = harness.taskRepository.updatePatches.single;
    expect(patch.content, 'Refined');
    expect(patch.labelNames, ['coding']);
    expect(patch.schedule!.start!.toLocal(), DateTime(2026, 5, 5, 17, 30));
    expect(patch.schedule!.end!.toLocal(), DateTime(2026, 5, 5, 17, 45));
    expect(harness.taskRepository.movedProjectIds, ['project-1']);
  });

  testWidgets('task title rename keeps its existing schedule', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'task-1',
          'Scheduled task',
          schedule: TaskSchedule.timed(
            start: DateTime(2026, 5, 5, 10),
            end: DateTime(2026, 5, 5, 11),
          ),
        ),
      ],
    );

    router.go('/task/task-1');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('task-title-display')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-editor')),
      'Renamed task',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);

    final patch = harness.taskRepository.updatePatches.single;
    expect(patch.content, 'Renamed task');
    expect(patch.schedule, isNull);
    expect(patch.dueDate, isNull);
  });

  testWidgets('wide project keeps inline quick add', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      size: const Size(1200, 900),
      onRouter: (value) => router = value,
    );

    router.go('/project/project-1');
    await _pumpFrames(tester);

    expect(find.byType(QuickAddBar), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Task in project');
    await tester.tap(find.byTooltip('Add'));
    await _pumpFrames(tester);

    expect(harness.taskRepository.createdInputs.single.projectId, 'project-1');
  });

  testWidgets(
    'compact project quick add starts with the active project selected',
    (tester) async {
      late GoRouter router;
      final harness = await _pumpApp(
        tester,
        onRouter: (value) => router = value,
      );

      router.go('/project/project-1');
      await _pumpFrames(tester);
      expect(find.byType(QuickAddBar), findsNothing);

      final add = find.byKey(const Key('compact-add-task'));
      await tester.tap(add);
      await _pumpFrames(tester);
      final input = find.byKey(const Key('sidebar-quick-add-input'));
      final l10n = AppLocalizations.of(tester.element(input));
      expect(tester.widget<TextField>(input).controller!.text, isEmpty);
      final project = find.byTooltip('${l10n.kanbanProjectField}: Work');
      expect(project, findsOneWidget);

      await tester.tap(project);
      await _pumpFrames(tester);
      await tester.tap(find.text(l10n.navInbox).hitTestable());
      await _pumpFrames(tester);
      expect(
        find.byTooltip('${l10n.kanbanProjectField}: ${l10n.navInbox}'),
        findsOneWidget,
      );

      await tester.enterText(input, 'Task in project');
      await tester.tap(find.byKey(const Key('sidebar-quick-add-submit')));
      await _pumpFrames(tester);
      final task = harness.taskRepository.createdInputs.single;
      expect(task.content, 'Task in project');
      expect(task.projectId, 'project-1');

      router.go('/project/missing');
      await _pumpFrames(tester);
      expect(add, findsNothing);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('task detail comment edits and clears inline', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/task/task-1');
    await _pumpFrames(tester);

    await tester.enterText(
      find.byKey(const Key('task-comment-editor')),
      'Call before noon',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await _pumpFrames(tester);

    expect(harness.taskRepository.updatePatches.single.updateDescription, true);
    expect(
      harness.taskRepository.updatePatches.single.description,
      'Call before noon',
    );

    router.go('/task/inbox-1');
    await _pumpFrames(tester);
    await tester.enterText(find.byKey(const Key('task-comment-editor')), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await _pumpFrames(tester);

    final clearPatch = harness.taskRepository.updatePatches.last;
    expect(clearPatch.updateDescription, true);
    expect(clearPatch.description, isNull);
  });

  testWidgets('task detail priority chip updates priority', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/task/task-1');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('task-detail-priority-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShadContextMenuItem, 'Priority 1'));
    await tester.pumpAndSettle();

    expect(harness.taskRepository.updatePatches.single.priority, 1);
  });

  testWidgets('task detail schedule chip updates and clears date', (
    tester,
  ) async {
    late GoRouter router;
    final now = DateTime(2026, 1, 2, 11);
    final today = DateTime(now.year, now.month, now.day);
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'timed-task',
          'Timed task',
          schedule: _scheduleAt(today, 18, 30, const Duration(minutes: 45)),
        ),
      ],
    );

    router.go('/task/timed-task');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('task-detail-schedule-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomorrow').last);
    await tester.pumpAndSettle();

    final tomorrowSchedule =
        harness.taskRepository.updatePatches.single.schedule!;
    final tomorrow = today.add(const Duration(days: 1));
    expect(tomorrowSchedule.isTimed, isTrue);
    expect(tomorrowSchedule.start!.toLocal(), _dateAt(tomorrow, 18, 30));
    expect(tomorrowSchedule.end!.toLocal(), _dateAt(tomorrow, 19, 15));

    await tester.tap(find.byKey(const Key('task-detail-schedule-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All-day').last);
    await tester.pumpAndSettle();
    expect(
      harness.taskRepository.updatePatches.last.schedule!.isAllDay,
      isTrue,
    );

    await tester.tap(find.byKey(const Key('task-detail-schedule-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear date').last);
    await tester.pumpAndSettle();

    expect(harness.taskRepository.updatePatches.last.clearSchedule, isTrue);
  });

  testWidgets('task row secondary click completes through multi-select', (
    tester,
  ) async {
    final harness = await _pumpApp(tester);

    await _openTaskContextMenu(tester, 'Today task');

    expect(find.text('Select'), findsOneWidget);
    expect(find.text('Focus history'), findsNothing);

    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete selected'));
    await tester.pumpAndSettle();

    expect(harness.taskRepository.completedTaskIds, ['task-1']);
    expect(find.text('Task completed'), findsOneWidget);
    _expectTaskCompletionSnackBar(tester);
    expect(find.text('Focus history'), findsNothing);

    await tester.tap(find.text('Undo'));
    await _pumpFrames(tester);
    expect(harness.taskRepository.uncompletedTaskIds, ['task-1']);
  });

  testWidgets('task menu enters multi-selection and toggles visible rows', (
    tester,
  ) async {
    final today = _todaySchedule();
    await _pumpApp(
      tester,
      tasks: [
        _task('select-1', 'First selectable task', schedule: today),
        _task('select-2', 'Second selectable task', schedule: today),
      ],
    );

    await _openTaskContextMenu(tester, 'First selectable task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task-selection-header')), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.text('Due'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    await tester.tap(find.text('Second selectable task'));
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Deselect all'));
    await tester.pump();
    expect(find.text('0 selected'), findsOneWidget);
  });

  testWidgets('bulk due preset keeps a typed time range and closes selection', (
    tester,
  ) async {
    final today = _todaySchedule();
    final harness = await _pumpApp(
      tester,
      tasks: [
        _task('due-1', 'First due task', schedule: today),
        _task('due-2', 'Second due task', schedule: today),
      ],
    );

    await _openTaskContextMenu(tester, 'First due task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second due task'));
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-due-input')),
      '20:00-21:00',
    );
    await tester.tap(find.text('Tomorrow').last);
    await _pumpFrames(tester);

    expect(harness.taskRepository.updatePatches, hasLength(2));
    for (final patch in harness.taskRepository.updatePatches) {
      final schedule = patch.schedule!;
      expect(schedule.start!.toLocal(), DateTime(2026, 1, 3, 20));
      expect(schedule.end!.toLocal(), DateTime(2026, 1, 3, 21));
    }
    expect(find.byKey(const Key('task-selection-header')), findsNothing);
    expect(find.byKey(const Key('task-selection-bottom-bar')), findsNothing);
  });

  testWidgets('Schedule date preset keeps each selected task time range', (
    tester,
  ) async {
    final today = DateTime(2026, 1, 2);
    final harness = await _pumpApp(
      tester,
      tasks: [
        _task(
          'due-1',
          'First timed task',
          schedule: _scheduleAt(today, 18, 30, const Duration(minutes: 45)),
        ),
        _task(
          'due-2',
          'Second timed task',
          schedule: _scheduleAt(today, 20, 15, const Duration(hours: 1)),
        ),
      ],
    );

    await _openTaskContextMenu(tester, 'First timed task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second timed task'));
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomorrow').last);
    await _pumpFrames(tester);

    expect(harness.taskRepository.updatePatches, hasLength(2));
    final first = harness.taskRepository.updatePatches[0].schedule!;
    final second = harness.taskRepository.updatePatches[1].schedule!;
    expect(first.start!.toLocal(), DateTime(2026, 1, 3, 18, 30));
    expect(first.end!.toLocal(), DateTime(2026, 1, 3, 19, 15));
    expect(second.start!.toLocal(), DateTime(2026, 1, 3, 20, 15));
    expect(second.end!.toLocal(), DateTime(2026, 1, 3, 21, 15));
  });

  testWidgets('due panel validates text, uses calendar, and clears due', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [_task('task-1', 'Project task', projectId: 'project-1')],
    );
    router.go('/project/project-1');
    await _pumpFrames(tester);
    await _openTaskContextMenu(tester, 'Project task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-due-input')),
      '2026-08-25 18:00',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);
    expect(
      harness.taskRepository.updatePatches.single.schedule!.start!.toLocal(),
      DateTime(2026, 8, 25, 18),
    );

    await _openTaskContextMenu(tester, 'Project task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-due-input')),
      '2026-02-31 99:99',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('Enter a valid date or time'), findsOneWidget);
    expect(harness.taskRepository.updatePatches, hasLength(1));

    await tester.enterText(find.byKey(const Key('task-due-input')), '');
    final day = find.descendant(
      of: find.byType(AppCalendarGrid),
      matching: find.text('15'),
    );
    await tester.ensureVisible(day);
    await tester.tap(day);
    await tester.tap(find.byKey(const Key('task-due-done')));
    await _pumpFrames(tester);
    expect(harness.taskRepository.updatePatches, hasLength(2));
    expect(
      harness.taskRepository.updatePatches.last.schedule!.displayDate,
      DateTime(2026, 1, 15),
    );

    await _openTaskContextMenu(tester, 'Project task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear due'));
    await _pumpFrames(tester);
    expect(harness.taskRepository.updatePatches.last.clearSchedule, isTrue);
  });

  testWidgets('bulk project labels priority and duplicate close selection', (
    tester,
  ) async {
    final today = _todaySchedule();
    final harness = await _pumpApp(
      tester,
      tasks: [
        _task('action-1', 'First action task', schedule: today),
        _task('action-2', 'Second action task', schedule: today),
      ],
    );
    Future<void> selectBoth() async {
      await _openTaskContextMenu(tester, 'First action task');
      await tester.tap(find.text('Select').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Second action task'));
      await tester.pump();
    }

    await selectBoth();
    await tester.tap(find.text('Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(harness.taskRepository.movedProjectIds, ['project-1', 'project-1']);
    expect(find.byKey(const Key('task-selection-header')), findsNothing);

    await selectBoth();
    await tester.tap(find.text('Labels'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('coding'));
    await tester.pump();
    expect(
      tester
          .widget<ShadButton>(find.widgetWithText(ShadButton, 'Add to tasks'))
          .enabled,
      isTrue,
    );
    await tester.tap(find.text('Add to tasks'));
    await tester.pumpAndSettle();
    await _pumpFrames(tester);
    expect(
      harness.taskRepository.updatePatches.where(
        (patch) => patch.labelNames != null,
      ),
      hasLength(2),
    );
    expect(
      harness.taskRepository.updatePatches
          .where((patch) => patch.labelNames != null)
          .map((patch) => patch.labelNames),
      everyElement(['coding']),
    );
    expect(find.byKey(const Key('task-selection-header')), findsNothing);

    await selectBoth();
    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority 1'));
    await tester.pumpAndSettle();
    expect(
      harness.taskRepository.updatePatches
          .where((patch) => patch.priority != null)
          .map((patch) => patch.priority),
      [1, 1],
    );
    expect(find.byKey(const Key('task-selection-header')), findsNothing);

    await selectBoth();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(find.text('Selected only'), findsOneWidget);
    expect(find.text('With subtasks'), findsOneWidget);
    await tester.tap(find.text('With subtasks'));
    await tester.pumpAndSettle();
    expect(harness.taskRepository.duplicatedTaskIds.single, {
      'action-1',
      'action-2',
    });
    expect(harness.taskRepository.duplicateIncludeSubtasks.single, isTrue);
    expect(find.byKey(const Key('task-selection-header')), findsNothing);
    expect(find.byKey(const Key('task-selection-bottom-bar')), findsNothing);
  });

  testWidgets('completed multi-select reopens tasks and offers one Undo', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'reopen-1',
          'Reopen selected task',
          status: 'completed',
          completedAt: DateTime.now().toUtc(),
        ),
      ],
    );
    router.go('/browse/completed');
    await _pumpFrames(tester);
    await _openTaskContextMenu(tester, 'Reopen selected task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reopen selected'));
    await tester.pumpAndSettle();

    expect(harness.taskRepository.uncompletedTaskIds, ['reopen-1']);
    expect(find.byKey(const Key('task-selection-header')), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('bulk partial errors leave only failed tasks selected', (
    tester,
  ) async {
    final today = _todaySchedule();
    await _pumpApp(
      tester,
      updateErrorTaskIds: {'failure-2'},
      tasks: [
        _task('success-1', 'Successful task', schedule: today),
        _task('failure-2', 'Failed task', schedule: today),
      ],
    );
    await _openTaskContextMenu(tester, 'Successful task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Failed task'));
    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority 1'));
    await tester.pumpAndSettle();

    expect(find.text('1 selected'), findsOneWidget);
    expect(find.text('1 task could not be updated'), findsOneWidget);
    expect(_taskCheckboxValue(tester, 'Successful task'), isFalse);
    expect(_taskCheckboxValue(tester, 'Failed task'), isTrue);
  });

  testWidgets('touch long press opens task actions without a drag handle', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await _pumpApp(tester);

      expect(
        find.byKey(const ValueKey('task-drag-handle-task-1')),
        findsNothing,
      );
      await tester.longPress(find.text('Today task'));
      await tester.pumpAndSettle();

      expect(find.text('Select'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Escape and route changes close task selection', (tester) async {
    late GoRouter router;
    await _pumpApp(tester, onRouter: (value) => router = value);

    await _openTaskContextMenu(tester, 'Today task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byKey(const Key('task-selection-header')), findsNothing);

    await _openTaskContextMenu(tester, 'Today task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(_routerUri(router), '/today');
    expect(find.byKey(const Key('task-selection-header')), findsNothing);

    await _openTaskContextMenu(tester, 'Today task');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    router.go('/inbox');
    await _pumpFrames(tester);
    expect(find.byKey(const Key('task-selection-header')), findsNothing);
  });

  testWidgets('selection is available on every scoped task screen', (
    tester,
  ) async {
    late GoRouter router;
    final today = _todaySchedule();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task('today-scope', 'Today scoped', schedule: today),
        _task('inbox-scope', 'Inbox scoped'),
        _task('project-scope', 'Project scoped', projectId: 'project-1'),
        _task(
          'done-scope',
          'Completed scoped',
          status: 'completed',
          schedule: today,
          completedAt: DateTime.now().toUtc(),
        ),
        _task(
          'upcoming-scope',
          'Upcoming scoped',
          schedule: TaskSchedule.allDay(
            today.displayDate.add(const Duration(days: 1)),
          ),
        ),
      ],
    );

    for (final target in [
      ('/today', 'Today scoped'),
      ('/inbox', 'Inbox scoped'),
      ('/project/project-1', 'Project scoped'),
      ('/browse/completed', 'Completed scoped'),
      ('/upcoming', 'Upcoming scoped'),
      ('/priority-matrix', 'Today scoped'),
    ]) {
      router.go(target.$1);
      await _pumpFrames(tester);
      await tester.pumpAndSettle();
      expect(find.text(target.$2), findsOneWidget, reason: target.$1);
      await _openTaskContextMenu(tester, target.$2);
      expect(find.text('Select'), findsOneWidget, reason: target.$1);
      await tester.ensureVisible(find.text('Select').last);
      await tester.tap(find.text('Select').last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('task-selection-header')),
        findsOneWidget,
        reason: target.$1,
      );
      router.go('/settings');
      await _pumpFrames(tester);
    }

    router.go('/search');
    await _pumpFrames(tester);
    await tester.enterText(find.byType(EditableText).first, 'Today');
    await _pumpFrames(tester);
    await _openTaskContextMenu(tester, 'Today scoped');
    await tester.tap(find.text('Select').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-selection-header')), findsOneWidget);
  });

  test('selection closes only when selected visible rows disappear', () async {
    final container = ProviderContainer(
      overrides: [
        taskBlockingConflictsProvider.overrideWith(
          (ref) => Stream.value(<String>{}),
        ),
        taskBlockingPolicyProvider.overrideWith(
          (ref) =>
              Stream.value(TaskBlockingPolicy(tasks: const [], actorId: 'me')),
        ),
        taskRepositoryProvider.overrideWithValue(_FakeTaskRepository(const [])),
        projectsProvider.overrideWith(
          (ref) => Stream.value(const <ProjectItem>[]),
        ),
        labelsProvider.overrideWith((ref) => Stream.value(const <LabelItem>[])),
        clockProvider.overrideWithValue(FixedClock(_testToday())),
      ],
    );
    addTearDown(container.dispose);
    final selection = container.read(
      taskSelectionViewModelProvider(Object()).notifier,
    );
    final task = _task('selection-controller', 'Selection controller');

    selection.updateVisible([task]);
    selection.begin(task.id);
    selection.toggle(task.id);
    expect(selection.active, isTrue);
    expect(selection.selectedCount, 0);

    selection.toggle(task.id);
    selection.updateVisible(const <TaskItem>[]);
    expect(selection.active, isFalse);
  });

  test('due presets use current Saturday and strictly future Monday', () {
    expect(taskWeekendPresetDate(DateTime(2026, 1, 2)), DateTime(2026, 1, 3));
    expect(taskWeekendPresetDate(DateTime(2026, 1, 3)), DateTime(2026, 1, 3));
    expect(taskNextWeekPresetDate(DateTime(2026, 1, 5)), DateTime(2026, 1, 12));
  });

  testWidgets('task quick actions update priority', (tester) async {
    final harness = await _pumpApp(tester);

    await _openTaskContextMenu(tester, 'Today task');
    await tester.tap(find.text('Priority').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority 1').last);
    await tester.pumpAndSettle();

    expect(harness.taskRepository.updatePatches.single.priority, 1);
  });

  testWidgets('recurring task quick delete can delete only this task', (
    tester,
  ) async {
    final today = _testToday();
    final harness = await _pumpApp(
      tester,
      tasks: [
        _task(
          'repeat-1',
          'Repeating task',
          schedule: TaskSchedule.allDay(
            today,
            recurrenceSeriesId: 'repeat-series',
          ),
        ),
      ],
    );

    await _openTaskContextMenu(tester, 'Repeating task');
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.text('Delete selected tasks?'), findsOneWidget);
    await tester.tap(find.text('Delete this task'));
    await _pumpFrames(tester);

    expect(harness.taskRepository.recurringDeleteTaskIds, ['repeat-1']);
    expect(harness.taskRepository.recurringDeleteIncludeFollowing, [false]);
  });

  testWidgets('task detail adds a subtask under the current task', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [_task('parent-1', 'Parent task')],
    );

    router.go('/task/parent-1');
    await _pumpFrames(tester);

    final addSubtask = find.widgetWithText(TextButton, 'Add sub-task');
    await tester.ensureVisible(addSubtask);
    await tester.tap(addSubtask);
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(const Key('add-subtask-field')),
      'Draft outline tomorrow p1 @writing 2p',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _pumpFrames(tester);

    final input = harness.taskRepository.createdInputs.single;
    expect(input.content, 'Draft outline');
    expect(input.projectId, inboxProjectId);
    expect(input.parentId, 'parent-1');
    expect(input.priority, 1);
    expect(input.labelNames, ['writing']);
    expect(input.estimatedFocusIntervals, 2);
  });

  testWidgets('subtask quick Tomorrow keeps its existing time range', (
    tester,
  ) async {
    late GoRouter router;
    final now = DateTime(2026, 1, 2, 11);
    final today = DateTime(now.year, now.month, now.day);
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task('parent-1', 'Parent task'),
        _task(
          'child-1',
          'Timed child',
          parentId: 'parent-1',
          schedule: _scheduleAt(today, 18, 30, const Duration(minutes: 45)),
        ),
      ],
    );

    router.go('/task/parent-1');
    await _pumpFrames(tester);
    await _openTaskContextMenu(tester, 'Timed child');
    await tester.ensureVisible(find.text('Tomorrow').last);
    await tester.tap(find.text('Tomorrow').last);
    await _pumpFrames(tester);

    final schedule = harness.taskRepository.updatePatches.single.schedule!;
    final tomorrow = today.add(const Duration(days: 1));
    expect(schedule.start!.toLocal(), _dateAt(tomorrow, 18, 30));
    expect(schedule.end!.toLocal(), _dateAt(tomorrow, 19, 15));
  });

  testWidgets(
    'task list keeps nested rows compact without visible drag controls',
    (tester) async {
      final today = _todaySchedule();
      await _pumpApp(
        tester,
        tasks: [
          _task('parent-1', 'Parent task', schedule: today, orderKey: '1'),
          _task(
            'child-1',
            'Child task',
            schedule: today,
            parentId: 'parent-1',
            orderKey: '2',
          ),
        ],
      );

      expect(find.text('Parent task'), findsOneWidget);
      expect(find.text('Child task'), findsOneWidget);
      expect(find.byKey(const Key('task-drag-parent-1')), findsNothing);
      expect(find.byKey(const Key('task-collapse-parent-1')), findsNothing);
      expect(tester.getTopLeft(find.text('Parent task')).dx, lessThan(64));
      expect(
        tester.getTopLeft(find.text('Child task')).dx,
        greaterThan(tester.getTopLeft(find.text('Parent task')).dx),
      );
      expect(
        tester.getTopLeft(find.text('Child task')).dx -
            tester.getTopLeft(find.text('Parent task')).dx,
        lessThan(30),
      );
    },
  );

  testWidgets('macOS mouse drag on task text makes it a subtask', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      final today = _todaySchedule();
      final harness = await _pumpApp(
        tester,
        tasks: [
          _task('target-1', 'Target task', schedule: today, orderKey: '1'),
          _task('dragged-1', 'Dragged task', schedule: today, orderKey: '2'),
        ],
      );

      await _dragTaskOnto(
        tester,
        'Dragged task',
        'Target task',
        holdDuration: Duration.zero,
        kind: PointerDeviceKind.mouse,
      );

      expect(harness.taskRepository.movedParentIds.last, 'target-1');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('dragging a task onto itself is ignored', (tester) async {
    final today = _todaySchedule();
    final harness = await _pumpApp(
      tester,
      tasks: [_task('task-1', 'Self task', schedule: today)],
    );

    await _dragTaskOnto(tester, 'Self task', 'Self task');

    expect(harness.taskRepository.movedParentIds, isEmpty);
  });

  testWidgets('priority matrix groups tasks by priority and sorts by date', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task('p1-late', 'P1 20:00', priority: 1, schedule: _timedSchedule(20)),
        _task(
          'p1-early',
          'P1 19:00',
          priority: 1,
          schedule: _timedSchedule(19),
        ),
        _task('p1-none', 'P1 no date', priority: 1),
        _task('p2-one', 'P2 task', priority: 2),
        _task('p3-one', 'P3 task', priority: 3),
        _task('p4-one', 'P4 task', priority: 4),
        _task('done-p1', 'Done P1 task', priority: 1, status: 'completed'),
      ],
    );

    router.go('/priority-matrix');
    await _pumpFrames(tester);

    expect(find.text('Priority Matrix'), findsOneWidget);
    expect(find.text('Do now'), findsNWidgets(2));
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Delegate'), findsOneWidget);
    expect(find.text('Drop'), findsOneWidget);
    expect(find.text('Done P1 task'), findsNothing);

    expect(
      tester.getTopLeft(find.text('P1 19:00')).dy,
      lessThan(tester.getTopLeft(find.text('P1 20:00')).dy),
    );
    expect(
      tester.getTopLeft(find.text('P1 20:00')).dy,
      lessThan(tester.getTopLeft(find.text('P1 no date')).dy),
    );
  });

  testWidgets('priority matrix shows semantic axes on wide layouts', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
    );

    router.go('/priority-matrix');
    await _pumpFrames(tester);

    expect(
      find.byKey(const Key('priority-matrix-axis-urgent')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('priority-matrix-axis-not-urgent')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('priority-matrix-axis-important')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('priority-matrix-axis-not-important')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('priority-matrix-meaning-p1')), findsNothing);
  });

  testWidgets(
    'priority matrix switches the narrow task list and adds to the selected priority',
    (tester) async {
      late GoRouter router;
      final harness = await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        tasks: [
          _task('urgent', 'Sign contract', priority: 1),
          _task('planned', 'Plan next week', priority: 2),
        ],
      );

      router.go('/priority-matrix');
      await _pumpFrames(tester);

      expect(
        find.byKey(const Key('priority-matrix-axis-urgent')),
        findsNothing,
      );
      for (final priority in [1, 2, 3, 4]) {
        expect(
          find.byKey(Key('priority-matrix-meaning-p$priority')),
          findsOneWidget,
        );
      }
      expect(find.text('Important / Urgent'), findsOneWidget);
      expect(find.text('Important / Not urgent'), findsOneWidget);
      expect(find.text('Not important / Urgent'), findsOneWidget);
      expect(find.text('Not important / Not urgent'), findsOneWidget);
      expect(find.text('Sign contract'), findsOneWidget);
      expect(find.text('Plan next week'), findsNothing);
      expect(find.byKey(const Key('compact-add-task')), findsNothing);
      await tester.tap(find.byKey(const Key('priority-matrix-quadrant-p2')));
      await _pumpFrames(tester);
      expect(find.text('Sign contract'), findsNothing);
      expect(find.text('Plan next week'), findsOneWidget);
      await tester.tap(find.byKey(const Key('priority-matrix-add')));
      await _pumpFrames(tester);
      await tester.enterText(
        find.byKey(const Key('sidebar-quick-add-input')),
        'Review plan',
      );
      await tester.tap(find.byKey(const Key('sidebar-quick-add-submit')));
      await _pumpFrames(tester);
      expect(harness.taskRepository.createdInputs.single.priority, 2);
    },
  );

  testWidgets('priority matrix mirrors Arabic axes with their quadrants', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      locale: const Locale('ar'),
    );

    router.go('/priority-matrix');
    await _pumpFrames(tester);

    final urgent = find.byKey(const Key('priority-matrix-axis-urgent'));
    final notUrgent = find.byKey(const Key('priority-matrix-axis-not-urgent'));
    final p1 = find.byKey(const Key('priority-matrix-quadrant-p1'));
    final p2 = find.byKey(const Key('priority-matrix-quadrant-p2'));

    expect(find.text('عاجل'), findsOneWidget);
    expect(tester.getCenter(p1).dx, greaterThan(tester.getCenter(p2).dx));
    expect(
      tester.getCenter(urgent).dx > tester.getCenter(notUrgent).dx,
      tester.getCenter(p1).dx > tester.getCenter(p2).dx,
    );
  });

  testWidgets('priority matrix drag updates priority without moving task', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      late GoRouter router;
      final schedule = _timedSchedule(19);
      final harness = await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        tasks: [
          _task(
            'dragged-p1',
            'Matrix drag task',
            priority: 1,
            schedule: schedule,
          ),
        ],
      );

      router.go('/priority-matrix');
      await _pumpFrames(tester);

      await _dragTaskToPriority(tester, 'Matrix drag task', 2);

      expect(harness.taskRepository.updatePatches.single.priority, 2);
      expect(harness.taskRepository.updatePatches.single.schedule, isNull);
      expect(
        harness.taskRepository.updatePatches.single.clearSchedule,
        isFalse,
      );
      expect(harness.taskRepository.movedParentIds, isEmpty);
      expect(harness.taskRepository.movedProjectIds, isEmpty);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'wide matrix reveals one list without moving the other quadrants',
    (tester) async {
      late GoRouter router;
      await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        size: const Size(1440, 900),
        tasks: [
          for (final p in [1, 2, 3, 4])
            for (var index = 1; index <= 8; index++)
              _task('p$p-$index', 'Task $p.$index', priority: p),
        ],
      );
      router.go('/priority-matrix');
      await _pumpFrames(tester);

      final other = find.byKey(const Key('priority-matrix-quadrant-p4'));
      final initial = tester.getRect(other);
      expect(initial.bottom, lessThanOrEqualTo(900));
      for (final p in [1, 2, 3, 4]) {
        expect(find.text('Task $p.3'), findsOneWidget);
        expect(find.text('Task $p.4'), findsNothing);
      }
      await tester.tap(find.byKey(const Key('priority-matrix-show-all-p1')));
      await _pumpFrames(tester);
      expect(find.text('Task 1.4'), findsOneWidget);
      expect(find.text('Task 4.4'), findsNothing);
      expect(tester.getRect(other), initial);
      await tester.tap(find.byKey(const Key('priority-matrix-collapse-p1')));
      await _pumpFrames(tester);
      expect(find.text('Task 1.4'), findsNothing);
      expect(tester.getRect(other), initial);
    },
  );

  testWidgets('priority matrix quick add creates task with quadrant priority', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: const <TaskItem>[],
      size: const Size(1200, 900),
    );

    router.go('/priority-matrix');
    await _pumpFrames(tester);
    final p3 = find.byKey(const Key('priority-matrix-quadrant-p3'));
    expect(
      find.descendant(of: p3, matching: find.byType(QuickAddBar)),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('priority-matrix-add-p3')));
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(const Key('sidebar-quick-add-input')),
      'Matrix created task',
    );
    await tester.tap(find.byKey(const Key('sidebar-quick-add-submit')));
    await _pumpFrames(tester);

    final input = harness.taskRepository.createdInputs.single;
    expect(input.content, 'Matrix created task');
    expect(input.priority, 3);
    expect(input.projectId, isNull);
    expect(input.dueDate, isNull);
  });

  testWidgets('timeline groups selected day tasks and hides completed tasks', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [
        _task(
          'all-day',
          'Timeline all-day',
          schedule: TaskSchedule.allDay(day),
        ),
        _task('visible', 'Timeline visible', schedule: _scheduleAt(day, 10)),
        _task('before', 'Timeline before', schedule: _scheduleAt(day, 7)),
        _task('after', 'Timeline after', schedule: _scheduleAt(day, 20)),
        _task(
          'done',
          'Timeline done',
          status: 'completed',
          schedule: _scheduleAt(day, 11),
        ),
        _task(
          'other-day',
          'Timeline other day',
          schedule: TaskSchedule.allDay(day.add(const Duration(days: 1))),
        ),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    expect(find.text('Timeline'), findsAtLeastNWidgets(1));
    expect(find.text('Timeline all-day'), findsOneWidget);
    expect(find.text('Timeline visible'), findsOneWidget);
    expect(find.text('Before visible hours'), findsOneWidget);
    expect(find.text('Timeline before'), findsOneWidget);
    expect(find.text('After visible hours'), findsOneWidget);
    expect(find.text('Timeline after'), findsOneWidget);
    expect(find.text('Timeline done'), findsNothing);
    expect(find.text('Timeline other day'), findsNothing);
  });

  testWidgets('timeline all-day completion offers undo', (tester) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'all-day-undo',
          'All-day action',
          schedule: TaskSchedule.allDay(day),
        ),
      ],
    );
    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await tester.tap(
      find.byKey(const Key('task-completion-control-all-day-undo')),
    );
    await _pumpFrames(tester);
    expect(harness.taskRepository.completedTaskIds, ['all-day-undo']);
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _pumpFrames(tester);
    expect(harness.taskRepository.uncompletedTaskIds, ['all-day-undo']);
  });

  testWidgets('timeline desktop quick add uses the selected day', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday().add(const Duration(days: 2));
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const [],
    );
    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('timeline-add-task')));
    await _pumpFrames(tester);
    expect(
      tester
          .widget<QuickAddComposer>(find.byType(QuickAddComposer))
          .defaultDate,
      day,
    );
  });

  testWidgets('routine time choices update only the edited boundary', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const [],
    );
    router.go('/calendar');
    await _pumpFrames(tester);
    await tester.tap(find.text('Configure periods'));
    await _pumpFrames(tester);
    final start = find.byKey(const ValueKey('routine-start-0'));
    final end = find.byKey(const ValueKey('routine-end-0'));
    for (final (field, minutes) in [(start, 375), (end, 705)]) {
      await tester.tap(field);
      await _pumpFrames(tester);
      final option = find.byWidgetPredicate(
        (widget) => widget is ShadOption<int> && widget.value == minutes,
      );
      await tester.ensureVisible(option);
      await _pumpFrames(tester);
      await tester.tap(option);
      await _pumpFrames(tester);
      expect(find.byType(ShadOption<int>), findsNothing);
    }
    expect(
      find.descendant(of: start, matching: find.textContaining('6:15')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: end, matching: find.textContaining('11:45')),
      findsOneWidget,
    );
  });

  testWidgets('search drops rows that stop matching the status filter', (
    tester,
  ) async {
    late GoRouter router;
    final open = _task('match', 'Search match');
    final done = _task(open.id, open.content, status: 'completed');
    final updates = StreamController<List<TaskItem>>.broadcast();
    addTearDown(updates.close);
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [done],
      taskStream: updates.stream,
    );
    router.go('/search?q=match');
    await _pumpFrames(tester);
    updates.add([done]);
    await _pumpFrames(tester);

    Future<void> selectStatus(String label) async {
      await tester.tap(find.byKey(const Key('search-status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    final toggle = find.byKey(const Key('task-completion-control-match'));
    await selectStatus('Completed');
    await tester.tap(toggle);
    // Let the row register its motion event before the query stream updates.
    await _pumpFrames(tester);
    expect(harness.taskRepository.uncompletedTaskIds, [open.id]);
    updates.add([open]);
    await _pumpFrames(tester);
    expect(toggle, findsNothing);
    expect(find.text('No matching tasks'), findsOneWidget);

    await selectStatus('Open');
    await tester.tap(toggle);
    await _pumpFrames(tester);
    expect(harness.taskRepository.completedTaskIds, [done.id]);
    updates.add([done]);
    await _pumpFrames(tester);
    expect(toggle, findsNothing);
    expect(find.text('No matching tasks'), findsOneWidget);

    await selectStatus('All statuses');
    expect(toggle, findsOneWidget);
  });

  testWidgets('timeline live task replaces an older retained snapshot', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final oldTask = _task(
      'timeline-live-task',
      'Timeline live task',
      schedule: _scheduleAt(day, 9),
    );
    final freshTask = _task(
      oldTask.id,
      oldTask.content,
      schedule: _scheduleAt(day, 11),
    );
    final updates = StreamController<List<TaskItem>>.broadcast();
    addTearDown(updates.close);
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const [],
      taskStream: updates.stream,
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    updates.add([oldTask]);
    await _pumpFrames(tester);
    final block = find.byKey(Key('timeline-task-${oldTask.id}'));
    final motion = TaskMotionScope.maybeOf(tester.element(block))!;
    motion.reopened([oldTask]);
    await tester.pump();
    final oldLeft = tester.getTopLeft(block).dx;

    updates.add([freshTask]);
    await _pumpFrames(tester);

    expect(find.text('11:00 – 12:00'), findsOneWidget);
    expect(find.text('09:00 – 10:00'), findsNothing);
    expect(tester.getTopLeft(block).dx, greaterThan(oldLeft));
  });

  testWidgets('task list live task replaces an older retained snapshot', (
    tester,
  ) async {
    late GoRouter router;
    final day = _testToday();
    final oldTask = _task(
      'list-live-task',
      'Old list snapshot',
      schedule: _scheduleAt(day, 9),
    );
    final freshTask = _task(
      oldTask.id,
      'Fresh list task',
      schedule: _scheduleAt(day, 11),
    );
    final updates = StreamController<List<TaskItem>>.broadcast();
    addTearDown(updates.close);
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: const [],
      taskStream: updates.stream,
    );

    router.go('/today');
    await _pumpFrames(tester);
    updates.add([oldTask]);
    await _pumpFrames(tester);
    final row = find.byKey(ValueKey('task-list-item-row-${oldTask.id}'));
    final motion = TaskMotionScope.maybeOf(tester.element(row))!;
    motion.reopened([oldTask]);
    await tester.pump();

    updates.add([freshTask]);
    await _pumpFrames(tester);

    expect(find.text('Fresh list task'), findsOneWidget);
    expect(find.text('Old list snapshot'), findsNothing);
    expect(find.text('11:00 AM-12:00 PM'), findsOneWidget);
    expect(find.text('09:00 AM-10:00 AM'), findsNothing);
  });

  testWidgets('timeline task blocks follow the soft-fill visual contract', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      projects: [
        _project(inboxProjectId, 'Inbox', orderKey: '0'),
        _project(
          'violet',
          'Violet',
          orderKey: '1',
          color: '#8B5CF6',
          isFavorite: true,
        ),
        _project(
          'green',
          'Green',
          orderKey: '2',
          color: '#36A269',
          isFavorite: true,
        ),
      ],
      tasks: [
        _task(
          'violet-task',
          'Violet task',
          projectId: 'violet',
          priority: 1,
          schedule: _scheduleAt(day, 10),
        ),
        _task(
          'green-task',
          'Green task',
          projectId: 'green',
          priority: 1,
          schedule: _scheduleAt(day, 12),
        ),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    BoxDecoration decorationFor(String taskId) {
      final block = find.byKey(Key('timeline-task-$taskId'));
      final surface = find
          .descendant(
            of: block,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container && widget.decoration is BoxDecoration,
            ),
          )
          .first;
      return tester.widget<Container>(surface).decoration! as BoxDecoration;
    }

    final violet = decorationFor('violet-task');
    final green = decorationFor('green-task');
    final colors = tester
        .element(find.byKey(const Key('timeline-task-violet-task')))
        .appColors;

    expect(violet.color, colors.accentTint);
    expect(green.color, colors.accentTint);

    final violetBlock = find.byKey(const Key('timeline-task-violet-task'));
    final projectRail = find
        .descendant(
          of: violetBlock,
          matching: find.byWidgetPredicate((widget) {
            if (widget is! DecoratedBox ||
                widget.decoration is! BoxDecoration) {
              return false;
            }
            return (widget.decoration as BoxDecoration).borderRadius ==
                const BorderRadiusDirectional.horizontal(
                  start: Radius.circular(8),
                );
          }),
        )
        .first;
    final completion = find.byKey(
      const Key('task-completion-paint-violet-task'),
    );
    expect(
      tester.getTopLeft(projectRail).dx,
      lessThanOrEqualTo(tester.getTopLeft(violetBlock).dx + 3),
    );
    expect(
      tester.getTopRight(projectRail).dx,
      lessThanOrEqualTo(tester.getTopLeft(completion).dx),
    );

    final resizeHandle = find.byKey(const Key('timeline-resize-violet-task'));
    expect(resizeHandle, findsOneWidget);
    expect(
      find.descendant(of: resizeHandle, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
  });

  testWidgets(
    'timeline orders favorite and busy project zones with hierarchy',
    (tester) async {
      _setTimelineVisibleHourPrefs();
      late GoRouter router;
      final day = _testToday();
      await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        size: const Size(1200, 900),
        projects: [
          _project(inboxProjectId, 'Inbox', orderKey: '0'),
          _project('favorite', 'Favorite', orderKey: '2', isFavorite: true),
          _project('parent', 'Parent', orderKey: '3'),
          _project('child', 'Child', orderKey: '4', parentId: 'parent'),
          _project(
            'favorite-child',
            'Favorite child',
            orderKey: '5',
            parentId: 'parent',
            isFavorite: true,
          ),
          _project('hidden', 'Hidden', orderKey: '5'),
        ],
        tasks: [
          _task(
            'child-task',
            'Child project task',
            projectId: 'child',
            schedule: _scheduleAt(day, 10),
          ),
        ],
      );

      router.go('/timeline?date=${_routeDate(day)}');
      await _pumpFrames(tester);

      final inbox = find.byKey(const Key('timeline-project-row-inbox'));
      final favorite = find.byKey(const Key('timeline-project-row-favorite'));
      final parent = find.byKey(const Key('timeline-project-row-parent'));
      final child = find.byKey(const Key('timeline-project-row-child'));
      final favoriteChild = find.byKey(
        const Key('timeline-project-row-favorite-child'),
      );
      expect(inbox, findsOneWidget);
      expect(favorite, findsOneWidget);
      expect(parent, findsOneWidget);
      expect(child, findsOneWidget);
      expect(favoriteChild, findsOneWidget);
      expect(
        find.byKey(const Key('timeline-project-row-hidden')),
        findsNothing,
      );
      expect(
        tester.getTopLeft(inbox).dy,
        lessThan(tester.getTopLeft(favorite).dy),
      );
      expect(
        tester.getTopLeft(favorite).dy,
        lessThan(tester.getTopLeft(parent).dy),
      );
      expect(
        tester.getTopLeft(parent).dy,
        lessThan(tester.getTopLeft(favoriteChild).dy),
      );
      expect(
        tester.getTopLeft(favoriteChild).dy,
        lessThan(tester.getTopLeft(child).dy),
      );

      final labelStart = tester
          .getTopLeft(find.descendant(of: inbox, matching: find.text('Inbox')))
          .dx;
      double dotCenter(String id) => tester
          .getCenter(
            find.descendant(
              of: find.byKey(Key('timeline-project-color-$id')),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).shape ==
                        BoxShape.circle,
              ),
            ),
          )
          .dx;
      for (final (id, label, row) in [
        ('favorite', 'Favorite', favorite),
        ('parent', 'Parent', parent),
        ('child', 'Child', child),
        ('favorite-child', 'Favorite child', favoriteChild),
      ]) {
        expect(
          tester
              .getTopLeft(find.descendant(of: row, matching: find.text(label)))
              .dx,
          labelStart,
        );
        expect(dotCenter(id), dotCenter(inboxProjectId));
      }

      await tester.tap(
        find.byKey(const Key('timeline-project-collapse-parent')),
      );
      await _pumpFrames(tester);
      expect(find.byKey(const Key('timeline-project-row-child')), findsNothing);
      expect(
        find.byKey(const Key('timeline-project-row-favorite-child')),
        findsNothing,
      );
    },
  );

  testWidgets('timeline overlaps timed tasks in vertical lanes', (
    tester,
  ) async {
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [
        _task('overlap-a', 'Overlap A', schedule: _scheduleAt(day, 10)),
        _task('overlap-b', 'Overlap B', schedule: _scheduleAt(day, 10, 30)),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await tester.ensureVisible(
      find.byKey(const Key('timeline-task-overlap-a')),
    );
    await tester.pump();

    final a = find.byKey(const Key('timeline-task-overlap-a'));
    final b = find.byKey(const Key('timeline-task-overlap-b'));
    final aRect = tester.getRect(a);
    final bRect = tester.getRect(b);
    expect(aRect.top, isNot(closeTo(bRect.top, 1)));
    expect(aRect.left, lessThan(bRect.right));
    expect(bRect.left, lessThan(aRect.right));
  });

  testWidgets('timeline switches between horizontal and vertical time axes', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final desktopScroll = tester.widget<SingleChildScrollView>(
      find.byKey(const Key('timeline-horizontal-scroll')),
    );
    expect(desktopScroll.scrollDirection, Axis.horizontal);
    expect(find.byKey(const Key('timeline-project-column')), findsOneWidget);

    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(390, 844),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final track = find.byKey(const Key('timeline-vertical-track'));
    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    final laterSlot = find.byKey(const Key('timeline-slot-inbox-660'));
    expect(track, findsOneWidget);
    expect(find.byKey(const Key('timeline-horizontal-scroll')), findsNothing);
    expect(find.byKey(const Key('timeline-project-column')), findsNothing);
    expect(tester.getTopLeft(laterSlot).dy - tester.getTopLeft(slot).dy, 48);
    await _openTimelineSettings(tester);
    expect(find.byKey(const Key('timeline-start-minutes')), findsOneWidget);
    expect(find.byKey(const Key('timeline-zoom-out')), findsOneWidget);
    expect(find.byKey(const Key('timeline-zoom-in')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'timeline mobile keeps Today and options in the heading',
    (tester) async {
      _setTimelineVisibleHourPrefs();
      late GoRouter router;
      final today = _testToday();
      final tomorrow = DateTime(today.year, today.month, today.day + 1);
      await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        tasks: const <TaskItem>[],
        locale: const Locale('ru'),
      );
      router.go('/timeline?date=${_routeDate(tomorrow)}');
      await _pumpFrames(tester);

      final title = find.byKey(const Key('shell-page-title'));
      final todayButton = find.byKey(const Key('timeline-shell-today'));
      final settings = find.byKey(const Key('timeline-settings'));
      final navigator = find.byKey(const Key('timeline-day-navigator'));
      final l10n = AppLocalizations.of(tester.element(title));
      expect(tester.widget<Text>(title).data, l10n.navTimeline);
      expect(tester.getCenter(title).dx, 195);
      expect(tester.getCenter(todayButton).dy, tester.getCenter(title).dy);
      expect(tester.getCenter(settings).dy, tester.getCenter(title).dy);
      expect(
        tester.getBottomLeft(settings).dy,
        lessThan(tester.getTopLeft(navigator).dy),
      );

      await tester.tap(todayButton);
      await _pumpFrames(tester);
      expect(_routerUri(router), '/timeline?date=${_routeDate(today)}');
      await tester.tap(find.byTooltip(l10n.timelineNextDay));
      await _pumpFrames(tester);
      expect(_routerUri(router), '/timeline?date=${_routeDate(tomorrow)}');
      await tester.tap(find.byTooltip(l10n.timelinePreviousDay));
      await _pumpFrames(tester);
      expect(_routerUri(router), '/timeline?date=${_routeDate(today)}');

      await tester.tap(navigator);
      await _pumpFrames(tester);
      expect(find.text(l10n.timelinePickDate), findsOneWidget);
      await tester.tap(find.text(l10n.commonCancel));
      await _pumpFrames(tester);
      await _openTimelineSettings(tester);
      expect(find.byKey(const Key('timeline-start-minutes')), findsOneWidget);
      expect(find.byKey(const Key('timeline-zoom-in')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('timeline mobile moves and resizes within the same project', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      projects: [
        _project(inboxProjectId, 'Inbox', orderKey: '0'),
        _project('study', 'Study', orderKey: '1'),
      ],
      tasks: [
        _task(
          'mobile-timed',
          'Study session',
          projectId: 'study',
          schedule: _scheduleAt(day, 9),
        ),
        _task(
          'mobile-all-day',
          'Read notes',
          projectId: 'study',
          schedule: TaskSchedule.allDay(day),
        ),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await _dragTimelineTaskToSlot(tester, 'Study session', 660);
    final move = harness.taskRepository.updatePatches.single.schedule!;
    expect(move.start!.toLocal(), _dateAt(day, 11));
    expect(move.duration, const Duration(hours: 1));

    final handle = find.byKey(const Key('timeline-resize-mobile-timed'));
    await tester.drag(handle, const Offset(0, 42));
    await _pumpFrames(tester);
    final resize = harness.taskRepository.updatePatches.last.schedule!;
    expect(resize.start!.toLocal(), _dateAt(day, 9));
    expect(resize.end!.toLocal(), _dateAt(day, 10, 30));

    await _dragTimelineTaskToSlot(tester, 'Read notes', 600);
    expect(harness.taskRepository.updatePatches.last.schedule!.isTimed, isTrue);
    await tester.tap(find.byKey(const Key('timeline-all-day-toggle')));
    await _pumpFrames(tester);
    await _dragTimelineTaskToAllDay(tester, 'Study session');
    expect(
      harness.taskRepository.updatePatches.last.schedule!.isAllDay,
      isTrue,
    );
    expect(harness.taskRepository.placedTaskIds, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('timeline mobile pinch keeps the time at the focal point', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs(endMinutes: 24 * 60);
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: const [],
    );
    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    final slot = find.byKey(const Key('timeline-slot-inbox-720'));
    final position = Scrollable.of(
      tester.element(slot),
      axis: Axis.vertical,
    ).position;
    position.jumpTo(140);
    await tester.pump();
    final focal = tester.getCenter(slot);
    final first = TestPointer(41, PointerDeviceKind.touch);
    final second = TestPointer(42, PointerDeviceKind.touch);
    await tester.sendEventToBinding(first.down(focal - const Offset(50, 0)));
    await tester.sendEventToBinding(second.down(focal + const Offset(50, 0)));
    await tester.sendEventToBinding(first.move(focal - const Offset(75, 0)));
    await tester.sendEventToBinding(second.move(focal + const Offset(75, 0)));
    await _pumpFrames(tester);

    expect(tester.getSize(slot).height, 18);
    expect(tester.getCenter(slot).dy, closeTo(focal.dy, 0.1));
    await tester.sendEventToBinding(first.up());
    await tester.sendEventToBinding(second.up());
  });

  testWidgets('timeline mobile sets visible hours in the settings popover', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: const [],
    );
    router.go('/timeline');
    await _pumpFrames(tester);
    await _openTimelineSettings(tester);

    final start = find.byKey(const Key('timeline-start-minutes'));
    await tester.tap(start);
    await _pumpFrames(tester);
    final option = find.widgetWithText(ShadOption<int>, '09:00');
    await tester.ensureVisible(option);
    await tester.tap(option);
    await _pumpFrames(tester);
    expect(start, findsOneWidget);
    expect(find.byKey(const Key('timeline-slot-inbox-480')), findsNothing);
    expect(find.byKey(const Key('timeline-slot-inbox-540')), findsOneWidget);
  });

  testWidgets(
    'timeline mouse wheel scrolls horizontally and releases at edge',
    (tester) async {
      _setTimelineVisibleHourPrefs(endMinutes: 24 * 60);
      late GoRouter router;
      final day = _testToday();
      await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        size: const Size(1200, 500),
        projects: [
          _project(inboxProjectId, 'Inbox', orderKey: '0'),
          for (var index = 1; index <= 6; index++)
            _project(
              'favorite-$index',
              'Favorite $index',
              orderKey: '$index',
              isFavorite: true,
            ),
        ],
        tasks: const <TaskItem>[],
      );

      router.go('/timeline?date=${_routeDate(day)}');
      await _pumpFrames(tester);

      final scrollFinder = find.byKey(const Key('timeline-horizontal-scroll'));
      await tester.ensureVisible(scrollFinder);
      await tester.pump();
      final horizontal = tester
          .widget<SingleChildScrollView>(scrollFinder)
          .controller!;
      final vertical = tester
          .stateList<ScrollableState>(
            find.descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            ),
          )
          .firstWhere(
            (state) =>
                axisDirectionToAxis(state.position.axisDirection) ==
                Axis.vertical,
          )
          .position;
      final visibleGrid = tester
          .getRect(scrollFinder)
          .intersect(Offset.zero & tester.view.physicalSize);
      final mouse = TestPointer(44, PointerDeviceKind.mouse)
        ..hover(visibleGrid.center);

      horizontal.jumpTo(200);
      final verticalBeforeWheel = vertical.pixels;
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
      await tester.pump();

      expect(horizontal.offset, 320);
      expect(vertical.pixels, verticalBeforeWheel);

      horizontal.jumpTo(horizontal.position.maxScrollExtent);
      final verticalBeforeEdge = vertical.pixels;
      expect(verticalBeforeEdge, lessThan(vertical.maxScrollExtent));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
      await tester.pump();

      expect(horizontal.offset, horizontal.position.maxScrollExtent);
      expect(vertical.pixels, greaterThan(verticalBeforeEdge));
    },
  );

  testWidgets('timeline arrows scroll only while the grid has focus', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs(endMinutes: 24 * 60);
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final frameFinder = find.byKey(const Key('timeline-grid-frame'));
    final scrollFinder = find.byKey(const Key('timeline-horizontal-scroll'));
    final frame = tester.widget<Container>(frameFinder);
    expect((frame.decoration as BoxDecoration).color, Colors.white);
    final foregroundDecoration = frame.foregroundDecoration as BoxDecoration;
    expect(foregroundDecoration.color, isNull);
    final controller = tester
        .widget<SingleChildScrollView>(scrollFinder)
        .controller!;
    controller.jumpTo(300);
    await tester.pump();
    final borderBeforeFocus = foregroundDecoration.border!;
    expect(
      borderBeforeFocus.top.color,
      tester
          .element(find.byKey(const Key('timeline-grid-frame')))
          .appColors
          .border,
    );
    expect(borderBeforeFocus.top.width, 1);
    final scrollRect = tester.getRect(scrollFinder);
    await tester.tapAt(Offset(scrollRect.center.dx, scrollRect.top + 12));
    await tester.pump();
    final borderWithFocus =
        (tester.widget<Container>(frameFinder).foregroundDecoration
                as BoxDecoration)
            .border!;

    expect(
      borderWithFocus.top.color,
      tester
          .element(find.byKey(const Key('timeline-grid-frame')))
          .appColors
          .accent
          .withValues(alpha: 0.35),
    );
    expect(borderWithFocus.top.width, 1);
    final keyHandled = await tester.sendKeyDownEvent(
      LogicalKeyboardKey.arrowRight,
    );
    expect(keyHandled, isTrue);
    await tester.pumpAndSettle();
    final afterKeyDown = controller.offset;
    expect(afterKeyDown, greaterThan(300));
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(afterKeyDown));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);

    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    await tester.ensureVisible(slot);
    final slotScrollOffset = controller.offset;
    await tester.tap(slot);
    await tester.pump();
    final inlineAdd = find.byKey(const Key('timeline-inline-add-timed'));
    expect(inlineAdd, findsOneWidget);
    await tester.tap(
      find.descendant(of: inlineAdd, matching: find.byType(TextField)),
    );
    await tester.pump();
    final editable = find.descendant(
      of: inlineAdd,
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(editable).focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(controller.offset, slotScrollOffset);
  });

  testWidgets('timeline arrows follow RTL visual direction', (tester) async {
    _setTimelineVisibleHourPrefs(endMinutes: 24 * 60);
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      locale: const Locale('ar'),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final scrollFinder = find.byKey(const Key('timeline-horizontal-scroll'));
    final controller = tester
        .widget<SingleChildScrollView>(scrollFinder)
        .controller!;
    controller.jumpTo(300);
    await tester.pump();
    final scrollRect = tester.getRect(scrollFinder);
    await tester.tapAt(Offset(scrollRect.center.dx, scrollRect.top + 12));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.offset, lessThan(300));

    final afterRight = controller.offset;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(afterRight));
  });

  testWidgets('timeline zoom resizes slots and preserves the viewed time', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    final initialSlotWidth = tester.getSize(slot).width;
    final scroll = tester.widget<SingleChildScrollView>(
      find.byKey(const Key('timeline-horizontal-scroll')),
    );
    final controller = scroll.controller!;

    await _openTimelineSettings(tester);
    await tester.tap(find.byKey(const Key('timeline-zoom-in')));
    await _pumpFrames(tester);
    expect(tester.getSize(slot).width, closeTo(initialSlotWidth * 1.5, 0.01));
    expect(controller.offset, 0);

    controller.jumpTo(300);
    final oldCenterMinutes =
        (controller.offset + controller.position.viewportDimension / 2) /
        (initialSlotWidth * 1.5 / timelineSnapMinutes);
    await tester.tap(find.byKey(const Key('timeline-zoom-in')));
    await _pumpFrames(tester);
    final newCenterMinutes =
        (controller.offset + controller.position.viewportDimension / 2) /
        (tester.getSize(slot).width / timelineSnapMinutes);

    expect(newCenterMinutes, moreOrLessEquals(oldCenterMinutes, epsilon: 0.1));
    expect(
      tester
          .widget<ShadIconButton>(find.byKey(const Key('timeline-zoom-in')))
          .onPressed,
      isNull,
    );

    for (var index = 0; index < 4; index++) {
      await tester.tap(find.byKey(const Key('timeline-zoom-out')));
      await _pumpFrames(tester);
    }
    expect(tester.getSize(slot).width, closeTo(initialSlotWidth / 2, 0.01));
    expect(
      tester
          .widget<ShadIconButton>(find.byKey(const Key('timeline-zoom-out')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('timeline touchscreen pinch zooms around its focal point', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    final scrollFinder = find.byKey(const Key('timeline-horizontal-scroll'));
    final controller = tester
        .widget<SingleChildScrollView>(scrollFinder)
        .controller!;
    controller.jumpTo(30);
    await tester.pump();
    final scrollRect = tester.getRect(scrollFinder);
    final focalPoint = Offset(scrollRect.left + 300, scrollRect.center.dy);
    const focalX = 300.0;
    final initialSlotWidth = tester.getSize(slot).width;
    final timeAtFocalPoint =
        (controller.offset + focalX) / (initialSlotWidth / timelineSnapMinutes);
    final first = TestPointer(41, PointerDeviceKind.touch);
    final second = TestPointer(42, PointerDeviceKind.touch);

    await tester.sendEventToBinding(
      first.down(focalPoint - const Offset(50, 0)),
    );
    await tester.sendEventToBinding(
      second.down(focalPoint + const Offset(50, 0)),
    );
    await tester.sendEventToBinding(
      first.move(focalPoint - const Offset(75, 0)),
    );
    await tester.sendEventToBinding(
      second.move(focalPoint + const Offset(75, 0)),
    );
    await _pumpFrames(tester);

    expect(tester.getSize(slot).width, closeTo(initialSlotWidth * 1.5, 0.01));
    expect(
      (controller.offset + focalX) /
          (tester.getSize(slot).width / timelineSnapMinutes),
      moreOrLessEquals(timeAtFocalPoint, epsilon: 0.1),
    );

    await tester.sendEventToBinding(
      first.move(focalPoint - const Offset(50, 0)),
    );
    await tester.sendEventToBinding(
      second.move(focalPoint + const Offset(50, 0)),
    );
    await _pumpFrames(tester);

    expect(tester.getSize(slot).width, closeTo(initialSlotWidth, 0.01));
    expect(
      (controller.offset + focalX) / (initialSlotWidth / timelineSnapMinutes),
      moreOrLessEquals(timeAtFocalPoint, epsilon: 0.1),
    );

    await tester.sendEventToBinding(first.up());
    await tester.sendEventToBinding(second.up());
  });

  testWidgets('timeline trackpad pan scrolls and pinch zooms', (tester) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);

    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    final scrollFinder = find.byKey(const Key('timeline-horizontal-scroll'));
    final controller = tester
        .widget<SingleChildScrollView>(scrollFinder)
        .controller!;
    controller.jumpTo(30);
    await tester.pump();
    final scrollRect = tester.getRect(scrollFinder);
    final focalPoint = Offset(scrollRect.left + 300, scrollRect.center.dy);
    const focalX = 300.0;
    final trackpad = TestPointer(43, PointerDeviceKind.trackpad);

    await tester.sendEventToBinding(trackpad.panZoomStart(focalPoint));
    await tester.sendEventToBinding(
      trackpad.panZoomUpdate(focalPoint, pan: const Offset(-80, 0)),
    );
    await tester.sendEventToBinding(
      trackpad.panZoomUpdate(focalPoint, pan: const Offset(-160, 0)),
    );
    await tester.pump();

    expect(controller.offset, isNot(30));
    final initialSlotWidth = tester.getSize(slot).width;
    final timeAtFocalPoint =
        (controller.offset + focalX) / (initialSlotWidth / timelineSnapMinutes);

    await tester.sendEventToBinding(
      trackpad.panZoomUpdate(
        focalPoint,
        pan: const Offset(-160, 0),
        scale: 1.5,
      ),
    );
    await _pumpFrames(tester);

    expect(tester.getSize(slot).width, closeTo(initialSlotWidth * 1.5, 0.01));
    expect(
      (controller.offset + focalX) /
          (tester.getSize(slot).width / timelineSnapMinutes),
      moreOrLessEquals(timeAtFocalPoint, epsilon: 0.1),
    );

    await tester.sendEventToBinding(trackpad.panZoomEnd());
  });

  testWidgets('timeline project menu reveals edits and favorites projects', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      projects: [
        _project(inboxProjectId, 'Inbox', orderKey: '0'),
        _project('hidden', 'Hidden project', orderKey: '1'),
      ],
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    expect(find.byKey(const Key('timeline-project-row-hidden')), findsNothing);

    await _openTimelineSettings(tester);
    await tester.tap(find.byKey(const Key('timeline-project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-project-menu-toggle-hidden')),
    );
    await tester.tap(find.text('Close'));
    await _pumpFrames(tester);

    expect(
      find.byKey(const Key('timeline-project-row-hidden')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('timeline-project-color-hidden')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-color-option-5')));
    await _pumpFrames(tester);
    expect(
      harness.projectRepository.updateProjectPatches.single.color,
      projectColorPalette[5],
    );

    await _openTimelineSettings(tester);
    await tester.tap(find.byKey(const Key('timeline-project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('timeline-project-menu-favorite-hidden')),
    );
    await _pumpFrames(tester);
    expect(
      harness.projectRepository.updateProjectPatches.last.isFavorite,
      isTrue,
    );
  });

  testWidgets('timeline uses short quarter ticks and today indicator', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final today = DateTime(2026, 1, 2);
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
      focusNow: DateTime(2026, 1, 2, 11),
    );

    router.go('/timeline?date=${_routeDate(today)}');
    await _pumpFrames(tester);

    expect(find.byKey(const Key('timeline-hour-line-600')), findsOneWidget);
    final tick = find.byKey(const Key('timeline-quarter-tick-615'));
    expect(tick, findsOneWidget);
    expect(tester.getSize(tick).height, 8);
    expect(
      find.byKey(const Key('timeline-current-time-indicator')),
      findsOneWidget,
    );

    router.go(
      '/timeline?date=${_routeDate(today.add(const Duration(days: 1)))}',
    );
    await _pumpFrames(tester);
    expect(
      find.byKey(const Key('timeline-current-time-indicator')),
      findsNothing,
    );
  });

  for (final size in [const Size(390, 844), const Size(1200, 900)]) {
    testWidgets(
      'timeline slot inline add creates timed task at ${size.width}px',
      (tester) async {
        _setTimelineVisibleHourPrefs();
        late GoRouter router;
        final day = _testToday();
        final harness = await _pumpApp(
          tester,
          onRouter: (value) => router = value,
          size: size,
          tasks: const <TaskItem>[],
        );

        router.go('/timeline?date=${_routeDate(day)}');
        await _pumpFrames(tester);
        await tester.ensureVisible(
          find.byKey(const Key('timeline-slot-inbox-600')),
        );
        await tester.tap(find.byKey(const Key('timeline-slot-inbox-600')));
        await tester.pump();
        final inline = find.byKey(const Key('timeline-inline-add-timed'));
        await tester.enterText(
          find.descendant(of: inline, matching: find.byType(TextField)),
          'Created from slot',
        );
        await tester.tap(
          find.descendant(of: inline, matching: find.byTooltip('Add')),
        );
        await _pumpFrames(tester);

        final input = harness.taskRepository.createdInputs.single;
        expect(input.content, 'Created from slot');
        expect(input.projectId, inboxProjectId);
        expect(input.dueDate, isNull);
        expect(input.schedule!.start!.toLocal(), _dateAt(day, 10));
        expect(input.schedule!.duration, const Duration(minutes: 30));
      },
    );
  }

  testWidgets('timeline slot explicit project overrides the row project', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      projects: [
        _project(inboxProjectId, 'Inbox', orderKey: '0'),
        _project('project-1', 'Work', orderKey: '1', isFavorite: true),
        _project('project-2', 'Personal', orderKey: '2', isFavorite: true),
      ],
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    final slot = find.byKey(const Key('timeline-slot-project-2-600'));
    await tester.ensureVisible(slot);
    await tester.tap(slot);
    await tester.pump();
    final inline = find.byKey(const Key('timeline-inline-add-timed'));
    await tester.enterText(
      find.descendant(of: inline, matching: find.byType(TextField)),
      'Explicit project #Work',
    );
    await tester.tap(
      find.descendant(of: inline, matching: find.byTooltip('Add')),
    );
    await _pumpFrames(tester);

    final input = harness.taskRepository.createdInputs.single;
    expect(input.projectId, 'project-1');
    expect(harness.projectRepository.createdProjectNames, ['Work']);
  });

  testWidgets('timeline all-day inline add creates all-day task', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: const <TaskItem>[],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await tester.tap(find.text('No all-day tasks'));
    await tester.pump();
    final inline = find.byKey(const Key('timeline-inline-add-all-day'));
    await tester.enterText(
      find.descendant(of: inline, matching: find.byType(TextField)),
      'Created all-day',
    );
    await tester.tap(
      find.descendant(of: inline, matching: find.byTooltip('Add')),
    );
    await _pumpFrames(tester);

    final input = harness.taskRepository.createdInputs.single;
    expect(input.content, 'Created all-day');
    expect(input.dueDate, isNull);
    expect(input.schedule!.isAllDay, isTrue);
    expect(input.schedule!.date, day);
  });

  testWidgets('timeline drag timed task updates schedule without moveTask', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs(hourWidth: 96);
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [_task('drag-timed', 'Drag timed', schedule: _scheduleAt(day, 9))],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await _dragTimelineTaskToSlot(tester, 'Drag timed', 600);

    final patch = harness.taskRepository.updatePatches.single;
    expect(patch.schedule!.start!.toLocal(), _dateAt(day, 10));
    expect(patch.schedule!.duration, const Duration(hours: 1));
    expect(harness.taskRepository.movedParentIds, isEmpty);
    expect(harness.taskRepository.movedProjectIds, isEmpty);
  });

  testWidgets('timeline ignores drops past the last visible hour', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs(endMinutes: 10 * 60);
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [
        _task(
          'drag-boundary',
          'Drag to boundary',
          schedule: _scheduleAt(day, 8),
        ),
      ],
    );
    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    final edge = tester.getTopLeft(
      find.byKey(const Key('timeline-hour-line-600')),
    );
    final source = tester.getCenter(
      _timelineTaskBlockForTitle('Drag to boundary'),
    );
    final gesture = await tester.startGesture(source);
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(Offset(edge.dx + 16, source.dy));
    await tester.pump();
    await gesture.up();
    await _pumpFrames(tester);

    expect(harness.taskRepository.updatePatches, isEmpty);
    expect(harness.taskRepository.placedTaskIds, isEmpty);
  });

  testWidgets('timeline drag across project zones places task atomically', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      projects: [
        _project(inboxProjectId, 'Inbox', orderKey: '0'),
        _project('project-1', 'Work', orderKey: '1', isFavorite: true),
        _project('project-2', 'Personal', orderKey: '2', isFavorite: true),
      ],
      tasks: [
        _task(
          'cross-project',
          'Cross project',
          projectId: 'project-1',
          schedule: _scheduleAt(day, 9),
        ),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await _dragTimelineTaskToSlot(
      tester,
      'Cross project',
      600,
      projectId: 'project-2',
    );

    expect(harness.taskRepository.placedTaskIds, ['cross-project']);
    expect(harness.taskRepository.placedProjectIds, ['project-2']);
    expect(
      harness.taskRepository.placedSchedules.single.start!.toLocal(),
      _dateAt(day, 10),
    );
    expect(harness.taskRepository.updatePatches, isEmpty);
  });

  testWidgets('timeline all-day and timed drops convert schedule kind', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs();
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [
        _task(
          'all-day-drag',
          'Drag all-day',
          schedule: TaskSchedule.allDay(day),
        ),
        _task('timed-drag', 'Drop to all-day', schedule: _scheduleAt(day, 9)),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    await _dragTimelineTaskToSlot(tester, 'Drag all-day', 600);
    await _dragTimelineTaskToAllDay(tester, 'Drop to all-day');

    expect(
      harness.taskRepository.updatePatches.first.schedule!.isTimed,
      isTrue,
    );
    expect(
      harness.taskRepository.updatePatches.first.schedule!.duration,
      const Duration(minutes: 30),
    );
    expect(
      harness.taskRepository.updatePatches.last.schedule!.isAllDay,
      isTrue,
    );
    expect(harness.taskRepository.updatePatches.last.schedule!.date, day);
    expect(harness.taskRepository.movedParentIds, isEmpty);
  });

  testWidgets('timeline resize snaps end time within day bounds', (
    tester,
  ) async {
    _setTimelineVisibleHourPrefs(hourWidth: 96);
    late GoRouter router;
    final day = _testToday();
    final harness = await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      size: const Size(1200, 900),
      tasks: [
        _task(
          'resize-1',
          'Resize task',
          schedule: _scheduleAt(day, 10, 0, const Duration(minutes: 30)),
        ),
      ],
    );

    router.go('/timeline?date=${_routeDate(day)}');
    await _pumpFrames(tester);
    final slot = find.byKey(const Key('timeline-slot-inbox-600'));
    final width = tester.getSize(slot).width;
    final handle = find.byKey(const Key('timeline-resize-resize-1'));
    await tester.ensureVisible(handle);
    await tester.drag(handle, Offset(width * 2 + 18, 0));
    await tester.pumpAndSettle();

    final schedule = harness.taskRepository.updatePatches.single.schedule!;
    expect(schedule.start!.toLocal(), _dateAt(day, 10));
    expect(schedule.end!.toLocal(), _dateAt(day, 11));
  });

  test('timeline visible hours persist in shared preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(taskPreferencesRepositoryProvider)
        .setVisibleHours(8 * 60, 18 * 60);
    final prefs = await SharedPreferences.getInstance();

    expect(prefs.getInt(timelineVisibleStartMinutesPreferenceKey), 8 * 60);
    expect(prefs.getInt(timelineVisibleEndMinutesPreferenceKey), 18 * 60);

    final restored = ProviderContainer();
    addTearDown(restored.dispose);
    restored.read(timelineVisibleHoursProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(
      restored.read(timelineVisibleHoursProvider),
      const TimelineVisibleHours(startMinutes: 8 * 60, endMinutes: 18 * 60),
    );
  });

  test(
    'timeline zoom persists known levels and rejects invalid values',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(timelineHourWidthProvider), 192);
      await container.read(taskPreferencesRepositoryProvider).zoomIn();
      expect(container.read(timelineHourWidthProvider), 288);
      await container.read(taskPreferencesRepositoryProvider).setHourWidth(384);
      expect(container.read(timelineHourWidthProvider), 384);
      await container.read(taskPreferencesRepositoryProvider).setHourWidth(123);
      expect(container.read(timelineHourWidthProvider), 384);
      expect(
        (await SharedPreferences.getInstance()).getInt(
          timelineHourWidthPreferenceKey,
        ),
        384,
      );

      final restored = ProviderContainer();
      addTearDown(restored.dispose);
      restored.read(timelineHourWidthProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(restored.read(timelineHourWidthProvider), 384);

      SharedPreferences.setMockInitialValues({
        timelineHourWidthPreferenceKey: 123,
      });
      final invalid = ProviderContainer();
      addTearDown(invalid.dispose);
      invalid.read(timelineHourWidthProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(invalid.read(timelineHourWidthProvider), 192);
    },
  );

  test(
    'timeline collapsed project ids persist in shared preferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(taskPreferencesRepositoryProvider)
          .toggleCollapsedProject('project-1');
      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getStringList(timelineCollapsedProjectIdsPreferenceKey), [
        'project-1',
      ]);

      final restored = ProviderContainer();
      addTearDown(restored.dispose);
      restored.read(timelineCollapsedProjectIdsProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(restored.read(timelineCollapsedProjectIdsProvider), {'project-1'});
    },
  );

  testWidgets('completing a parent task completes its subtasks', (
    tester,
  ) async {
    final today = _todaySchedule();
    final harness = await _pumpApp(
      tester,
      tasks: [
        _task('parent-1', 'Parent task', schedule: today, orderKey: '1'),
        _task(
          'child-1',
          'Child task',
          schedule: today,
          parentId: 'parent-1',
          orderKey: '2',
        ),
      ],
    );

    await tester.tap(find.byKey(const Key('task-completion-control-parent-1')));
    await _pumpFrames(tester);

    expect(
      harness.taskRepository.completedTaskIds,
      containsAll(['parent-1', 'child-1']),
    );
  });

  testWidgets('mobile bottom navigation switches primary sections', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      onboardingCompletedPreferenceKey: true,
      launchOfferStartedAtPreferenceKey: '2026-01-01T10:00:00.000Z',
      focusViewModePreferenceKey: FocusViewMode.full.storageValue,
      bottomNavigationPreferenceKey: BottomNavigationPreferences(
        style: BottomNavigationStyle.labels,
      ).encode(),
    });
    await _pumpApp(tester);

    expect(
      tester.getCenter(find.text('Focus')).dx,
      moreOrLessEquals(tester.view.physicalSize.width / 2),
    );
    final bottomNavigation = find.byKey(const Key('mobile-bottom-navigation'));

    await tester.tap(
      find.descendant(of: bottomNavigation, matching: find.text('Upcoming')),
    );
    await _pumpFrames(tester);
    expect(find.byKey(const ValueKey('upcoming-calendar')), findsOneWidget);
    expect(find.byKey(const ValueKey('upcoming-agenda')), findsOneWidget);

    await tester.tap(
      find.descendant(of: bottomNavigation, matching: find.text('Inbox')),
    );
    await _pumpFrames(tester);
    expect(find.text('Inbox task'), findsOneWidget);

    await tester.tap(
      find.descendant(of: bottomNavigation, matching: find.text('Focus')),
    );
    await _pumpFrames(tester);
    expect(find.byKey(const Key('focus-state-idle')), findsOneWidget);
  });

  testWidgets('task list scrolls last row above compact bottom chrome', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      onboardingCompletedPreferenceKey: true,
      launchOfferStartedAtPreferenceKey: '2026-01-01T10:00:00.000Z',
      focusViewModePreferenceKey: FocusViewMode.full.storageValue,
    });
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPadding);
    final now = DateTime.utc(2026, 4, 30, 10);
    final today = _todaySchedule();
    await _pumpApp(
      tester,
      tasks: [
        for (var index = 0; index < 18; index++)
          _task(
            'scroll-$index',
            'Scroll task ${index + 1}',
            schedule: today,
            orderKey: index.toString().padLeft(2, '0'),
          ),
      ],
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'running'),
      focusNow: now,
    );

    final lastTask = find.text('Scroll task 18');
    await tester.scrollUntilVisible(
      lastTask,
      420,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await _pumpFrames(tester);

    final surface = find.byKey(const Key('mini-focus-player-surface'));
    final bottomNavigation = find.byKey(const Key('mobile-bottom-navigation'));
    final lastTaskRow = find
        .ancestor(of: lastTask, matching: find.byType(InkWell))
        .first;
    expect(surface, findsOneWidget);
    expect(bottomNavigation, findsOneWidget);
    expect(
      tester.getBottomLeft(lastTaskRow).dy,
      lessThanOrEqualTo(tester.getTopLeft(surface).dy),
    );

    await tester.tap(lastTask);
    await _pumpFrames(tester);

    expect(find.text('Focus history'), findsOneWidget);
  });

  testWidgets('upcoming calendar filters the agenda from the selected day', (
    tester,
  ) async {
    late GoRouter router;
    final today = DateTime(2026, 1, 2);
    final tomorrow = today.add(const Duration(days: 1));
    final later = today.add(const Duration(days: 2));
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task(
          'today-upcoming-test',
          'Today task',
          schedule: TaskSchedule.allDay(today),
        ),
        _task(
          'tomorrow-upcoming-test',
          'Upcoming task',
          schedule: TaskSchedule.allDay(tomorrow),
        ),
        _task(
          'later-upcoming-test',
          'Later upcoming task',
          schedule: TaskSchedule.allDay(later),
        ),
      ],
    );

    await tester.tap(find.text('Upcoming'));
    await _pumpFrames(tester);

    final routeDate = _routeDate(tomorrow);
    final laterRouteDate = _routeDate(later);
    final day = find.byKey(ValueKey('upcoming-calendar-day-$routeDate'));

    expect(find.byKey(const ValueKey('upcoming-calendar')), findsOneWidget);
    expect(find.text('Upcoming task'), findsOneWidget);
    expect(find.text('Later upcoming task'), findsOneWidget);
    expect(find.text('Today task'), findsOneWidget);

    await tester.tap(day);
    await _pumpFrames(tester);

    expect(_routerUri(router), '/upcoming?date=$routeDate');
    expect(find.text('Upcoming task'), findsOneWidget);
    expect(find.text('Later upcoming task'), findsOneWidget);
    expect(find.text('Today task'), findsNothing);
    expect(
      find.byKey(ValueKey('upcoming-day-group-$laterRouteDate')),
      findsOneWidget,
    );
    final selectedGroup = find.byKey(ValueKey('upcoming-day-group-$routeDate'));
    expect(selectedGroup, findsOneWidget);
    final selectedRect = tester.getRect(selectedGroup);
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(selectedRect.bottom, greaterThan(0));
    expect(selectedRect.top, lessThan(viewportHeight));
    expect(
      find.byKey(ValueKey('upcoming-calendar-selected-marker-$routeDate')),
      findsOneWidget,
    );

    await tester.ensureVisible(day);
    await _pumpFrames(tester);
    await tester.tap(day);
    await _pumpFrames(tester);

    expect(_routerUri(router), '/upcoming');
    expect(find.text('Upcoming task'), findsOneWidget);
    expect(find.text('Later upcoming task'), findsOneWidget);
    expect(
      find.byKey(ValueKey('upcoming-calendar-selected-marker-$routeDate')),
      findsNothing,
    );
  });

  testWidgets('focus active controls call repository methods', (tester) async {
    SharedPreferences.setMockInitialValues({
      focusViewModePreferenceKey: FocusViewMode.full.storageValue,
      focusTimerVisualStylePreferenceKey:
          FocusTimerVisualStyle.bar.storageValue,
    });
    final now = DateTime.utc(2026, 4, 30, 10);
    final focusRepository = _FakeFocusRepository(
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'running'),
    );

    await _pumpFocusScreen(tester, focusRepository, now);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Log distraction'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Finish'));
    await tester.pump();
    await _tapFullFocusMenuItem(tester, 'Skip');
    await _tapFullFocusMenuItem(tester, 'Stop');
    await tester.pump();

    expect(focusRepository.pauseCount, 1);
    expect(focusRepository.completeCount, 1);
    expect(focusRepository.skipCount, 1);
    expect(focusRepository.stopReasons, [StopFocusReason.stopped]);
    expect(focusRepository.distractionRunIds, isEmpty);
  });

  testWidgets('focus minimal active controls keep primary and mode action', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      focusViewModePreferenceKey: FocusViewMode.minimal.storageValue,
    });
    final now = DateTime.utc(2026, 4, 30, 10);
    final focusRepository = _FakeFocusRepository(
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'running'),
    );

    await _pumpFocusScreen(tester, focusRepository, now);

    // Minimal mode is icon-only: it keeps the primary action and a route to
    // the Full view, and exposes none of the full dock's secondary actions.
    expect(find.widgetWithText(ShadButton, 'Complete interval'), findsNothing);
    expect(find.widgetWithText(ShadButton, 'Skip'), findsNothing);
    expect(find.widgetWithText(ShadButton, 'Stop'), findsNothing);
    expect(find.byKey(const Key('minimal-active-more-menu')), findsNothing);
    expect(find.byKey(const Key('focus-details-menu')), findsNothing);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Complete interval'), findsNothing);
    expect(find.text('Stop'), findsNothing);

    // The mode toggle lives in the minimal header row, not in a dock menu.
    // Its affordance is a keyed semantic label, not rendered text.
    final switchMode = find.byKey(const Key('focus-switch-view-mode'));
    expect(switchMode, findsOneWidget);
    expect(tester.getSemantics(switchMode).label, 'Switch to Full');

    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pump();

    expect(focusRepository.pauseCount, 1);
    expect(focusRepository.completeCount, 0);
    expect(focusRepository.skipCount, 0);
    expect(focusRepository.stopReasons, isEmpty);
    expect(focusRepository.distractionRunIds, isEmpty);
  });

  testWidgets('focus minimal paused state exposes Resume control', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      focusViewModePreferenceKey: FocusViewMode.minimal.storageValue,
    });
    final now = DateTime.utc(2026, 4, 30, 10);
    final focusRepository = _FakeFocusRepository(
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'paused', pausedAt: now),
    );

    await _pumpFocusScreen(tester, focusRepository, now);

    // Minimal mode renders the primary action as an icon whose accessible
    // name is the semantic label, so drive it by that label.
    final resume = find.bySemanticsLabel('Resume');
    expect(resume, findsOneWidget);
    await tester.tap(resume);
    await tester.pump();

    expect(focusRepository.resumeCount, 1);
  });

  testWidgets('focus minimal ready state starts the next interval', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      focusViewModePreferenceKey: FocusViewMode.minimal.storageValue,
    });
    final now = DateTime.utc(2026, 4, 30, 10);
    final focusRepository = _FakeFocusRepository(
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'ready'),
    );

    await _pumpFocusScreen(tester, focusRepository, now);

    final start = find.bySemanticsLabel('Start interval');
    expect(start, findsOneWidget);
    await tester.tap(start);
    await tester.pump();

    expect(focusRepository.startReadyCount, 1);
  });

  testWidgets('focus paused state exposes Resume control', (tester) async {
    final now = DateTime.utc(2026, 4, 30, 10);
    final focusRepository = _FakeFocusRepository(
      activeRun: _focusRun(now),
      activeInterval: _focusInterval(now, status: 'paused', pausedAt: now),
    );

    await _pumpFocusScreen(tester, focusRepository, now);

    // No view-mode preference means the default minimal shell, where the
    // primary action carries its label as a semantic label only.
    final resume = find.bySemanticsLabel('Resume');
    expect(resume, findsOneWidget);
    await tester.tap(resume);
    await tester.pump();

    expect(focusRepository.resumeCount, 1);
  });

  testWidgets('browse inline create icons create projects and labels', (
    tester,
  ) async {
    final harness = await _pumpBrowseScreen(tester);

    await tester.tap(find.text('New project'));
    await _pumpFrames(tester);
    await tester.enterText(
      find.byKey(const Key('project-create-input')),
      'Personal',
    );
    await tester.tap(find.widgetWithText(ShadButton, 'Add'));
    await _pumpFrames(tester);
    await tester.ensureVisible(find.byTooltip('New label'));
    await tester.tap(find.byTooltip('New label'));
    await _pumpFrames(tester);
    await tester.enterText(find.byKey(const Key('label-create-input')), 'home');
    await tester.tap(find.widgetWithText(ShadButton, 'Add'));
    await _pumpFrames(tester);

    expect(harness.projectRepository.createdProjectNames, ['Personal']);
    expect(harness.labelRepository.createdLabelNames, ['home']);
  });

  testWidgets(
    'browse productivity error can be retried without a stuck loader',
    (tester) async {
      var attempts = 0;
      await _pumpBrowseScreen(
        tester,
        productivitySummary: () {
          attempts += 1;
          return attempts == 1
              ? Stream<ProductivitySummary>.error(StateError('summary failed'))
              : Stream.value(_summary);
        },
      );

      expect(
        find.byKey(const Key('browse-productivity-error')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('browse-productivity-loading')),
        findsNothing,
      );
      expect(attempts, 1);

      await tester.tap(find.byKey(const Key('browse-productivity-retry')));
      await _pumpFrames(tester);

      expect(find.byKey(const Key('browse-productivity-error')), findsNothing);
      expect(
        find.byKey(const Key('browse-productivity-loading')),
        findsNothing,
      );
      expect(attempts, 2);
    },
  );

  testWidgets('projects screen switches to labels and confirms deletes', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/projects');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('projects-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('project-create-input')),
      'Personal',
    );
    await tester.tap(find.byKey(const Key('project-create-submit')));
    await _pumpFrames(tester);

    expect(harness.projectRepository.createdProjectNames, ['Personal']);

    await _openTextContextMenu(tester, 'Work');
    await tester.tap(find.text('Delete project'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-project-button')));
    await _pumpFrames(tester);

    expect(harness.projectRepository.deletedProjectIds, ['project-1']);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('projects-mode-segmented-button')),
        matching: find.byTooltip('Labels'),
      ),
    );
    await _pumpFrames(tester);

    expect(
      find.byKey(const ValueKey('projects-screen-label-label-1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('labels-add-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('label-create-input')), 'home');
    await tester.tap(find.byKey(const Key('label-create-submit')));
    await _pumpFrames(tester);

    expect(harness.labelRepository.createdLabelNames, ['home']);

    await _longPressTextContextMenu(tester, '@coding');
    expect(find.text('Delete label'), findsOneWidget);
    await tester.tap(find.text('Delete label'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await _pumpFrames(tester);

    await _openTextContextMenu(tester, '@coding');
    await tester.tap(find.text('Delete label'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-label-button')));
    await _pumpFrames(tester);

    expect(harness.labelRepository.deletedLabelIds, ['label-1']);
  });

  testWidgets('projects create edit colors and toggle favorites', (
    tester,
  ) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/projects');
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const Key('projects-add-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('project-color-option-3')), findsOneWidget);
    await tester.tap(find.byKey(const Key('project-color-option-3')));
    await tester.enterText(
      find.byKey(const Key('project-create-input')),
      'Color project',
    );
    await tester.tap(find.byKey(const Key('project-create-submit')));
    await _pumpFrames(tester);

    expect(harness.projectRepository.createdProjectNames, ['Color project']);
    expect(harness.projectRepository.createdProjectColors, [
      projectColorPalette[3],
    ]);

    await tester.tap(find.byKey(const ValueKey('project-color-project-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-color-option-7')));
    await _pumpFrames(tester);

    await tester.tap(find.byKey(const ValueKey('project-favorite-project-1')));
    await _pumpFrames(tester);

    expect(harness.projectRepository.updatedProjectIds, [
      'project-1',
      'project-1',
    ]);
    expect(
      harness.projectRepository.updateProjectPatches[0].color,
      projectColorPalette[7],
    );
    expect(
      harness.projectRepository.updateProjectPatches[1].isFavorite,
      isTrue,
    );
  });

  testWidgets('project menu renames a project', (tester) async {
    late GoRouter router;
    final harness = await _pumpApp(tester, onRouter: (value) => router = value);

    router.go('/projects');
    await _pumpFrames(tester);

    await _openTextContextMenu(tester, 'Work');
    await tester.tap(find.text('Rename project'));
    await tester.pumpAndSettle();

    final input = find.byKey(const Key('project-rename-input'));
    expect(tester.widget<ShadInput>(input).controller!.text, 'Work');
    await tester.enterText(input, 'Renamed project');
    await tester.tap(find.byKey(const Key('project-rename-submit')));
    await _pumpFrames(tester);

    expect(harness.projectRepository.updatedProjectIds, ['project-1']);
    expect(
      harness.projectRepository.updateProjectPatches.single.name,
      'Renamed project',
    );
  });

  testWidgets('browse links to completed tasks without rendering them inline', (
    tester,
  ) async {
    await _pumpBrowseScreen(
      tester,
      tasks: [
        _task('open-browse', 'Open browse task'),
        _task(
          'done-browse',
          'Done task',
          status: 'completed',
          completedAt: DateTime.now().toUtc(),
        ),
      ],
    );
    await _pumpFrames(tester);

    expect(find.byKey(const Key('browse-completed-tasks')), findsOneWidget);
    expect(find.text('Done task'), findsNothing);
    expect(find.text('Open browse task'), findsNothing);
  });

  testWidgets(
    'Blocking opens from the compact drawer with device-specific controls',
    (tester) async {
      final semantics = tester.ensureSemantics();
      late GoRouter router;
      await _pumpApp(
        tester,
        onRouter: (value) => router = value,
        size: const Size(360, 800),
        locale: const Locale('ru'),
      );
      await tester.tap(find.byKey(const Key('shell-menu-button')));
      await _pumpFrames(tester);
      await tester.tap(
        find.byKey(const ValueKey('sidebar-destination-/blocking')),
      );
      await _pumpFrames(tester);
      expect(_routerUri(router), '/blocking');
      final l10n = AppLocalizations.of(
        tester.element(find.byType(BlockingScreen)),
      );
      expect(find.text('Блокировки'), findsOneWidget);
      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().headingLevel == 1,
        ),
        isSemantics(label: l10n.blockingTitle, isHeader: true),
      );
      expect(find.byKey(const Key('compact-add-task')), findsNothing);
      expect(find.byKey(const Key('blocking-profile')), findsOneWidget);
      expect(find.text(l10n.distractionPair), findsNothing);
      if (defaultTargetPlatform == TargetPlatform.android) {
        expect(
          find.byKey(const Key('focus-block-distracting-apps')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('focus-block-distracting-sites-android')),
          findsOneWidget,
        );
      } else {
        expect(find.text(l10n.blockingMobile), findsOneWidget);
      }
      await tester.tap(find.text(l10n.openFocus));
      await _pumpFrames(tester);
      expect(_routerUri(router), '/focus');
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('browse completed task link opens completed task screen', (
    tester,
  ) async {
    late GoRouter router;
    await _pumpApp(
      tester,
      onRouter: (value) => router = value,
      tasks: [
        _task('open-browse', 'Open browse task'),
        _task(
          'done-browse',
          'Done task',
          status: 'completed',
          completedAt: DateTime.now().toUtc(),
        ),
      ],
    );

    router.go('/browse');
    await _pumpFrames(tester);
    await tester.ensureVisible(find.byKey(const Key('browse-completed-tasks')));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('browse-completed-tasks')));
    await _pumpFrames(tester);

    expect(_routerUri(router), '/browse/completed');
    expect(find.text('Done task'), findsOneWidget);
    expect(find.text('Open browse task'), findsNothing);
  });
}

class _TestApp extends ConsumerWidget {
  const _TestApp({this.onRouter, this.locale});

  final ValueChanged<GoRouter>? onRouter;
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    onRouter?.call(router);
    return MaterialApp.router(
      builder: testAppBuilder,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

class _AppHarness {
  const _AppHarness({
    required this.taskRepository,
    required this.focusRepository,
    required this.projectRepository,
    required this.labelRepository,
  });

  final _FakeTaskRepository taskRepository;
  final _FakeFocusRepository focusRepository;
  final _FakeProjectRepository projectRepository;
  final _FakeLabelRepository labelRepository;
}

class _BrowseHarness {
  const _BrowseHarness({
    required this.projectRepository,
    required this.labelRepository,
  });

  final _FakeProjectRepository projectRepository;
  final _FakeLabelRepository labelRepository;
}

Future<_BrowseHarness> _pumpBrowseScreen(
  WidgetTester tester, {
  List<TaskItem> tasks = const <TaskItem>[],
  Stream<ProductivitySummary> Function()? productivitySummary,
}) async {
  final projectRepository = _FakeProjectRepository();
  final labelRepository = _FakeLabelRepository();

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        taskBlockingConflictsProvider.overrideWith(
          (ref) => Stream.value(<String>{}),
        ),
        taskBlockingPolicyProvider.overrideWith(
          (ref) =>
              Stream.value(TaskBlockingPolicy(tasks: const [], actorId: 'me')),
        ),
        applePurchasesSupportedProvider.overrideWithValue(false),
        taskRepositoryProvider.overrideWithValue(_FakeTaskRepository(tasks)),
        focusRepositoryProvider.overrideWithValue(_FakeFocusRepository()),
        projectRepositoryProvider.overrideWithValue(projectRepository),
        labelRepositoryProvider.overrideWithValue(labelRepository),
        productivitySummaryProvider.overrideWith(
          (ref) => productivitySummary?.call() ?? Stream.value(_summary),
        ),
        pendingSyncCommandCountProvider.overrideWith((ref) => Stream.value(0)),
      ],
      child: MaterialApp(
        builder: testAppBuilder,
        theme: AppTheme.light(),
        home: const BrowseScreen(),
      ),
    ),
  );
  await _pumpFrames(tester);

  return _BrowseHarness(
    projectRepository: projectRepository,
    labelRepository: labelRepository,
  );
}

Future<_AppHarness> _pumpApp(
  WidgetTester tester, {
  ValueChanged<GoRouter>? onRouter,
  List<TaskItem>? tasks,
  List<ProjectItem>? projects,
  FocusRunItem? activeRun,
  FocusIntervalItem? activeInterval,
  DateTime? focusNow,
  bool accountSignedIn = false,
  Object? taskMoveError,
  Set<String> updateErrorTaskIds = const {},
  Completer<void>? startupCompleter,
  Stream<List<TaskItem>>? taskStream,
  Size size = const Size(390, 844),
  Locale? locale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final taskRepository = _FakeTaskRepository(
    tasks ?? _testTasks(),
    moveError: taskMoveError,
    updateErrorTaskIds: updateErrorTaskIds,
  );
  final focusRepository = _FakeFocusRepository(
    activeRun: activeRun,
    activeInterval: activeInterval,
  );
  final projectRepository = _FakeProjectRepository(projects: projects);
  final labelRepository = _FakeLabelRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskBlockingConflictsProvider.overrideWith(
          (ref) => Stream.value(<String>{}),
        ),
        taskBlockingPolicyProvider.overrideWith(
          (ref) =>
              Stream.value(TaskBlockingPolicy(tasks: const [], actorId: 'me')),
        ),
        applePurchasesSupportedProvider.overrideWithValue(false),
        appStartupProvider.overrideWith(
          (ref) => startupCompleter?.future ?? Future<void>.value(),
        ),
        taskStartNotificationCoordinatorProvider.overrideWith((ref) {}),
        reengagementNotificationCoordinatorProvider.overrideWith((ref) {}),
        clockProvider.overrideWithValue(
          FixedClock(DateTime.utc(2026, 1, 2, 11)),
        ),
        taskRepositoryProvider.overrideWithValue(taskRepository),
        if (taskStream != null)
          tasksByQueryProvider.overrideWith((ref, query) => taskStream),
        focusRepositoryProvider.overrideWithValue(focusRepository),
        if (focusNow != null)
          focusTickerProvider.overrideWith((ref) => Stream.value(focusNow)),
        projectRepositoryProvider.overrideWithValue(projectRepository),
        labelRepositoryProvider.overrideWithValue(labelRepository),
        quickAddUseCaseProvider.overrideWithValue(
          QuickAddUseCase(
            parser: const QuickAddParser(),
            taskRepository: taskRepository,
            projectRepository: projectRepository,
          ),
        ),
        productivitySummaryProvider.overrideWith(
          (ref) => Stream.value(_summary),
        ),
        achievementsProvider.overrideWith(
          (ref) => Stream.value(const <AchievementItem>[]),
        ),
        achievementRepositoryProvider.overrideWithValue(
          _FakeAchievementRepository(),
        ),
        pendingSyncCommandCountProvider.overrideWith((ref) => Stream.value(0)),
        if (accountSignedIn) ...[
          accountAuthStateProvider.overrideWith(
            (ref) => Stream.value(const AccountAuthState(signedIn: true)),
          ),
          accountSessionProvider.overrideWith(
            (ref) => Stream.value((userId: 'user', generation: 1)),
          ),
        ],
        accountProfileProvider.overrideWith(
          (ref) => const PomodoistAccountProfile(
            id: localUserId,
            displayName: 'Local User',
          ),
        ),
        calendarIntegrationRepositoryProvider.overrideWithValue(
          _FakeCalendarIntegrationRepository(),
        ),
      ],
      child: _TestApp(onRouter: onRouter, locale: locale),
    ),
  );
  await _pumpFrames(tester);
  await tester.pump();

  return _AppHarness(
    taskRepository: taskRepository,
    focusRepository: focusRepository,
    projectRepository: projectRepository,
    labelRepository: labelRepository,
  );
}

Future<void> _pumpFocusScreen(
  WidgetTester tester,
  _FakeFocusRepository focusRepository,
  DateTime now,
) async {
  // A phone viewport keeps `FocusScreen` on its compact shell breakpoint, and
  // the messenger has to own the Scaffold so action feedback can reach it.
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskBlockingConflictsProvider.overrideWith(
          (ref) => Stream.value(<String>{}),
        ),
        taskBlockingPolicyProvider.overrideWith(
          (ref) =>
              Stream.value(TaskBlockingPolicy(tasks: const [], actorId: 'me')),
        ),
        applePurchasesSupportedProvider.overrideWithValue(false),
        focusRepositoryProvider.overrideWithValue(focusRepository),
        focusTickerProvider.overrideWith((ref) => Stream.value(now)),
      ],
      child: MaterialApp(
        builder: testAppBuilder,
        theme: AppTheme.light(),
        home: const ScaffoldMessenger(child: Scaffold(body: FocusScreen())),
      ),
    ),
  );
  await _pumpFrames(tester);
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

DateTime _testToday() {
  final now = DateTime(2026, 1, 2, 11);
  return DateTime(now.year, now.month, now.day);
}

void _expectTaskCompletionSnackBar(WidgetTester tester) {
  final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
  expect(snackBar.duration, const Duration(seconds: 7));
  expect(snackBar.action, isNull);
  expect(snackBar.showCloseIcon, isFalse);
  expect(snackBar.width, 320);
  expect(
    snackBar.padding,
    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  );
  expect(tester.getSize(find.byType(SnackBar)).height, lessThanOrEqualTo(48));
  expect(find.byIcon(LucideIcons.x), findsOneWidget);
}

void _setTimelineVisibleHourPrefs({
  int startMinutes = 8 * 60,
  int endMinutes = 18 * 60,
  int hourWidth = 192,
}) {
  SharedPreferences.setMockInitialValues({
    onboardingCompletedPreferenceKey: true,
    launchOfferStartedAtPreferenceKey: '2026-01-01T10:00:00.000Z',
    timelineVisibleStartMinutesPreferenceKey: startMinutes,
    timelineVisibleEndMinutesPreferenceKey: endMinutes,
    timelineHourWidthPreferenceKey: hourWidth,
  });
}

Future<void> _tapFullFocusMenuItem(WidgetTester tester, String label) async {
  final menu = find.byKey(const Key('focus-details-menu'));
  // Action feedback from an earlier step renders as a toast that covers the
  // dock, so it has to be dismissed or it swallows the trigger tap.
  ScaffoldMessenger.of(
    tester.element(find.byType(FocusScreen)),
  ).hideCurrentSnackBar();
  await tester.pumpAndSettle();
  // The dock sits inside the page scroll view, so the trigger has to be
  // brought into the viewport before its hit test can succeed.
  await tester.ensureVisible(menu);
  await tester.pump();
  await tester.tap(
    find.descendant(of: menu, matching: find.byIcon(LucideIcons.ellipsis)),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _openTaskContextMenu(WidgetTester tester, String taskTitle) async {
  await _openTextContextMenu(tester, taskTitle);
}

Future<void> _openTextContextMenu(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.pump();
  await tester.tapAt(
    tester.getCenter(find.text(text).first),
    buttons: kSecondaryMouseButton,
  );
  await tester.pumpAndSettle();
}

Future<void> _longPressTextContextMenu(WidgetTester tester, String text) async {
  await tester.longPress(find.text(text).first);
  await tester.pumpAndSettle();
}

Future<void> _dragTaskOnto(
  WidgetTester tester,
  String draggedTitle,
  String targetTitle, {
  Duration holdDuration = Duration.zero,
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) async {
  final source = tester.getCenter(_taskDragSource(draggedTitle));
  final target = tester.getCenter(find.text(targetTitle).first);
  final gesture = await tester.startGesture(source, kind: kind);
  await tester.pump(holdDuration);
  await gesture.moveTo(target);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _dragTaskToPriority(
  WidgetTester tester,
  String draggedTitle,
  int priority,
) async {
  final source = tester.getCenter(_taskDragSource(draggedTitle));
  final target = tester.getCenter(
    find.byKey(Key('priority-matrix-quadrant-p$priority')),
  );
  final gesture = await tester.startGesture(source);
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(target);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Finder _taskDragSource(String title) {
  final row = find.ancestor(
    of: find.text(title).first,
    matching: find.byType(InkWell),
  );
  if (row.evaluate().isEmpty) return find.text(title).first;
  final handle = find.descendant(
    of: row.first,
    matching: find.byIcon(LucideIcons.gripVertical),
  );
  return handle.evaluate().isEmpty ? find.text(title).first : handle.first;
}

bool? _taskCheckboxValue(WidgetTester tester, String title) {
  final row = find.ancestor(
    of: find.text(title).first,
    matching: find.byType(InkWell),
  );
  return tester
      .widget<Checkbox>(
        find.descendant(of: row.first, matching: find.byType(Checkbox)).first,
      )
      .value;
}

Future<void> _openTimelineSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('timeline-settings')));
  await _pumpFrames(tester);
}

Future<void> _dragTimelineTaskToSlot(
  WidgetTester tester,
  String draggedTitle,
  int minute, {
  String projectId = inboxProjectId,
}) async {
  final slot = find.byKey(Key('timeline-slot-$projectId-$minute'));
  final sourceFinder = _timelineTaskBlockForTitle(draggedTitle);
  await tester.ensureVisible(slot);
  await tester.ensureVisible(sourceFinder);
  await tester.pump();
  final source = tester.getCenter(sourceFinder);
  final target = tester.getCenter(slot);
  final gesture = await tester.startGesture(source);
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(target);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _dragTimelineTaskToAllDay(
  WidgetTester tester,
  String draggedTitle,
) async {
  final targetFinder = find.byKey(const Key('timeline-all-day-section'));
  final sourceFinder = _timelineTaskBlockForTitle(draggedTitle);
  await tester.ensureVisible(targetFinder);
  await tester.ensureVisible(sourceFinder);
  await tester.pump();
  final source = tester.getCenter(sourceFinder);
  final target = tester.getCenter(targetFinder);
  final gesture = await tester.startGesture(source);
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(target);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

Finder _timelineTaskBlockForTitle(String title) {
  return find
      .ancestor(
        of: find.text(title).first,
        matching: find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('timeline-task-');
        }),
      )
      .first;
}

TaskSchedule _todaySchedule() {
  final now = DateTime(2026, 1, 2, 11);
  return TaskSchedule.allDay(DateTime(now.year, now.month, now.day));
}

TaskSchedule _timedSchedule(int hour) {
  final now = DateTime(2026, 1, 2, 11);
  final start = DateTime(now.year, now.month, now.day, hour);
  return TaskSchedule.timed(
    start: start,
    end: start.add(const Duration(hours: 1)),
  );
}

TaskSchedule _scheduleAt(
  DateTime day,
  int hour, [
  int minute = 0,
  Duration duration = const Duration(hours: 1),
]) {
  final start = _dateAt(day, hour, minute);
  return TaskSchedule.timed(start: start, end: start.add(duration));
}

DateTime _dateAt(DateTime day, int hour, [int minute = 0]) {
  return DateTime(day.year, day.month, day.day, hour, minute);
}

String _routerUri(GoRouter router) {
  return router.routeInformationProvider.value.uri.toString();
}

String _routeDate(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

List<TaskItem> _testTasks() {
  final now = DateTime(2026, 1, 2, 11);
  final today = DateTime(now.year, now.month, now.day);
  return [
    _task(
      'task-1',
      'Today task',
      schedule: TaskSchedule.allDay(today),
      estimatedFocusIntervals: 2,
    ),
    _task(
      'done-1',
      'Done task',
      status: 'completed',
      schedule: TaskSchedule.allDay(today),
    ),
    _task('inbox-1', 'Inbox task', description: 'Existing comment'),
    _task(
      'upcoming-1',
      'Upcoming task',
      schedule: TaskSchedule.allDay(today.add(const Duration(days: 1))),
    ),
  ];
}

TaskItem _task(
  String id,
  String content, {
  String projectId = inboxProjectId,
  String status = 'open',
  String? description,
  String? sectionId,
  String? parentId,
  TaskSchedule? schedule,
  int priority = 4,
  int? estimatedFocusIntervals,
  int completedFocusIntervals = 0,
  int totalFocusSeconds = 0,
  String? orderKey,
  bool isCollapsed = false,
  DateTime? completedAt,
}) {
  final now = DateTime.utc(2026);
  return TaskItem(
    id: id,
    userId: localUserId,
    content: content,
    description: description,
    projectId: projectId,
    sectionId: sectionId,
    parentId: parentId,
    priority: priority,
    dueJson: schedule?.toJsonString(),
    status: status,
    estimatedFocusIntervals: estimatedFocusIntervals,
    completedFocusIntervals: completedFocusIntervals,
    totalFocusSeconds: totalFocusSeconds,
    orderKey: orderKey ?? id,
    isDeleted: false,
    isCollapsed: isCollapsed,
    createdAt: now,
    updatedAt: now,
    completedAt: status == 'completed' ? completedAt ?? now : null,
  );
}

ProjectItem _project(
  String id,
  String name, {
  required String orderKey,
  String? color,
  String? parentId,
  bool isFavorite = false,
}) {
  final now = DateTime.utc(2026);
  return ProjectItem(
    id: id,
    userId: localUserId,
    name: name,
    color: color,
    parentId: parentId,
    isFavorite: isFavorite,
    orderKey: orderKey,
    createdAt: now,
    updatedAt: now,
  );
}

TaskItem _copyTask(
  TaskItem task, {
  String? content,
  String? description,
  bool updateDescription = false,
  String? projectId,
  bool updateProjectId = false,
  int? priority,
  String? dueJson,
  bool updateDueJson = false,
  int? estimatedFocusIntervals,
  bool updateEstimatedFocusIntervals = false,
  String? status,
  bool? isDeleted,
  String? parentId,
  bool updateParentId = false,
  String? sectionId,
  bool updateSectionId = false,
  String? orderKey,
  bool? isCollapsed,
  DateTime? completedAt,
}) {
  return TaskItem(
    id: task.id,
    userId: task.userId,
    content: content ?? task.content,
    description: updateDescription ? description : task.description,
    projectId: updateProjectId ? (projectId ?? task.projectId) : task.projectId,
    sectionId: updateSectionId ? sectionId : task.sectionId,
    parentId: updateParentId ? parentId : task.parentId,
    priority: priority ?? task.priority,
    dueJson: updateDueJson ? dueJson : task.dueJson,
    deadlineJson: task.deadlineJson,
    durationSeconds: task.durationSeconds,
    status: status ?? task.status,
    estimatedFocusIntervals: updateEstimatedFocusIntervals
        ? estimatedFocusIntervals
        : task.estimatedFocusIntervals,
    completedFocusIntervals: task.completedFocusIntervals,
    totalFocusSeconds: task.totalFocusSeconds,
    orderKey: orderKey ?? task.orderKey,
    dayOrder: task.dayOrder,
    isCollapsed: isCollapsed ?? task.isCollapsed,
    isDeleted: isDeleted ?? task.isDeleted,
    createdAt: task.createdAt,
    updatedAt: DateTime.utc(2026, 1, 2),
    completedAt: completedAt ?? task.completedAt,
  );
}

FocusRunItem _focusRun(DateTime now) {
  return FocusRunItem(
    id: 'run-1',
    userId: localUserId,
    presetId: 'default',
    status: 'running',
    startedAt: now.subtract(const Duration(minutes: 2)),
    targetWorkIntervals: 4,
    completedWorkIntervals: 1,
    createdAt: now,
    updatedAt: now,
  );
}

FocusIntervalItem _focusInterval(
  DateTime now, {
  required String status,
  DateTime? pausedAt,
}) {
  return FocusIntervalItem(
    id: 'interval-1',
    runId: 'run-1',
    type: 'work',
    status: status,
    plannedSeconds: 1500,
    startedAt: now.subtract(const Duration(minutes: 2)),
    pausedAt: pausedAt,
    pausedTotalSeconds: 0,
    sequenceNumber: 1,
    createdAt: now,
    updatedAt: now,
  );
}

final _summary = ProductivitySummary(
  completedTasks: 0,
  completedFocusIntervals: 0,
  totalFocusSeconds: 0,
  plannedFocusIntervals: 2,
  openTasks: 3,
  allTimeCompletedTasks: 0,
  allTimeCompletedFocusIntervals: 0,
);

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository(
    List<TaskItem> tasks, {
    this.moveError,
    this.updateErrorTaskIds = const {},
  }) : _tasks = {for (final task in tasks) task.id: task};

  final Map<String, TaskItem> _tasks;
  final Object? moveError;
  final Set<String> updateErrorTaskIds;
  final completedTaskIds = <String>[];
  final uncompletedTaskIds = <String>[];
  final deletedTaskIds = <String>[];
  final recurringDeleteTaskIds = <String>[];
  final recurringDeleteIncludeFollowing = <bool>[];
  final restoredBatches = <DeletedTaskBatch>[];
  final createdInputs = <CreateTaskInput>[];
  final updatePatches = <UpdateTaskPatch>[];
  final movedProjectIds = <String?>[];
  final movedParentIds = <String?>[];
  final placedTaskIds = <String>[];
  final placedSchedules = <TaskSchedule>[];
  final placedProjectIds = <String>[];
  final duplicatedTaskIds = <Set<String>>[];
  final duplicateIncludeSubtasks = <bool>[];

  @override
  Future<Result<void>> removeLabels(String id, List<String> names) =>
      Result.capture<void>(() async {});

  @override
  Stream<List<TaskItem>> watchTasks(TaskQuery query) {
    return Stream.value(
      _tasks.values.where((task) {
        if (task.isDeleted) {
          return false;
        }
        final now = query.now ?? DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final due = task.dueDate;
        return switch (query.kind) {
          TaskQueryKind.inbox =>
            !task.isCompleted &&
                task.projectId == inboxProjectId &&
                due == null,
          TaskQueryKind.today =>
            !task.isCompleted && due != null && !due.isAfter(today),
          TaskQueryKind.upcoming =>
            !task.isCompleted && due != null && due.isAfter(today),
          TaskQueryKind.day =>
            !task.isCompleted &&
                due != null &&
                due ==
                    DateTime(
                      (query.date ?? today).year,
                      (query.date ?? today).month,
                      (query.date ?? today).day,
                    ),
          TaskQueryKind.project =>
            !task.isCompleted && task.projectId == query.projectId,
          TaskQueryKind.label => false,
          TaskQueryKind.search => !task.isCompleted,
          TaskQueryKind.all => !task.isCompleted,
          TaskQueryKind.completed => task.isCompleted,
        };
      }).toList(),
    );
  }

  @override
  Stream<TaskItem?> watchTask(String id) => Stream.value(_tasks[id]);

  @override
  Future<Result<String>> createTask(CreateTaskInput input) =>
      Result.capture<String>(() async {
        createdInputs.add(input);
        return 'created-${createdInputs.length}';
      });

  @override
  Future<Result<List<String>>> duplicateTasks(
    Set<String> taskIds, {
    required bool includeSubtasks,
  }) => Result.capture<List<String>>(() async {
    duplicatedTaskIds.add(taskIds);
    duplicateIncludeSubtasks.add(includeSubtasks);
    return [for (final id in taskIds) 'copy-$id'];
  });

  @override
  Future<Result<void>> updateTask(String id, UpdateTaskPatch patch) =>
      Result.capture<void>(() async {
        if (updateErrorTaskIds.contains(id)) {
          throw StateError('update failed');
        }
        updatePatches.add(patch);
        final task = _tasks[id];
        if (task == null) {
          return;
        }
        final schedule =
            patch.schedule ??
            (patch.dueDate == null
                ? null
                : TaskSchedule.allDay(patch.dueDate!));
        _tasks[id] = _copyTask(
          task,
          content: patch.content,
          description: patch.description,
          updateDescription: patch.updateDescription,
          priority: patch.priority,
          dueJson: patch.clearSchedule ? null : schedule?.toJsonString(),
          updateDueJson: patch.clearSchedule || schedule != null,
          estimatedFocusIntervals: patch.estimatedFocusIntervals,
          updateEstimatedFocusIntervals: patch.estimatedFocusIntervals != null,
          isCollapsed: patch.isCollapsed,
        );
      });

  @override
  Future<Result<void>> materializeDueRecurringTasks({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> moveTask(
    String id, {
    String? projectId,
    String? sectionId,
    bool clearSectionId = false,
    String? parentId,
    bool clearParentId = false,
    String? orderKey,
  }) => Result.capture<void>(() async {
    if (moveError != null) {
      throw moveError!;
    }
    movedProjectIds.add(projectId);
    movedParentIds.add(clearParentId ? null : parentId);
    final task = _tasks[id];
    if (task != null) {
      _tasks[id] = _copyTask(
        task,
        projectId: projectId,
        updateProjectId: projectId != null,
        sectionId: clearSectionId ? null : sectionId,
        updateSectionId: clearSectionId || sectionId != null,
        parentId: clearParentId ? null : parentId,
        updateParentId: clearParentId || parentId != null,
        orderKey: orderKey,
      );
    }
  });

  @override
  Future<Result<void>> placeTaskOnTimeline(
    String id, {
    required TaskSchedule schedule,
    required String projectId,
  }) => Result.capture<void>(() async {
    placedTaskIds.add(id);
    placedSchedules.add(schedule);
    placedProjectIds.add(projectId);
    final task = _tasks[id];
    if (task != null) {
      _tasks[id] = _copyTask(
        task,
        projectId: projectId,
        updateProjectId: true,
        dueJson: schedule.toJsonString(),
        updateDueJson: true,
      );
    }
  });

  @override
  Future<Result<void>> placeTask(
    String id, {
    required String projectId,
    required String? parentId,
    required String? beforeTaskId,
  }) => moveTask(
    id,
    projectId: projectId,
    parentId: parentId,
    clearParentId: parentId == null,
    clearSectionId: true,
  );

  @override
  Future<Result<void>> completeTask(String id) =>
      Result.capture<void>(() async {
        for (final taskId in _subtreeIds(id)) {
          completedTaskIds.add(taskId);
          final task = _tasks[taskId];
          if (task != null) {
            _tasks[taskId] = _copyTask(
              task,
              status: 'completed',
              completedAt: DateTime.utc(2026, 1, 2),
            );
          }
        }
      });

  @override
  Future<Result<void>> uncompleteTask(String id) =>
      Result.capture<void>(() async {
        for (final taskId in _subtreeIds(id)) {
          uncompletedTaskIds.add(taskId);
          final task = _tasks[taskId];
          if (task != null) {
            _tasks[taskId] = _copyTask(task, status: 'open', completedAt: null);
          }
        }
      });

  @override
  Future<Result<DeletedTaskBatch>> deleteTask(String id) =>
      Result.capture<DeletedTaskBatch>(
        () async => deleteTasks({id}).then((result) => result.getOrThrow()),
      );

  @override
  Future<Result<DeletedTaskBatch>> deleteTasks(Set<String> ids) =>
      Result.capture<DeletedTaskBatch>(() async {
        final deletedIds = <String>{};
        for (final id in ids) {
          deletedIds.addAll(_subtreeIds(id));
        }
        for (final taskId in deletedIds) {
          deletedTaskIds.add(taskId);
          final task = _tasks[taskId];
          if (task != null) {
            _tasks[taskId] = _copyTask(task, isDeleted: true);
          }
        }
        return DeletedTaskBatch(
          taskIds: deletedIds,
          undoUntil: DateTime.now().toUtc().add(const Duration(seconds: 7)),
        );
      });

  @override
  Future<Result<DeletedTaskBatch>> deleteRecurringOccurrence(
    String id, {
    required bool includeFollowing,
  }) => Result.capture<DeletedTaskBatch>(() async {
    recurringDeleteTaskIds.add(id);
    recurringDeleteIncludeFollowing.add(includeFollowing);
    return deleteTask(id).then((result) => result.getOrThrow());
  });

  @override
  Future<Result<bool>> restoreDeletedTasks(DeletedTaskBatch batch) =>
      Result.capture<bool>(() async {
        restoredBatches.add(batch);
        for (final id in batch.taskIds) {
          final task = _tasks[id];
          if (task != null) {
            _tasks[id] = _copyTask(task, isDeleted: false);
          }
        }
        return true;
      });

  @override
  Future<Result<void>> updateFocusAggregates(String id) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<String>> createTaskFromCalendar(
    RemoteCalendarTaskInput input,
  ) => Result.capture<String>(() async {
    return 'remote-task';
  });

  @override
  Future<Result<void>> applyRemoteCalendarPatch(
    String id,
    RemoteCalendarTaskPatch patch,
  ) => Result.capture<void>(() async {});

  List<String> _subtreeIds(String rootId) {
    final result = <String>[];
    final stack = <String>[rootId];
    final seen = <String>{};
    while (stack.isNotEmpty) {
      final id = stack.removeLast();
      if (!seen.add(id) || !_tasks.containsKey(id)) {
        continue;
      }
      result.add(id);
      for (final task in _tasks.values) {
        if (task.parentId == id && !task.isDeleted) {
          stack.add(task.id);
        }
      }
    }
    return result;
  }
}

Iterable<MethodCall> _hapticCalls(Iterable<MethodCall> calls) =>
    calls.where((call) => call.method == 'HapticFeedback.vibrate');

class _FakeFocusRepository implements FocusRepository {
  @override
  Future<Result<void>> adjustActiveIntervalDuration(
    String intervalId,
    int deltaSeconds, {
    DateTime? now,
  }) async => throw UnimplementedError();

  @override
  Future<Result<void>> setPresetDistractionProfile(
    String presetId,
    String? profileId,
  ) async => const Result.ok(null);

  _FakeFocusRepository({this.activeRun, this.activeInterval});

  final FocusRunItem? activeRun;
  final FocusIntervalItem? activeInterval;
  final startInputs = <StartFocusRunInput>[];
  final stopReasons = <StopFocusReason>[];
  final distractionRunIds = <String>[];
  final changedPresetIds = <String>[];
  int pauseCount = 0;
  int resumeCount = 0;
  int completeCount = 0;
  int skipCount = 0;
  int startReadyCount = 0;

  @override
  Stream<List<FocusPresetItem>> watchPresets() => Stream.value([
    FocusPresetItem(
      id: defaultPresetId,
      userId: localUserId,
      name: 'Classic',
      workSeconds: 25 * 60,
      shortBreakSeconds: 5 * 60,
      longBreakSeconds: 15 * 60,
      intervalsBeforeLongBreak: 4,
      autoStartBreaks: false,
      autoStartWork: false,
      allowPause: true,
      strictMode: false,
      isDefault: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  ]);

  @override
  Stream<FocusRunItem?> watchActiveRun() => Stream.value(activeRun);

  @override
  Stream<FocusIntervalItem?> watchActiveInterval() =>
      Stream.value(activeInterval);

  @override
  Stream<List<FocusRunItem>> watchRunsForTask(String taskId) =>
      Stream.value(const []);

  @override
  Stream<List<FocusIntervalItem>> watchIntervalsForTask(String taskId) =>
      Stream.value(const []);

  @override
  Stream<List<FocusIntervalItem>> watchIntervalsForRun(String runId) =>
      Stream.value(const []);

  @override
  Stream<FocusDailyStats> watchDailyStats(DateTime localDate) {
    return Stream.value(
      const FocusDailyStats(
        completedTasks: 0,
        completedFocusIntervals: 0,
        totalFocusSeconds: 0,
        interruptedIntervals: 0,
        plannedFocusIntervals: 0,
      ),
    );
  }

  @override
  Future<Result<String>> startRun(StartFocusRunInput input, {DateTime? now}) =>
      Result.capture<String>(() async {
        startInputs.add(input);
        return 'run-${startInputs.length}';
      });

  @override
  Future<Result<String>> createPreset(CreateFocusPresetInput input) =>
      Result.capture<String>(() async => 'preset');

  @override
  Future<Result<void>> updatePreset(String id, UpdateFocusPresetInput input) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> deletePreset(String id) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> setDefaultPreset(String id) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> changeActiveRunPreset(String presetId) =>
      Result.capture<void>(() async {
        changedPresetIds.add(presetId);
      });

  @override
  Future<Result<void>> startReadyInterval() => Result.capture<void>(() async {
    startReadyCount++;
  });

  @override
  Future<Result<void>> pauseActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {
        pauseCount++;
      });

  @override
  Future<Result<void>> resumeActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {
        resumeCount++;
      });

  @override
  Future<Result<void>> restartActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> completeActiveInterval({
    DateTime? now,
    String? expiredIntervalId,
  }) => Result.capture<void>(() async {
    completeCount++;
  });

  @override
  Future<Result<void>> skipActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {
        skipCount++;
      });

  @override
  Future<Result<void>> stopActiveRun({
    required StopFocusReason reason,
    DateTime? now,
  }) => Result.capture<void>(() async {
    stopReasons.add(reason);
  });

  @override
  Future<Result<void>> logDistraction({required String runId, String? note}) =>
      Result.capture<void>(() async {
        distractionRunIds.add(runId);
      });
}

class _FakeProjectRepository implements ProjectRepository {
  _FakeProjectRepository({List<ProjectItem>? projects})
    : _projects =
          projects ??
          [
            _project(inboxProjectId, 'Inbox', orderKey: '0'),
            _project(
              'project-1',
              'Work',
              orderKey: 'project-1',
              color: projectColorPalette[1],
            ),
          ];

  final List<ProjectItem> _projects;
  final createdProjectNames = <String>[];
  final createdProjectColors = <String?>[];
  final updatedProjectIds = <String>[];
  final updateProjectPatches = <UpdateProjectPatch>[];
  final deletedProjectIds = <String>[];

  @override
  Stream<List<ProjectItem>> watchProjects() => Stream.value(_projects);

  @override
  Future<Result<ProjectItem?>> findByName(String name) =>
      Result.capture<ProjectItem?>(() async => null);

  @override
  Future<Result<String>> createProject(
    String name, {
    String? color,
    String? parentId,
  }) => Result.capture<String>(() async {
    createdProjectNames.add(name);
    createdProjectColors.add(color);
    return 'project-${createdProjectNames.length}';
  });

  @override
  Future<Result<void>> updateProject(String id, UpdateProjectPatch patch) =>
      Result.capture<void>(() async {
        updatedProjectIds.add(id);
        updateProjectPatches.add(patch);
      });

  @override
  Future<Result<void>> moveProject(
    String id, {
    required String? parentId,
    String? beforeProjectId,
  }) => Result.capture<void>(() async {});

  @override
  Future<Result<void>> deleteProject(String id) =>
      Result.capture<void>(() async {
        deletedProjectIds.add(id);
      });
}

class _FakeLabelRepository implements LabelRepository {
  final createdLabelNames = <String>[];
  final deletedLabelIds = <String>[];

  @override
  Stream<List<LabelItem>> watchLabels() => Stream.value([
    LabelItem(
      id: 'label-1',
      userId: localUserId,
      name: 'coding',
      orderKey: 'label-1',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  ]);

  @override
  Stream<Map<String, int>> watchOpenTaskCounts() => Stream.value(const {});

  @override
  Future<Result<LabelItem?>> findByName(String name) =>
      Result.capture<LabelItem?>(() async => null);

  @override
  Future<Result<String>> createLabel(
    String name, {
    String? icon,
    String? color,
  }) => Result.capture<String>(() async {
    createdLabelNames.add(name);
    return 'label-${createdLabelNames.length}';
  });

  @override
  Future<Result<void>> updateLabelIcon(String id, String icon) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> updateLabel(
    String id, {
    required String name,
    required String color,
    required String icon,
  }) => Result.capture<void>(() async {});

  @override
  Future<Result<void>> deleteLabel(String id) => Result.capture<void>(() async {
    deletedLabelIds.add(id);
  });
}

class _FakeAchievementRepository implements AchievementRepository {
  @override
  Stream<List<AchievementItem>> watchAchievements() =>
      Stream.value(const <AchievementItem>[]);

  @override
  Future<Result<List<AchievementItem>>> takePendingAnnouncements(
    List<AchievementItem> items,
  ) => Result.capture<List<AchievementItem>>(
    () async => const <AchievementItem>[],
  );
}

class _FakeCalendarIntegrationRepository
    implements CalendarIntegrationRepository {
  @override
  Stream<GoogleCalendarConnection?> watchConnection() => Stream.value(null);

  @override
  Stream<GoogleCalendarEventLink?> watchLinkForTask(String taskId) =>
      Stream.value(null);
}
