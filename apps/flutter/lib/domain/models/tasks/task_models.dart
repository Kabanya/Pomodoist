import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const inboxProjectId = 'inbox';

class LabelNameTakenException implements Exception {}

class TaskSchedule {
  const TaskSchedule._({
    required this.kind,
    this.date,
    this.start,
    this.end,
    this.timeZone,
    this.recurrence,
    this.recurrenceSeriesId,
  });

  factory TaskSchedule.allDay(
    DateTime date, {
    TaskRecurrence? recurrence,
    String? recurrenceSeriesId,
  }) {
    return TaskSchedule._(
      kind: TaskScheduleKind.allDay,
      date: _dateOnly(date),
      recurrence: recurrence,
      recurrenceSeriesId: recurrence == null
          ? _cleanSeriesId(recurrenceSeriesId)
          : null,
    );
  }

  factory TaskSchedule.timed({
    required DateTime start,
    required DateTime end,
    String? timeZone,
    TaskRecurrence? recurrence,
    String? recurrenceSeriesId,
  }) {
    if (!end.isAfter(start)) {
      throw ArgumentError.value(end, 'end', 'End must be after start');
    }
    return TaskSchedule._(
      kind: TaskScheduleKind.timed,
      start: start.toUtc(),
      end: end.toUtc(),
      timeZone: timeZone,
      recurrence: recurrence,
      recurrenceSeriesId: recurrence == null
          ? _cleanSeriesId(recurrenceSeriesId)
          : null,
    );
  }

  final TaskScheduleKind kind;
  final DateTime? date;
  final DateTime? start;
  final DateTime? end;
  final String? timeZone;
  final TaskRecurrence? recurrence;
  final String? recurrenceSeriesId;

  bool get isAllDay => kind == TaskScheduleKind.allDay;
  bool get isTimed => kind == TaskScheduleKind.timed;
  bool get isRecurringOccurrence =>
      recurrence != null || recurrenceSeriesId != null;
  String? get recurrenceSeriesKey => recurrence?.seriesId ?? recurrenceSeriesId;

  DateTime get displayDate {
    return switch (kind) {
      TaskScheduleKind.allDay => date!,
      TaskScheduleKind.timed => _dateOnly(start!.toLocal()),
    };
  }

  Duration? get duration {
    if (!isTimed) {
      return null;
    }
    return end!.difference(start!);
  }

  TaskSchedule moveToDate(DateTime value) {
    if (isAllDay) {
      return TaskSchedule.allDay(
        value,
        recurrence: recurrence,
        recurrenceSeriesId: recurrenceSeriesId,
      );
    }
    final localStart = start!.toLocal();
    final movedStart = DateTime(
      value.year,
      value.month,
      value.day,
      localStart.hour,
      localStart.minute,
      localStart.second,
      localStart.millisecond,
      localStart.microsecond,
    );
    return TaskSchedule.timed(
      start: movedStart,
      end: movedStart.add(duration!),
      timeZone: timeZone,
      recurrence: recurrence,
      recurrenceSeriesId: recurrenceSeriesId,
    );
  }

  DateTime get occurrenceStartLocal {
    return switch (kind) {
      TaskScheduleKind.allDay => date!,
      TaskScheduleKind.timed => start!.toLocal(),
    };
  }

  TaskSchedule withRecurrence(TaskRecurrence? value) {
    return switch (kind) {
      TaskScheduleKind.allDay => TaskSchedule.allDay(date!, recurrence: value),
      TaskScheduleKind.timed => TaskSchedule.timed(
        start: start!,
        end: end!,
        timeZone: timeZone,
        recurrence: value,
      ),
    };
  }

  TaskSchedule withRecurrenceSeriesId(String? value) {
    return switch (kind) {
      TaskScheduleKind.allDay => TaskSchedule.allDay(
        date!,
        recurrenceSeriesId: value,
      ),
      TaskScheduleKind.timed => TaskSchedule.timed(
        start: start!,
        end: end!,
        timeZone: timeZone,
        recurrenceSeriesId: value,
      ),
    };
  }

  TaskSchedule withoutRecurrence({bool keepSeriesId = false}) {
    return withRecurrenceSeriesId(keepSeriesId ? recurrenceSeriesKey : null);
  }

