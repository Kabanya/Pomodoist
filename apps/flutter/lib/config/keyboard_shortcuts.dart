// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show ShortcutActivator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/data/repositories/settings/keyboard_shortcuts_repository.dart';
import 'package:pomodoist/data/repositories/settings/keyboard_shortcuts_repository_impl.dart';
import 'package:pomodoist/domain/models/settings/app_shortcut.dart';

export 'package:pomodoist/domain/models/settings/app_shortcut.dart';
export 'package:pomodoist/data/repositories/settings/keyboard_shortcuts_repository.dart'
    show keyboardShortcutsPreferenceKey;

const _legacyAppShortcutCommands = [
  AppShortcutCommand.toggleSidebar,
  AppShortcutCommand.quickAdd,
  AppShortcutCommand.search,
  AppShortcutCommand.today,
  AppShortcutCommand.inbox,
  AppShortcutCommand.focus,
];

const _newAppShortcutCommands = [
  AppShortcutCommand.browse,
  AppShortcutCommand.upcoming,
  AppShortcutCommand.priorityMatrix,
  AppShortcutCommand.timeline,
  AppShortcutCommand.kanban,
  AppShortcutCommand.reports,
  AppShortcutCommand.settings,
];

typedef ShortcutModifiers = ({bool control, bool alt, bool shift, bool meta});

extension ShortcutModifierLabels on ShortcutModifiers {
  List<String> labelsFor(TargetPlatform platform) {
    final apple = _isApplePlatform(platform);
    return [
      if (control) apple ? '⌃' : 'Ctrl',
      if (alt) apple ? '⌥' : 'Alt',
      if (shift) apple ? '⇧' : 'Shift',
      if (meta) apple ? '⌘' : 'Meta',
    ];
  }
}

@immutable
class AppShortcutBinding implements ShortcutActivator {
  const AppShortcutBinding({
    required this.physicalKeyId,
    required this.keyLabel,
    this.meta = false,
    this.control = false,
    this.alt = false,
    this.shift = false,
  });

  factory AppShortcutBinding.fromEvent(
    KeyEvent event,
    HardwareKeyboard keyboard,
  ) {
    final logicalLabel = event.logicalKey.keyLabel.trim();
    return AppShortcutBinding(
      physicalKeyId: event.physicalKey.usbHidUsage,
      keyLabel: logicalLabel.isEmpty
          ? event.physicalKey.debugName ?? 'Key'
          : logicalLabel.toUpperCase(),
      meta: keyboard.isMetaPressed,
      control: keyboard.isControlPressed,
      alt: keyboard.isAltPressed,
      shift: keyboard.isShiftPressed,
    );
  }

  factory AppShortcutBinding.fromRawEvent(RawKeyEvent event) {
    final logicalLabel = event.logicalKey.keyLabel.trim();
    return AppShortcutBinding(
      physicalKeyId: event.physicalKey.usbHidUsage,
      keyLabel: logicalLabel.isEmpty
          ? event.physicalKey.debugName ?? 'Key'
          : logicalLabel.toUpperCase(),
      meta: event.data.isModifierPressed(ModifierKey.metaModifier),
      control: event.data.isModifierPressed(ModifierKey.controlModifier),
      alt: event.data.isModifierPressed(ModifierKey.altModifier),
      shift: event.data.isModifierPressed(ModifierKey.shiftModifier),
    );
  }

  final int physicalKeyId;
  final String keyLabel;
  final bool meta;
  final bool control;
  final bool alt;
  final bool shift;

  bool get isValid =>
      physicalKeyId > 0 &&
      keyLabel.trim().isNotEmpty &&
      (meta || control || alt);

  String get signature =>
      '$physicalKeyId:${meta ? 1 : 0}:${control ? 1 : 0}:${alt ? 1 : 0}:${shift ? 1 : 0}';

  String get displaySignature =>
      '${keyLabel.trim().toUpperCase()}:${meta ? 1 : 0}:${control ? 1 : 0}:${alt ? 1 : 0}:${shift ? 1 : 0}';

