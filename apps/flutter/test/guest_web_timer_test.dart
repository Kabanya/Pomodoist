import 'package:pomodoist/utils/result.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository.dart';
import 'support/test_app.dart';
import 'dart:async';

import 'package:app_account/app_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/ui/core/widgets/adaptive_shell.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/ui/focus/widgets/focus_screen.dart';
import 'package:pomodoist/ui/settings/widgets/settings_screen.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(loadTestAppResources);
  setUp(() => SharedPreferences.setMockInitialValues(const {}));

  testWidgets('guest timer stays dormant while the login screen is open', (
    tester,
  ) async {
    var attempts = 0;
    final container = _guestContainer(() async => attempts += 1);
    addTearDown(container.dispose);

    await _pumpGuestLogin(tester, container);

    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.text('Sign in with email'), findsOneWidget);
    expect(find.byKey(const Key('guest-timer-open')), findsOneWidget);
    expect(find.byKey(const Key('guest-timer-loading')), findsNothing);
    expect(find.byType(FocusScreen), findsNothing);
    expect(attempts, 0);

    await tester.tap(find.text('Sign in with email'));
    await tester.pump();
    expect(find.byKey(const Key('account-auth-mode')), findsOneWidget);
  });

  testWidgets('Pomo reacts on every press without starting the guest timer', (
    tester,
  ) async {
    var attempts = 0;
    final container = _guestContainer(() async => attempts += 1);
    addTearDown(container.dispose);
    await _pumpGuestLogin(tester, container);

    final button = find.byTooltip('Say hello to Pomo');
    final picture = find.descendant(of: button, matching: find.byType(Image));
    String pose() =>
        (tester.widget<Image>(picture).image as AssetImage).assetName;
    expect(pose(), endsWith('greeting-still.webp'));
    for (final mood in ['happy', 'focus', 'greeting']) {
      await tester.tap(button);
      await tester.pump();
      expect(pose(), endsWith('$mood-still.webp'));
    }
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(attempts, 0);
  });

  for (final size in [const Size(390, 844), const Size(1366, 900)]) {
    testWidgets(
      'Russian welcome fits one line and timer label opens it at $size',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var attempts = 0;
        final container = _guestContainer(() async => attempts++);
        addTearDown(container.dispose);
        await _pumpGuestLogin(tester, container, locale: const Locale('ru'));

        final heading = find.text('С возвращением!');
        final line = tester.renderObject<RenderParagraph>(heading);
        final boxes = line.getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: line.text.toPlainText().length,
          ),
        );
        expect(boxes.map((box) => box.top).toSet(), hasLength(1));
        final title = tester.getRect(heading);
        final form = tester.getRect(find.text('Войти через Apple'));
        expect(title.left, greaterThanOrEqualTo(0));
        expect(title.right, lessThanOrEqualTo(size.width));
        expect(title.center.dy, lessThan(form.top));
        final label = find.text('Таймер без входа');
        expect(
          find.descendant(
            of: find.byKey(const Key('guest-timer-open')),
            matching: label,
          ),
          findsOneWidget,
        );
        await tester.tap(label);
        await tester.pumpAndSettle();
        expect(attempts, 1);
        expect(find.byType(FocusScreen), findsOneWidget);
      },
    );
  }

  testWidgets('guest timer invitation moves vertically over time', (
    tester,
  ) async {
    final container = _guestContainer(() async {});
    addTearDown(container.dispose);

    await _pumpGuestLogin(tester, container);
    final invitation = find.text('Timer without signing in');
    final openButton = find.byKey(const Key('guest-timer-open'));
    final initialInvitation = tester.getTopLeft(invitation).dy;
    final initialButton = tester.getTopLeft(openButton).dy;
    await tester.pump(const Duration(milliseconds: 300));

    final invitationDelta =
        tester.getTopLeft(invitation).dy - initialInvitation;
    final buttonDelta = tester.getTopLeft(openButton).dy - initialButton;
    expect(invitationDelta, closeTo(-0.88, 0.2));
    expect(buttonDelta, closeTo(invitationDelta, 0.01));
  });

  testWidgets('guest timer invitation stays still with Reduce Motion', (
    tester,
  ) async {
    final container = _guestContainer(() async {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            builder: testAppBuilder,
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: LoginScreen(showGuestTimer: true),
          ),
        ),
      ),
    );
    await tester.pump();
    final invitation = find.text('Timer without signing in');
    final initial = tester.getTopLeft(invitation).dy;
    await tester.pump(const Duration(milliseconds: 800));

    expect(tester.getTopLeft(invitation).dy, initial);
  });

  testWidgets('guest timer opens as a separate Full screen and closes', (
    tester,
  ) async {
    final startup = Completer<void>();
    var attempts = 0;
    final container = _guestContainer(() {
      attempts += 1;
      return startup.future;
    });
    addTearDown(container.dispose);

    await _pumpGuestLogin(tester, container);
    await tester.tap(find.byKey(const Key('guest-timer-open')));
    await tester.pump();

    expect(attempts, 1);
    expect(find.byKey(const Key('guest-timer-loading')), findsOneWidget);
    expect(find.text('Welcome back!'), findsOneWidget);

    startup.complete();
    await tester.pumpAndSettle();

    expect(find.text('Welcome back!'), findsNothing);
    expect(find.byKey(const Key('guest-timer-close')), findsOneWidget);
    expect(find.byType(FocusScreen), findsOneWidget);
    expect(find.byKey(const Key('focus-circular-timer')), findsOneWidget);
    expect(find.byKey(const Key('focus-header-minimize')), findsNothing);
    expect(find.byKey(const Key('focus-details-menu')), findsNothing);
    expect(find.byType(AdaptiveShell), findsNothing);
    expect(find.byType(Scaffold), findsOneWidget);

    await tester.tap(find.byKey(const Key('guest-timer-close')));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.byType(FocusScreen), findsNothing);
  });

  testWidgets('guest startup error stays inline and retries', (tester) async {
    var attempts = 0;
    final container = _guestContainer(() {
      attempts += 1;
      return attempts == 1
          ? Future<void>.error(StateError('guest startup failed'))
          : Future<void>.value();
    });
    addTearDown(container.dispose);

    await _pumpGuestLogin(tester, container);
    await tester.tap(find.byKey(const Key('guest-timer-open')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back!'), findsNothing);
    expect(find.byKey(const Key('guest-timer-error')), findsOneWidget);
    expect(find.byKey(const Key('guest-timer-retry')), findsOneWidget);

    await tester.tap(find.byKey(const Key('guest-timer-retry')));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.byType(FocusScreen), findsOneWidget);
  });

  testWidgets('guest re-entry prepares data before showing the timer', (
    tester,
  ) async {
    final first = Completer<void>();
    final second = Completer<void>();
    var attempts = 0;
    final container = _guestContainer(() {
      attempts += 1;
      return attempts == 1 ? first.future : second.future;
    });
    addTearDown(container.dispose);

    await _pumpGuestLogin(tester, container);
    expect(attempts, 0);
    expect(find.byType(FocusScreen), findsNothing);

    await tester.tap(find.byKey(const Key('guest-timer-open')));
    await tester.pump();
    expect(attempts, 1);
    first.complete();
    await tester.pumpAndSettle();
    expect(find.byType(FocusScreen), findsOneWidget);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(builder: testAppBuilder, home: SizedBox()),
      ),
    );
    await tester.pump();
    await tester.pump();

    await _pumpGuestLogin(tester, container);
    expect(attempts, 1);
    expect(find.byType(FocusScreen), findsNothing);

    await tester.tap(find.byKey(const Key('guest-timer-open')));
    await tester.pump();
    expect(attempts, 2);
    second.complete();
    await tester.pumpAndSettle();
    expect(find.byType(FocusScreen), findsOneWidget);
  });

  for (final size in [
    const Size(390, 844),
    const Size(675, 450),
    const Size(1280, 800),
  ]) {
    testWidgets('guest login and timer fit without overflow at $size', (
      tester,
    ) async {
      final previousSize = tester.view.physicalSize;
      final previousDevicePixelRatio = tester.view.devicePixelRatio;
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(() {
        tester.view
          ..physicalSize = previousSize
          ..devicePixelRatio = previousDevicePixelRatio;
      });
      final container = _guestContainer(() async {});
      addTearDown(container.dispose);

      await _pumpGuestLogin(tester, container);
      final registerLink = find.byKey(const Key('login-register-link'));
      await tester.ensureVisible(registerLink);
      await tester.pump(const Duration(milliseconds: 1200));

      expect(tester.takeException(), isNull);
      expect(find.text('Welcome back!'), findsOneWidget);
      expect(find.byKey(const Key('guest-timer-open')), findsOneWidget);
      expect(
        tester.getBottomRight(registerLink).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(const Key('guest-timer-cta'))).dy,
        ),
      );

      await tester.tap(find.byKey(const Key('guest-timer-open')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Welcome back!'), findsNothing);
      expect(find.byKey(const Key('guest-timer-close')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('focus-circular-timer')),
        100,
        scrollable: find.descendant(
          of: find.byKey(const Key('guest-timer-scroll')),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final status = tester.getRect(
        find.byKey(const Key('focus-circular-timer')),
      );
      expect(status.top, greaterThanOrEqualTo(0));
      expect(status.bottom, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
    });
  }
}

ProviderContainer _guestContainer(Future<void> Function() startup) {
  return ProviderContainer(
    overrides: [
      accountClientProvider.overrideWithValue(_GuestAccount()),
      accountConfiguredProvider.overrideWithValue(true),
      accountAuthStateProvider.overrideWithValue(
        const AsyncData(AccountAuthState(signedIn: false)),
      ),
      accountOverviewProvider.overrideWith((ref) async => null),
      guestDataStartupProvider.overrideWith((ref) => startup()),
      focusRepositoryProvider.overrideWithValue(_GuestFocusRepository()),
    ],
  );
}

Future<void> _pumpGuestLogin(
  WidgetTester tester,
  ProviderContainer container, {
  Locale? locale,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        builder: testAppBuilder,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(showGuestTimer: true),
      ),
    ),
  );
  await tester.pump();
}

