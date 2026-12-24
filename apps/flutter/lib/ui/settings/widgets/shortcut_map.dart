import 'package:flutter/material.dart';
import 'package:pomodoist/domain/models/settings/app_shortcut.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/compact_shell_layout.dart';
import 'package:pomodoist/ui/core/widgets/shortcut_hints.dart';
import 'package:pomodoist/ui/settings/view_models/shortcut_directory.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons, ShadButton;

class ShortcutMap extends StatelessWidget {
  const ShortcutMap({
    super.key,
    required this.directory,
    required this.platform,
    required this.selected,
    required this.showAll,
    required this.onToggleAll,
    required this.onSelect,
    required this.onRecord,
  });

  final ShortcutDirectory directory;
  final TargetPlatform platform;
  final AppShortcutCommand selected;
  final bool showAll;
  final VoidCallback onToggleAll;
  final ValueChanged<AppShortcutCommand> onSelect;
  final ValueChanged<AppShortcutCommand> onRecord;

  ShortcutModifiers get modifier => directory.bindings[selected]!.modifiers;

  String _modifierLabel(ShortcutModifiers value) =>
      value.labelsFor(platform).join(' + ');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final groups = directory.groups(showAll ? null : modifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toolbar(context),
        if (!showAll) ...[
          const SizedBox(height: 20),
          _numbers(context),
          const SizedBox(height: 24),
          _preview(context),
        ],
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 12),
        Text(
          showAll
              ? l10n.settingsShortcutsAllCommands
              : l10n.settingsShortcutsByModifier(_modifierLabel(modifier)),
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _CommandColumns(
          rows: [
            for (final entry in groups.entries)
              Wrap(
                key: Key('shortcut-row-${entry.key.storageKey}'),
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelect(entry.value.first),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: _targetHeight(context),
                      ),
                      child: Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          appShortcutLabel(l10n, entry.key),
                          style: text.bodyLarge,
                        ),
                      ),
                    ),
                  ),
                  _bindings(context, entry.value),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Wrap(
          spacing: 20,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.settingsShortcutsModifier,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<ShortcutModifiers>(
                emptySelectionAllowed: showAll,
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  backgroundColor: colors.surface,
                  foregroundColor: colors.primaryText,
                  selectedBackgroundColor: colors.accentFill,
                  selectedForegroundColor: colors.onAccent,
                  side: BorderSide(color: colors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                segments: [
                  for (final value in directory.modifiers)
                    ButtonSegment(
                      value: value,
                      label: Text(
                        _modifierLabel(value),
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                ],
                selected: {if (!showAll) modifier},
                onSelectionChanged: (values) {
                  if (values.isNotEmpty) {
                    onSelect(directory.initialCommand(values.single));
                  }
                },
              ),
            ),
          ],
        ),
        Semantics(
          selected: showAll,
          child: ShadButton.ghost(
            key: const Key('shortcuts-all-commands'),
            onPressed: onToggleAll,
            backgroundColor: showAll ? colors.accentTint : null,
            leading: const Icon(LucideIcons.list, size: 20),
            height: 0,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Flexible(child: Text(l10n.settingsShortcutsAllCommands)),
          ),
        ),
      ],
    );
  }

  Widget _numbers(BuildContext context) {
    final assigned = directory.numberRow(modifier);
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(28) / 28;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gap = width >= 840 ? 12.0 : 8.0;
        final count = width >= 10 * (48 * scale + gap) - gap ? 10 : 5;
        final keyWidth = ((width - gap * (count - 1)) / count).clamp(
          48.0,
          double.infinity,
        );
        return Wrap(
          textDirection: TextDirection.ltr,
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (index, key) in ShortcutDirectory.digits.indexed)
              Builder(
                builder: (context) {
                  final command = assigned[key];
                  final active = command == selected;
                  final digit = (index + 1) % 10;
                  final label = command == null
                      ? null
                      : appShortcutLabel(context.l10n, command);
                  return Semantics(
                    selected: active,
                    label: label,
                    child: OutlinedButton(
                      key: Key('shortcut-digit-$digit'),
                      onPressed: command == null
                          ? null
                          : () => onSelect(command),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.standard,
                        minimumSize: Size(
                          keyWidth,
                          (keyWidth * .86).clamp(48.0, 80.0),
                        ),
                        maximumSize: Size(keyWidth, double.infinity),
                        padding: EdgeInsets.zero,
                        animationDuration: AppMotion.duration(
                          context,
                          AppMotion.hover,
                        ),
                        backgroundColor: active
                            ? colors.accentFill
                            : colors.surface,
                        disabledBackgroundColor: colors.surfaceTint,
                        foregroundColor: active
                            ? colors.onAccent
                            : colors.primaryText,
                        disabledForegroundColor: colors.mutedText,
                        textStyle: text.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(
                          color: active ? colors.accentFill : colors.border,
                        ),
                      ),
                      child: Text('$digit'),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _preview(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final action = selected.primary;
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_actionIcon(action), size: 24),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            appShortcutLabel(l10n, action),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
    final bindings = _bindings(
      context,
      directory.groups()[action]!,
      preview: true,
    );
    final edit = ShadButton.outline(
      key: const Key('shortcut-edit-selected'),
      onPressed: () => onRecord(selected),
      leading: const Icon(LucideIcons.pencil, size: 16),
      height: 0,
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: _targetHeight(context) == 48 ? 14 : 8,
      ),
      child: Flexible(child: Text(l10n.settingsShortcutsEdit)),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.appColors.surfaceTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <
              720 * MediaQuery.textScalerOf(context).scale(14) / 14) {
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [title, bindings, edit],
            );
          }
          return Row(
            children: [
              Expanded(child: title),
              Expanded(child: Center(child: bindings)),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: edit,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bindings(
    BuildContext context,
    List<AppShortcutCommand> commands, {
    bool preview = false,
  }) {
    return Wrap(
      spacing: preview ? 12 : 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, command) in commands.indexed) ...[
          if (index != 0)
            Text(
              preview ? context.l10n.settingsShortcutsOr : '/',
              style: TextStyle(color: context.appColors.secondaryText),
            ),
          ShortcutBindingButton(
            key: Key(
              'shortcut-${preview ? "preview" : "binding"}-${command.storageKey}',
            ),
            title: appShortcutLabel(context.l10n, command),
            label: directory.bindings[command]!.labelFor(platform),
            keys: directory.bindings[command]!.keysFor(platform),
            onPressed: () => onRecord(command),
          ),
        ],
      ],
    );
  }
}