  // Weekly selections follow the calendar in which the series was created.
  DateTime get recurrenceStart {
    if (isAllDay || timeZone == null) return occurrenceStartLocal;
    if (!tz.timeZoneDatabase.isInitialized) tz_data.initializeTimeZones();
    try {
      return tz.TZDateTime.from(start!, tz.getLocation(timeZone!));
    } on tz.LocationNotFoundException {
      return occurrenceStartLocal;
    }
  }

  /// Align a newly selected rule without moving an already matching date.
  TaskSchedule alignToWeekdays() {
    final days = recurrence?.weekdays;
    if (days == null || days.values.contains(recurrenceStart.weekday)) {
      return this;
    }
    // The first matching date anchors the cadence, even after a weekend.
    return _onWeekday(days.daysUntilNext(recurrenceStart.weekday, 1));
  }

  TaskSchedule _onWeekday(int offset) {
    final value = recurrenceStart;
    final day = value.day + offset;
    // Calendar arithmetic keeps the wall time across DST boundaries.
    if (value is! tz.TZDateTime) {
      return moveToDate(DateTime(value.year, value.month, day));
    }
    final next = tz.TZDateTime(
      value.location,
      value.year,
      value.month,
      day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    ).native;
    return TaskSchedule.timed(
      start: next,
      end: next.add(duration!),
      timeZone: timeZone,
      recurrence: recurrence,
    );
  }

  TaskSchedule nextOccurrence() {
    final repeat = recurrence;
    if (repeat == null) {
      return this;
    }
    final days = repeat.weekdays;
    if (days != null) {
      return _onWeekday(
        days.daysUntilNext(recurrenceStart.weekday, repeat.interval),
      );
    }
    return switch (kind) {
      TaskScheduleKind.allDay => TaskSchedule.allDay(
        _addRecurrence(date!, repeat),
        recurrence: repeat,
      ),
      TaskScheduleKind.timed => () {
        final localStart = start!.toLocal();
        final nextStart = _addRecurrence(localStart, repeat);
        return TaskSchedule.timed(
          start: nextStart,
          end: nextStart.add(duration!),
          timeZone: timeZone,
          recurrence: repeat,
        );
      }(),
    };
  }

  TaskSchedule nextOccurrenceAfter(DateTime now, {bool advanceFirst = false}) {
    final repeat = recurrence;
    if (repeat == null ||
        (!advanceFirst && occurrenceStartLocal.isAfter(now))) {
      return this;
    }
    final days = repeat.weekdays;
    if (days != null) {
      // Jump directly to the current cycle in calendar days. Iterate only
      // its selected dates, even if the device has been offline for years.
      final origin = recurrenceStart;
      final localNow = origin is tz.TZDateTime
          ? tz.TZDateTime.from(now, origin.location)
          : now.toLocal();
      DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
      final elapsed = dateOnly(localNow).difference(dateOnly(origin)).inDays;
      final period = 7 * repeat.interval;
      final cycle = elapsed < 0 ? 0 : (elapsed + origin.weekday - 1) ~/ period;
      final monday = cycle * period - origin.weekday + 1;
      for (final day in days.values) {
        final offset = monday + day - 1;
        if (offset <= 0 || offset < elapsed) continue;
        final candidate = _onWeekday(offset);
        if (candidate.occurrenceStartLocal.isAfter(now)) return candidate;
      }
      return _onWeekday(monday + period + days.values.first - 1);
    }
    var next = advanceFirst ? nextOccurrence() : this;
    while (!next.occurrenceStartLocal.isAfter(now.toLocal())) {
      next = next.nextOccurrence();
    }
    return next;
  }

  String toJsonString() {
    final json = switch (kind) {
      TaskScheduleKind.allDay => {
        'type': 'allDay',
        'date': _formatDate(date!),
        if (recurrence != null) 'recurrence': recurrence!.toJson(),
        if (recurrence == null && recurrenceSeriesId != null)
          'recurrenceSeriesId': recurrenceSeriesId,
      },
      TaskScheduleKind.timed => {
        'type': 'timed',
        'start': start!.toUtc().toIso8601String(),
        'end': end!.toUtc().toIso8601String(),
        if (timeZone != null && timeZone!.trim().isNotEmpty)
          'timeZone': timeZone,
        if (recurrence != null) 'recurrence': recurrence!.toJson(),
        if (recurrence == null && recurrenceSeriesId != null)
          'recurrenceSeriesId': recurrenceSeriesId,
      },
    };
    return jsonEncode(json);
  }

