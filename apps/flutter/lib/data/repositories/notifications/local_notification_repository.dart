import 'package:pomodoist/domain/models/habits/habit_models.dart';
import 'package:pomodoist/domain/models/notifications/habit_reminder_status.dart';
import 'package:pomodoist/data/repositories/notifications/habit_reminder_plan.dart';
import 'package:pomodoist/data/repositories/notifications/notification_repository.dart';
import 'package:pomodoist/data/services/local/preferences_service.dart';
import 'package:pomodoist/data/services/notifications/notification_scheduler.dart';
import 'package:pomodoist/domain/models/notifications/notification_copy.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/utils/clock.dart';

const _reengagementReminderHour = 20;
const _reengagementReminderMinute = 30;
const _reengagementHorizonDays = 30;
const _reengagementCycleStartKey =
    'notifications.reengagement.cycleStartMonday';

/// Wraps the platform scheduler and owns the notification policy that used to
/// live in composition: which task-start notifications are desired, when the
/// reengagement reminder fires, and which localized copy is used.
class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(
    this._scheduler,
    this._copy, {
    Clock clock = const SystemClock(),
    PreferencesService? preferences,
  }) : _clock = clock,
       _preferences = preferences;

  final Clock _clock;
  final PreferencesService? _preferences;

  final NotificationScheduler _scheduler;
  final NotificationCopy Function() _copy;
  Future<void> _habitUpdate = Future<void>.value();
  Future<void> _taskUpdate = Future<void>.value();
  final _taskSignatures =
      <String, ({DateTime start, String title, String body})>{};
  int _habitRevision = 0;
  ({List<Habit> habits, List<HabitCheckIn> checkIns})? _habitRequest;

  Future<void> _refreshHabitCapacity() async {
    final request = _habitRequest;
    if (request == null) return;
    await syncHabitNotifications(
      habits: request.habits,
      checkIns: request.checkIns,
      now: _clock.now(),
    );
  }

  Future<void> _reengagementUpdate = Future<void>.value();
  int _reengagementRevision = 0;
  DateTime? _reengagementCycleStartMonday;

  Future<void> _queueReengagementUpdate(Future<void> Function() update) {
    final previous = _reengagementUpdate;
    final revision = ++_reengagementRevision;
    final current = () async {
      try {
        await previous;
      } catch (_) {
        // A failed update must not prevent the next cancellation or refresh.
      }
      if (revision == _reengagementRevision) {
        await update();
      }
    }();
    _reengagementUpdate = current;
    return current.whenComplete(_refreshHabitCapacity);
  }

  @override
  Future<HabitReminderStatus> syncHabitNotifications({
    required List<Habit> habits,
    required List<HabitCheckIn> checkIns,
    required DateTime now,
  }) {
    _habitRequest = (
      habits: List.unmodifiable(habits),
      checkIns: List.unmodifiable(checkIns),
    );
    final previous = _habitUpdate;
    final revision = ++_habitRevision;
    final update = () async {
      try {
        await previous;
      } catch (_) {}
      if (!_scheduler.supportsHabitReminders) {
        return HabitReminderStatus.unsupported;
      }
      if (revision != _habitRevision) return HabitReminderStatus.available;
      try {
        await _scheduler.cancelHabitNotifications();
        if (!habits.any(
          (h) =>
              !h.isDeleted &&
              h.reminderMinutes != null &&
              !h.isFinishedOn(now.toLocal()),
        )) {
          return HabitReminderStatus.available;
        }
        if (!await _scheduler.requestHabitPermission()) {
          return HabitReminderStatus.denied;
        }
        final queue = planHabitReminders(
          habits: habits,
          checkIns: checkIns,
          now: now,
          budget: await _scheduler.habitNotificationBudget(),
        );
        final copy = _copy();
        for (var i = 0; i < queue.length; i++) {
          if (revision != _habitRevision) break;
          final reminder = queue[i];
          await _scheduler.scheduleHabitReminder(
            id: NotificationScheduler.habitNotificationBaseId + i,
            habitId: reminder.habitId,
            scheduledAt: reminder.scheduledAt,
            title: copy.habitReminderTitle,
            body: reminder.title,
          );
        }
        return HabitReminderStatus.available;
      } catch (_) {
        return HabitReminderStatus.failed;
      }
    }();
    _habitUpdate = update.then((_) {});
    return update;
  }

  @override
  Future<void> initialize() => _scheduler.initialize();

  @override
  Future<void> refreshLanguage() => _scheduler.refreshLanguage();

  @override
  Future<void> requestPermission() =>
      _scheduler.requestNotificationPermissions();

  @override
  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String intervalType,
  }) {
    return _scheduler
        .scheduleFocusIntervalEnd(
          expectedEndAt: expectedEndAt,
          title: 'pomodoist',
          body: _scheduler.focusCompletedBody(intervalType),
        )
        .whenComplete(_refreshHabitCapacity);
  }

  @override
  Future<void> cancelFocusIntervalEnd() =>
      _scheduler.cancelFocusNotification().whenComplete(_refreshHabitCapacity);

  @override
  Future<void> syncTaskStartNotifications({
    required List<TaskItem> tasks,
    required DateTime now,
  }) {
    final update = _taskUpdate
        .catchError((Object _) {})
        .then((_) => _syncTaskStarts(tasks, now));
    _taskUpdate = update;
    return update;
  }

  Future<void> _syncTaskStarts(List<TaskItem> tasks, DateTime now) async {
    try {
      final desired = <String, TaskItem>{};
      for (final task in tasks) {
        final schedule = task.schedule;
        if (task.isCompleted ||
            task.isDeleted ||
            schedule == null ||
            !schedule.isTimed ||
            !schedule.start!.toLocal().isAfter(now.toLocal())) {
          continue;
        }
        desired[task.id] = task;
      }

      final pending = await _scheduler.pendingTaskStartTaskIds();
      for (final taskId in pending.difference(desired.keys.toSet())) {
        await _scheduler.cancelTaskStart(taskId);
        _taskSignatures.remove(taskId);
      }
      _taskSignatures.removeWhere((id, _) => !desired.containsKey(id));
      if (desired.isEmpty) {
        return;
      }

      final title = _copy().taskStarting;
      var requested = false;
      for (final task in desired.values) {
        final signature = (
          start: task.schedule!.start!,
          title: title,
          body: task.content,
        );
        if (pending.contains(task.id) &&
            _taskSignatures[task.id] == signature) {
          continue;
        }
        if (!requested) {
          await _scheduler.requestNotificationPermissions();
          requested = true;
        }
        await _scheduler.scheduleTaskStart(
          taskId: task.id,
          startAt: task.schedule!.start!,
          title: title,
          body: task.content,
        );
        _taskSignatures[task.id] = signature;
      }
    } finally {
      await _refreshHabitCapacity();
    }
  }

  @override
  Future<void> syncReengagementReminder({
    required bool enabled,
    required DateTime now,
    required bool hasProgressToday,
  }) => _queueReengagementUpdate(() async {
    if (!enabled) {
      await _scheduler.cancelReengagementReminder();
      return;
    }

    final localNow = now.toLocal();
    final DateTime cycleStart;
    try {
      cycleStart = await _loadReengagementCycleStart(localNow);
    } catch (_) {
      await _scheduler.cancelReengagementReminder();
      rethrow;
    }

    await _scheduler.requestNotificationPermissions();
    await _scheduler.scheduleReengagementReminder(
      scheduledDates: _reengagementReminderDates(
        localNow,
        cycleStart,
        hasProgressToday: hasProgressToday,
      ),
      copy: _copy(),
    );
  });

  Future<DateTime> _loadReengagementCycleStart(DateTime localNow) async {
    if (_reengagementCycleStartMonday case final DateTime cached) return cached;

    final values = await _preferences?.read(const [_reengagementCycleStartKey]);
    final stored = values?.getOrThrow()[_reengagementCycleStartKey];
    final monday = stored is String ? DateTime.tryParse(stored) : null;
    if (monday != null && monday.isUtc && monday.weekday == DateTime.monday) {
      return _reengagementCycleStartMonday = DateTime.utc(
        monday.year,
        monday.month,
        monday.day,
      );
    }

    final firstMonday = DateTime.utc(
      localNow.year,
      localNow.month,
      localNow.day - localNow.weekday + DateTime.monday,
    );
    final saved = await _preferences?.write({
      _reengagementCycleStartKey: firstMonday.toIso8601String(),
    });
    saved?.getOrThrow();
    return _reengagementCycleStartMonday = firstMonday;
  }

  @override
  Future<void> cancelReengagementReminder() =>
      _queueReengagementUpdate(_scheduler.cancelReengagementReminder);
}

