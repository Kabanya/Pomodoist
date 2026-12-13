import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/data/repositories/voice/desktop_voice_models_repository.dart';
import 'package:pomodoist/data/repositories/voice/desktop_voice_models_repository_impl.dart';
import 'package:pomodoist/data/repositories/voice/voice_preferences_repository.dart';
import 'package:pomodoist/data/repositories/voice/voice_preferences_repository_impl.dart';
import 'package:pomodoist/data/services/voice/desktop_voice_models.dart';
import 'package:pomodoist/data/services/voice/desktop_voice_models_stub.dart'
    if (dart.library.io) 'package:pomodoist/data/services/voice/desktop_voice_models_io.dart';
import 'package:pomodoist/data/services/voice/local_voice_engine.dart';
import 'package:pomodoist/data/services/voice/voice_transcription_policy.dart';
import 'package:pomodoist/domain/models/voice/voice_preferences.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';

final voiceTranscriptionModeSelectionSupportedProvider = Provider<bool>(
  (ref) => supportsVoiceTranscriptionModeSelection(
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
  ),
);

final downloadableVoiceModelProvider = Provider<bool>(
  (ref) => usesDownloadableVoiceModel(
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
  ),
);

final voicePreferencesRepositoryProvider = Provider<VoicePreferencesRepository>(
  (ref) {
    final repository = LocalVoicePreferencesRepository(
      ref.watch(preferencesServiceProvider),
      defaultMode: defaultVoiceTranscriptionMode(
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      ),
    );
    ref.onDispose(repository.dispose);
    return repository;
  },
);

final voicePreferencesStateProvider = Provider<VoicePreferences>((ref) {
  final repository = ref.watch(voicePreferencesRepositoryProvider);
  final subscription = repository.watch().listen((_) => ref.invalidateSelf());
  ref.onDispose(subscription.cancel);
  return repository.state;
});

final voiceTranscriptionModeProvider = Provider<VoiceTranscriptionMode>(
  (ref) => ref.watch(voicePreferencesStateProvider).mode,
);

final voiceSmartModeProvider = Provider<bool>(
  (ref) => ref.watch(voicePreferencesStateProvider).smartMode,
);

final checkWhisperModelProvider = Provider((ref) => isVoiceModelReady);
final downloadWhisperModelProvider = Provider((ref) => downloadVoiceModel);

final desktopVoiceModelsSupportedProvider = Provider<bool>(
  (ref) =>
      !kIsWeb &&
      const {
        TargetPlatform.linux,
        TargetPlatform.windows,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform),
);

final desktopVoiceFilesProvider = Provider<DesktopVoiceModels>(
  (ref) => createDesktopVoiceModels(),
);

final desktopVoiceModelsProvider = Provider<DesktopVoiceModelsRepository>(
  (ref) =>
      LocalDesktopVoiceModelsRepository(ref.watch(desktopVoiceFilesProvider)),
);

final externalVoiceModelProvider = Provider(
  (ref) => ref.watch(desktopVoiceModelsSupportedProvider)
      ? ref.watch(voicePreferencesStateProvider.select((s) => s.external))
      : null,
);
