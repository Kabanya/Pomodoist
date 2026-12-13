import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/config/billing_dependencies.dart';
import 'package:pomodoist/config/custom_model_access.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/config/voice_dependencies.dart';
import 'package:pomodoist/config/voice_preferences_dependencies.dart';
import 'package:pomodoist/config/voice_task_route.dart';
import 'package:pomodoist/data/repositories/voice/voice_capture_repository.dart';
import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';
import 'package:pomodoist/domain/models/planning/task_decomposition.dart';
import 'package:pomodoist/domain/models/settings/custom_model_config.dart';
import 'package:pomodoist/domain/models/voice/desktop_voice_model.dart';
import 'package:pomodoist/domain/models/voice/voice_capture_state.dart';
import 'package:pomodoist/domain/models/voice/voice_quick_add_state.dart';
import 'package:pomodoist/domain/models/voice/voice_transcription_mode.dart';
import 'package:pomodoist/domain/models/voice/whisper_model.dart';
import 'package:pomodoist/utils/result.dart';

final voiceQuickAddViewModelProvider = NotifierProvider.autoDispose
    .family<VoiceQuickAddViewModel, VoiceQuickAddState, Object>(
      VoiceQuickAddViewModel.new,
    );

/// Owns the editable drafts and panel presentation for one retained session.
///
/// Device capture and transcription live behind [VoiceCaptureRepository].
/// Drafts, draft revision, analysis and the saving flag stay here so they
/// survive rebuilds and never outlive the overlay.
class VoiceQuickAddViewModel extends Notifier<VoiceQuickAddState> {
  VoiceQuickAddViewModel(this.session);
  final Object session;

  late final VoiceCaptureRepository _capture;
  VoiceCaptureState _captureState = const VoiceCaptureState();
  String _locale = 'en';
  bool _smartMode = false;
  List<DecomposedTaskDraft> _drafts = const [];
  int _draftRevision = 0;
  Object? _analysisError;
  bool _analyzing = false;
  bool _recordingUsesLocalModel = false;
  bool get _usesLocalModel =>
      ref.read(downloadableVoiceModelProvider) ||
      ref.read(externalVoiceModelProvider) != null;
  bool _saving = false;
  bool _changingMode = false;
  VoiceTaskTarget? _recordingTarget;
  int? _recordingGeneration;
  bool _recordingSmart = false;

  int get _accountGeneration =>
      ref.read(accountSessionProvider).asData?.value.generation ??
      ref.read(accountSessionRepositoryProvider).currentSession.generation;

  @override
  VoiceQuickAddState build() {
    final capture = ref.watch(voiceCaptureRepositoryProvider(session));
    final captureState = capture.currentState;
    final captureSubscription = capture.watchState().listen(_onCaptureState);
    ref.onDispose(captureSubscription.cancel);
    ref.listen<bool>(voiceSmartModeProvider, (_, next) {
      _smartMode = next;
      _emit();
    });
    ref.listen(voiceTaskTargetProvider(false), (_, _) => _emit());
    ref.listen(voiceTaskTargetProvider(true), (_, _) => _emit());
    ref.listen(managedVoiceAccessProvider, (_, _) => _emit());
    ref.listen(voiceTranscriptionModeProvider, (_, _) => _emit());
    ref.listen(externalVoiceModelProvider, (_, _) {
      if (_analysisError == VoiceQuickAddError.modelUnavailable ||
          _analysisError == VoiceQuickAddError.localEngine) {
        _analysisError = null;
      }
      _emit();
    });
    ref.listen(accountSignedInProvider, (_, _) => _emit());
    ref.listen(accountSessionProvider, (previous, next) {
      final generation = next.value?.generation;
      final oldGeneration = previous?.value?.generation;
      if (oldGeneration != null && generation != oldGeneration) {
        _drafts = const [];
        _draftRevision++;
        _analysisError = null;
      }
      if (previous != null) _emit();
    }, fireImmediately: true);
    _capture = capture;
    _captureState = captureState;
    _smartMode = ref.read(voiceSmartModeProvider);
    return _state;
  }