  static TaskSchedule? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, Object?>) {
      return null;
    }
    final type = decoded['type'];
    if (type == 'timed') {
      final start = _parseDateTime(decoded['start']);
      final end = _parseDateTime(decoded['end']);
      final recurrence = TaskRecurrence.fromJson(decoded['recurrence']);
      final recurrenceSeriesId = _cleanSeriesId(decoded['recurrenceSeriesId']);
      if (start == null || end == null || !end.isAfter(start)) {
        return null;
      }
      final timeZone = decoded['timeZone'];
      return TaskSchedule.timed(
        start: start,
        end: end,
        timeZone: timeZone is String ? timeZone : null,
        recurrence: recurrence,
        recurrenceSeriesId: recurrenceSeriesId,
      );
    }

    final date = _parseDateOnly(decoded['date']);
    final recurrence = TaskRecurrence.fromJson(decoded['recurrence']);
    final recurrenceSeriesId = _cleanSeriesId(decoded['recurrenceSeriesId']);
    if (date == null) {
      return null;
    }
    return TaskSchedule.allDay(
      date,
      recurrence: recurrence,
      recurrenceSeriesId: recurrenceSeriesId,
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  static DateTime? _parseDateOnly(Object? value) {
    if (value is! String) {
      return null;
    }
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      final parts = value.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    }
    final parsed = DateTime.tryParse(value);
    return parsed == null ? null : _dateOnly(parsed);
  }

  static DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static String? _cleanSeriesId(Object? value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _formatDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  static DateTime _addRecurrence(DateTime value, TaskRecurrence recurrence) {
    return switch (recurrence.unit) {
      TaskRecurrenceUnit.day => value.add(Duration(days: recurrence.interval)),
      TaskRecurrenceUnit.week => value.add(
        Duration(days: 7 * recurrence.interval),
      ),
      TaskRecurrenceUnit.month => _addMonths(value, recurrence.interval),
    };
  }

  static DateTime _addMonths(DateTime value, int months) {
    final targetMonth = value.month + months;
    final year = value.year + (targetMonth - 1) ~/ 12;
    final month = (targetMonth - 1) % 12 + 1;
    final day = value.day.clamp(1, _lastDayOfMonth(year, month)).toInt();
    return DateTime(
      year,
      month,
      day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }

  static int _lastDayOfMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskSchedule &&
            other.kind == kind &&
            other.date == date &&
            other.start == start &&
            other.end == end &&
            other.timeZone == timeZone &&
            other.recurrence == recurrence &&
            other.recurrenceSeriesId == recurrenceSeriesId;
  }

  @override
  int get hashCode => Object.hash(
    kind,
    date,
    start,
    end,
    timeZone,
    recurrence,
    recurrenceSeriesId,
  );
}

enum TaskScheduleKind { allDay, timed }

/// Nonempty selection of ISO weekdays in ascending order.
class TaskWeekdays {
  TaskWeekdays(Iterable<int> days)
    : values = List.unmodifiable(days.toList()..sort()) {
    if (values.isEmpty ||
        values.first < 1 ||
        values.last > 7 ||
        values.toSet().length != values.length) {
      throw ArgumentError.value(days, 'days');
    }
  }

  final List<int> values;

  int daysUntilNext(int current, int interval) {
    for (final day in values) {
      if (day > current) return day - current;
    }
    return 7 * interval - current + values.first;
  }

  @override
  bool operator ==(Object other) =>
      other is TaskWeekdays &&
      const ListEquality<int>().equals(values, other.values);

  @override
  int get hashCode => Object.hashAll(values);
}

class TaskRecurrence {
  const TaskRecurrence({
    required this.interval,
    required this.unit,
    required this.seriesId,
    this.weekdays,
  }) : assert(weekdays == null || unit == TaskRecurrenceUnit.week),
       assert(interval >= 1 && interval <= 999),
       assert(seriesId.length > 0);

