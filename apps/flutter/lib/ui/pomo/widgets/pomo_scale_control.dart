import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/pomo/view_models/pomo_controller.dart';

/// Shared live draft and commit behavior in the main settings and utility panel.
class PomoScaleControl extends ConsumerWidget {
  const PomoScaleControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (scale, limitedScale) = ref.watch(
      pomoControllerProvider.select((c) => (c.scale, c.limitedScale)),
    );
    final c = ref.read(pomoControllerProvider);
    final l = context.l10n;
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final percent = (scale * 100).round();
    final limit = limitedScale == null ? null : (limitedScale * 100).round();
    final nearestStep = (percent / 5).round() * 5;
    final buttonStyle = IconButton.styleFrom(
      minimumSize: const Size.square(44),
      foregroundColor: colors.primaryText,
      backgroundColor: colors.surfaceTint,
      disabledBackgroundColor: colors.surfaceTint,
      side: BorderSide(color: colors.border),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(l.pomoSize, style: text.titleMedium)),
            if (limit != null && limit < percent)
              Tooltip(
                message: l.pomoSizeEffective(limit),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.monitor,
                      size: 16,
                      color: colors.secondaryText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$limit%',
                      style: text.bodySmall?.merge(AppTheme.monoTextStyle),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            Container(
              constraints: const BoxConstraints(minWidth: 64),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors.accentTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$percent%',
                textAlign: TextAlign.center,
                style: text.labelLarge
                    ?.merge(AppTheme.monoTextStyle)
                    .copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            IconButton(
              style: buttonStyle,
              tooltip: l.pomoSizeDecrease,
              onPressed: percent <= 25
                  ? null
                  : () => unawaited(c.changeScale((nearestStep - 5) / 100)),
              icon: const Icon(LucideIcons.minus, size: 20),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: colors.accent,
                  inactiveTrackColor: colors.border,
                  thumbColor: colors.accent,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 20,
                  ),
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                ),
                child: Slider(
                  min: .25,
                  max: 2.5,
                  divisions: 45,
                  value: scale,
                  semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                  onChanged: c.previewScale,
                  onChangeEnd: (_) => unawaited(c.commitScale()),
                ),
              ),
            ),
            IconButton(
              style: buttonStyle,
              tooltip: l.pomoSizeIncrease,
              onPressed: percent >= 250
                  ? null
                  : () => unawaited(c.changeScale((nearestStep + 5) / 100)),
              icon: const Icon(LucideIcons.plus, size: 20),
            ),
          ],
        ),
        Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: colors.primaryText,
              disabledForegroundColor: colors.mutedText,
              minimumSize: const Size(0, 40),
            ),
            onPressed: percent == 100
                ? null
                : () => unawaited(c.changeScale(1)),
            icon: const Icon(LucideIcons.rotateCcw, size: 16),
            label: Text(l.pomoSizeReset),
          ),
        ),
      ],
    );
  }
}