class _GuestAccount implements AccountClient {
  @override
  String? get currentUserId => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GuestFocusRepository implements FocusRepository {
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

  @override
  Stream<List<FocusPresetItem>> watchPresets() => Stream.value(_presets);

  @override
  Stream<FocusRunItem?> watchActiveRun() => Stream.value(null);

  @override
  Stream<FocusIntervalItem?> watchActiveInterval() => Stream.value(null);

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
  Stream<FocusDailyStats> watchDailyStats(DateTime localDate) => Stream.value(
    const FocusDailyStats(
      completedTasks: 0,
      completedFocusIntervals: 0,
      totalFocusSeconds: 0,
      interruptedIntervals: 0,
      plannedFocusIntervals: 0,
    ),
  );

  @override
  Future<Result<String>> createPreset(CreateFocusPresetInput input) =>
      Result.capture<String>(() async => 'created');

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
      Result.capture<void>(() async {});

  @override
  Future<Result<String>> startRun(StartFocusRunInput input, {DateTime? now}) =>
      Result.capture<String>(() async => 'run');

  @override
  Future<Result<void>> startReadyInterval() =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> pauseActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> resumeActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> restartActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> completeActiveInterval({
    DateTime? now,
    String? expiredIntervalId,
  }) => Result.capture<void>(() async {});

  @override
  Future<Result<void>> skipActiveInterval({DateTime? now}) =>
      Result.capture<void>(() async {});

  @override
  Future<Result<void>> stopActiveRun({
    required StopFocusReason reason,
    DateTime? now,
  }) => Result.capture<void>(() async {});

  @override
  Future<Result<void>> logDistraction({required String runId, String? note}) =>
      Result.capture<void>(() async {});
}

final _presets = [
  FocusPresetItem(
    id: 'guest-default',
    userId: 'guest',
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
    createdAt: DateTime.utc(2026, 9, 1),
    updatedAt: DateTime.utc(2026, 9, 1),
  ),
];
