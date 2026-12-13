import 'package:shadcn_ui/shadcn_ui.dart' show ShadSwitch;
import 'support/test_app.dart';
// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/keyboard_shortcuts.dart';
import 'package:pomodoist/data/services/platform/global_quick_add_service.dart';
import 'package:pomodoist/data/repositories/platform/global_quick_add_repository_impl.dart';
import 'package:pomodoist/ui/settings/widgets/keyboard_shortcuts_screen.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(loadTestAppResources);
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(quickAddChannelName);

  setUp(() {
    SharedPreferences.setMockInitialValues(const {});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return switch (call.method) {
            quickAddGetGlobalShortcutMethod => {
              'keyCode': 49,
              'keyLabel': 'Space',
              'meta': false,
              'control': false,
              'alt': true,
              'shift': false,
            },
            quickAddCaptureGlobalShortcutMethod => {
              'keyCode': 38,
              'keyLabel': 'J',
              'meta': true,
              'control': false,
              'alt': false,
              'shift': false,
            },
            quickAddSetGlobalShortcutMethod ||
            quickAddCancelGlobalShortcutCaptureMethod => null,
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('map filters shortcuts and all commands exposes every binding', (
    tester,
  ) async {
    await _pumpScreen(tester);
    expect(find.byKey(const Key('shortcut-preview-focus')), findsOneWidget);
    expect(
      find.byKey(const Key('shortcut-preview-focusAlternate')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('shortcut-row-reports')), findsNothing);
    final zero = find.byKey(const Key('shortcut-digit-0'));
    expect(tester.widget<OutlinedButton>(zero).onPressed, isNull);

    await tester.tap(find.text('⇧ + ⌘'));
    await tester.pumpAndSettle();
    await tester.tap(zero);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shortcut-preview-reports')), findsOneWidget);
    expect(
      find.byKey(const Key('shortcut-binding-toggleTaskDetailsAlternate')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('shortcut-binding-toggleTaskDetails')),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('shortcut-edit-selected')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shortcut-recorder-dialog')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shortcuts-all-commands')));
    await tester.pumpAndSettle();
    for (final command in AppShortcutCommand.values) {
      expect(
        find.byKey(Key('shortcut-binding-${command.storageKey}')),
        findsOneWidget,
      );
    }
    final globalRow = find.byKey(const Key('shortcut-row-global'));
    expect(globalRow, kIsWeb ? findsNothing : findsOneWidget);
    if (!kIsWeb) _expectKeys('global', ['⌥', 'Space']);
  });

  testWidgets('global quick add can be disabled from desktop settings', (
    tester,
  ) async {
    await _pumpScreen(tester);

    if (!kIsWeb) {
      await tester.scrollUntilVisible(
        find.byKey(const Key('shortcut-row-global')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
    }
    final toggle = find.byKey(const Key('global-quick-add-enabled'));
    expect(toggle, kIsWeb ? findsNothing : findsOneWidget);
    if (kIsWeb) return;

    await tester.scrollUntilVisible(
      toggle,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(globalQuickAddEnabledPreferenceKey), isFalse);
    expect(tester.widget<ShadSwitch>(toggle).value, isFalse);

    await tester.scrollUntilVisible(
      find.byKey(const Key('shortcuts-reset-all')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('shortcuts-reset-all')));
    await tester.pumpAndSettle();

    expect(tester.widget<ShadSwitch>(toggle).value, isFalse);
    expect(preferences.getBool(globalQuickAddEnabledPreferenceKey), isFalse);
  });

  testWidgets('recorder saves a valid shortcut and Escape cancels', (
    tester,
  ) async {
    await _pumpScreen(tester);

    await _tapQuickAdd(tester);
    await tester.pumpAndSettle();
    await _pressShortcut(
      tester,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.keyJ,
    );
    await tester.pumpAndSettle();
    _expectKeys('quickAdd', ['⌘', 'J']);

    await _tapQuickAdd(tester);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shortcut-recorder-dialog')), findsNothing);
    _expectKeys('quickAdd', ['⌘', 'J']);
  });

  testWidgets('recorder uses macOS modifier flags', (tester) async {
    await _pumpScreen(tester);

    await _tapQuickAdd(tester);
    await tester.pumpAndSettle();
    _sendRawMacShortcut(keyCode: 38, character: 'j');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shortcut-recorder-dialog')), findsNothing);
    _expectKeys('quickAdd', ['⌘', 'J']);
  });

  testWidgets('Windows global shortcut uses the Flutter recorder', (
    tester,
  ) async {
    await _pumpScreen(tester, platform: TargetPlatform.windows);
    await tester.scrollUntilVisible(
      find.byKey(const Key('shortcut-row-global')),
      240,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.ensureVisible(
      find.byKey(const Key('shortcut-binding-global')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shortcut-binding-global')));
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    _expectKeys('global', ['Ctrl', 'Alt', 'J']);
  });

  testWidgets(
    'duplicate shortcut remains in the recorder and reset restores defaults',
    (tester) async {
      await _pumpScreen(tester);

      await _tapQuickAdd(tester);
      await tester.pumpAndSettle();
      await _pressShortcut(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.digit2,
      );
      await tester.pumpAndSettle();

      expect(find.text('This shortcut is already in use.'), findsOneWidget);
      expect(find.byKey(const Key('shortcut-recorder-dialog')), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _tapQuickAdd(tester);
      await tester.pumpAndSettle();
      await _pressShortcut(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyJ,
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('shortcuts-reset-all')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('shortcuts-reset-all')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('shortcut-binding-quickAdd')),
        -300,
        scrollable: find.byType(Scrollable).first,
      );

      _expectKeys('quickAdd', ['⌘', 'N']);
    },
  );
}

Future<void> _tapQuickAdd(WidgetTester tester) async {
  final button = find.byKey(const Key('shortcut-binding-quickAdd'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
}

void _expectKeys(String command, List<String> expected) {
  final keycaps = find.descendant(
    of: find.byKey(Key('shortcut-binding-$command')),
    matching: find.byType(Text),
  );
  expect(
    keycaps.evaluate().map((element) => (element.widget as Text).data),
    expected,
  );
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.macOS,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [shortcutTargetPlatformProvider.overrideWithValue(platform)],
      child: MaterialApp(
        builder: testAppBuilder,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: KeyboardShortcutsScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pressShortcut(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  await tester.sendKeyUpEvent(modifier);
}

void _sendRawMacShortcut({required int keyCode, required String character}) {
  final data = RawKeyEventDataMacOs(
    characters: character,
    charactersIgnoringModifiers: character,
    keyCode: keyCode,
    modifiers: RawKeyEventDataMacOs.modifierCommand,
  );
  RawKeyboard.instance.handleRawKeyEvent(RawKeyDownEvent(data: data));
  RawKeyboard.instance.handleRawKeyEvent(RawKeyUpEvent(data: data));
}