  final int interval;
  final TaskRecurrenceUnit unit;
  final String seriesId;
  final TaskWeekdays? weekdays;

  Map<String, Object?> toJson() {
    return {
      'interval': interval,
      'unit': unit.name,
      'seriesId': seriesId,
      if (weekdays != null) 'weekdays': weekdays!.values,
    };
  }

  static TaskRecurrence? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final json = Map<String, Object?>.from(raw);
    final interval = json['interval'];
    TaskRecurrenceUnit? unit;
    for (final value in TaskRecurrenceUnit.values) {
      if (value.name == json['unit']) {
        unit = value;
        break;
      }
    }
    final seriesId = json['seriesId'];
    if (interval is! int ||
        interval < 1 ||
        interval > 999 ||
        unit == null ||
        seriesId is! String ||
        seriesId.trim().isEmpty) {
      return null;
    }
    final days = json['weekdays'];
    TaskWeekdays? weekdays;
    if (days != null) {
      if (unit != TaskRecurrenceUnit.week ||
          days is! List ||
          days.any((day) => day is! int)) {
        return null;
      }
      try {
        weekdays = TaskWeekdays(days.cast<int>());
      } on ArgumentError {
        return null;
      }
    }
    return TaskRecurrence(
      interval: interval,
      unit: unit,
      seriesId: seriesId,
      weekdays: weekdays,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskRecurrence &&
            other.interval == interval &&
            other.unit == unit &&
            other.weekdays == weekdays &&
            other.seriesId == seriesId;
  }

  @override
  int get hashCode => Object.hash(interval, unit, seriesId, weekdays);
}

enum TaskRecurrenceUnit { day, week, month }

class TaskItem {
  TaskItem({
    this.scopeId,
    this.createdBy,
    this.completedBy,
    List<String> assigneeIds = const [],
    List<String> prerequisiteIds = const [],
    this.canEdit = true,
    required this.id,
    required this.userId,
    required this.content,
    required this.projectId,
    required this.priority,
    required this.status,
    required this.completedFocusIntervals,
    required this.totalFocusSeconds,
    required this.orderKey,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.sectionId,
    this.parentId,
    this.dueJson,
    this.deadlineJson,
    this.durationSeconds,
    this.estimatedFocusIntervals,
    this.isFocusEstimateManual = false,
    this.dayOrder,
    this.isCollapsed = false,
    this.completedAt,
  }) : assigneeIds = List.unmodifiable(assigneeIds),
       prerequisiteIds = List.unmodifiable(prerequisiteIds);

  final String? scopeId;
  final String? createdBy;
  final String? completedBy;
  final List<String> assigneeIds;
  final List<String> prerequisiteIds;
  final bool canEdit;
  final String id;
  final String userId;
  final String content;
  final String? description;
  final String projectId;
  final String? sectionId;
  final String? parentId;
  final int priority;
  final String? dueJson;
  final String? deadlineJson;
  final int? durationSeconds;
  final String status;
  final int? estimatedFocusIntervals;
  final bool isFocusEstimateManual;
  final int completedFocusIntervals;
  final int totalFocusSeconds;
  final String orderKey;
  final int? dayOrder;
  final bool isCollapsed;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  bool get isCompleted => status == 'completed';

  DateTime? get dueDate {
    return schedule?.displayDate;
  }

  late final TaskSchedule? _schedule = TaskSchedule.fromJsonString(dueJson);
  TaskSchedule? get schedule => _schedule;

  int get remainingFocusIntervals {
    final estimate = estimatedFocusIntervals;
    if (estimate == null) {
      return 0;
    }
    final remaining = estimate - completedFocusIntervals;
    return remaining < 0 ? 0 : remaining;
  }
}

enum ProjectIcon {
  hash,
  folder,
  briefcase,
  house,
  bookOpen,
  code,
  heart,
  star,
  target,
  plane,
  music,
  coffee,
}

class ProjectItem {
  const ProjectItem({
    this.scopeId,
    this.canEdit = true,
    this.canManage = true,
    this.isOwner = true,
    required this.id,
    required this.userId,
    required this.name,
    required this.orderKey,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.icon,
    this.parentId,
    this.viewStyle = 'list',
    this.isFavorite = false,
    this.isArchived = false,
    this.isDeleted = false,
  });

