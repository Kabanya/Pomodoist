import 'dart:math' as math;

import 'package:pomodoist/domain/models/productivity/productivity_models.dart';

enum ReportsProjectPeriod {
  today,
  lastSevenDays,
  lastThirtyDays,
  lastYear,
  allTime,
}

enum ReportGrouping { hour, day, week, month }

/// A null selection means all projects. A selection with a null id is unlinked.
typedef ReportSelection = ({String? id});
typedef FocusBucket = ({DateTime start, DateTime end, int seconds});

class FocusReport {
  FocusReport._(
    this.start,
    this.end,
    this.projects,
    this.selected,
    this.intervals,
    this.buckets,
    this.grouping,
    this.hourly,
    this.weekdays,
  );

  final DateTime start;
  final DateTime end;
  final List<ProjectFocusSummary> projects;
  final ProjectFocusSummary? selected;
  final int intervals;
  final List<FocusBucket> buckets;
  final ReportGrouping grouping;
  // Seconds by local start weekday (Monday first) and local start hour.
  final List<List<int>> hourly;
  final List<int> weekdays;

  late final int duration = buckets.fold(0, (n, b) => n + b.seconds);
  late final int dayCount = calendarIndex(end) - calendarIndex(start) + 1;
  late final int average = (duration / dayCount).round();
  late final int allProjectsDuration = projects.fold(
    0,
    (n, p) => n + p.totalFocusSeconds,
  );
  late final List<int> byHour = List.generate(
    24,
    (h) => hourly.fold<int>(0, (n, row) => n + row[h]),
  );
  late final List<double> daily = List.generate(7, (i) => cell(i, 0, 24));
  late final List<double> parts = [
    for (final h in [6, 12, 18, 0]) hourAverage(h, 6),
  ];

  double hourAverage(int startHour, int hours) =>
      byHour
          .getRange(startHour, startHour + hours)
          .fold<int>(0, (n, v) => n + v) /
      dayCount;
  double cell(int day, int hour, int span) => weekdays[day] == 0
      ? 0
      : hourly[day].getRange(hour, hour + span).fold<int>(0, (n, v) => n + v) /
            weekdays[day];

  ({int day, int hour})? peak(int span) {
    double best = 0;
    ({int day, int hour})? result;
    for (var d = 0; d < 7; d++) {
      for (var h = 0; h < 24; h += span) {
        final seconds = cell(d, h, span);
        if (seconds > best) {
          best = seconds;
          result = (day: d, hour: h);
        }
      }
    }
    return result;
  }

  /// Round shares together so that the legend adds up to exactly 100%.
  late final List<int> shares = _shares();
  List<int> _shares() {
    final total = allProjectsDuration;
    if (total == 0) return List.filled(projects.length, 0);
    final weights = projects.map((p) => p.totalFocusSeconds * 100).toList();
    final values = weights.map((v) => v ~/ total).toList();
    final indices = List.generate(values.length, (i) => i)
      ..sort((a, b) {
        final order = (weights[b] % total).compareTo(weights[a] % total);
        return order == 0 ? a.compareTo(b) : order;
      });
    final extra = 100 - values.fold<int>(0, (n, v) => n + v);
    for (final i in indices.take(extra)) {
      values[i]++;
    }
    return values;
  }

  factory FocusReport.fromSummary(
    ProductivitySummary summary,
    DateTime today,
    ReportsProjectPeriod period, {
    ReportSelection? selection,
    bool alternate = false,
  }) {
    final history = summary.history;
    final end = DateTime(today.year, today.month, today.day);
    // Subtract a year from the exclusive end so both February lengths work.
    final tomorrow = DateTime(end.year, end.month, end.day + 1);
    final last = calendarIndex(end);
    final first = switch (period) {
      ReportsProjectPeriod.today => last,
      ReportsProjectPeriod.lastSevenDays => last - 6,
      ReportsProjectPeriod.lastThirtyDays => last - 29,
      ReportsProjectPeriod.lastYear => calendarIndex(
        DateTime(tomorrow.year - 1, tomorrow.month, tomorrow.day),
      ),
      ReportsProjectPeriod.allTime => history.sessions.fold<int>(
        last,
        (d, s) => math.min(d, calendarIndex(s.start)),
      ),
    };
    final count = last - first + 1;
    DateTime date(int offset) =>
        DateTime(end.year, end.month, end.day + offset - count + 1);
    final start = date(0);
    final projects = switch (period) {
      ReportsProjectPeriod.today => summary.todayProjects,
      ReportsProjectPeriod.lastSevenDays => summary.lastSevenDaysProjects,
      _ => history.projectsSince(start),
    };
    final selected = selection == null
        ? null
        : projects.where((p) => p.projectId == selection.id).firstOrNull;
    final weekdays = List.generate(
      7,
      (d) => count ~/ 7 + (((d + 1 - start.weekday) % 7) < count % 7 ? 1 : 0),
    );
    final hourly = List.generate(7, (_) => List.filled(24, 0));
    final grouping = switch (period) {
      ReportsProjectPeriod.today => ReportGrouping.hour,
      ReportsProjectPeriod.lastSevenDays ||
      ReportsProjectPeriod.lastThirtyDays =>
        alternate ? ReportGrouping.hour : ReportGrouping.day,
      ReportsProjectPeriod.lastYear || ReportsProjectPeriod.allTime =>
        alternate ? ReportGrouping.month : ReportGrouping.week,
    };
    int monthIndex(DateTime d) =>
        (d.year - start.year) * 12 + d.month - start.month;
    final size = switch (grouping) {
      ReportGrouping.hour => 24,
      ReportGrouping.day => count,
      ReportGrouping.week => (count + 6) ~/ 7,
      ReportGrouping.month => monthIndex(end) + 1,
    };
    final values = List.filled(size, 0);
    var sessions = 0;
    for (final s in history.sessions) {
      if (selected != null && s.projectId != selected.projectId) continue;
      final d = s.start;
      final offset = calendarIndex(d) - first;
      if (offset < 0 || offset >= count) continue;
      sessions++;
      hourly[d.weekday - 1][d.hour] += s.seconds;
      final index = switch (grouping) {
        ReportGrouping.hour => d.hour,
        ReportGrouping.day => offset,
        ReportGrouping.week => offset ~/ 7,
        ReportGrouping.month => monthIndex(d),
      };
      values[index] += s.seconds;
    }
    final buckets = List.generate(size, (i) {
      // Hour labels represent wall-clock slots even on a DST transition.
      final from = switch (grouping) {
        ReportGrouping.hour => DateTime.utc(
          start.year,
          start.month,
          start.day,
          i,
        ),
        ReportGrouping.day => date(i),
        ReportGrouping.week => date(i * 7),
        ReportGrouping.month =>
          i == 0 ? start : DateTime(start.year, start.month + i),
      };
      final to = switch (grouping) {
        ReportGrouping.hour => from.add(const Duration(hours: 1)),
        ReportGrouping.day => from,
        ReportGrouping.week => date(math.min(count - 1, i * 7 + 6)),
        ReportGrouping.month =>
          i == size - 1 ? end : DateTime(start.year, start.month + i + 1, 0),
      };
      return (start: from, end: to, seconds: values[i]);
    });
    return FocusReport._(
      start,
      end,
      projects,
      selected,
      sessions,
      buckets,
      grouping,
      hourly,
      weekdays,
    );
  }
}