  bool get _cloudAvailable =>
      ref.read(accountSignedInProvider) && ref.read(managedVoiceAccessProvider);
  bool get _modeSelectable =>
      ref.read(voiceTranscriptionModeSelectionSupportedProvider);
  VoiceTranscriptionMode get _displayMode {
    if (_captureState.motionActive || _analyzing) {
      return _captureState.cloudMode
          ? VoiceTranscriptionMode.cloud
          : VoiceTranscriptionMode.system;
    }
    if (!_modeSelectable) return VoiceTranscriptionMode.cloud;
    return _cloudAvailable
        ? ref.read(voiceTranscriptionModeProvider)
        : VoiceTranscriptionMode.system;
  }

  VoiceQuickAddState get _state => VoiceQuickAddState(
    status: _captureState.status,
    transcript: _captureState.transcript,
    error:
        _analysisError ??
        _captureError ??
        (ref.read(voiceTaskTargetProvider(_smartMode)).hasError
            ? VoiceQuickAddError.customSetup
            : null),
    recognitionErrorMessage: _captureState.recognitionErrorMessage,
    voiceErrorCode: _captureState.voiceErrorCode,
    restoring: _captureState.restoring,
    accessBusy: _captureState.accessBusy,
    analyzing: _analyzing,
    saving: _saving,
    stopping: _captureState.stopping,
    captureActive: _captureState.capturing,
    smartMode: _smartMode,
    amplitudeLevel: _captureState.amplitudeLevel,
    recordingSecondsRemaining: _captureState.recordingSecondsRemaining,
    isCapturing: _captureState.isCapturing,
    isTranscribing: _captureState.isTranscribing,
    canStart:
        _captureState.canStart &&
        !_analyzing &&
        !_saving &&
        !_changingMode &&
        !_preparingCapture,
    taskRouteReady:
        ref.read(voiceTaskTargetProvider(_smartMode)).asData != null,
    motionActive: _captureState.motionActive || _analyzing,
    canUseCloudFallback: _cloudAvailable && _captureState.canUseCloudFallback,
    needsPermissionRequest: _captureState.needsPermissionRequest,
    settingsDestination: _captureState.settingsDestination,
    canRetryTranscription: _captureState.canRetryTranscription,
    cloudMode: _captureState.cloudMode,
    transcriptionMode: _displayMode,
    transcriptionModeSelectable: _modeSelectable,
    cloudTranscriptionAvailable: _cloudAvailable,
    usesLocalVoiceModel: _captureState.motionActive || _analyzing
        ? _recordingUsesLocalModel
        : _usesLocalModel,
    customHost: _customHost,
    drafts: _drafts,
    draftRevision: _draftRevision,
  );

  String? get _customHost {
    final target = _captureState.motionActive || _analyzing
        ? _recordingTarget
        : ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value;
    if (target == null || target.baseUrl.isEmpty) return null;
    return Uri.parse(target.baseUrl).authority;
  }

  Future<bool> _canUseTarget(VoiceTaskTarget target) async {
    if (target == managedVoiceTarget) {
      return ref.read(managedVoiceAccessProvider);
    }
    return ref.read(customModelAccessProvider.future);
  }

  VoiceQuickAddError? get _captureError => switch (_captureState.failure) {
    null => null,
    VoiceCaptureFailure.general => VoiceQuickAddError.general,
    VoiceCaptureFailure.settings => VoiceQuickAddError.settings,
    VoiceCaptureFailure.restricted => VoiceQuickAddError.restricted,
    VoiceCaptureFailure.microphoneDenied => VoiceQuickAddError.microphoneDenied,
    VoiceCaptureFailure.speechDenied => VoiceQuickAddError.speechDenied,
    VoiceCaptureFailure.recognition => VoiceQuickAddError.recognition,
  };

  void _emit() {
    if (!ref.mounted) return;
    state = _state;
  }

