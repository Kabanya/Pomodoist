import 'package:pomodoist/data/repositories/focus/focus_repository.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/use_cases/focus/complete_expired_focus_interval_use_case.dart';
import 'package:pomodoist/utils/timer_engine.dart';

/// No per-second messages. The launcher counts down to [end] locally.
class AndroidFocusSnapshot {
  const AndroidFocusSnapshot(this.run, this.interval, this.preset, this.title);

  final FocusRunItem? run;
  final FocusIntervalItem? interval;
  final FocusPresetItem? preset;
  final String? title;

  bool get isBreak => interval != null && interval!.type != 'work';
  int get total =>
      run?.targetWorkIntervals ?? preset?.intervalsBeforeLongBreak ?? 1;
  int get ordinal =>
      ((run?.completedWorkIntervals ?? 0) + (isBreak ? 0 : 1)).clamp(1, total);
  DateTime? get end {
    final current = interval;
    if (current == null || current.status != 'running') return null;
    return calculateExpectedEndAt(
      startedAt: current.startedAt,
      plannedSeconds: current.plannedSeconds,
      pausedTotalSeconds: current.pausedTotalSeconds,
    );
  }

  int seconds(DateTime now) {
    final current = interval;
    if (current == null) return preset?.workSeconds ?? 1500;
    if (current.status == 'ready') return current.plannedSeconds;
    return calculateRemaining(
      now: now,
      startedAt: current.startedAt,
      plannedSeconds: current.plannedSeconds,
      pausedTotalSeconds: current.pausedTotalSeconds,
      pausedAt: current.pausedAt,
    ).inSeconds;
  }

  // Bind the action to the phase that was on screen when the user tapped.
  // Never toggle the current interval blindly after a cold engine start.
  String? get command => switch (interval?.status) {
    null when run == null => 'start',
    'running' when preset?.allowPause == true => 'pause:${interval!.id}',
    'paused' => 'resume:${interval!.id}',
    'ready' => 'begin:${interval!.id}',
    _ => null,
  };
}

class AndroidFocusWidgetUseCase {
  AndroidFocusWidgetUseCase(this.focus, this.tasks, this.presetId);
  final FocusRepository focus;
  final TaskRepository tasks;
  final String? presetId;

  Future<AndroidFocusSnapshot> read() async {
    final run = await focus.watchActiveRun().first;
    final interval = await focus.watchActiveInterval().first;
    final preset = selectedFocusPresetOrDefault(
      await focus.watchPresets().first,
      run?.presetId ?? presetId,
    );
    final taskId = run?.taskId;
    final task = taskId == null ? null : await tasks.watchTask(taskId).first;
    return AndroidFocusSnapshot(
      run,
      interval,
      preset,
      task != null && !task.isDeleted && task.scopeId == null
          ? task.content
          : null,
    );
  }

  Future<AndroidFocusSnapshot> execute(String command, DateTime now) async {
    final state = await read();
    if (state.end?.isAfter(now) == false) {
      await CompleteExpiredFocusIntervalUseCase(focus)(state.interval, now);
      return read();
    }
    if (state.command != command || state.interval?.runId != state.run?.id) {
      return state;
    }
    switch (command.split(':').first) {
      case 'start':
        (await focus.startRun(
          StartFocusRunInput(presetId: state.preset?.id),
          now: now,
        )).getOrThrow();
      case 'pause':
        (await focus.pauseActiveInterval(now: now)).getOrThrow();
      case 'resume':
        (await focus.resumeActiveInterval(now: now)).getOrThrow();
      case 'begin':
        (await focus.startReadyInterval()).getOrThrow();
    }
    return read();
  }
}