  bool matches(KeyEvent event, HardwareKeyboard keyboard) {
    return physicalKeyId == event.physicalKey.usbHidUsage &&
        meta == keyboard.isMetaPressed &&
        control == keyboard.isControlPressed &&
        alt == keyboard.isAltPressed &&
        shift == keyboard.isShiftPressed;
  }

  @override
  Iterable<LogicalKeyboardKey>? get triggers => null;

  @override
  String debugDescribeKeys() => labelFor(defaultTargetPlatform);

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) =>
      (event is KeyDownEvent || event is KeyRepeatEvent) &&
      matches(event, state);

  bool matchesRawEvent(RawKeyEvent event) {
    return physicalKeyId == event.physicalKey.usbHidUsage &&
        meta == event.data.isModifierPressed(ModifierKey.metaModifier) &&
        control == event.data.isModifierPressed(ModifierKey.controlModifier) &&
        alt == event.data.isModifierPressed(ModifierKey.altModifier) &&
        shift == event.data.isModifierPressed(ModifierKey.shiftModifier);
  }

  ShortcutModifiers get modifiers =>
      (control: control, alt: alt, shift: shift, meta: meta);

  List<String> keysFor(TargetPlatform platform) => [
    ...modifiers.labelsFor(platform),
    keyLabel,
  ];

  String labelFor(TargetPlatform platform) =>
      keysFor(platform).join(_isApplePlatform(platform) ? '' : '+');

  Map<String, Object> toJson() => {
    'physicalKeyId': physicalKeyId,
    'keyLabel': keyLabel,
    'meta': meta,
    'control': control,
    'alt': alt,
    'shift': shift,
  };

  static AppShortcutBinding? tryFromJson(Object? value) {
    if (value is! Map) return null;
    final physicalKeyId = value['physicalKeyId'];
    final keyLabel = value['keyLabel'];
    final meta = value['meta'];
    final control = value['control'];
    final alt = value['alt'];
    final shift = value['shift'];
    if (physicalKeyId is! int ||
        keyLabel is! String ||
        meta is! bool ||
        control is! bool ||
        alt is! bool ||
        shift is! bool) {
      return null;
    }
    final binding = AppShortcutBinding(
      physicalKeyId: physicalKeyId,
      keyLabel: keyLabel,
      meta: meta,
      control: control,
      alt: alt,
      shift: shift,
    );
    return binding.isValid ? binding : null;
  }

  @override
  bool operator ==(Object other) =>
      other is AppShortcutBinding &&
      physicalKeyId == other.physicalKeyId &&
      keyLabel == other.keyLabel &&
      meta == other.meta &&
      control == other.control &&
      alt == other.alt &&
      shift == other.shift;

  @override
  int get hashCode =>
      Object.hash(physicalKeyId, keyLabel, meta, control, alt, shift);
}

Map<AppShortcutCommand, AppShortcutBinding> defaultAppShortcutBindings(
  TargetPlatform platform,
) {
  AppShortcutBinding binding(
    PhysicalKeyboardKey key,
    String label, {
    bool shift = false,
  }) => _platformBinding(platform, key, label, shift: shift);

  return {
    AppShortcutCommand.toggleSidebar: binding(PhysicalKeyboardKey.keyB, 'B'),
    AppShortcutCommand.togglePomo: binding(PhysicalKeyboardKey.keyE, 'E'),
    AppShortcutCommand.toggleTaskDetails: _platformBinding(
      platform,
      PhysicalKeyboardKey.keyB,
      'B',
      alt: true,
    ),
    AppShortcutCommand.toggleTaskDetailsAlternate: binding(
      PhysicalKeyboardKey.keyB,
      'B',
      shift: true,
    ),
    AppShortcutCommand.quickAdd: binding(PhysicalKeyboardKey.keyN, 'N'),
    AppShortcutCommand.browse: binding(PhysicalKeyboardKey.digit1, '1'),
    AppShortcutCommand.search: binding(PhysicalKeyboardKey.digit2, '2'),
    AppShortcutCommand.today: binding(PhysicalKeyboardKey.digit3, '3'),
    AppShortcutCommand.upcoming: binding(PhysicalKeyboardKey.digit4, '4'),
    AppShortcutCommand.focus: binding(PhysicalKeyboardKey.digit5, '5'),
    AppShortcutCommand.focusAlternate: binding(PhysicalKeyboardKey.keyF, 'F'),
    AppShortcutCommand.inbox: binding(PhysicalKeyboardKey.digit6, '6'),
    AppShortcutCommand.priorityMatrix: binding(PhysicalKeyboardKey.digit7, '7'),
    AppShortcutCommand.calendar: binding(
      PhysicalKeyboardKey.digit2,
      '2',
      shift: true,
    ),
    AppShortcutCommand.timeline: binding(PhysicalKeyboardKey.digit8, '8'),
    AppShortcutCommand.kanban: binding(PhysicalKeyboardKey.digit9, '9'),
    AppShortcutCommand.reports: binding(
      PhysicalKeyboardKey.digit0,
      '0',
      shift: true,
    ),
    AppShortcutCommand.settings: binding(
      PhysicalKeyboardKey.digit1,
      '1',
      shift: true,
    ),
  };
}