  void _onCaptureState(VoiceCaptureState next) {
    final previous = _captureState;
    _captureState = next;
    if (next.capturing && !previous.capturing) {
      _drafts = const [];
      _draftRevision++;
      _analysisError = null;
      _analyzing = false;
    }
    if (next.status == VoiceCaptureStatus.completed &&
        previous.status != VoiceCaptureStatus.completed &&
        next.transcript.trim().isNotEmpty) {
      unawaited(decomposeTranscript(next.transcript));
    }
    _emit();
  }

  void setLocale(String locale) => _locale = locale;

  Future<void> loadSmartMode() async {
    final result = await ref.read(voicePreferencesRepositoryProvider).ready;
    result.getOrThrow();
  }

  Future<void> setSmartMode(bool value) async {
    final result = await ref
        .read(voicePreferencesRepositoryProvider)
        .setSmartMode(value);
    try {
      result.getOrThrow();
    } catch (_) {
      _analysisError = VoiceQuickAddError.general;
      _emit();
    }
  }

  Future<void> restoreRecording() =>
      _capture.restore().then((result) => result.getOrThrow());

  Future<void> setTranscriptionMode(VoiceTranscriptionMode mode) async {
    if (!state.canStart ||
        !_modeSelectable ||
        (mode == VoiceTranscriptionMode.cloud && !_cloudAvailable)) {
      return;
    }
    _changingMode = true;
    if (_analysisError == VoiceQuickAddError.preference) _analysisError = null;
    _emit();
    try {
      (await ref.read(voicePreferencesRepositoryProvider).setMode(mode))
          .getOrThrow();
    } catch (_) {
      _analysisError = VoiceQuickAddError.preference;
    } finally {
      _changingMode = false;
      _emit();
    }
  }

  bool _preparingCapture = false;

  Future<void> start({
    bool retry = false,
    Future<void> Function(WhisperModel)? offerDownload,
  }) async {
    if (_changingMode || _preparingCapture) return;
    final generation = _accountGeneration;
    final audioMode = _displayMode;
    _preparingCapture = true;
    _emit();
    try {
      final target = await ref.read(voiceTaskTargetProvider(_smartMode).future);
      if (!ref.mounted) return;
      if (!await _canUseTarget(target)) {
        if (ref.mounted) {
          _analysisError = target == managedVoiceTarget
              ? VoiceQuickAddError.customSetup
              : VoiceQuickAddError.customAccess;
          _emit();
        }
        return;
      }
      if (!ref.mounted ||
          (retry &&
              _captureState.cloudMode &&
              !ref.read(managedVoiceAccessProvider))) {
        return;
      }
      if (!retry &&
          (ref.read(downloadableVoiceModelProvider) ||
              ref.read(desktopVoiceModelsSupportedProvider))) {
        final preferences = ref.read(voicePreferencesRepositoryProvider);
        (await preferences.ready).getOrThrow();
        if (!ref.mounted) return;
        final external = ref.read(externalVoiceModelProvider);
        if (_displayMode == VoiceTranscriptionMode.system && external != null) {
          final checked = await ref
              .read(desktopVoiceModelsProvider)
              .validate(external);
          if (!ref.mounted ||
              _displayMode != VoiceTranscriptionMode.system ||
              external != ref.read(externalVoiceModelProvider)) {
            return;
          }
          if (checked is! Success<DesktopVoiceModel> ||
              checked.value != external) {
            _analysisError =
                checked is Failure<DesktopVoiceModel> &&
                    checked.error == VoiceModelProblem.engine
                ? VoiceQuickAddError.localEngine
                : VoiceQuickAddError.modelUnavailable;
            _emit();
            return;
          }
        } else if (_displayMode == VoiceTranscriptionMode.system &&
            ref.read(downloadableVoiceModelProvider)) {
          final model = preferences.state.whisper.model;
          final ready = await ref.read(checkWhisperModelProvider)(model);
          if (!ref.mounted ||
              _displayMode != VoiceTranscriptionMode.system ||
              ref.read(externalVoiceModelProvider) != null ||
              model != preferences.state.whisper.model) {
            return;
          }
          if (!ready) {
            await offerDownload?.call(model);
            return;
          }
        }
      }
      if (!ref.mounted ||
          generation != _accountGeneration ||
          audioMode != _displayMode ||
          target !=
              ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value) {
        return;
      }
      _pinTarget(target);
      (await _capture.start(_locale, retry: retry)).getOrThrow();
    } catch (_) {
      if (ref.mounted) {
        _analysisError = VoiceQuickAddError.general;
        _emit();
      }
    } finally {
      _preparingCapture = false;
      _emit();
    }
  }

