import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/focus/view_models/focus_website_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_website_controls.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadInput, ShadSwitch;

import '../../support/test_app.dart';

void main() {
  setUpAll(loadTestAppResources);

  testWidgets('only an acknowledged browser displays as blocking', (
    tester,
  ) async {
    final model = _WebsiteViewModel();
    await _pump(tester, model);
    expect(find.text('Chrome connected'), findsOneWidget);
    expect(find.text('Blocking in Firefox'), findsOneWidget);
    expect(find.text('Blocking in Chrome'), findsNothing);

    model.setBrowsers([(name: 'Chrome', applied: true)]);
    await tester.pump();
    expect(find.text('Blocking in Firefox'), findsNothing);
    expect(find.text('Blocking in Chrome'), findsOneWidget);
  });

  testWidgets(
    'strict mode locks the switch and keeps domain editing available',
    (tester) async {
      await _pump(tester, _WebsiteViewModel());
      final toggle = tester.widget<ShadSwitch>(find.byType(ShadSwitch));
      expect(toggle.value, isTrue);
      expect(toggle.enabled, isFalse);

      await tester.tap(find.text('Website settings'));
      await tester.pumpAndSettle();
      final field = find.byType(ShadInput);
      expect(tester.widget<ShadInput>(field).controller!.text, 'youtube.com');

      await tester.enterText(field, 'invalid-domain');
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(
        find.text('Enter a valid website address on each line.'),
        findsOneWidget,
      );
      expect(
        tester.widget<ShadInput>(field).controller!.text,
        'invalid-domain',
      );

      await tester.enterText(field, '');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      await tester.tap(find.text('Website settings'));
      await tester.pumpAndSettle();
      expect(tester.widget<ShadInput>(field).controller!.text, isEmpty);
    },
  );
}

Future<void> _pump(WidgetTester tester, _WebsiteViewModel model) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [focusWebsiteViewModelProvider.overrideWith(() => model)],
      child: MaterialApp(
        builder: testAppBuilder,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: FocusWebsiteControls())),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _WebsiteViewModel extends FocusWebsiteViewModel {
  @override
  FocusWebsiteState build() => const FocusWebsiteState(
    enabled: true,
    canTurnOff: false,
    domains: ['youtube.com'],
    canConnect: true,
    supportsSafariSetup: false,
    browsers: [
      (name: 'Chrome', applied: false),
      (name: 'Firefox', applied: true),
    ],
  );

  @override
  Future<void> setDomains(List<String> domains) async {
    final current = state!;
    state = FocusWebsiteState(
      enabled: current.enabled,
      canTurnOff: current.canTurnOff,
      domains: domains,
      canConnect: current.canConnect,
      supportsSafariSetup: current.supportsSafariSetup,
      browsers: current.browsers,
    );
  }

  void setBrowsers(List<({String name, bool applied})> browsers) {
    final current = state!;
    state = FocusWebsiteState(
      enabled: current.enabled,
      canTurnOff: current.canTurnOff,
      domains: current.domains,
      canConnect: current.canConnect,
      supportsSafariSetup: current.supportsSafariSetup,
      browsers: browsers,
    );
  }
}
