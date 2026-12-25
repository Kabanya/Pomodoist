import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadOption, ShadSelect;

import 'package:pomodoist/ui/core/themes/app_theme.dart';

/// A labeled, single-value field. Long choices wrap in the menu even when
/// the closed field only has room for a single line.
class AppChoiceField<T extends Object> extends StatelessWidget {
  const AppChoiceField({
    required this.value,
    required this.choices,
    required this.onChanged,
    this.label,
    this.icon,
    this.textStyle,
    super.key,
  });

  final T value;
  final Map<T, String> choices;
  final ValueChanged<T>? onChanged;
  final String? label;
  final IconData? icon;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onChanged != null;
    final field = ShadSelect<T>(
      // Restore the saved value if an asynchronous change fails.
      key: ValueKey(enabled),
      enabled: enabled,
      initialValue: value,
      minWidth: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      options: [
        for (final entry in choices.entries)
          ShadOption<T>(
            value: entry.key,
            child: Text(entry.value, style: textStyle),
          ),
      ],
      selectedOptionBuilder: (_, selected) {
        final title = choices[selected] ?? '';
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: colors.secondaryText),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  title,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        );
      },
      onChanged: (next) {
        if (next != null) onChanged?.call(next);
      },
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: colors.secondaryText),
        ),
        const SizedBox(height: 4),
        Semantics(label: label, child: field),
      ],
    );
  }
}
