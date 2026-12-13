import 'package:flutter/foundation.dart';
import 'package:pomodoist/config/keyboard_shortcuts.dart';
import 'package:pomodoist/data/repositories/platform/global_quick_add_repository.dart';

extension GlobalShortcutLabels on GlobalQuickAddBinding {
  List<String> keysFor(TargetPlatform platform) {
    final modifiers = (control: control, alt: alt, shift: shift, meta: meta);
    return [...modifiers.labelsFor(platform), keyLabel];
  }

  String labelFor(TargetPlatform platform) =>
      keysFor(platform).join(platform == TargetPlatform.macOS ? '' : '+');

  String get label => labelFor(TargetPlatform.macOS);
}
