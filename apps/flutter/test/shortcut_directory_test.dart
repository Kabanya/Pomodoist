import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/keyboard_shortcuts.dart';
import 'package:pomodoist/ui/settings/view_models/shortcut_directory.dart';

void main() {
  for (final platform in [
    TargetPlatform.linux,
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  ]) {
    test('number row and exact modifier filters follow $platform bindings', () {
      final bindings = defaultAppShortcutBindings(platform);
      final directory = ShortcutDirectory(bindings, platform);
      final base = directory.modifiers.first;
      expect(base.labelsFor(platform), [
        platform == TargetPlatform.linux ? 'Ctrl' : '⌘',
      ]);
      expect(directory.initialCommand(base), AppShortcutCommand.focus);
      expect(directory.numberRow(base)[PhysicalKeyboardKey.digit0], isNull);
      final groups = directory.groups(base);
      expect(groups.keys, [
        AppShortcutCommand.browse,
        AppShortcutCommand.search,
        AppShortcutCommand.today,
        AppShortcutCommand.upcoming,
        AppShortcutCommand.focus,
        AppShortcutCommand.inbox,
        AppShortcutCommand.priorityMatrix,
        AppShortcutCommand.timeline,
        AppShortcutCommand.kanban,
        AppShortcutCommand.toggleSidebar,
        AppShortcutCommand.quickAdd,
        AppShortcutCommand.togglePomo,
      ]);
      expect(groups[AppShortcutCommand.focus], [
        AppShortcutCommand.focus,
        AppShortcutCommand.focusAlternate,
      ]);
      final shift = directory.modifiers.singleWhere((value) => value.shift);
      expect(
        directory.numberRow(shift)[PhysicalKeyboardKey.digit0],
        AppShortcutCommand.reports,
      );
      expect(directory.groups(shift)[AppShortcutCommand.toggleTaskDetails], [
        AppShortcutCommand.toggleTaskDetailsAlternate,
      ]);
      final alt = directory.modifiers.singleWhere((value) => value.alt);
      expect(directory.numberRow(alt), isEmpty);
      expect(
        directory.initialCommand(alt),
        AppShortcutCommand.toggleTaskDetails,
      );
      expect(
        directory.groups().values.expand((group) => group),
        unorderedEquals(AppShortcutCommand.values),
      );
      expect(
        directory.modifiers.expand(
          (modifier) =>
              directory.groups(modifier).values.expand((group) => group),
        ),
        unorderedEquals(AppShortcutCommand.values),
      );
    });
  }

  test(
    'remaps use physical digits, distinguish numpad and preserve alternate identities',
    () {
      const platform = TargetPlatform.windows;
      final bindings = defaultAppShortcutBindings(platform);
      bindings[AppShortcutCommand.focus] = AppShortcutBinding(
        physicalKeyId: PhysicalKeyboardKey.numpad5.usbHidUsage,
        keyLabel: '5',
        control: true,
      );
      bindings[AppShortcutCommand.focusAlternate] = AppShortcutBinding(
        physicalKeyId: PhysicalKeyboardKey.digit5.usbHidUsage,
        keyLabel: '%',
        shift: true,
        alt: true,
      );
      final directory = ShortcutDirectory(bindings, platform);
      final base = directory.modifiers.first;
      expect(directory.numberRow(base)[PhysicalKeyboardKey.digit5], isNull);
      expect(directory.initialCommand(base), AppShortcutCommand.browse);
      final custom = directory.modifiers.singleWhere((m) => m.shift && m.alt);
      expect(
        directory.numberRow(custom)[PhysicalKeyboardKey.digit5],
        AppShortcutCommand.focusAlternate,
      );
      expect(
        directory.initialCommand(custom),
        AppShortcutCommand.focusAlternate,
      );
      expect(directory.groups(custom)[AppShortcutCommand.focus], [
        AppShortcutCommand.focusAlternate,
      ]);
      expect(directory.groups()[AppShortcutCommand.focus], [
        AppShortcutCommand.focus,
        AppShortcutCommand.focusAlternate,
      ]);
      expect(bindings[AppShortcutCommand.focusAlternate]!.keysFor(platform), [
        'Alt',
        'Shift',
        '%',
      ]);
    },
  );
}
