import 'package:pomodoist/ui/core/widgets/app_choice_field.dart';
import 'package:pomodoist/ui/focus/view_models/android_protection_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_android_controls.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show ShadButton, ShadSwitch, LucideIcons;
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/ui/billing/view_models/billing_view_model.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/widgets/compact_shell_layout.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/distractions/view_models/blocking_view_model.dart';
import 'package:pomodoist/ui/distractions/view_models/distraction_view_model.dart';
import 'package:pomodoist/ui/distractions/widgets/distraction_settings.dart';
import 'package:pomodoist/ui/focus/view_models/focus_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_preset_localizations.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';
import 'package:pomodoist/ui/distractions/widgets/blocking_preset_picker.dart';
import 'package:pomodoist/ui/distractions/widgets/blocking_devices.dart';
import 'package:pomodoist/ui/distractions/widgets/blocking_rules.dart';

enum _Panel { overview, presets, profiles, block, allow, behavior, devices }

class BlockingScreen extends ConsumerStatefulWidget {
  const BlockingScreen({super.key});

  @override
  ConsumerState<BlockingScreen> createState() => _BlockingScreenState();
}

class _BlockingScreenState extends ConsumerState<BlockingScreen> {
  _Panel panel = _Panel.overview;
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _open(_Panel next) {
    setState(() => panel = next);
    if (scroll.hasClients && scroll.offset > 0) {
      final duration = AppMotion.duration(context, AppMotion.popup);
      if (duration == Duration.zero) {
        scroll.jumpTo(0);
      } else {
        scroll.animateTo(0, duration: duration, curve: AppMotion.curve);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = ref.watch(mobileBlockingEditorProvider);
    final state = ref.watch(distractionViewModelProvider);
    final l = context.l10n;
    final android = ref.watch(androidProtectionAvailableProvider);
    final title = CompactShellHeading.isShown(context)
        ? null
        : Semantics(
            container: true,
            header: true,
            headingLevel: 1,
            child: Text(
              l.blockingTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          );
    if (!state.available) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(usesCompactMobileLayout(context) ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[title, const SizedBox(height: 8)],
            if (android)
              const FocusAndroidControls()
            else
              Text(
                l.distractionNativeUnavailable,
                style: TextStyle(color: context.appColors.secondaryText),
              ),
            const SizedBox(height: 24),
            Align(
              alignment: android
                  ? Alignment.center
                  : AlignmentDirectional.centerStart,
              child: MergeSemantics(
                child: ShadButton.outline(
                  height: 48,
                  onPressed: () => context.go('/focus'),
                  child: Text(l.openFocus),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final focus = ref.watch(focusViewModelProvider);
    final editor = ref.watch(blockingViewModelProvider);
    final vm = ref.read(blockingViewModelProvider.notifier);
    final commands = ref.watch(distractionCommandsProvider)!;
    final preset = selectedFocusPresetOrDefault(
      focus.presets,
      editor.selectedPresetId,
    );
    final profileId = preset?.effectiveDistractionProfileId(state.profileId);
    final profile = state.profiles.where((p) => p.id == profileId).firstOrNull;
    final missing = profileId != null && profile == null;
    final active = focus.run != null || (!mobile && state.active);
    final busy = editor.saving;
    final usedBy = focus.presets.where(
      (p) => p.effectiveDistractionProfileId(state.profileId) == profileId,
    );

    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final secondary = text.bodyMedium?.copyWith(color: colors.secondaryText);
    final scope = l.blockingSharedPresets(
      usedBy.map((p) => p.displayName(l)).join(', '),
    );
    void close() => _open(_Panel.overview);

    Future<void> classify(ResourceAssignment resource) async {
      final action = automaticCategoryAction(
        ref.read(billingViewModelProvider),
        true,
      );
      if (action == AutomaticCategoryAction.wait) {
        throw StateError(l.settingsSubscriptionError);
      }
      if (action == AutomaticCategoryAction.paywall) {
        await showBlockingPaywall(context);
        return;
      }
      await commands.classify(resource);
    }

    Future<void> resources() => showDialog<void>(
      context: context,
      animationStyle: AnimationStyle(
        duration: AppMotion.duration(context, AppMotion.popup),
      ),
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 760,
            maxHeight: MediaQuery.sizeOf(ctx).height * .85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ShadButton.ghost(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l.commonClose),
                  ),
                ),
                DistractionResources(profileId: profileId, classify: classify),
              ],
            ),
          ),
        ),
      ),
    );

    Widget picker({bool compact = false}) => BlockingPresetPicker(
      presets: focus.presets,
      current: preset!,
      onExpand: compact ? () => _open(_Panel.presets) : null,
      onSelected: busy
          ? null
          : (item) {
              vm.selectPreset(item.id);
              close();
            },
    );

    Widget profiles() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final option in [...state.profiles, null])
          Semantics(
            selected: option?.id == profileId,
            button: true,
            child: InkWell(
              onTap: busy
                  ? null
                  : () async {
                      if (await vm.setProfile(preset!.id, option?.id) &&
                          mounted) {
                        close();
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      option == null
                          ? LucideIcons.shieldOff
                          : LucideIcons.shield,
                      size: 18,
                      color: colors.secondaryText,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(option?.name ?? l.distractionNone)),
                    if (option?.id == profileId)
                      Icon(LucideIcons.check, size: 20, color: colors.accent),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ShadButton.outline(
              height: 48,
              leading: const Icon(LucideIcons.plus, size: 16),
              onPressed: busy
                  ? null
                  : () => showDistractionProfileEditor(context, ref),
              child: Text(l.distractionAddProfile),
            ),
            if (profile != null)
              ShadButton.ghost(
                height: 48,
                onPressed: busy
                    ? null
                    : () => showDistractionProfileEditor(context, ref, profile),
                child: Text(l.distractionEditProfile),
              ),
            if (profile == null)
              ShadButton.ghost(
                height: 48,
                onPressed: busy ? null : resources,
                child: Text(l.distractionResources),
              ),
          ],
        ),
      ],
    );

    Widget overview() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: const Key('blocking-profile'),
          onTap: busy ? null : () => _open(_Panel.profiles),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  profile == null ? LucideIcons.shieldOff : LucideIcons.shield,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    profile == null
                        ? (missing ? l.distractionProfile : l.distractionNone)
                        : l.blockingProfileName(profile.name),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  LucideIcons.chevronDown,
                  size: 16,
                  color: colors.secondaryText,
                ),
              ],
            ),
          ),
        ),
        if (active) Text(l.distractionBeforeStart, style: secondary),
        if (missing) ...[
          Text(l.blockingProfileMissing, style: TextStyle(color: colors.error)),
          ShadButton.ghost(
            height: 44,
            onPressed: busy ? null : () => vm.save(commands.reload),
            child: Text(l.commonRetry),
          ),
        ] else if (profile == null) ...[
          const SizedBox(height: 8),
          Text(l.blockingDescription, style: secondary),
          const SizedBox(height: 16),
          ShadButton.outline(
            height: 48,
            onPressed: busy ? null : () => _open(_Panel.profiles),
            child: Text(l.blockingChooseProfile),
          ),
        ] else ...[
          Text(scope, style: secondary),
          BlockingRules(
            profile: profile,
            onAdd: (action) =>
                _open(action == 'block' ? _Panel.block : _Panel.allow),
          ),
          const SizedBox(height: 24),
          Divider(height: 1, color: colors.border),
          _BehaviorSummary(
            profile: profile,
            preset: preset!,
            onPressed: busy ? null : () => _open(_Panel.behavior),
          ),
        ],
      ],
    );

    Widget content() {
      if (panel == _Panel.overview && preset != null) return overview();
      if (panel != _Panel.devices && preset == null) return Text(l.noPreset);
      final (title, body) = switch (panel) {
        _Panel.presets => (l.preset, picker()),
        _Panel.profiles => (l.distractionProfile, profiles()),
        _Panel.devices => (l.blockingDevices, const BlockingDevices()),
        _Panel.block || _Panel.allow when profile != null => (
          panel == _Panel.allow ? l.blockingWhatToKeep : l.blockingWhatToClose,
          BlockingAddRules(
            profile: profile,
            allow: panel == _Panel.allow,
            onResources: resources,
          ),
        ),
        _Panel.behavior when profile != null => (
          l.blockingBehavior,
          _Behavior(profile: profile, active: active, preset: preset!),
        ),
        _ => (l.distractionProfile, profiles()),
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleLarge)),
              IconButton(
                tooltip: l.commonClose,
                onPressed: close,
                icon: const Icon(LucideIcons.x, size: 18),
              ),
            ],
          ),
          if (profile != null &&
              const {
                _Panel.block,
                _Panel.allow,
                _Panel.behavior,
              }.contains(panel))
            Text(scope, style: secondary),
          const SizedBox(height: 12),
          body,
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ShadButton.outline(
              height: 44,
              onPressed: close,
              child: Text(l.commonDone),
            ),
          ),
        ],
      );
    }

    final detail = CallbackShortcuts(
      bindings: {
        if (panel != _Panel.overview)
          const SingleActivator(LogicalKeyboardKey.escape): close,
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((commands, panel, preset?.id, profileId)),
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.duration(context, AppMotion.state),
          curve: AppMotion.curve,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 4 * (1 - value)),
              child: child,
            ),
          ),
          child: content(),
        ),
      ),
    );

    final start = ShadButton(
      height: 48,
      leading: Icon(active ? LucideIcons.timer : LucideIcons.play, size: 16),
      enabled:
          !busy &&
          (active ||
              (preset != null &&
                  !missing &&
                  !focus.loading &&
                  focus.loadError == null)),
      onPressed: () async {
        if (active) {
          context.go('/focus');
          return;
        }
        final started = await vm.save(
          () => ref.read(focusViewModelProvider.notifier).startFocus(preset!),
        );
        if (started && context.mounted) context.go('/focus');
      },
      child: Flexible(
        child: Text(active ? l.blockingCurrentFocus : l.startFocus),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720 && panel != _Panel.presets;
        return SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.all(wide ? 32 : 16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: title == null
                        ? WrapAlignment.end
                        : WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [?title, start],
                  ),
                  SizedBox(
                    height: 24,
                    child: busy || focus.loading
                        ? Center(
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              semanticsLabel: busy ? l.blockingSaving : null,
                            ),
                          )
                        : null,
                  ),
                  if (editor.error != null)
                    Text(
                      editor.error!,
                      style: TextStyle(color: context.appColors.error),
                    ),
                  if (state.error != null)
                    Text(
                      state.error!,
                      style: TextStyle(color: context.appColors.error),
                    ),
                  if (focus.loadError != null)
                    Text(
                      '${focus.loadError}',
                      style: TextStyle(color: context.appColors.error),
                    ),

                  if (state.error != null && mobile && !missing)
                    ShadButton.ghost(
                      onPressed: busy ? null : () => vm.save(commands.reload),
                      child: Text(l.commonRetry),
                    ),
                  if (wide && preset != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: (constraints.maxWidth * .25).clamp(204, 248),
                          child: picker(),
                        ),
                        const SizedBox(width: 32),
                        Expanded(child: detail),
                      ],
                    )
                  else ...[
                    if (preset != null && panel != _Panel.presets) ...[
                      picker(compact: true),
                      const SizedBox(height: 16),
                    ],
                    if (!focus.loading || preset != null) detail,
                  ],
                  if (panel != _Panel.devices) ...[
                    const SizedBox(height: 20),
                    Divider(height: 1, color: colors.border),
                    const SizedBox(height: 12),
                    if (android) ...[
                      Text(l.blockingOnDevice, style: text.titleSmall),
                      const FocusAndroidControls.inSheet(),
                    ] else if (mobile)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.info,
                            size: 16,
                            color: colors.secondaryText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l.blockingMobile, style: secondary),
                          ),
                        ],
                      )
                    else
                      BlockingDevices(onOpen: () => _open(_Panel.devices)),
                    if (mobile && !active)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ShadButton.ghost(
                          height: 44,
                          onPressed: busy ? null : () => context.go('/focus'),
                          child: Text(l.openFocus),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BehaviorSummary extends StatelessWidget {
  const _BehaviorSummary({
    required this.profile,
    required this.preset,
    required this.onPressed,
  });
  final DistractionProfile profile;
  final FocusPresetItem preset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final phases = [
      l.navFocus,
      if (preset.allowPause && (profile.blockOnPause || preset.strictMode))
        l.pause,
      if (profile.blockOnShortBreak) l.shortBreak,
      if (profile.blockOnLongBreak) l.longBreak,
    ];
    final colors = context.appColors;
    return InkWell(
      key: const Key('blocking-behavior'),
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(LucideIcons.clock, size: 18, color: colors.secondaryText),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l.blockingBehavior,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    phases.join(' · '),
                    style: TextStyle(color: colors.secondaryText),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: colors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}

class _Behavior extends ConsumerWidget {
  const _Behavior({
    required this.profile,
    required this.active,
    required this.preset,
  });
  final DistractionProfile profile;
  final FocusPresetItem preset;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(distractionViewModelProvider);
    final l = context.l10n;
    final editor = ref.watch(blockingViewModelProvider);
    final vm = ref.read(blockingViewModelProvider.notifier);
    final commands = ref.watch(distractionCommandsProvider)!;
    final busy = editor.saving;
    Widget toggle(
      String title,
      bool value,
      String field, {
      bool locked = false,
    }) => SettingsRow(
      title: title,
      controlWidth: 48,
      control: Semantics(
        label: title,
        child: ShadSwitch(
          value: value,
          onChanged: busy || locked
              ? null
              : (v) => vm.updateProfile(profile.id, {field: v}),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.blockingRhythm(
            preset.workSeconds ~/ 60,
            preset.shortBreakSeconds ~/ 60,
            preset.longBreakSeconds ~/ 60,
            preset.intervalsBeforeLongBreak,
          ),
        ),
        toggle(
          l.distractionOnPause,
          profile.blockOnPause,
          'blockOnPause',
          locked: active && state.strict,
        ),
        toggle(
          l.distractionOnShortBreak,
          profile.blockOnShortBreak,
          'blockOnShortBreak',
        ),
        toggle(
          l.distractionOnLongBreak,
          profile.blockOnLongBreak,
          'blockOnLongBreak',
        ),
        if (!ref.watch(mobileBlockingEditorProvider))
          SettingsRow(
            title: l.distractionStrictExit,
            subtitle: l.distractionStrictDescription,
            control: AppChoiceField<int>(
              key: const Key('blocking-exit'),
              value: state.strictExitSeconds,
              choices: {
                60: l.distractionWait60,
                0: l.distractionConfirmImmediately,
              },
              onChanged: active || busy
                  ? null
                  : (v) => unawaited(
                      vm.save(() => commands.configure(strictExitSeconds: v)),
                    ),
            ),
          ),
      ],
    );
  }
}
