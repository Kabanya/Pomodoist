import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show LucideIcons, ShadBorder, ShadButton, ShadDecoration;

import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';

/// Task actions in adaptive panels and suggestions in the inline composer.
class TaskMenuRow extends StatelessWidget {
  const TaskMenuRow({
    required this.leading,
    required this.title,
    required this.onPressed,
    this.trailing,
    this.destructive = false,
    this.checked,
    this.highlighted = false,
    this.canRequestFocus = true,
    super.key,
  });

  final Widget leading;
  final String title;
  final Widget? trailing;
  final VoidCallback onPressed;
  final bool destructive;
  final bool? checked;
  final bool highlighted;
  final bool canRequestFocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foreground = destructive ? colors.error : colors.primaryText;
    return Semantics(
      checked: checked,
      selected: highlighted ? true : null,
      child: ShadButton.ghost(
        height: 0,
        expands: true,
        canRequestFocus: canRequestFocus,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        backgroundColor: checked == true
            ? colors.accentTint
            : highlighted
            ? colors.surfaceHover
            : Colors.transparent,
        hoverBackgroundColor: colors.surfaceHover,
        foregroundColor: foreground,
        hoverForegroundColor: foreground,
        pressedForegroundColor: foreground,
        onPressed: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              IconTheme(
                data: IconThemeData(
                  size: 18,
                  color: destructive ? colors.error : colors.secondaryText,
                ),
                child: leading,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, textAlign: TextAlign.start)),
              if (checked != null) ...[
                const SizedBox(width: 8),
                Icon(
                  checked! ? LucideIcons.squareCheck : LucideIcons.square,
                  size: 18,
                  color: checked! ? colors.accent : colors.secondaryText,
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Flexible(child: trailing!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class TaskPriorityOption extends StatelessWidget {
  const TaskPriorityOption({
    required this.priority,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final int priority;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final number = priority;
    final color = colors
        .quickAddStyle(
          colors.quickAddTokenColor(
            QuickAddTokenKind.priority,
            priority: number,
          ),
        )
        .color!;
    final subtitle = switch (number) {
      1 => l10n.priorityUrgent,
      2 => l10n.priorityHigh,
      3 => l10n.priorityNormal,
      _ => l10n.priorityLow,
    };
    final tint = colors.quickAddBackground(color);
    return Semantics(
      selected: selected,
      child: ShadButton.ghost(
        onPressed: onPressed,
        height: 0,
        expands: true,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        foregroundColor: colors.primaryText,
        hoverForegroundColor: colors.primaryText,
        pressedForegroundColor: colors.primaryText,
        backgroundColor: selected ? tint : Colors.transparent,
        hoverBackgroundColor: colors.quickAddBackground(
          color,
          emphasized: true,
        ),
        pressedBackgroundColor: colors.quickAddBackground(
          color,
          emphasized: true,
        ),
        decoration: ShadDecoration(
          border: ShadBorder.all(
            color: selected ? color : Colors.transparent,
            width: 1,
            radius: BorderRadius.circular(8),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.quickAddBorder(color)),
                ),
                child: Icon(LucideIcons.flag, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.priority(number),
                      textAlign: TextAlign.start,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      subtitle,
                      textAlign: TextAlign.start,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.quickAddBackground(color, emphasized: true),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'P$number',
                    style: Theme.of(context).textTheme.labelMedium!
                        .merge(AppTheme.monoTextStyle)
                        .copyWith(color: color),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 18,
                child: selected
                    ? Icon(LucideIcons.check, color: color, size: 18)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
