import 'package:flutter/services.dart';
import 'package:pomodoist/config/keyboard_shortcuts.dart';

export 'package:pomodoist/config/keyboard_shortcuts.dart'
    show ShortcutModifiers, ShortcutModifierLabels;

extension ShortcutAction on AppShortcutCommand {
  AppShortcutCommand get primary => switch (this) {
    AppShortcutCommand.focusAlternate => AppShortcutCommand.focus,
    AppShortcutCommand.toggleTaskDetailsAlternate =>
      AppShortcutCommand.toggleTaskDetails,
    _ => this,
  };
}

/// A projection of the current bindings. The number row uses physical keys,
/// so a shifted symbol or a numpad digit cannot replace a top-row key.
class ShortcutDirectory {
  ShortcutDirectory(this.bindings, TargetPlatform platform) {
    final apple =
        platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
    final base = (control: !apple, alt: false, shift: false, meta: apple);
    final used = bindings.values.map((binding) => binding.modifiers).toSet();
    modifiers = {
      base,
      (control: !apple, alt: false, shift: true, meta: apple),
      (control: !apple, alt: true, shift: false, meta: apple),
      ...used,
    }.where(used.contains).toList();
  }

  final Map<AppShortcutCommand, AppShortcutBinding> bindings;
  late final List<ShortcutModifiers> modifiers;

  static const digits = [
    PhysicalKeyboardKey.digit1,
    PhysicalKeyboardKey.digit2,
    PhysicalKeyboardKey.digit3,
    PhysicalKeyboardKey.digit4,
    PhysicalKeyboardKey.digit5,
    PhysicalKeyboardKey.digit6,
    PhysicalKeyboardKey.digit7,
    PhysicalKeyboardKey.digit8,
    PhysicalKeyboardKey.digit9,
    PhysicalKeyboardKey.digit0,
  ];

  Map<PhysicalKeyboardKey, AppShortcutCommand> numberRow(
    ShortcutModifiers modifier,
  ) => {
    for (final entry in bindings.entries)
      if (entry.value.modifiers == modifier &&
          digits.contains(PhysicalKeyboardKey(entry.value.physicalKeyId)))
        PhysicalKeyboardKey(entry.value.physicalKeyId): entry.key,
  };

  AppShortcutCommand initialCommand(ShortcutModifiers modifier) {
    final numbers = numberRow(modifier);
    return numbers[PhysicalKeyboardKey.digit5] ??
        digits.map((digit) => numbers[digit]).nonNulls.firstOrNull ??
        bindings.keys.firstWhere(
          (command) => bindings[command]!.modifiers == modifier,
        );
  }

  // Put the number row first, then the common letter shortcuts in reading order.
  Map<AppShortcutCommand, List<AppShortcutCommand>> groups([
    ShortcutModifiers? filter,
  ]) {
    final numbers = filter == null ? null : numberRow(filter);
    final order = <AppShortcutCommand>{
      if (numbers != null)
        for (final digit in digits) ?numbers[digit],
      AppShortcutCommand.toggleSidebar,
      AppShortcutCommand.quickAdd,
      AppShortcutCommand.togglePomo,
      ...AppShortcutCommand.values,
    };
    final result = <AppShortcutCommand, List<AppShortcutCommand>>{};
    for (final command in order) {
      final binding = bindings[command];
      if (binding == null || (filter != null && binding.modifiers != filter)) {
        continue;
      }
      (result[command.primary] ??= []).add(command);
    }
    return result;
  }
}
