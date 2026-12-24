import 'dart:typed_data';

import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';

abstract interface class DesktopVoiceModels {
  Future<List<DesktopVoiceModel>> discover();
  Future<DesktopVoiceModel?> pick();
  Future<bool> addFolder();
  Future<DesktopVoiceModel> validate(
    DesktopVoiceModel model, {
    bool checkWeights = true,
  });
  Future<void> forget(String path);
  Future<String> transcribe(
    DesktopVoiceModel model,
    Uint8List pcm,
    String? locale,
    Future<void> cancellation,
  );
}
