import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:shadcn_ui/shadcn_ui.dart' as shad;
import 'package:pomodoist/ui/billing/view_models/billing_view_model.dart';
import 'package:pomodoist/ui/billing/widgets/launch_offer_paywall.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/distractions/view_models/blocking_view_model.dart';
import 'package:pomodoist/ui/distractions/view_models/distraction_view_model.dart';
import 'package:pomodoist/ui/distractions/widgets/distraction_settings.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';

Future<void> showBlockingPaywall(BuildContext context) => showDialog<void>(
  context: context,
  animationStyle: AnimationStyle(
    duration: AppMotion.duration(context, AppMotion.popup),
  ),
  builder: (ctx) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: LaunchOfferPaywall(
          compact: true,
          showPlansWhenActive: true,
          onClose: () => Navigator.pop(ctx),
        ),
      ),
    ),
  ),
);

class BlockingDevices extends riverpod.ConsumerWidget {
  const BlockingDevices({super.key, this.onOpen});
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    final state = ref.watch(distractionViewModelProvider);
    final l = context.l10n;
    final editor = ref.watch(blockingViewModelProvider);
    final vm = ref.read(blockingViewModelProvider.notifier);
    final busy = editor.saving;
    final now = DateTime.now();
    final chromeStatuses = state.devices
        .where((device) => device['platform'] == 'chrome')
        .map(
          (device) => distractionDeviceStatus(
            device,
            revision: state.sessionRevision,
            now: now,
          ),
        )
        .toList();