  Future<void> stop() => _capture.stop().then((result) => result.getOrThrow());

  Future<bool> closeVoice() async {
    if (_saving) return false;
    return (await _capture.close()).getOrThrow();
  }

  Future<void> refreshAccess({bool request = false}) => _capture
      .refreshAccess(locale: _locale, request: request)
      .then((result) => result.getOrThrow());

  Future<void> recoverAccess() =>
      _capture.recoverAccess(_locale).then((result) => result.getOrThrow());

  void _pinTarget(VoiceTaskTarget target) {
    _recordingUsesLocalModel = _usesLocalModel;
    _recordingTarget = target;
    _recordingSmart = _smartMode;
    _recordingGeneration = _accountGeneration;
  }

  Future<void> useCloudTranscription() async {
    final target = ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value;
    if (!_cloudAvailable || target == null || _preparingCapture) return;
    final generation = _accountGeneration;
    try {
      if (!await _canUseTarget(target) ||
          !ref.mounted ||
          !_cloudAvailable ||
          generation != _accountGeneration ||
          target !=
              ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value) {
        return;
      }
      _pinTarget(target);
      (await _capture.useCloudTranscription(_locale)).getOrThrow();
    } catch (_) {
      if (ref.mounted) {
        _analysisError = VoiceQuickAddError.general;
        _emit();
      }
    }
  }

  Future<void> retryAnalysis() async {
    final text = _captureState.transcript;
    final target = ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value;
    if (_analysisError == null ||
        _analyzing ||
        target == null ||
        text.trim().isEmpty ||
        (_recordingTarget != null &&
            _recordingGeneration != _accountGeneration)) {
      return;
    }
    _pinTarget(target);
    await decomposeTranscript(text);
  }

  Future<void> decomposeTranscript(String transcript) async {
    if (_analyzing) return;
    final now = ref.read(clockProvider).now();
    final accountGeneration = _accountGeneration;
    _analysisError = null;
    _analyzing = true;
    _drafts = const [];
    _draftRevision++;
    _emit();
    List<DecomposedTaskDraft> drafts;
    Object? failure;
    try {
      final smart = _recordingTarget != null ? _recordingSmart : _smartMode;
      final selected = await ref.read(voiceTaskTargetProvider(smart).future);
      if (!ref.mounted) return;
      final target = _recordingTarget ?? selected;
      if (target != selected ||
          (_recordingTarget != null &&
              _recordingGeneration != _accountGeneration)) {
        throw const _VoiceRouteChanged();
      }
      if (!await _canUseTarget(target)) {
        throw const _VoiceAccessUnavailable();
      }
      if (!ref.mounted ||
          accountGeneration != _accountGeneration ||
          target != ref.read(voiceTaskTargetProvider(smart)).asData?.value) {
        throw const _VoiceRouteChanged();
      }
      if (target == managedVoiceTarget) {
        final tasks = await ref
            .read(taskDecomposerProvider)
            .decompose(transcript, now: now, locale: _locale, smartMode: smart);
        drafts = tasks.isEmpty ? fallbackQuickAddTasks(transcript) : tasks;
      } else {
        final key = await ref.read(voiceApiKeyProvider)(target.baseUrl);
        if (!ref.mounted) return;
        if (!ref.read(verifiedCustomModelAccessProvider)) {
          throw const _VoiceAccessUnavailable();
        }
        if (accountGeneration != _accountGeneration ||
            target != ref.read(voiceTaskTargetProvider(smart)).asData?.value) {
          throw const _VoiceRouteChanged();
        }
        drafts = await ref.read(customVoiceAnalysisProvider)(
          baseUrl: Uri.parse(target.baseUrl),
          model: target.model,
          apiKey: key,
          transcript: transcript,
          now: now,
          locale: _locale,
          smartMode: smart,
        );
      }
    } catch (exception) {
      if (!ref.mounted) return;
      final managedFailure =
          _recordingTarget == managedVoiceTarget ||
          (_recordingTarget == null &&
              ref.read(voiceTaskTargetProvider(_smartMode)).asData?.value ==
                  managedVoiceTarget);
      if (exception is _VoiceAccessUnavailable) {
        failure = VoiceQuickAddError.customAccess;
        drafts = [];
      } else if (managedFailure && exception is! _VoiceRouteChanged) {
        failure = exception is TaskDecompositionException
            ? exception.message
            : VoiceQuickAddError.fallback;
        drafts = fallbackQuickAddTasks(transcript);
      } else {
        failure = exception is CustomModelException
            ? exception.code
            : VoiceQuickAddError.customAnalysis;
        drafts = [];
      }
    }
    if (!ref.mounted) return;
    if (accountGeneration != _accountGeneration ||
        (_recordingTarget != null &&
            _recordingGeneration != _accountGeneration)) {
      _analyzing = false;
      _emit();
      return;
    }
    _analysisError = failure;
    _drafts = List.unmodifiable(drafts);
    _draftRevision++;
    _analyzing = false;
    _emit();
  }

