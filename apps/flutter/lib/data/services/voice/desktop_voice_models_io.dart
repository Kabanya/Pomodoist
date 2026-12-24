import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pomodoist/data/services/voice/desktop_voice_models.dart';
import 'package:pomodoist/data/services/voice/local_voice_audio.dart';
import 'package:pomodoist/data/services/voice/voice_recording.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';

DesktopVoiceModels createDesktopVoiceModels() => DesktopVoiceModelsIo();

Map<String, VoiceModelOrigin> modelDirectories(
  Map<String, String> env, {
  required bool windows,
}) {
  final paths = windows ? p.windows : p.posix;
  final home = env['HOME'];
  final data =
      env['XDG_DATA_HOME'] ??
      (home == null ? null : paths.join(home, '.local', 'share'));
  final config =
      env['XDG_CONFIG_HOME'] ??
      (home == null ? null : paths.join(home, '.config'));
  final hex = env['HEX_APPLICATION_SUPPORT_DIR'];
  return {
    if (hex != null && paths.isAbsolute(hex))
      paths.join(hex, 'models'): VoiceModelOrigin.hex,
    for (final root in windows ? [env['LOCALAPPDATA'], env['APPDATA']] : [data])
      if (root != null && paths.isAbsolute(root))
        paths.join(root, 'hex', 'models'): VoiceModelOrigin.hex,
    for (final root in windows ? [env['APPDATA']] : [data, config])
      if (root != null && paths.isAbsolute(root))
        paths.join(root, 'com.pais.handy', 'models'): VoiceModelOrigin.handy,
  };
}

final class DesktopVoiceModelsIo implements DesktopVoiceModels {
  DesktopVoiceModelsIo({
    String? executable,
    Map<String, VoiceModelOrigin>? directories,
  }) : _executable =
           executable ??
           p.join(
             p.dirname(Platform.resolvedExecutable),
             Platform.isWindows ? 'pomodoist_gguf.exe' : 'pomodoist_gguf',
           ),
       _directories =
           directories ??
           modelDirectories(Platform.environment, windows: Platform.isWindows);

  static const _mac = MethodChannel('pomodoist/voice_models');
  final String _executable;
  final Map<String, VoiceModelOrigin> _directories;