  final String? scopeId;
  final bool canEdit;
  final bool canManage;
  final bool isOwner;
  final String id;
  final String userId;
  final String name;
  final String? color;
  final String? icon;
  final String? parentId;
  final String viewStyle;
  final bool isFavorite;
  final bool isArchived;
  final bool isDeleted;
  final String orderKey;
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum LabelIcon {
  tag,
  bookmark,
  flag,
  bolt,
  lightbulb,
  clock,
  bell,
  pin,
  phone,
  mail,
  link,
  wrench,
}

class LabelItem {
  const LabelItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.orderKey,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.icon,
    this.isFavorite = false,
    this.isDeleted = false,
  });

  final String id;
  final String userId;
  final String name;
  final String? color;
  final String? icon;
  final String orderKey;
  final bool isFavorite;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum LabelKind { user, kanbanStatus }

enum KanbanSystemKey { backlog, todo, inProgress, done }

class KanbanStatus {
  const KanbanStatus({
    required this.id,
    required this.userId,
    required this.name,
    required this.orderKey,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.systemKey,
  });

  final String id;
  final String userId;
  final String name;
  final String? color;
  final String orderKey;
  final KanbanSystemKey? systemKey;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isBacklog => systemKey == KanbanSystemKey.backlog;
  bool get isDone => systemKey == KanbanSystemKey.done;
  bool get isProtected => isBacklog || isDone;
}

class KanbanSettings {
  KanbanSettings({
    required this.id,
    required this.userId,
    required Iterable<String> selectedProjectIds,
    required this.focusStatusLabelId,
    required this.createdAt,
    required this.updatedAt,
  }) : selectedProjectIds = List.unmodifiable(selectedProjectIds);

  final String id;
  final String userId;
  final List<String> selectedProjectIds;
  final String focusStatusLabelId;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class KanbanCard {
  const KanbanCard({
    required this.task,
    required this.project,
    required this.statusId,
    required this.totalSubtasks,
    required this.completedSubtasks,
  });

  final TaskItem task;
  final ProjectItem project;
  final String statusId;
  final int totalSubtasks;
  final int completedSubtasks;
}

class KanbanBoardSnapshot {
  KanbanBoardSnapshot({
    required Iterable<KanbanStatus> statuses,
    required this.settings,
    required this.focusedStatusId,
    required Iterable<ProjectItem> availableProjects,
    required Map<String, List<KanbanCard>> cardsByStatusId,
  }) : statuses = List.unmodifiable(statuses),
       availableProjects = List.unmodifiable(availableProjects),
       cardsByStatusId = Map<String, List<KanbanCard>>.unmodifiable({
         for (final entry in cardsByStatusId.entries)
           entry.key: List<KanbanCard>.unmodifiable(entry.value),
       });

  final List<KanbanStatus> statuses;
  final KanbanSettings settings;

  /// The rendered column the board highlights, which is
  /// [KanbanSettings.focusStatusLabelId] resolved to the column that holds it so
  /// that a status which is only a member of a merged column still focuses that
  /// column. It keeps the stored label id when no column holds it.
  final String focusedStatusId;

  final List<ProjectItem> availableProjects;
  final Map<String, List<KanbanCard>> cardsByStatusId;

  List<KanbanCard> cardsForStatus(String statusId) {
    return cardsByStatusId[statusId] ?? const [];
  }
}

enum TaskQueryKind {
  inbox,
  today,
  upcoming,
  day,
  project,
  label,
  search,
  all,
  completed,
}

class TaskQuery {
  const TaskQuery({
    required this.kind,
    this.projectId,
    this.labelId,
    this.search,
    this.creatorId,
    this.assigneeId,
    this.now,
    this.date,
  });

  const TaskQuery.inbox() : this(kind: TaskQueryKind.inbox);
  const TaskQuery.today() : this(kind: TaskQueryKind.today);
  const TaskQuery.upcoming() : this(kind: TaskQueryKind.upcoming);
  const TaskQuery.day(DateTime date)
    : this(kind: TaskQueryKind.day, date: date);
  const TaskQuery.all() : this(kind: TaskQueryKind.all);
  const TaskQuery.completed() : this(kind: TaskQueryKind.completed);

