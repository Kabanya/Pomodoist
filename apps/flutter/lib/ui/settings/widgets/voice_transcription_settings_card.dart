import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show
        LucideIcons,
        ShadButton,
        ShadContextMenuItem,
        ShadOption,
        ShadPopoverController,
        ShadSelect;
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/app_action_menu.dart';

import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/settings/view_models/voice_settings_view_model.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';
import 'package:pomodoist/ui/voice/view_models/whisper_model_view_model.dart';
import 'package:pomodoist/ui/voice/widgets/whisper_model_controls.dart';

class VoiceTranscriptionSettingsCard extends ConsumerWidget {
  const VoiceTranscriptionSettingsCard({this.signedIn, super.key});

  final bool? signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(voiceSettingsViewModelProvider);
    if (!state.supported) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final signedIn = this.signedIn ?? state.signedIn;
    final cloudAvailable = signedIn && state.managedAccess;
    final mode = cloudAvailable ? state.mode : VoiceTranscriptionMode.system;
    final whisper = ref.watch(whisperModelSettingsProvider);
    return SettingsRow(
      title: l10n.settingsVoiceTranscriptionTitle,
      subtitle: l10n.settingsVoiceTranscriptionSubtitle,
      control: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in VoiceTranscriptionMode.values)
                ChoiceChip(
                  label: Text(
                    option == VoiceTranscriptionMode.system
                        ? l10n.settingsVoiceTranscriptionSystem
                        : l10n.settingsVoiceTranscriptionCloud,
                  ),
                  selected: mode == option,
                  onSelected:
                      option == VoiceTranscriptionMode.cloud && !cloudAvailable
                      ? null
                      : (_) => saveSetting(
                          context,
                          ref
                              .read(voiceSettingsViewModelProvider.notifier)
                              .setMode(option, signedIn: signedIn),
                        ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.settingsVoiceTranscriptionCloudDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (whisper.supported || whisper.desktop) ...[
            const SizedBox(height: 12),
            _ModelPicker(cloud: mode == VoiceTranscriptionMode.cloud),
          ],
          if (!cloudAvailable) ...[
            const SizedBox(height: 4),
            Text(
              l10n.settingsVoiceTranscriptionCloudRequiresSignIn,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModelPicker extends ConsumerStatefulWidget {
  const _ModelPicker({required this.cloud});
  final bool cloud;

  @override
  ConsumerState<_ModelPicker> createState() => _ModelPickerState();
}

class _ModelPickerState extends ConsumerState<_ModelPicker> {
  final _menu = ShadPopoverController();

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(whisperModelSettingsProvider);
    final action = ref.watch(desktopModelActionsProvider);
    final actions = ref.read(desktopModelActionsProvider.notifier);
    final catalog = settings.desktop
        ? ref.watch(desktopModelCatalogProvider)
        : null;
    final selected = settings.external;
    final files = {
      for (final m in catalog?.value ?? const <DesktopVoiceModel>[]) m.path: m,
      if (settings.desktop)
        for (final m in settings.added) m.path: m,
    };
    if (selected != null) files[selected.path] = selected;
    final small = Theme.of(context).textTheme.bodySmall;
    String source(DesktopVoiceModel model) => switch (model.origin) {
      VoiceModelOrigin.hex => 'Hex',
      VoiceModelOrigin.handy => 'Handy',
      VoiceModelOrigin.file || VoiceModelOrigin.folder => l10n.localModelFile,
    };
    String tier(WhisperPreference choice) =>
        choice == WhisperPreference.automatic
        ? l10n.whisperDefault
        : '${choice.model.label} · ${l10n.whisperSize(choice.model.megabytes)}';
    Widget command(IconData icon, String name, VoidCallback run) =>
        ShadButton.ghost(
          height: 44,
          mainAxisAlignment: MainAxisAlignment.start,
          leading: Icon(icon, size: 16),
          onPressed: () {
            _menu.hide();
            run();
          },
          child: Flexible(child: Text(name)),
        );

    final current =
        selected?.path ??
        (settings.supported ? settings.choice : WhisperPreference.automatic);
    String label(Object value) => switch (value) {
      WhisperPreference choice =>
        settings.supported ? tier(choice) : l10n.localModelApple,
      _ => files[value]?.name ?? '',
    };
    final error = action.error ?? catalog?.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          key: const ValueKey('voice-model-picker'),
          child: ShadSelect<Object>(
            key: ValueKey((action.isLoading, action.hasError)),
            popoverController: _menu,
            enabled: !action.isLoading,
            initialValue: current,
            padding: const EdgeInsets.all(12),
            selectedOptionBuilder: (_, value) => Text(
              label(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            options: [
              for (final choice
                  in settings.supported
                      ? WhisperPreference.values
                      : [WhisperPreference.automatic])
                ShadOption<Object>(value: choice, child: Text(label(choice))),
              if (files.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(l10n.localModelFound, style: small),
                ),
              for (final m in files.values)
                ShadOption<Object>(
                  value: m.path,
                  child: Tooltip(
                    message: m.path,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${source(m)} · ${l10n.whisperSize((m.bytes / 1000000).round())}',
                          style: small,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              if (settings.desktop) ...[
                Divider(height: 8, color: context.appColors.border),
                command(
                  LucideIcons.plus,
                  l10n.localModelPick,
                  () => actions.select(),
                ),
                if (!settings.supported)
                  command(
                    LucideIcons.folder,
                    l10n.localModelFolder,
                    actions.folder,
                  ),
                command(
                  LucideIcons.refreshCw,
                  l10n.localModelRefresh,
                  actions.refresh,
                ),
              ],
            ],
            onChanged: (value) {
              if (value is WhisperPreference) actions.builtIn(value);
              if (files[value] case final model?) {
                actions.select(model);
              }
            },
          ),
        ),
        if (action.isLoading || catalog?.isLoading == true)
          Text(l10n.localModelChecking, style: small),
        if (error != null)
          Text(
            switch (error) {
              VoiceModelProblem.incompatible => l10n.localModelInvalid,
              VoiceModelProblem.unavailable => l10n.localModelUnavailable,
              VoiceModelProblem.engine => l10n.localModelEngineError,
              _ => l10n.settingsSaveError,
            },
            style: small?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        if (selected == null && settings.supported)
          Text(switch (settings.choice.model) {
            WhisperModel.tiny => l10n.whisperFast,
            WhisperModel.base => l10n.whisperBalanced,
            WhisperModel.small => l10n.whisperAccuracy,
          }),
        if (selected != null || settings.supported) const WhisperModelStatus(),
        if (widget.cloud && selected != null)
          Text(l10n.localModelActivate, style: small),
        if (settings.desktop && settings.added.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppActionMenu(
              enabled: !action.isLoading,
              tooltip: l10n.localModelRemove,
              width: null,
              constraints: const BoxConstraints(minWidth: 240, maxWidth: 360),
              items: [
                for (final model in settings.added)
                  ShadContextMenuItem(
                    height: 72,
                    leading: Icon(
                      LucideIcons.minus,
                      size: 16,
                      color: context.appColors.error,
                    ),
                    onPressed: () => actions.remove(model),
                    child: Tooltip(
                      message: model.path,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            model.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            model.path,
                            style: small,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.minus, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.localModelRemove,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
