import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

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

enum _ModelAction { pick, refresh, folder }

class _ModelPicker extends ConsumerWidget {
  const _ModelPicker({required this.cloud});
  final bool cloud;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    DropdownMenuItem<Object> command(
      _ModelAction value,
      IconData icon,
      String name,
    ) => DropdownMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(name)),
        ],
      ),
    );
    final error = action.error ?? catalog?.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButton<Object>(
          key: const ValueKey('voice-model-picker'),
          isExpanded: true,
          itemHeight: null,
          value:
              selected?.path ??
              (settings.supported
                  ? settings.choice
                  : WhisperPreference.automatic),
          items: [
            if (settings.supported)
              for (final choice in WhisperPreference.values)
                DropdownMenuItem(
                  value: choice,
                  child: Text(tier(choice), overflow: TextOverflow.ellipsis),
                )
            else
              DropdownMenuItem(
                value: WhisperPreference.automatic,
                child: Text(l10n.localModelApple),
              ),
            if (files.isNotEmpty)
              DropdownMenuItem(
                enabled: false,
                child: Text(l10n.localModelFound, style: small),
              ),
            for (final m in files.values)
              DropdownMenuItem(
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
              command(_ModelAction.pick, LucideIcons.plus, l10n.localModelPick),
              if (!settings.supported)
                command(
                  _ModelAction.folder,
                  LucideIcons.folder,
                  l10n.localModelFolder,
                ),
              command(
                _ModelAction.refresh,
                LucideIcons.refreshCw,
                l10n.localModelRefresh,
              ),
            ],
          ],
          onChanged: action.isLoading
              ? null
              : (value) {
                  switch (value) {
                    case WhisperPreference choice:
                      actions.builtIn(choice);
                    case String path:
                      if (files[path] case final model?) actions.select(model);
                    case _ModelAction.pick:
                      actions.select();
                    case _ModelAction.refresh:
                      actions.refresh();
                    case _ModelAction.folder:
                      actions.folder();
                  }
                },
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
        if (cloud && selected != null)
          Text(l10n.localModelActivate, style: small),
        if (settings.desktop && settings.added.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PopupMenuButton<DesktopVoiceModel>(
              enabled: !action.isLoading,
              tooltip: l10n.localModelRemove,
              onSelected: actions.remove,
              itemBuilder: (_) => [
                for (final model in settings.added)
                  PopupMenuItem(
                    value: model,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(model.name),
                        Text(
                          model.path,
                          style: small,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.minus, size: 16),
                    const SizedBox(width: 8),
                    Flexible(child: Text(l10n.localModelRemove)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