  final TaskQueryKind kind;
  final String? projectId;
  final String? labelId;
  final String? search;
  final String? creatorId;
  final String? assigneeId;
  final DateTime? now;
  final DateTime? date;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskQuery &&
            other.kind == kind &&
            other.projectId == projectId &&
            other.labelId == labelId &&
            other.search == search &&
            other.creatorId == creatorId &&
            other.assigneeId == assigneeId &&
            other.now == now &&
            other.date == date;
  }

  @override
  int get hashCode => Object.hash(
    creatorId,
    assigneeId,
    kind,
    projectId,
    labelId,
    search,
    now,
    date,
  );
}

class CreateTaskInput {
  CreateTaskInput({
    required this.content,
    this.description,
    this.projectId,
    this.labelId,
    this.sectionId,
    this.parentId,
    this.priority,
    List<String> labelNames = const [],
    List<String> assigneeIds = const [],
    List<String> prerequisiteIds = const [],
    this.dueDate,
    this.schedule,
    this.deadline,
    this.durationSeconds,
    this.estimatedFocusIntervals,
    this.isFocusEstimateManual = false,
    this.kanbanStatusId,
  }) : labelNames = List.unmodifiable(labelNames),
       assigneeIds = List.unmodifiable(assigneeIds),
       prerequisiteIds = List.unmodifiable(prerequisiteIds);

  final String content;
  final String? description;
  final String? projectId;
  final String? labelId;
  final String? sectionId;
  final String? parentId;
  final int? priority;
  final List<String> labelNames;
  final List<String> assigneeIds;
  final List<String> prerequisiteIds;
  final DateTime? dueDate;
  final TaskSchedule? schedule;
  final DateTime? deadline;
  final int? durationSeconds;
  final int? estimatedFocusIntervals;
  final bool isFocusEstimateManual;
  final String? kanbanStatusId;
}

class UpdateTaskPatch {
  UpdateTaskPatch({
    this.content,
    this.description,
    this.updateDescription = false,
    this.priority,
    this.dueDate,
    this.schedule,
    this.clearSchedule = false,
    this.estimatedFocusIntervals,
    this.isFocusEstimateManual,
    this.isCollapsed,
    List<String>? labelNames,
    List<String>? prerequisiteIds,
  }) : prerequisiteIds = prerequisiteIds == null
           ? null
           : List.unmodifiable(prerequisiteIds),
       labelNames = labelNames == null ? null : List.unmodifiable(labelNames);

  final String? content;
  final String? description;
  final bool updateDescription;
  final int? priority;
  final DateTime? dueDate;
  final TaskSchedule? schedule;
  final bool clearSchedule;
  final int? estimatedFocusIntervals;
  final bool? isFocusEstimateManual;
  final bool? isCollapsed;
  final List<String>? labelNames;
  final List<String>? prerequisiteIds;
}

class UpdateProjectPatch {
  const UpdateProjectPatch({
    this.name,
    this.color,
    this.icon,
    this.isFavorite,
    this.isArchived,
  });

  final String? icon;

  final String? name;
  final String? color;
  final bool? isFavorite;
  final bool? isArchived;
}

class RemoteCalendarTaskInput {
  const RemoteCalendarTaskInput({
    required this.content,
    required this.schedule,
    required this.updatedAt,
    this.description,
    this.isCompleted = false,
  });

  final String content;
  final String? description;
  final TaskSchedule schedule;
  final bool isCompleted;
  final DateTime updatedAt;
}

class RemoteCalendarTaskPatch {
  const RemoteCalendarTaskPatch({
    required this.updatedAt,
    this.content,
    this.description,
    this.updateDescription = false,
    this.schedule,
    this.isCompleted,
    this.isDeleted,
  });

  final String? content;
  final String? description;
  final bool updateDescription;
  final TaskSchedule? schedule;
  final bool? isCompleted;
  final bool? isDeleted;
  final DateTime updatedAt;
}

class DeletedTaskBatch {
  DeletedTaskBatch({required Set<String> taskIds, required this.undoUntil})
    : taskIds = Set.unmodifiable(taskIds);

  final Set<String> taskIds;
  final DateTime undoUntil;
}
