import 'package:pomodoist/domain/models/productivity/focus_history.dart';

export 'package:pomodoist/domain/models/productivity/focus_history.dart';

class ProductivitySummary {
  ProductivitySummary({
    required this.completedTasks,
    required this.completedFocusIntervals,
    required this.totalFocusSeconds,
    required this.plannedFocusIntervals,
    required this.openTasks,
    required this.allTimeCompletedTasks,
    required this.allTimeCompletedFocusIntervals,
    this.history = const FocusHistory.empty(),
    List<ProductivityDaySummary> lastSevenDays = const [],
    List<ProjectFocusSummary> todayProjects = const [],
    List<ProjectFocusSummary> lastSevenDaysProjects = const [],
  }) : lastSevenDays = List.unmodifiable(lastSevenDays),
       todayProjects = List.unmodifiable(todayProjects),
       lastSevenDaysProjects = List.unmodifiable(lastSevenDaysProjects);

  final FocusHistory history;
  final int completedTasks;
  final int completedFocusIntervals;
  final int totalFocusSeconds;
  final int plannedFocusIntervals;
  final int openTasks;
  final int allTimeCompletedTasks;
  final int allTimeCompletedFocusIntervals;
  final List<ProductivityDaySummary> lastSevenDays;
  final List<ProjectFocusSummary> todayProjects;
  final List<ProjectFocusSummary> lastSevenDaysProjects;
}

class ProductivityDaySummary {
  const ProductivityDaySummary({
    required this.localDate,
    required this.completedTasks,
    required this.completedFocusIntervals,
    required this.totalFocusSeconds,
  });

  final DateTime localDate;
  final int completedTasks;
  final int completedFocusIntervals;
  final int totalFocusSeconds;
}