enum AppZoomCommand { increase, decrease, reset }

Map<AppShortcutBinding, AppZoomCommand> appZoomBindings(
  TargetPlatform platform,
) => {
  _platformBinding(platform, PhysicalKeyboardKey.equal, '='):
      AppZoomCommand.increase,
  _platformBinding(platform, PhysicalKeyboardKey.equal, '+', shift: true):
      AppZoomCommand.increase,
  _platformBinding(platform, PhysicalKeyboardKey.numpadAdd, '+'):
      AppZoomCommand.increase,
  _platformBinding(platform, PhysicalKeyboardKey.minus, '-'):
      AppZoomCommand.decrease,
  _platformBinding(platform, PhysicalKeyboardKey.numpadSubtract, '-'):
      AppZoomCommand.decrease,
  _platformBinding(platform, PhysicalKeyboardKey.digit0, '0'):
      AppZoomCommand.reset,
  _platformBinding(platform, PhysicalKeyboardKey.numpad0, '0'):
      AppZoomCommand.reset,
};

bool isAppZoomBinding(AppShortcutBinding binding, TargetPlatform platform) =>
    appZoomBindings(
      platform,
    ).keys.any((candidate) => candidate.signature == binding.signature);

Map<AppShortcutCommand, AppShortcutBinding> _legacyDefaultBindings(
  TargetPlatform platform,
) => {
  AppShortcutCommand.toggleSidebar: _platformBinding(
    platform,
    PhysicalKeyboardKey.keyB,
    'B',
  ),
  AppShortcutCommand.quickAdd: _platformBinding(
    platform,
    PhysicalKeyboardKey.keyN,
    'N',
  ),
  AppShortcutCommand.search: _platformBinding(
    platform,
    PhysicalKeyboardKey.keyK,
    'K',
  ),
  AppShortcutCommand.today: _platformBinding(
    platform,
    PhysicalKeyboardKey.digit1,
    '1',
  ),
  AppShortcutCommand.inbox: _platformBinding(
    platform,
    PhysicalKeyboardKey.digit2,
    '2',
  ),
  AppShortcutCommand.focus: _platformBinding(
    platform,
    PhysicalKeyboardKey.digit3,
    '3',
  ),
};

AppShortcutBinding _platformBinding(
  TargetPlatform platform,
  PhysicalKeyboardKey key,
  String label, {
  bool shift = false,
  bool alt = false,
}) {
  final apple = _isApplePlatform(platform);
  return AppShortcutBinding(
    physicalKeyId: key.usbHidUsage,
    keyLabel: label,
    meta: apple,
    control: !apple,
    alt: alt,
    shift: shift,
  );
}

bool _isApplePlatform(TargetPlatform platform) =>
    platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;

final shortcutTargetPlatformProvider = Provider<TargetPlatform>(
  (ref) => defaultTargetPlatform,
);

