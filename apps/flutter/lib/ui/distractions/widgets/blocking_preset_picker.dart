import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:shadcn_ui/shadcn_ui.dart' as shad;
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/distractions/view_models/blocking_view_model.dart';
import 'package:pomodoist/ui/distractions/view_models/distraction_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_preset_localizations.dart';

class BlockingPresetPicker extends riverpod.ConsumerWidget {
  const BlockingPresetPicker({
    super.key,
    required this.presets,
    required this.current,
    required this.onSelected,
    this.onExpand,
  });

  final List<FocusPresetItem> presets;
  final FocusPresetItem current;
  final ValueChanged<FocusPresetItem>? onSelected;
  final VoidCallback? onExpand;

  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    final l = context.l10n;
    final colors = context.appColors;
    final duration = AppMotion.duration(context, AppMotion.state);
    final text = Theme.of(context).textTheme;
    final expanded = ref.watch(blockingPresetsExpandedProvider);
    final state = ref.watch(distractionViewModelProvider);
    if (onExpand != null) {
      return shad.ShadButton.outline(
        key: const Key('blocking-presets'),
        expands: true,
        height: 48,
        leading: const Icon(shad.LucideIcons.timer, size: 18),
        trailing: const Icon(shad.LucideIcons.chevronDown, size: 16),
        onPressed: onSelected == null ? null : onExpand,
        child: Text(
          '${current.displayName(l)}  ·  ${current.workSeconds ~/ 60} ${l.minutesSuffix}',
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    Widget tile(FocusPresetItem preset) {
      final selected = current.id == preset.id;
      final id = preset.effectiveDistractionProfileId(state.profileId);
      final name = id == null
          ? l.distractionNone
          : state.profiles.where((p) => p.id == id).firstOrNull?.name ??
                l.blockingProfileMissing;
      final rhythm = l.blockingRhythm(
        preset.workSeconds ~/ 60,
        preset.shortBreakSeconds ~/ 60,
        preset.longBreakSeconds ~/ 60,
        preset.intervalsBeforeLongBreak,
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: colors.surface,
          animationDuration: duration,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: selected ? colors.accent : colors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('blocking-preset-${preset.id}'),
            onTap: onSelected == null ? null : () => onSelected!(preset),
            child: Semantics(
              selected: selected,
              button: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preset.displayName(l),
                            style: text.titleSmall,
                          ),
                        ),
                        AnimatedScale(
                          duration: duration,
                          curve: AppMotion.curve,
                          scale: selected ? 1 : 0,
                          child: ExcludeSemantics(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.accentFill,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  shad.LucideIcons.check,
                                  size: 12,
                                  color: colors.onAccent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      label: rhythm,
                      excludeSemantics: true,
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${preset.workSeconds ~/ 60}',
                                  style: AppTheme.monoTextStyle.copyWith(
                                    fontSize: 28,
                                    height: 1.15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primaryText,
                                  ),
                                ),
                                TextSpan(text: ' ${l.minutesSuffix}'),
                              ],
                            ),
                            style: text.bodySmall,
                          ),
                          Tooltip(
                            message: rhythm,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  shad.LucideIcons.coffee,
                                  size: 16,
                                  color: colors.secondaryText,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '${preset.shortBreakSeconds ~/ 60} / ${preset.longBreakSeconds ~/ 60} ${l.minutesSuffix}',
                                    style: text.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          id == null
                              ? shad.LucideIcons.shieldOff
                              : shad.LucideIcons.shield,
                          size: 16,
                          color: colors.secondaryText,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            name,
                            style: text.bodySmall?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final hidden = !expanded && !presets.take(3).contains(current);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final preset in expanded ? presets : presets.take(3)) tile(preset),
        if (presets.length > 3)
          Semantics(
            expanded: expanded,
            child: shad.ShadButton.ghost(
              height: 44,
              expands: true,
              trailing: Icon(
                expanded
                    ? shad.LucideIcons.chevronUp
                    : shad.LucideIcons.chevronDown,
                size: 16,
              ),
              onPressed: ref
                  .read(blockingPresetsExpandedProvider.notifier)
                  .toggle,
              child: Text(
                expanded
                    ? l.blockingCollapsePresets
                    : hidden
                    ? '${l.blockingShowAllPresets} · ${current.displayName(l)}'
                    : l.blockingShowAllPresets,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );
    final resizeDuration = AppMotion.duration(context, AppMotion.panel);
    if (resizeDuration == Duration.zero) return content;
    return AnimatedSize(
      alignment: AlignmentDirectional.topStart,
      duration: resizeDuration,
      curve: AppMotion.curve,
      child: content,
    );
  }
}
