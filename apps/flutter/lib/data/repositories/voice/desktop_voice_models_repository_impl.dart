import 'package:pomodoist/data/repositories/voice/desktop_voice_models_repository.dart';
import 'package:pomodoist/data/services/voice/desktop_voice_models.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/utils/result.dart';

final class LocalDesktopVoiceModelsRepository
    implements DesktopVoiceModelsRepository {
  const LocalDesktopVoiceModelsRepository(this._files);
  final DesktopVoiceModels _files;

  @override
  Future<Result<List<DesktopVoiceModel>>> discover() =>
      Result.capture(_files.discover);
  @override
  Future<Result<DesktopVoiceModel?>> pick() => Result.capture(_files.pick);
  @override
  Future<Result<bool>> addFolder() => Result.capture(_files.addFolder);
  @override
  Future<Result<DesktopVoiceModel>> validate(
    DesktopVoiceModel model, {
    bool checkWeights = true,
  }) =>
      Result.capture(() => _files.validate(model, checkWeights: checkWeights));
  @override
  Future<Result<void>> forget(String path) =>
      Result.capture(() => _files.forget(path));
}
