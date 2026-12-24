import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/repositories/voice/voice_preferences_repository_impl.dart';
import 'package:pomodoist/data/services/local/preferences_service.dart';
import 'package:pomodoist/data/services/voice/desktop_voice_models_io.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const file = (
    path: '/fixtures/voice/речь 1.gguf',
    name: 'Whisper',
    bytes: 100,
    origin: VoiceModelOrigin.file,
  );
  const hex = (
    path: '/fixtures/voice/hex/models/model.gguf',
    name: 'Nemotron',
    bytes: 101,
    origin: VoiceModelOrigin.hex,
  );
  test(
    'external references survive reloads without changing mode or the last built-in tier',
    () async {
      SharedPreferences.setMockInitialValues({whisperPreferenceKey: 'base'});
      Future<LocalVoicePreferencesRepository> open() async {
        final repository = LocalVoicePreferencesRepository(
          PreferencesService(SharedPreferences.getInstance),
        );
        addTearDown(repository.dispose);
        (await repository.ready).getOrThrow();
        return repository;
      }

      final preferences = await open();
      expect(preferences.state.whisper, WhisperPreference.base);
      (await preferences.selectExternal(file)).getOrThrow();
      (await preferences.selectExternal(file)).getOrThrow();
      (await preferences.selectExternal(hex)).getOrThrow();
      (await preferences.setMode(VoiceTranscriptionMode.cloud)).getOrThrow();
      final restored = await open();
      expect(restored.state.external, hex);
      expect(restored.state.addedModels, [file]);
      expect(() => restored.state.addedModels.clear(), throwsUnsupportedError);
      (await restored.setWhisper(WhisperPreference.small)).getOrThrow();
      final builtIn = await open();
      expect(builtIn.state.external, isNull);
      expect(builtIn.state.addedModels, [file]);
      (await builtIn.selectExternal(file)).getOrThrow();
      (await builtIn.forgetExternal(file.path)).getOrThrow();
      final removed = await open();
      expect(removed.state.addedModels, isEmpty);
      expect(removed.state.external, isNull);
      expect(removed.mode, VoiceTranscriptionMode.cloud);
      expect(removed.state.whisper, WhisperPreference.small);
    },
  );

  test('model search respects desktop-specific directories', () {
    expect(
      modelDirectories({
        'HOME': '/fixtures/user',
        'XDG_DATA_HOME': '/media/apps',
      }, windows: false),
      {
        '/media/apps/hex/models': VoiceModelOrigin.hex,
        '/media/apps/com.pais.handy/models': VoiceModelOrigin.handy,
        '/fixtures/user/.config/com.pais.handy/models': VoiceModelOrigin.handy,
      },
    );
    expect(
      modelDirectories({
        'LOCALAPPDATA': r'C:\Local',
        'APPDATA': r'C:\Roaming',
      }, windows: true),
      {
        r'C:\Local\hex\models': VoiceModelOrigin.hex,
        r'C:\Roaming\hex\models': VoiceModelOrigin.hex,
        r'C:\Roaming\com.pais.handy\models': VoiceModelOrigin.handy,
      },
    );
  });

  test(
    'discovery ignores unrelated files and duplicates, validates before use and never copies a file',
    () async {
      final temp = await Directory.systemTemp.createTemp('voice-test');
      addTearDown(() => temp.delete(recursive: true));
      final path = '${temp.path}/модель 1.gguf';
      await File(path).writeAsString('GGUF1234');
      await Link('${temp.path}/duplicate.gguf').create(path);
      await File('${temp.path}/bad.gguf').writeAsString('not a model');
      await File('${temp.path}/vad.gguf').writeAsString('GGUF0000');
      await File('${temp.path}/other.bin').writeAsString('GGUF0000');
      final helper = File('${temp.path}/helper');
      await helper.writeAsString(r'''#!/bin/sh
if grep -aq vad.gguf; then exit 2; fi
if [ "$1" = transcribe ]; then echo "text"; else echo "Parakeet"; fi
''');
      await Process.run('chmod', ['+x', helper.path]);
      final service = DesktopVoiceModelsIo(
        executable: helper.path,
        directories: {temp.path: VoiceModelOrigin.handy},
      );
      final model = (await service.discover()).single;
      expect(model.name, 'Parakeet');
      expect(model.origin, VoiceModelOrigin.handy);
      expect(await service.validate(model), model);
      expect(
        await service.transcribe(
          model,
          Uint8List.fromList([0, 127]),
          'ru',
          Completer<void>().future,
        ),
        'text\n',
      );
      await File(path).delete();
      await expectLater(
        service.validate(model),
        throwsA(VoiceModelProblem.unavailable),
      );
      expect(await service.discover(), isEmpty);
    },
    skip: !Platform.isLinux,
  );
}
