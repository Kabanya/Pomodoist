import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';

typedef VoicePreferences = ({
  VoiceTranscriptionMode mode,
  bool smartMode,
  WhisperPreference whisper,
  DesktopVoiceModel? external,
  List<DesktopVoiceModel> addedModels,
});
