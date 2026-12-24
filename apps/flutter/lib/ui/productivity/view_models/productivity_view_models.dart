import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/domain/models/productivity/achievement_models.dart';
import 'package:pomodoist/domain/models/productivity/focus_report.dart';
import 'package:pomodoist/domain/models/productivity/productivity_models.dart';

export 'package:pomodoist/domain/models/productivity/focus_report.dart';

class ReportsState {
  const ReportsState({
    required this.summary,
    required this.achievements,
    required this.today,
    this.projectPeriod = ReportsProjectPeriod.allTime,
    this.report,
    this.expandedProjectIds = const {},
  });
  final AsyncValue<ProductivitySummary> summary;
  final AsyncValue<List<AchievementItem>> achievements;
  final DateTime today;
  final ReportsProjectPeriod projectPeriod;
  final FocusReport? report;
  final Set<String?> expandedProjectIds;
}

final reportsViewModelProvider =
    NotifierProvider.autoDispose<ReportsViewModel, ReportsState>(
      ReportsViewModel.new,
    );

class ReportsViewModel extends Notifier<ReportsState> {
  ReportsProjectPeriod _projectPeriod = ReportsProjectPeriod.allTime;
  bool _alternate = false;
  ReportSelection? _selection;
  Set<String?> _expandedProjectIds = const {};

  @override
  ReportsState build() {
    final clock = ref.watch(clockProvider);
    final today = ref.watch(
      focusTickerProvider.select((tick) {
        final now = (tick.value ?? clock.now()).toLocal();
        return DateTime(now.year, now.month, now.day);
      }),
    );
    final summary = ref.watch(productivitySummaryProvider);
    return ReportsState(
      summary: summary,
      report: _report(summary.value, today),
      achievements: ref.watch(achievementsProvider),
      today: today,
      projectPeriod: _projectPeriod,
      expandedProjectIds: _expandedProjectIds,
    );
  }

  FocusReport? _report(ProductivitySummary? summary, DateTime today) {
    if (summary == null) return null;
    final report = FocusReport.fromSummary(
      summary,
      today,
      _projectPeriod,
      selection: _selection,
      alternate: _alternate,
    );
    if (report.selected == null) _selection = null;
    return report;
  }

  void filterProject(String? id) {
    final next = (id: id);
    _selection = _selection == next ? null : next;
    _updateProjectView();
  }

  void toggleGrouping() {
    if (_projectPeriod == ReportsProjectPeriod.today) return;
    _alternate = !_alternate;
    _updateProjectView();
  }

  void setProjectPeriod(ReportsProjectPeriod period) {
    if (_projectPeriod == period) return;
    _projectPeriod = period;
    _alternate = false;
    _expandedProjectIds = const {};
    _updateProjectView();
  }

  void toggleProject(String? projectId) {
    final expanded = {..._expandedProjectIds};
    if (!expanded.remove(projectId)) expanded.add(projectId);
    _expandedProjectIds = Set.unmodifiable(expanded);
    _updateProjectView(expansionOnly: true);
  }

  void _updateProjectView({bool expansionOnly = false}) {
    state = ReportsState(
      summary: state.summary,
      report: expansionOnly
          ? state.report
          : _report(state.summary.value, state.today),
      achievements: state.achievements,
      today: state.today,
      projectPeriod: _projectPeriod,
      expandedProjectIds: _expandedProjectIds,
    );
  }
}

final achievementsViewModelProvider =
    NotifierProvider.autoDispose<
      AchievementsViewModel,
      AsyncValue<List<AchievementItem>>
    >(AchievementsViewModel.new);

class AchievementsViewModel
    extends Notifier<AsyncValue<List<AchievementItem>>> {
  @override
  AsyncValue<List<AchievementItem>> build() => ref.watch(achievementsProvider);
}
