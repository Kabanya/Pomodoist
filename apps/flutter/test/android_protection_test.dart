import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/distraction_dependencies.dart';
import 'package:pomodoist/config/distraction_protection_coordinator.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository.dart';
import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/focus/widgets/focus_android_controls.dart';

import 'support/test_app.dart';

class _Settings extends Fake implements AndroidProtectionRepository {
  @override
  AndroidProtectionSettings get state =>
      const AndroidProtectionSettings(sitesEnabled: true);
}

class _Access extends Fake implements AndroidAccessibilityAccess {
  bool enabled = true;

  @override
  Future<bool> accessibilityEnabled() async => enabled;
}

class _Coordinator extends Fake implements ProtectionCoordinator {
  final updates = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => updates.stream;

  @override
  bool nativeApplied = false;
}

void main() {
  setUpAll(loadTestAppResources);

  testWidgets('Android needs active rules and rechecks access on resume', (
    tester,
  ) async {
    final access = _Access();
    final coordinator = _Coordinator();
    addTearDown(coordinator.updates.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          androidProtectionRepositoryProvider.overrideWithValue(_Settings()),
          androidAccessibilityAccessProvider.overrideWithValue(access),
          protectionCoordinatorProvider.overrideWith(
            (ref) async => coordinator,
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: testAppBuilder,
          home: Scaffold(body: FocusAndroidControls()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FocusAndroidControls)),
    );
    final active = find.text(l10n.focusAccessibilityReady);
    expect(active, findsNothing);
    coordinator.nativeApplied = true;
    coordinator.updates.add(null);
    await tester.pumpAndSettle();
    expect(active, findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    access.enabled = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(active, findsNothing);
    expect(find.text(l10n.focusAccessibilityRequired), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
