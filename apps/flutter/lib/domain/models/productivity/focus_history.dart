import 'package:pomodoist/domain/models/tasks/task_models.dart';

typedef RecordedFocus = ({
  DateTime start,
  int seconds,
  String? projectId,
  String? taskId,
});

/// Local wall-clock starts, with actual elapsed work calculated before conversion.
class FocusHistory {
  const FocusHistory.empty()
    : sessions = const [],
      _projects = const {},
      _tasks = const {};

  FocusHistory({
    required Iterable<RecordedFocus> sessions,
    required Map<String, ProjectItem> projects,
    required Map<String, ({String name, bool canOpen})> tasks,
  }) : sessions = List.unmodifiable(sessions),
       _projects = Map.unmodifiable(projects),
       _tasks = Map.unmodifiable(tasks);

  final List<RecordedFocus> sessions;
  final Map<String, ProjectItem> _projects;
  final Map<String, ({String name, bool canOpen})> _tasks;

  List<ProjectFocusSummary> projectsSince(DateTime start) {
    final first = calendarIndex(start);
    final grouped = <String?, Map<String?, ({int seconds, int intervals})>>{};
    for (final session in sessions) {
      if (calendarIndex(session.start) < first) continue;
      final project = grouped.putIfAbsent(session.projectId, () => {});
      final previous = project[session.taskId] ?? (seconds: 0, intervals: 0);
      project[session.taskId] = (
        seconds: previous.seconds + session.seconds,
        intervals: previous.intervals + 1,
      );
    }
    final result = <ProjectFocusSummary>[];
    for (final entry in grouped.entries) {
      final tasks =
          [
            for (final task in entry.value.entries)
              TaskFocusSummary(
                taskId: task.key,
                name: _tasks[task.key]?.name,
                canOpen: _tasks[task.key]?.canOpen ?? false,
                totalFocusSeconds: task.value.seconds,
                completedFocusIntervals: task.value.intervals,
              ),
          ]..sort((a, b) {
            final time = b.totalFocusSeconds.compareTo(a.totalFocusSeconds);
            return time != 0
                ? time
                : (a.taskId ?? '').compareTo(b.taskId ?? '');
          });
      result.add(
        ProjectFocusSummary(
          projectId: entry.key,
          project: _projects[entry.key],
          totalFocusSeconds: tasks.fold(0, (n, t) => n + t.totalFocusSeconds),
          completedFocusIntervals: tasks.fold(
            0,
            (n, t) => n + t.completedFocusIntervals,
          ),
          tasks: tasks,
        ),
      );
    }
    return result..sort((a, b) {
      final time = b.totalFocusSeconds.compareTo(a.totalFocusSeconds);
      return time != 0
          ? time
          : (a.projectId ?? '').compareTo(b.projectId ?? '');
    });
  }
}

/// Compare civil days without counting 23/25-hour days as partial days.
int calendarIndex(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

class ProjectFocusSummary {
  ProjectFocusSummary({
    required this.projectId,
    required this.project,
    required this.totalFocusSeconds,
    required this.completedFocusIntervals,
    required List<TaskFocusSummary> tasks,
  }) : tasks = List.unmodifiable(tasks);

  final String? projectId;
  final ProjectItem? project;
  final int totalFocusSeconds;
  final int completedFocusIntervals;
  final List<TaskFocusSummary> tasks;

  String? get name => project?.name;
  String? get color => project?.color;
  bool get isUnavailable =>
      projectId != null && (project == null || project!.isDeleted);
}

class TaskFocusSummary {
  const TaskFocusSummary({
    required this.taskId,
    required this.name,
    required this.canOpen,
    required this.totalFocusSeconds,
    required this.completedFocusIntervals,
  });

  final String? taskId;
  final String? name;
  final bool canOpen;
  final int totalFocusSeconds;
  final int completedFocusIntervals;
}