final keyboardShortcutsRepositoryProvider =
    Provider<KeyboardShortcutsRepository>(
      (ref) => LocalKeyboardShortcutsRepository(
        ref.watch(preferencesServiceProvider),
      ),
    );

final keyboardShortcutsProvider =
    NotifierProvider<
      KeyboardShortcutsController,
      Map<AppShortcutCommand, AppShortcutBinding>
    >(KeyboardShortcutsController.new);

final keyboardShortcutsLoadedProvider = FutureProvider<void>((ref) {
  return ref.read(keyboardShortcutsProvider.notifier).load();
});

class KeyboardShortcutsController
    extends Notifier<Map<AppShortcutCommand, AppShortcutBinding>> {
  Future<void>? _loadFuture;

  TargetPlatform get _platform => ref.read(shortcutTargetPlatformProvider);

  @override
  Map<AppShortcutCommand, AppShortcutBinding> build() =>
      Map.unmodifiable(defaultAppShortcutBindings(_platform));

  Future<void> load() => _loadFuture ??= _load();

  Future<void> reload() async {
    await load();
    await _load();
  }

  Future<AppShortcutCommand?> setBinding(
    AppShortcutCommand command,
    AppShortcutBinding binding,
  ) async {
    if (!binding.isValid || isAppZoomBinding(binding, _platform)) {
      throw ArgumentError.value(binding, 'binding', 'Invalid shortcut');
    }
    for (final entry in state.entries) {
      if (entry.key != command && entry.value.signature == binding.signature) {
        return entry.key;
      }
    }
    state = Map.unmodifiable({...state, command: binding});
    await _persist();
    return null;
  }

  Future<void> resetAll() async {
    state = Map.unmodifiable(defaultAppShortcutBindings(_platform));
    await _persist();
  }

  Future<void> _load() async {
    final defaults = defaultAppShortcutBindings(_platform);
    final raw = (await ref.read(keyboardShortcutsRepositoryProvider).read())
        .getOrThrow();
    if (raw == null) {
      if (ref.mounted) state = Map.unmodifiable(defaults);
      return;
    }

    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    final decodedMap = decoded;

    if (_newAppShortcutCommands.every(
      (command) => !decodedMap.containsKey(command.storageKey),
    )) {
      await _loadLegacy(decodedMap, defaults);
      return;
    }

    final loaded = <AppShortcutCommand, AppShortcutBinding>{};
    for (final command in AppShortcutCommand.values) {
      loaded[command] =
          AppShortcutBinding.tryFromJson(decodedMap[command.storageKey]) ??
          defaults[command]!;
    }
    if (!decodedMap.containsKey(AppShortcutCommand.calendar.storageKey)) {
      final used = loaded.entries
          .where((entry) => entry.key != AppShortcutCommand.calendar)
          .map((entry) => entry.value.signature)
          .toSet();
      loaded[AppShortcutCommand.calendar] = [
        for (final alt in [false, true])
          for (final (key, label) in [
            (PhysicalKeyboardKey.digit2, '2'),
            (PhysicalKeyboardKey.digit3, '3'),
            (PhysicalKeyboardKey.digit4, '4'),
            (PhysicalKeyboardKey.digit5, '5'),
            (PhysicalKeyboardKey.digit6, '6'),
            (PhysicalKeyboardKey.digit7, '7'),
            (PhysicalKeyboardKey.digit8, '8'),
            (PhysicalKeyboardKey.digit9, '9'),
          ])
            _platformBinding(_platform, key, label, shift: true, alt: alt),
      ].firstWhere((binding) => !used.contains(binding.signature));
    }
    for (final command in [
      AppShortcutCommand.toggleTaskDetails,
      AppShortcutCommand.toggleTaskDetailsAlternate,
      AppShortcutCommand.focusAlternate,
      AppShortcutCommand.togglePomo,
    ]) {
      if (!decodedMap.containsKey(command.storageKey)) {
        _preserveNewShortcut(loaded, _platform, command);
      }
    }
    if (loaded.values.map((value) => value.signature).toSet().length !=
        AppShortcutCommand.values.length) {
      return;
    }
    // Reserve standard zoom keys while retaining unrelated custom shortcuts.
    final displaced = loaded.keys
        .where((command) => isAppZoomBinding(loaded[command]!, _platform))
        .toList();
    final used = loaded.entries
        .where((entry) => !displaced.contains(entry.key))
        .map((entry) => entry.value.signature)
        .toSet();
    for (final command in displaced) {
      final replacement = [
        defaults[command]!,
        ...defaults.values,
      ].firstWhere((binding) => !used.contains(binding.signature));
      loaded[command] = replacement;
      used.add(replacement.signature);
    }
    if (ref.mounted) state = Map.unmodifiable(loaded);
    if (ref.mounted &&
        (displaced.isNotEmpty ||
            !decodedMap.containsKey(AppShortcutCommand.togglePomo.storageKey) ||
            !decodedMap.containsKey(
              AppShortcutCommand.focusAlternate.storageKey,
            ))) {
      await _persist();
    }
  }

  Future<void> _loadLegacy(
    Map decoded,
    Map<AppShortcutCommand, AppShortcutBinding> defaults,
  ) async {
    final loaded = {...defaults};
    final legacyDefaults = _legacyDefaultBindings(_platform);
    for (final command in _legacyAppShortcutCommands) {
      final candidate = AppShortcutBinding.tryFromJson(
        decoded[command.storageKey],
      );
      if (candidate == null ||
          isAppZoomBinding(candidate, _platform) ||
          candidate.signature == legacyDefaults[command]!.signature) {
        continue;
      }
      final conflictsWithNumberedLayout = loaded.entries.any(
        (entry) =>
            entry.key != command &&
            entry.value.signature == candidate.signature,
      );
      if (!conflictsWithNumberedLayout) {
        loaded[command] = candidate;
      } else {
        for (final detailsCommand in [
          AppShortcutCommand.toggleTaskDetails,
          AppShortcutCommand.toggleTaskDetailsAlternate,
          AppShortcutCommand.focusAlternate,
          AppShortcutCommand.togglePomo,
        ]) {
          if (loaded[detailsCommand]?.signature == candidate.signature) {
            _preserveNewShortcut(loaded, _platform, detailsCommand, candidate);
            loaded[command] = candidate;
            break;
          }
        }
      }
    }
    if (!ref.mounted) return;
    state = Map.unmodifiable(loaded);
    await _persist();
  }

  Future<void> _persist() async {
    (await ref
            .read(keyboardShortcutsRepositoryProvider)
            .write(
              jsonEncode({
                for (final entry in state.entries)
                  entry.key.storageKey: entry.value.toJson(),
              }),
            ))
        .getOrThrow();
  }
}

void _preserveNewShortcut(
  Map<AppShortcutCommand, AppShortcutBinding> bindings,
  TargetPlatform platform,
  AppShortcutCommand command, [
  AppShortcutBinding? incoming,
]) {
  final used = {
    for (final entry in bindings.entries)
      if (entry.key != command) entry.value.signature,
    if (incoming != null) incoming.signature,
  };
  if (!used.contains(bindings[command]!.signature)) return;
  final firstLetter = PhysicalKeyboardKey.keyA.usbHidUsage;
  final letters = command == AppShortcutCommand.focusAlternate
      ? 'FGHIJKLMNOPQRSTUVWXYZ'
      : command == AppShortcutCommand.togglePomo
      ? 'EFGHIJKLMNOPQRSTUVWXYZ'
      : 'BCDEFGHIJKLMNOPQRSTUVWXYZ';
  for (final letter in letters.codeUnits) {
    final candidate = _platformBinding(
      platform,
      PhysicalKeyboardKey.findKeyByCode(firstLetter + letter - 65)!,
      String.fromCharCode(letter),
      alt: command == AppShortcutCommand.toggleTaskDetails,
      shift: true,
    );
    if (!used.contains(candidate.signature)) {
      bindings[command] = candidate;
      return;
    }
  }
}