double _targetHeight(BuildContext context) =>
    MediaQuery.sizeOf(context).width < compactShellBreakpoint ? 48 : 40;

class ShortcutBindingButton extends StatelessWidget {
  const ShortcutBindingButton({
    super.key,
    required this.title,
    required this.label,
    required this.keys,
    required this.onPressed,
  });

  final String title;
  final String label;
  final List<String> keys;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: '$title, $label',
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: BoxConstraints(
              minHeight: _targetHeight(context),
              minWidth: 48,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Center(
              heightFactor: 1,
              widthFactor: 1,
              child: Opacity(
                opacity: onPressed == null ? .5 : 1,
                child: Wrap(
                  textDirection: TextDirection.ltr,
                  spacing: 4,
                  runSpacing: 4,
                  children: [for (final key in keys) ShortcutKeycap(key)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommandColumns extends StatelessWidget {
  const _CommandColumns({required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final available = (constraints.maxWidth / (300 * scale)).floor().clamp(
        1,
        3,
      );
      final count = ((rows.length + 1) ~/ 2).clamp(1, available);
      final perColumn = (rows.length / count).ceil();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Container(
                decoration: i == 0
                    ? null
                    : BoxDecoration(
                        border: BorderDirectional(
                          start: BorderSide(color: context.appColors.border),
                        ),
                      ),
                padding: EdgeInsetsDirectional.only(
                  start: i == 0 ? 0 : 16,
                  end: i == count - 1 ? 0 : 16,
                ),
                child: SettingsGroup(
                  children: rows.skip(i * perColumn).take(perColumn).toList(),
                ),
              ),
            ),
        ],
      );
    },
  );
}

IconData _actionIcon(AppShortcutCommand command) => switch (command) {
  AppShortcutCommand.browse => LucideIcons.layoutGrid,
  AppShortcutCommand.search => LucideIcons.search,
  AppShortcutCommand.today => LucideIcons.calendarCheck,
  AppShortcutCommand.upcoming => LucideIcons.calendarDays,
  AppShortcutCommand.focus ||
  AppShortcutCommand.focusAlternate => LucideIcons.timer,
  AppShortcutCommand.inbox => LucideIcons.inbox,
  AppShortcutCommand.priorityMatrix => LucideIcons.grid2x2,
  AppShortcutCommand.calendar => LucideIcons.calendarRange,
  AppShortcutCommand.timeline => LucideIcons.chartNoAxesGantt,
  AppShortcutCommand.kanban => LucideIcons.columns3,
  AppShortcutCommand.reports => LucideIcons.chartNoAxesColumnIncreasing,
  AppShortcutCommand.settings => LucideIcons.settings2,
  AppShortcutCommand.toggleSidebar => LucideIcons.panelLeft,
  AppShortcutCommand.toggleTaskDetails ||
  AppShortcutCommand.toggleTaskDetailsAlternate => LucideIcons.panelRight,
  AppShortcutCommand.quickAdd => LucideIcons.plus,
  AppShortcutCommand.togglePomo => LucideIcons.power,
};