  @override
  Future<List<DesktopVoiceModel>> discover() async {
    final files = <String, VoiceModelOrigin>{};
    final resolved = <String>{};
    if (Platform.isMacOS) {
      final entries = await _mac.invokeMapMethod<String, String>('list');
      for (final entry in (entries ?? <String, String>{}).entries) {
        files[entry.key] = VoiceModelOrigin.values.byName(entry.value);
      }
    } else {
      for (final entry in _directories.entries) {
        try {
          await for (final file in Directory(entry.key).list()) {
            if (file is! File || !_gguf(file.path)) continue;
            try {
              final path = await file.resolveSymbolicLinks();
              // A GGUF link may point to a hash-named cache blob.
              if (resolved.add(path)) {
                files[_gguf(path) ? path : file.path] = entry.value;
              }
            } on FileSystemException {
              // Ignore a concurrent removal or a dangling link.
            }
          }
        } on FileSystemException {
          // A missing app or directory does not affect the other sources.
        }
      }
    }
    final result = <DesktopVoiceModel>[];
    for (final entry in files.entries) {
      try {
        result.add(
          await _describe(entry.key, entry.value, checkWeights: false),
        );
      } on VoiceModelProblem catch (problem) {
        if (problem == VoiceModelProblem.engine) rethrow;
        // A non-speech or incomplete file is not a selectable model.
      }
    }
    result.sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  @override
  Future<DesktopVoiceModel?> pick() async {
    final String? path;
    if (Platform.isMacOS) {
      path = await _mac.invokeMethod<String>('pick');
    } else {
      final selected = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'GGUF', extensions: ['gguf']),
        ],
      );
      if (selected == null) return null;
      try {
        final target = await File(selected.path).resolveSymbolicLinks();
        path = _gguf(target) ? target : selected.path;
      } on FileSystemException {
        throw VoiceModelProblem.unavailable;
      }
    }
    if (path == null) return null;
    return _describe(path, VoiceModelOrigin.file, checkWeights: true);
  }

  @override
  Future<bool> addFolder() async =>
      Platform.isMacOS && await _mac.invokeMethod<bool>('folder') == true;

  @override
  Future<void> forget(String path) async {
    if (Platform.isMacOS) await _mac.invokeMethod<void>('forget', path);
  }

  @override
  Future<DesktopVoiceModel> validate(
    DesktopVoiceModel model, {
    bool checkWeights = true,
  }) => _describe(model.path, model.origin, checkWeights: checkWeights);

  bool _gguf(String path) => p.extension(path).toLowerCase() == '.gguf';

  Future<({int bytes, List<int> token})> _access(String path) async {
    if (!_gguf(path) || !p.isAbsolute(path)) {
      throw VoiceModelProblem.incompatible;
    }
    try {
      if (Platform.isMacOS) {
        final data = await _mac.invokeMapMethod<String, Object>('access', path);
        if (data == null) throw VoiceModelProblem.unavailable;
        return (
          bytes: data['bytes'] as int,
          token: data['bookmark'] as Uint8List,
        );
      }
      final file = File(path);
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file) {
        throw VoiceModelProblem.unavailable;
      }
      final header = await file
          .openRead(0, 4)
          .fold<List<int>>([], (bytes, part) => bytes..addAll(part));
      if (String.fromCharCodes(header) != 'GGUF') {
        throw VoiceModelProblem.incompatible;
      }
      return (bytes: stat.size, token: utf8.encode(path));
    } on FileSystemException {
      throw VoiceModelProblem.unavailable;
    } on PlatformException catch (error) {
      throw error.code == 'invalid'
          ? VoiceModelProblem.incompatible
          : VoiceModelProblem.unavailable;
    }
  }

  Future<DesktopVoiceModel> _describe(
    String path,
    VoiceModelOrigin origin, {
    required bool checkWeights,
  }) async {
    final access = await _access(path);
    final raw = await _run(checkWeights ? 'validate' : 'inspect', access.token);
    final name = raw.replaceAll(RegExp(r'[\x00-\x1f]'), ' ').trim();
    return (
      path: path,
      origin: origin,
      bytes: access.bytes,
      name: name.isEmpty || name.length > 128
          ? p.basenameWithoutExtension(path)
          : name,
    );
  }

  @override
  Future<String> transcribe(
    DesktopVoiceModel model,
    Uint8List pcm,
    String? locale,
    Future<void> cancellation,
  ) async {
    final access = await _access(model.path);
    if (access.bytes != model.bytes) throw VoiceModelProblem.unavailable;
    final segments = localVoiceSegments(pcm, voicePcmSampleRate);
    if (segments.isEmpty) return '';
    return _run(
      'transcribe',
      access.token,
      locale: locale,
      segments: segments,
      cancellation: cancellation,
    );
  }

  Future<String> _run(
    String operation,
    List<int> token, {
    String? locale,
    List<Float32List> segments = const [],
    Future<void>? cancellation,
  }) async {
    final Process process;
    try {
      process = await Process.start(_executable, [operation, locale ?? 'auto']);
    } on ProcessException {
      throw VoiceModelProblem.engine;
    }
    // Drain both pipes, discarding native diagnostics that can include paths.
    final output = process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    final drained = process.stderr.drain<void>();
    var done = false;
    void stop() {
      if (!done) process.kill(ProcessSignal.sigkill);
    }

    unawaited(cancellation?.then((_) => stop()));
    final timer = Timer(
      Duration(seconds: operation == 'transcribe' ? 600 : 45),
      stop,
    );
    void size(int n) => process.stdin.add(
      (ByteData(4)..setUint32(0, n, Endian.little)).buffer.asUint8List(),
    );
    try {
      try {
        size(token.length);
        process.stdin.add(token);
        if (operation == 'transcribe') {
          for (final segment in segments) {
            size(segment.length);
            process.stdin.add(Uint8List.sublistView(segment));
          }
          size(0);
        }
        await process.stdin.close();
      } on IOException {
        // A rejected model can close stdin before reading the audio.
      }
      final exit = await process.exitCode;
      done = true;
      await drained;
      final result = await output;
      return switch (exit) {
        0 => result,
        2 => throw VoiceModelProblem.incompatible,
        3 => throw VoiceModelProblem.language,
        // A corrupt header may terminate its probe. Keep scanning other files.
        _ when operation == 'inspect' => throw VoiceModelProblem.incompatible,
        _ => throw VoiceModelProblem.engine,
      };
    } finally {
      timer.cancel();
      stop();
    }
  }
}
