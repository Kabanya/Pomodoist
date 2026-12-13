part of 'quick_add_bar.dart';

extension _VoiceQuickAddHostPanel on _VoiceQuickAddHostState {
  bool get _reviewReady =>
      _draftControllers.isNotEmpty &&
      !_voice.motionActive &&
      !_voice.analyzing &&
      !_voice.isTranscribing &&
      _error == null;

  bool get _useMobileLayout =>
      MediaQuery.sizeOf(context).width < 600 &&
      (_draftControllers.isEmpty || _reviewReady);

  Widget _expandedPanel(BuildContext context) {
    if (_useMobileLayout) {
      return _reviewReady ? _mobileReview(context) : _mobileRecorder(context);
    }
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(380, constraints.maxHeight),
          ),
          child: _expandedPanelContent(context),
        ),
      ),
    );
  }

  Widget _expandedPanelContent(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final acceptedTaskCount = _taskCount(_acceptedTasks);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: _voiceSheetBorderRadius,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 20,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(380, MediaQuery.sizeOf(context).height * .86),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _panelHeader(context),
              if (!_reviewReady) ...[
                const SizedBox(height: 14),
                if (_voice.transcriptionModeSelectable)
                  _transcriptionModeRow(context),
                _voiceSmartModeRow(context),
                const SizedBox(height: 10),
                _VoiceProcessingSteps(activeIndex: _processingStepIndex),
              ],
              const SizedBox(height: 16),
              Flexible(
                child: AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.state),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _body(colorScheme),
                ),
              ),
              if (_voice.canRetryTranscription &&
                  !_voice.captureActive &&
                  !_voice.isTranscribing) ...[
                const SizedBox(height: 10),
                Text(context.l10n.voiceRecordingSaved),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              _panelActions(context, acceptedTaskCount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panelHeader(BuildContext context) {
    final l10n = context.l10n;
    return VoicePanelSwipeArea(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!_reviewReady) ...[
            _VoicePulse(
              animation: _pulseController,
              active:
                  _voice.motionActive &&
                  !MediaQuery.disableAnimationsOf(context),
              listeningLevel: _voice.status == VoiceCaptureStatus.recording
                  ? _voice.amplitudeLevel
                  : null,
              icon: _voice.analyzing
                  ? LucideIcons.sparkles
                  : _voice.isTranscribing
                  ? LucideIcons.audioLines
                  : LucideIcons.mic,
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.voiceTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 3),
                Text(
                  _statusLabel(context),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('voice-collapse'),
            tooltip: l10n.voiceCollapse,
            onPressed: () => _setExpanded(false),
            icon: const Icon(LucideIcons.chevronDown),
          ),
          IconButton(
            tooltip: l10n.commonClose,
            onPressed: _voice.saving ? null : _closeVoice,
            icon: const Icon(LucideIcons.x),
          ),
        ],
      ),
    );
  }

  Widget _transcriptionModeRow(BuildContext context) {
    final l10n = context.l10n;
    final mode = _voice.transcriptionMode;
    String label(VoiceTranscriptionMode option) =>
        option == VoiceTranscriptionMode.system
        ? l10n.settingsVoiceTranscriptionSystem
        : l10n.settingsVoiceTranscriptionCloud;
    IconData icon(VoiceTranscriptionMode option) =>
        option == VoiceTranscriptionMode.system
        ? LucideIcons.mic
        : LucideIcons.cloud;

    final host = _voice.customHost ?? 'Pomodoist';
    final route = mode == VoiceTranscriptionMode.cloud
        ? l10n.customRouteCloud(host)
        : !kIsWeb &&
              !_voice.usesLocalVoiceModel &&
              (defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS)
        ? l10n.customRouteApple(host)
        : l10n.customRouteLocal(host);

    if (!_voice.transcriptionModeSelectable) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon(mode), size: 20),
        title: Text(l10n.settingsVoiceTranscriptionTitle),
        subtitle: Text(_voice.taskRouteReady ? route : label(mode)),
      );
    }
    return Column(
      key: const Key('voice-transcription-mode'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsVoiceTranscriptionTitle,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final option in VoiceTranscriptionMode.values)
              ChoiceChip(
                key: ValueKey('voice-transcription-${option.name}'),
                avatar: Icon(icon(option), size: 16),
                label: Text(label(option)),
                tooltip: option == VoiceTranscriptionMode.cloud
                    ? _voice.cloudTranscriptionAvailable
                          ? l10n.settingsVoiceTranscriptionCloudDescription
                          : l10n.settingsVoiceTranscriptionCloudRequiresSignIn
                    : null,
                selected: option == mode,
                onSelected:
                    _voice.canStart &&
                        (option == VoiceTranscriptionMode.system ||
                            _voice.cloudTranscriptionAvailable)
                    ? (selected) {
                        if (selected) {
                          _voiceActions.setTranscriptionMode(option);
                        }
                      }
                    : null,
              ),
          ],
        ),
        if (_voice.taskRouteReady)
          Text(route, style: Theme.of(context).textTheme.bodySmall),
        if (_voice.usesLocalVoiceModel &&
            _voice.error != VoiceQuickAddError.modelUnavailable &&
            _voice.error != VoiceQuickAddError.localEngine &&
            mode == VoiceTranscriptionMode.system &&
            !_voice.motionActive)
          const WhisperModelStatus(),
      ],
    );
  }

  Widget _voiceSmartModeRow(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Text(
          l10n.voiceSmartMode,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(width: 8),
        _smartModeSwitch(),
        const Spacer(),
        if (_voice.status == VoiceCaptureStatus.recording)
          Text(
            _recordingTimeLabel,
            key: const Key('voice-recording-countdown'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontFamily: AppTheme.monoTextStyle.fontFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  Widget _smartModeSwitch() => Semantics(
    label: context.l10n.voiceSmartMode,
    child: ShadSwitch(
      key: const Key('voice-smart-mode'),
      value: _voice.smartMode,
      enabled: !_voice.motionActive,
      onChanged: _voice.motionActive ? null : _voiceActions.setSmartMode,
    ),
  );

  Widget _panelActions(BuildContext context, int acceptedTaskCount) {
    final l10n = context.l10n;
    if (_reviewReady) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _voice.canRecord ? _startVoice : null,
              icon: const Icon(LucideIcons.mic),
              label: Text(l10n.voiceAgain),
            ),
          ),
          if (_voice.canRetryTranscription)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('voice-retry-transcription'),
                onPressed: _voice.canRecord
                    ? () => _voiceActions.start(retry: true)
                    : null,
                icon: const Icon(LucideIcons.rotateCw),
                label: Text(l10n.voiceRetryTranscription),
              ),
            ),
          FilledButton.icon(
            key: const Key('voice-add-all'),
            onPressed: _voice.saving || acceptedTaskCount == 0 ? null : _save,
            icon: const Icon(LucideIcons.check),
            label: Text(l10n.voiceAddCount(acceptedTaskCount)),
          ),
        ],
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: _voice.canRecord ? _startVoice : null,
          icon: const Icon(LucideIcons.mic),
          label: Text(
            _voice.transcript.isEmpty &&
                    _draftControllers.isEmpty &&
                    !_voice.canRetryTranscription
                ? l10n.voiceRecord
                : l10n.voiceAgain,
          ),
        ),
        OutlinedButton.icon(
          onPressed:
              _voice.captureActive && _voice.isCapturing && !_voice.stopping
              ? _voiceActions.stop
              : null,
          icon: const Icon(LucideIcons.square),
          label: Text(l10n.voiceStop),
        ),
        ..._recoveryActions(context),
        FilledButton.icon(
          onPressed:
              _voice.saving ||
                  acceptedTaskCount == 0 ||
                  _voice.captureActive ||
                  _voice.isCapturing ||
                  _voice.isTranscribing ||
                  _voice.analyzing
              ? null
              : _save,
          icon: const Icon(LucideIcons.check),
          label: Text(l10n.voiceAddCount(acceptedTaskCount)),
        ),
      ],
    );
  }

  List<Widget> _recoveryActions(BuildContext context) {
    final l10n = context.l10n;
    return [
      if (_voice.canRetryTranscription &&
          !_voice.captureActive &&
          !_voice.isTranscribing) ...[
        FilledButton.icon(
          key: const Key('voice-retry-transcription'),
          onPressed: _voice.canRecord
              ? () => _voiceActions.start(retry: true)
              : null,
          icon: const Icon(LucideIcons.rotateCw),
          label: Text(l10n.voiceRetryTranscription),
        ),
      ],
      if (_voice.needsPermissionRequest || _voice.settingsDestination != null)
        OutlinedButton.icon(
          key: const Key('voice-recover-access'),
          onPressed: _voice.canStart ? _voiceActions.recoverAccess : null,
          icon: const Icon(LucideIcons.settings2),
          label: Text(_recoveryLabel),
        ),
      if (_voice.canUseCloudFallback)
        OutlinedButton.icon(
          key: const Key('voice-use-cloud-transcription'),
          onPressed: _voice.canStart
              ? _voiceActions.useCloudTranscription
              : null,
          icon: const Icon(LucideIcons.cloud),
          label: Text(l10n.voiceUseCloudTranscription),
        ),
      if (_voice.canUseTranscriptAsTask)
        TextButton.icon(
          onPressed: _voiceActions.useTranscriptAsTask,
          icon: const Icon(LucideIcons.text),
          label: Text(l10n.customUseText),
        ),
      if (_error != null &&
          _voice.transcript.trim().isNotEmpty &&
          !_voice.captureActive &&
          !_voice.isTranscribing &&
          !_voice.analyzing)
        TextButton.icon(
          onPressed: _voice.canRecord ? _voiceActions.retryAnalysis : null,
          icon: const Icon(LucideIcons.rotateCw),
          label: Text(l10n.voiceRetryAnalysis),
        ),
    ];
  }

  Widget _body(ColorScheme colorScheme) {
    if (_voice.analyzing) {
      return _AnalysisPanel(
        key: const ValueKey('analysis'),
        transcript: _voice.transcript,
        progress: _analysisProgressController,
        activity: _pulseController,
      );
    }
    if (_draftControllers.isNotEmpty) {
      return _TaskDraftList(
        key: const ValueKey('drafts'),
        controllers: _draftControllers,
        defaultDate: widget.defaultDate,
        projectId: widget.projectId,
        priority: widget.defaultPriority,
        enabled: !_voice.saving && !_voice.motionActive,
        onChanged: () => _setSheetState(() {}),
        onRemove: _removeTask,
      );
    }
    if (_voice.transcript.isEmpty) {
      return const SizedBox.shrink(key: ValueKey('empty-transcript'));
    }
    return _TranscriptPanel(
      key: const ValueKey('transcript'),
      text: _voice.transcript,
      muted: false,
      colorScheme: colorScheme,
    );
  }

  String _statusLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (_voice.status) {
      VoiceCaptureStatus.idle => l10n.voiceStatusIdle,
      VoiceCaptureStatus.requestingPermission =>
        l10n.voiceStatusRequestingPermission,
      VoiceCaptureStatus.recording => l10n.voiceStatusRecording,
      VoiceCaptureStatus.transcribing => l10n.voiceStatusTranscribing,
      VoiceCaptureStatus.canceled => l10n.voiceStatusCanceled,
      VoiceCaptureStatus.unsupportedPlatform => l10n.voiceStatusUnsupported,
      VoiceCaptureStatus.error => l10n.voiceStatusError,
      VoiceCaptureStatus.completed =>
        _voice.analyzing ? l10n.voiceStatusAnalyzing : l10n.voiceStatusReview,
    };
  }

  String get _recordingTimeLabel {
    final minutes = _voice.recordingSecondsRemaining ~/ 60;
    final seconds = (_voice.recordingSecondsRemaining % 60).toString().padLeft(
      2,
      '0',
    );
    return '$minutes:$seconds';
  }

  String get _recoveryLabel {
    final l10n = context.l10n;
    if (_voice.needsPermissionRequest) return l10n.voiceAllowAccess;
    return switch (_voice.settingsDestination) {
      VoiceAccessSettings.microphone => l10n.voiceOpenMicrophoneSettings,
      VoiceAccessSettings.speech => l10n.voiceOpenSpeechSettings,
      VoiceAccessSettings.dictation => l10n.voiceEnableDictation,
      null => l10n.voiceAllowAccess,
    };
  }
}
