import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/utils/result.dart';

abstract interface class DesktopVoiceModelsRepository {
  Future<Result<List<DesktopVoiceModel>>> discover();
  Future<Result<DesktopVoiceModel?>> pick();
  Future<Result<bool>> addFolder();
  Future<Result<DesktopVoiceModel>> validate(
    DesktopVoiceModel model, {
    bool checkWeights = true,
  });
  Future<Result<void>> forget(String path);
}