    final connected = chromeStatuses.any((s) => s.connected);
    final applied = state.active && chromeStatuses.any((s) => s.applied);
    if (onOpen != null) {
      final colors = context.appColors;
      Widget status(
        Widget icon,
        String title, {
        bool enabled = false,
        Key? key,
      }) => shad.ShadButton.ghost(
        key: key,
        height: 44,
        onPressed: busy ? null : onOpen,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        leading: icon,
        child: Flexible(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  enabled &&
                      themeContrastRatio(colors.success, colors.canvas) >= 4.5
                  ? colors.success
                  : colors.secondaryText,
            ),
          ),
        ),
      );
      return Wrap(
        spacing: 12,
        alignment: WrapAlignment.spaceBetween,
        children: [
          status(
            Icon(
              state.nativeApplied
                  ? shad.LucideIcons.shieldCheck
                  : shad.LucideIcons.copy,
              size: 16,
              color: state.nativeApplied
                  ? colors.success
                  : colors.secondaryText,
            ),
            state.nativeApplied
                ? l.distractionNativeApplied
                : !state.nativeSupported
                ? l.distractionNativeUnavailable
                : state.discovery
                ? l.distractionNativeReady
                : l.distractionDiscovery,
            enabled: state.nativeApplied,
          ),
          status(
            shad.SvgPicture.asset(
              'assets/branding/chrome-logo.svg',
              width: 16,
              height: 16,
            ),
            applied
                ? l.focusWebsiteApplied('Chrome')
                : connected
                ? l.focusWebsiteConnected('Chrome')
                : 'Chrome · ${l.distractionDisconnected}',
            enabled: applied,
          ),
          status(
            Icon(
              shad.LucideIcons.settings2,
              size: 16,
              color: colors.secondaryText,
            ),
            l.navSettings,
            key: const Key('blocking-devices'),
          ),
        ],
      );
    }
    final commands = ref.watch(distractionCommandsProvider)!;
    final billing = ref.watch(billingViewModelProvider);
    final automaticAction = automaticCategoryAction(billing, true);
    Widget protectionRow({
      required Widget icon,
      required String title,
      required String subtitle,
      required bool enabled,
    }) {
      final colors = context.appColors;
      final tint = enabled
          ? Color.alphaBlend(
              colors.success.withValues(alpha: .12),
              colors.canvas,
            )
          : colors.surfaceTint;
      final statusColor = enabled ? colors.success : colors.secondaryText;
      return MergeSemantics(
        child: SettingsRow(
          leading: icon,
          title: title,
          subtitle: subtitle,
          controlWidth: MediaQuery.textScalerOf(
            context,
          ).scale(156).clamp(156.0, 280.0),
          control: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: tint,
                shape: const StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        enabled
                            ? shad.LucideIcons.circleCheck
                            : shad.LucideIcons.circlePause,
                        size: 20,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        enabled ? l.blockingEnabled : l.blockingDisabled,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: themeContrastRatio(statusColor, tint) >= 4.5
                              ? statusColor
                              : colors.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        protectionRow(
          icon: Icon(
            shad.LucideIcons.copy,
            size: 32,
            color: context.appColors.secondaryText,
          ),
          title: l.blockingApps,
          subtitle:
              state.nativeReason ??
              (state.nativeApplied
                  ? l.distractionNativeApplied
                  : state.nativeSupported
                  ? l.distractionNativeReady
                  : l.distractionNativeUnavailable),
          enabled: state.nativeApplied,
        ),
        Divider(height: 1, color: context.appColors.border),
        protectionRow(
          icon: shad.SvgPicture.asset(
            'assets/branding/chrome-logo.svg',
            width: 32,
            height: 32,
          ),
          title: 'Google Chrome',
          subtitle:
              '${l.distractionChrome} · ${connected ? l.distractionConnected : l.distractionDisconnected}',
          enabled: applied,
        ),
        SettingsRow(
          title: l.distractionChrome,
          subtitle: state.pairingCode == null
              ? l.distractionPairDescription
              : l.distractionPairCode(state.pairingCode!, state.bridgePort),
          control: shad.ShadButton.outline(
            height: 48,
            onPressed: busy ? null : () => unawaited(vm.save(commands.pair)),
            child: Text(l.distractionPair),
          ),
        ),
        SettingsRow(
          title: l.distractionDiscovery,
          subtitle: l.distractionDiscoveryPrivacy,
          controlWidth: 48,
          control: Semantics(
            label: l.distractionDiscovery,
            child: shad.ShadSwitch(
              value: state.discovery,
              onChanged: busy
                  ? null
                  : (v) => unawaited(
                      vm.save(() => commands.configure(discovery: v)),
                    ),
            ),
          ),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          expansionAnimationStyle: AnimationStyle(
            duration: AppMotion.duration(context, AppMotion.panel),
            curve: AppMotion.curve,
          ),
          title: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(
                state.local
                    ? l.distractionLocal
                    : state.online
                    ? l.distractionShared
                    : l.distractionOffline,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                l.blockingDeviceDetails,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          children: [
            SettingsRow(
              title: l.distractionAttempts,
              subtitle: l.distractionAttemptsPrivacy,
              controlWidth: 48,
              control: Semantics(
                label: l.distractionAttempts,
                child: shad.ShadSwitch(
                  value: state.collectAttempts,
                  onChanged: busy
                      ? null
                      : (v) => unawaited(
                          vm.save(() => commands.configure(collectAttempts: v)),
                        ),
                ),
              ),
            ),
            for (final device in state.devices)
              DistractionDeviceCoverage(
                device: device,
                revision: state.sessionRevision,
              ),
            if (state.conflict) ...[
              Text(l.distractionConflict),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  shad.ShadButton.outline(
                    onPressed: busy
                        ? null
                        : () => unawaited(vm.save(commands.joinShared)),
                    child: Text(l.distractionJoinShared),
                  ),
                  shad.ShadButton.outline(
                    onPressed: busy
                        ? null
                        : () => unawaited(vm.save(commands.finishLocal)),
                    child: Text(l.distractionFinishLocal),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Divider(color: context.appColors.border),
        Row(
          children: [
            Expanded(
              child: Text(
                l.distractionAutomatic,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Chip(
              label: Text(l.settingsPlanPro),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 12),
            Semantics(
              label: l.distractionAutomatic,
              child: shad.ShadSwitch(
                value: state.automatic,
                onChanged:
                    busy || automaticAction == AutomaticCategoryAction.wait
                    ? null
                    : (v) {
                        if (v &&
                            automaticAction ==
                                AutomaticCategoryAction.paywall) {
                          unawaited(showBlockingPaywall(context));
                          return;
                        }
                        unawaited(
                          vm.save(() => commands.configure(automatic: v)),
                        );
                      },
              ),
            ),
          ],
        ),
        Text(l.distractionAutomaticDescription),
        if (automaticAction == AutomaticCategoryAction.wait) ...[
          if (billing.loading) const LinearProgressIndicator(minHeight: 2),
          if (billing.error != null)
            shad.ShadButton.ghost(
              onPressed: () =>
                  ref.read(billingViewModelProvider.notifier).reload(),
              child: Text(l.commonRetry),
            ),
        ],
      ],
    );
  }
}
