import 'dart:async';
import 'dart:convert';

import 'package:pomodoist/data/repositories/voice/voice_preferences_repository.dart';
import 'package:pomodoist/data/services/local/preferences_service.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/voice_preferences.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';
import 'package:pomodoist/utils/result.dart';

const voiceSmartModePreferenceKey = 'voice.smartMode';

const whisperPreferenceKey = 'voice.whisperModel';

class LocalVoicePreferencesRepository implements VoicePreferencesRepository {
  LocalVoicePreferencesRepository(
    this._preferences, {
    VoiceTranscriptionMode defaultMode = VoiceTranscriptionMode.system,
  }) : _mode = defaultMode,
       _defaultMode = defaultMode {
    ready = _load();
  }
  final PreferencesService _preferences;
  @override
  late final Future<Result<void>> ready;
  final _states = StreamController<VoicePreferences>.broadcast(sync: true);
  final VoiceTranscriptionMode _defaultMode;
  VoiceTranscriptionMode _mode;
  @override
  VoiceTranscriptionMode get mode => _mode;
  WhisperPreference _whisper = WhisperPreference.automatic;
  DesktopVoiceModel? _external;
  List<DesktopVoiceModel> _added = const [];
  bool _smartMode = false;
  @override
  bool get smartMode => _smartMode;
  @override
  VoicePreferences get state => (
    mode: _mode,
    smartMode: _smartMode,
    whisper: _whisper,
    external: _external,
    addedModels: _added,
  );
  @override
  Stream<VoicePreferences> watch() => _states.stream;
  bool _modeEdited = false;
  bool _smartModeEdited = false;
  bool _disposed = false;
  Future<Result<void>> _load() => Result.capture(() async {
    final values = (await _preferences.read([
      voiceTranscriptionModePreferenceKey,
      voiceSmartModePreferenceKey,
      whisperPreferenceKey,
    ])).getOrThrow();
    if (_disposed) return;
    _loadModels(values[whisperPreferenceKey]);
    if (!_modeEdited) {
      final stored = values[voiceTranscriptionModePreferenceKey];
      _mode = stored == null
          ? _defaultMode
          : VoiceTranscriptionMode.fromStorageValue(stored);
    }
    if (!_smartModeEdited) {
      _smartMode = values[voiceSmartModePreferenceKey] as bool? ?? false;
    }
    _states.add(state);
  });
  @override
  Future<Result<void>> setMode(VoiceTranscriptionMode value) async {
    if (_disposed) return const Result.ok(null);
    _modeEdited = true;
    final result = await _preferences.write({
      voiceTranscriptionModePreferenceKey: value.storageValue,
    });
    if (result is Success<void> && !_disposed) {
      _mode = value;
      _states.add(state);
    } else if (result is Failure<void>) {
      _modeEdited = false;
    }
    return result;
  }

  @override
  Future<Result<void>> setSmartMode(bool value) async {
    if (_disposed) return const Result.ok(null);
    _smartModeEdited = true;
    final result = await _preferences.write({
      voiceSmartModePreferenceKey: value,
    });
    if (result is Success<void> && !_disposed) {
      _smartMode = value;
      _states.add(state);
    } else if (result is Failure<void>) {
      _smartModeEdited = false;
    }
    return result;
  }

  // Keep the original scalar values for built-in choices. With external files
  // present the same key stores one atomic snapshot, including the last tier.
  void _loadModels(Object? value) {
    if (value is! String || !value.startsWith('{')) {
      _whisper = WhisperPreference.fromStorage(value);
      return;
    }
    try {
      final data = jsonDecode(value);
      if (data is! Map || data['version'] != 1) return;
      _whisper = WhisperPreference.fromStorage(data['tier']);
      _external = _decodeModel(data['selected']);
      if (data['files'] case final List files) {
        _added = List.unmodifiable(
          files
              .map(_decodeModel)
              .whereType<DesktopVoiceModel>()
              .where((m) => m.origin == VoiceModelOrigin.file),
        );
      }
    } on FormatException {
      // Ignore damaged local preferences.
    }
  }

  DesktopVoiceModel? _decodeModel(Object? value) {
    if (value case {
      'path': final String path,
      'name': final String name,
      'bytes': final int bytes,
      'origin': final String origin,
    }) {
      for (final item in VoiceModelOrigin.values) {
        if (item.name == origin &&
            path.toLowerCase().endsWith('.gguf') &&
            bytes > 0) {
          return (path: path, name: name, bytes: bytes, origin: item);
        }
      }
    }
    return null;
  }

  Map<String, Object> _encodeModel(DesktopVoiceModel model) => {
    'path': model.path,
    'name': model.name,
    'bytes': model.bytes,
    'origin': model.origin.name,
  };

  @override
  Future<Result<void>> setWhisper(WhisperPreference value) async {
    final loaded = await ready;
    if (loaded is Failure<void>) return loaded;
    return _saveModels(value, null, _added);
  }

  @override
  Future<Result<void>> selectExternal(DesktopVoiceModel model) async {
    final loaded = await ready;
    if (loaded is Failure<void>) return loaded;
    return _saveModels(_whisper, model, [
      for (final file in _added)
        if (file.path != model.path) file,
      if (model.origin == VoiceModelOrigin.file) model,
    ]);
  }

  @override
  Future<Result<void>> forgetExternal(String path) async {
    final loaded = await ready;
    if (loaded is Failure<void>) return loaded;
    return _saveModels(_whisper, _external?.path == path ? null : _external, [
      for (final file in _added)
        if (file.path != path) file,
    ]);
  }

  Future<Result<void>> _saveModels(
    WhisperPreference tier,
    DesktopVoiceModel? selected,
    List<DesktopVoiceModel> files,
  ) async {
    if (_disposed) return const Result.ok(null);
    final result = await _preferences.write({
      whisperPreferenceKey: selected == null && files.isEmpty
          ? tier.storageValue
          : jsonEncode({
              'version': 1,
              'tier': tier.storageValue,
              'selected': selected == null ? null : _encodeModel(selected),
              'files': files.map(_encodeModel).toList(),
            }),
    });
    if (result is Success<void> && !_disposed) {
      _whisper = tier;
      _external = selected;
      _added = List.unmodifiable(files);
      _states.add(state);
    }
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    _states.close();
  }
}