  void useTranscriptAsTask() {
    if (!state.canUseTranscriptAsTask) return;
    final text = _captureState.transcript.trim();
    _drafts = [DecomposedTaskDraft(quickAdd: text)];
    _draftRevision++;
    _analysisError = null;
    _emit();
  }

  Future<List<String>?> save(
    List<DecomposedTaskDraft> drafts, {
    int? defaultPriority,
    DateTime? defaultDate,
    String? projectId,
    String? kanbanStatusId,
    String? labelId,
  }) async {
    if (!state.canStart || _saving || drafts.isEmpty) return null;
    final save = ref.read(saveVoiceDraftsProvider);
    _saving = true;
    _emit();
    try {
      return await save(
        drafts,
        defaultPriority: defaultPriority,
        defaultDate: defaultDate,
        projectId: projectId,
        kanbanStatusId: kanbanStatusId,
        labelId: labelId,
      );
    } finally {
      if (ref.mounted) {
        _saving = false;
        _emit();
      }
    }
  }
}

class _VoiceRouteChanged implements Exception {
  const _VoiceRouteChanged();
}

class _VoiceAccessUnavailable implements Exception {
  const _VoiceAccessUnavailable();
}

final voiceAccessViewModelProvider =
    AsyncNotifierProvider.autoDispose<VoiceAccessViewModel, bool>(
      VoiceAccessViewModel.new,
    );

class VoiceAccessViewModel extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    if (ref.watch(managedVoiceAccessProvider)) return true;
    try {
      return await ref.watch(customModelAccessProvider.future);
    } catch (_) {
      return false;
    }
  }

  Future<bool> check() async {
    final keepAlive = ref.keepAlive();
    try {
      var access = ref.read(billingAccessProvider).value;
      if (access == null || access.loading) {
        await ref.read(billingRepositoryProvider).refresh();
        if (!ref.mounted) return false;
        access = ref.read(billingAccessProvider).value;
      }
      if (access?.hasActiveEntitlement ?? false) return true;
      try {
        return await ref.read(customModelAccessProvider.future);
      } catch (_) {
        return false;
      }
    } finally {
      keepAlive.close();
    }
  }
}

final voiceDraftViewModelProvider = NotifierProvider.autoDispose
    .family<VoiceDraftViewModel, ParsedQuickAdd, (String, DateTime?)>(
      VoiceDraftViewModel.new,
    );

class VoiceDraftViewModel extends Notifier<ParsedQuickAdd> {
  VoiceDraftViewModel(this.input);
  final (String, DateTime?) input;
  @override
  ParsedQuickAdd build() => ref
      .watch(quickAddParserProvider)
      .parse(
        input.$1,
        now: ref.read(clockProvider).now(),
        defaultDate: input.$2,
      );
}
