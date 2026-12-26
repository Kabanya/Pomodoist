import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/focus/view_models/android_protection_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_android_controls.dart';

class FocusAndroidShield extends ConsumerWidget {
  const FocusAndroidShield({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(androidBlockingStatusProvider);
    if (status == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final title = l10n.focusBlockingTitle;
    final (icon, tooltip) = switch (status) {
      AndroidBlockingStatus.off => (
        LucideIcons.shieldOff,
        '$title · ${l10n.blockingDisabled}',
      ),
      AndroidBlockingStatus.configured => (
        LucideIcons.shield,
        l10n.distractionTitle,
      ),
      AndroidBlockingStatus.needsAccess => (
        LucideIcons.shieldAlert,
        '$title · ${l10n.focusBlockingNoAccess}',
      ),
      AndroidBlockingStatus.active => (
        LucideIcons.shieldCheck,
        l10n.focusAccessibilityReady,
      ),
    };
    final colors = context.appColors;
    return IconButton(
      key: const Key('focus-android-shield'),
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      color: status == AndroidBlockingStatus.off
          ? colors.secondaryText
          : colors.accent,
      icon: Icon(icon, size: 22),
      onPressed: () => _openSheet(context),
    );
  }

  Future<void> _openSheet(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      side: BorderSide(color: context.appColors.border),
    ),
    backgroundColor: context.appColors.surface,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: .24),
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.duration(context, AppMotion.panel),
      reverseDuration: AppMotion.duration(context, AppMotion.panel),
    ),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.l10n.focusBlockingTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            const FocusAndroidControls.inSheet(),
          ],
        ),
      ),
    ),
  );
}
