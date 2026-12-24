import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/ui/core/widgets/shortcut_hints.dart';

void main() {
  testWidgets(
    'Ctrl, Alt and Super reveal after 300 ms with synthesized keys held',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, child) => ShortcutHintsHost(child: child!),
          home: const ShortcutHintsScope(
            fallback: true,
            hints: [ShortcutHint('Add task', 'Ctrl+N', release: false)],
            child: Focus(autofocus: true, child: ShortcutHintsBar()),
          ),
        ),
      );
      await tester.pump();
      bool visible() =>
          tester.widget<Visibility>(find.byType(Visibility)).visible;

      final keyboard = HardwareKeyboard.instance;
      final reconciledKeys = {
        PhysicalKeyboardKey.numLock: LogicalKeyboardKey.numLock,
        PhysicalKeyboardKey.altRight: LogicalKeyboardKey.altRight,
      };
      for (final MapEntry(key: physical, value: logical)
          in reconciledKeys.entries) {
        keyboard.handleKeyEvent(
          KeyDownEvent(
            physicalKey: physical,
            logicalKey: logical,
            timeStamp: Duration.zero,
            synthesized: true,
          ),
        );
      }
      try {
        for (final (physical, logical) in const [
          (PhysicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlLeft),
          (PhysicalKeyboardKey.altLeft, LogicalKeyboardKey.altLeft),
          (PhysicalKeyboardKey.metaLeft, LogicalKeyboardKey.superKey),
        ]) {
          keyboard.handleKeyEvent(
            KeyDownEvent(
              physicalKey: physical,
              logicalKey: logical,
              timeStamp: Duration.zero,
            ),
          );
          try {
            await tester.pump(const Duration(milliseconds: 299));
            expect(visible(), isFalse, reason: logical.debugName);
            await tester.pump(const Duration(milliseconds: 1));
            expect(visible(), isTrue, reason: logical.debugName);
          } finally {
            keyboard.handleKeyEvent(
              KeyUpEvent(
                physicalKey: physical,
                logicalKey: logical,
                timeStamp: Duration.zero,
              ),
            );
          }
          await tester.pump();
          expect(visible(), isFalse, reason: logical.debugName);
        }
      } finally {
        for (final MapEntry(key: physical, value: logical)
            in reconciledKeys.entries) {
          keyboard.handleKeyEvent(
            KeyUpEvent(
              physicalKey: physical,
              logicalKey: logical,
              timeStamp: Duration.zero,
              synthesized: true,
            ),
          );
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );

  for (final useShortcut in [false, true]) {
    testWidgets(
      'tab change resets and rearms Command hints: shortcut=$useShortcut',
      (tester) async {
        var location = '/today';
        await tester.pumpWidget(
          MaterialApp(
            builder: (_, child) => ShortcutHintsHost(child: child!),
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: ShortcutHintsScope(
                  fallback: true,
                  identity: location,
                  hints: const [ShortcutHint('Add task', '⌘N', release: false)],
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(
                        LogicalKeyboardKey.digit2,
                        meta: true,
                      ): () =>
                          setState(() => location = '/upcoming'),
                    },
                    child: Focus(
                      autofocus: true,
                      child: Column(
                        children: [
                          TextButton(
                            onPressed: () =>
                                setState(() => location = '/upcoming'),
                            child: const Text('Upcoming'),
                          ),
                          const ShortcutHintsBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.widget<Visibility>(find.byType(Visibility)).visible,
          isTrue,
        );

        if (useShortcut) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
        } else {
          await tester.tap(find.text('Upcoming'));
        }
        await tester.pump();
        await tester
            .pump(); // Render the reset scheduled after the route builds.
        final navigationException = tester.takeException();
        expect(location, '/upcoming');
        final visibleAfterNavigation = tester
            .widget<Visibility>(find.byType(Visibility))
            .visible;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        final visibleAfterRelease = tester
            .widget<Visibility>(find.byType(Visibility))
            .visible;
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.widget<Visibility>(find.byType(Visibility)).visible,
          isTrue,
        );
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
        expect(navigationException, isNull);
        expect(visibleAfterNavigation, isFalse);
        expect(visibleAfterRelease, isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}
