import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pomodoist/config/voice_preferences_dependencies.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';

final whisperModelSettingsProvider = Provider(
  (ref) => (
    supported: ref.watch(downloadableVoiceModelProvider),
    desktop: ref.watch(desktopVoiceModelsSupportedProvider),
    external: ref.watch(externalVoiceModelProvider),
    added: ref.watch(
      voicePreferencesStateProvider.select((s) => s.addedModels),
    ),
    choice: ref.watch(
      voicePreferencesStateProvider.select((value) => value.whisper),
    ),
  ),
);

final whisperReadyProvider = FutureProvider.autoDispose
    .family<bool, WhisperModel>(
      (ref, model) => ref.watch(checkWhisperModelProvider)(model),
    );

final whisperModelActionsProvider = Provider((ref) => WhisperModelActions(ref));

class WhisperModelActions {
  WhisperModelActions(this._ref);
  final Ref _ref;

  Future<void> download(
    WhisperModel model,
    void Function(double) progress,
  ) async {
    await _ref.read(downloadWhisperModelProvider)(model, progress);
    if (_ref.mounted) _ref.invalidate(whisperReadyProvider(model));
  }
}

final desktopModelCatalogProvider = FutureProvider.autoDispose((ref) async {
  final repository = ref.watch(desktopVoiceModelsProvider);
  return (await repository.discover()).getOrThrow();
});

final externalModelStatusProvider = FutureProvider.autoDispose
    .family<bool, DesktopVoiceModel>((ref, model) async {
      final result = await ref
          .watch(desktopVoiceModelsProvider)
          .validate(model, checkWeights: false);
      return result.getOrThrow() == model;
    });

final desktopModelActionsProvider =
    NotifierProvider.autoDispose<DesktopModelActions, AsyncValue<void>>(
      DesktopModelActions.new,
    );

class DesktopModelActions extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> _perform(Future<void> Function() task) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(task);
    if (ref.mounted) state = result;
  }

  Future<void> select([DesktopVoiceModel? choice]) => _perform(() async {
    final files = ref.read(desktopVoiceModelsProvider);
    final model = choice == null
        ? (await files.pick()).getOrThrow()
        : (await files.validate(choice)).getOrThrow();
    if (model == null || !ref.mounted) return;
    (await ref.read(voicePreferencesRepositoryProvider).selectExternal(model))
        .getOrThrow();
    if (ref.mounted) ref.invalidate(externalModelStatusProvider(model));
  });

  Future<void> builtIn(WhisperPreference choice) => _perform(() async {
    (await ref.read(voicePreferencesRepositoryProvider).setWhisper(choice))
        .getOrThrow();
  });

  Future<void> remove(DesktopVoiceModel model) => _perform(() async {
    final files = ref.read(desktopVoiceModelsProvider);
    (await ref
            .read(voicePreferencesRepositoryProvider)
            .forgetExternal(model.path))
        .getOrThrow();
    (await files.forget(model.path)).getOrThrow();
  });

  void refresh() {
    state = const AsyncData(null);
    ref.invalidate(desktopModelCatalogProvider);
    ref.invalidate(externalModelStatusProvider);
  }

  Future<void> folder() => _perform(() async {
    if ((await ref.read(desktopVoiceModelsProvider).addFolder()).getOrThrow() &&
        ref.mounted) {
      refresh();
    }
  });
}