List<DateTime> _reengagementReminderDates(
  DateTime localNow,
  DateTime cycleStartMonday, {
  required bool hasProgressToday,
}) {
  // Use UTC midnights for date arithmetic so a daylight-saving transition
  // cannot shorten or lengthen a calendar week.
  final today = DateTime.utc(localNow.year, localNow.month, localNow.day);
  final firstOffset =
      hasProgressToday || !_reengagementTime(today).isAfter(localNow) ? 1 : 0;
  final dates = <DateTime>[];
  for (
    var offset = firstOffset;
    offset < firstOffset + _reengagementHorizonDays;
    offset++
  ) {
    final day = DateTime.utc(today.year, today.month, today.day + offset);
    final daysFromStart = day.difference(cycleStartMonday).inDays;
    if (daysFromStart < 0) continue;

    final weekShift =
        (daysFromStart ~/ DateTime.daysPerWeek) % DateTime.daysPerWeek;
    final weekday = day.weekday - DateTime.monday;
    final firstWeekFriday = DateTime.friday - DateTime.monday;
    if (weekday == weekShift ||
        weekday == (weekShift + firstWeekFriday) % DateTime.daysPerWeek) {
      dates.add(_reengagementTime(day));
    }
  }
  return dates;
}

DateTime _reengagementTime(DateTime day) => DateTime(
  day.year,
  day.month,
  day.day,
  _reengagementReminderHour,
  _reengagementReminderMinute,
);
