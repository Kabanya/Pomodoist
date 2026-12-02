import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:pomodoist/domain/models/app_flavor.dart';
import 'package:pomodoist/domain/models/notifications/notification_copy.dart';
import 'package:pomodoist/utils/clock.dart';

import 'package:pomodoist/data/services/notifications/android_alarm_policy.dart';

class NotificationScheduler {
  NotificationScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    NotificationCopy Function()? localizations,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _localizations = localizations ?? NotificationCopy.english;

  final NotificationCopy Function() _localizations;

  String focusCompletedBody(String type) => switch (type) {
    'work' => _localizations().focusCompleted,
    'longBreak' => _localizations().longBreakCompleted,
    _ => _localizations().breakCompleted,
  };

  NotificationDetails localizedDetails(NotificationDetails base) {
    final copy = _localizations();
    final channel = base.android!;
    final (name, description) = switch (channel.channelId) {
      'focus' => (copy.focusChannel, copy.focusDescription),
      'task_start' => (copy.taskChannel, copy.taskDescription),
      'habits' => (copy.habitChannel, copy.habitDescription),
      _ => (copy.returnChannel, copy.returnDescription),
    };
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.channelId,
        name,
        channelDescription: description,
        importance: channel.importance,
        priority: channel.priority,
      ),
      iOS: base.iOS,
      macOS: base.macOS,
      windows: base.windows,
    );
  }

  static const int habitNotificationBaseId = 44000;
  static const String habitPayloadPrefix = 'habit.reminder:';
  bool get supportsHabitReminders =>
      !kIsWeb &&
      defaultTargetPlatform != TargetPlatform.linux &&
      defaultTargetPlatform != TargetPlatform.fuchsia;
  static const NotificationDetails habitDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'habits',
      'Habits',
      channelDescription: 'Reminders for unfinished daily habit goals',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  Future<bool> requestHabitPermission() async {
    await initialize();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false,
      TargetPlatform.iOS =>
        await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false,
      TargetPlatform.macOS =>
        await _plugin
                .resolvePlatformSpecificImplementation<
                  MacOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, badge: true, sound: true) ??
            false,
      TargetPlatform.windows => true,
      _ => false,
    };
  }

  Future<int> habitNotificationBudget() async {
    await initialize();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    if (defaultTargetPlatform != TargetPlatform.iOS) return 30;
    final pending = await _plugin.pendingNotificationRequests();
    return habitNotificationCapacity(pending);
  }

  static int habitNotificationCapacity(
    Iterable<PendingNotificationRequest> pending,
  ) {
    final other = pending
        .where((p) => !(p.payload?.startsWith(habitPayloadPrefix) ?? false))
        .toList();
    final reserve = other.any((p) => p.id == focusNotificationId) ? 0 : 1;
    return (64 - other.length - reserve).clamp(0, 30);
  }

  static tz.TZDateTime habitReminderDate(DateTime day) =>
      _localReminderDate(day, tz.local);

  static tz.TZDateTime _localReminderDate(DateTime day, tz.Location location) =>
      tz.TZDateTime(
        location,
        day.year,
        day.month,
        day.day,
        day.hour,
        day.minute,
      );

  Future<void> cancelHabitNotifications() async {
    if (!supportsHabitReminders) return;
    await initialize();
    for (var i = 0; i < 30; i++) {
      await _plugin.cancel(id: habitNotificationBaseId + i);
    }
  }

  Future<void> scheduleHabitReminder({
    required int id,
    required String habitId,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {
    if (!supportsHabitReminders) return;
    await initialize();
    await _scheduleTimeSensitive(
      (mode) => _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: habitReminderDate(scheduledAt),
        notificationDetails: localizedDetails(habitDetails),
        androidScheduleMode: mode,
        payload: '$habitPayloadPrefix$habitId',
      ),
    );
  }

  static const int focusNotificationId = 42;
  static const int reengagementNotificationId = 43;
  static const int reengagementNotificationBaseId = 43000;
  // Cancel the whole range used by past versions that queued daily reminders.
  static const int _legacyReengagementReminderCount = 30;
  static const String taskStartPayloadPrefix = 'task.start:';

  /// Platform notification initialization for the running flavor.
  ///
  /// A getter rather than a constant because the Windows app name, app user
  /// model id and toast activation GUID all differ per flavor: side-by-side
  /// installs must never activate each other's notifications.
  static InitializationSettings get initializationSettings =>
      InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: const DarwinInitializationSettings(),
        macOS: const DarwinInitializationSettings(),
        linux: const LinuxInitializationSettings(
          defaultActionName: 'Open Pomodoist',
        ),
        windows: WindowsInitializationSettings(
          appName: appFlavor.displayName,
          appUserModelId: appFlavor.applicationId,
          guid: appFlavor.windowsToastGuid,
        ),
      );

  static const NotificationDetails focusDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'focus',
      'Focus',
      channelDescription: 'Focus interval completion notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  static const NotificationDetails reengagementDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'return_reminders',
      'Return reminders',
      channelDescription: 'Gentle reminders to return to Pomodoist',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  static const NotificationDetails taskStartDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_start',
      'Task start',
      channelDescription: 'Task start notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> refreshLanguage() async {
    if (kIsWeb) return;
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      for (final details in [
        focusDetails,
        taskStartDetails,
        reengagementDetails,
        habitDetails,
      ]) {
        final channel = localizedDetails(details).android!;
        await android?.createNotificationChannel(
          AndroidNotificationChannel(
            channel.channelId,
            channel.channelName,
            description: channel.channelDescription,
            importance: channel.importance,
          ),
        );
      }
    }
    if (defaultTargetPlatform == TargetPlatform.linux) {
      _initialized = false;
      await initialize();
    }
  }

  Future<void> initialize() async {
    if (_initialized || kIsWeb) {
      _initialized = true;
      return;
    }

    tz_data.initializeTimeZones();
    final localTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimeZone.identifier));
    await _plugin.initialize(
      settings: InitializationSettings(
        android: initializationSettings.android,
        iOS: initializationSettings.iOS,
        macOS: initializationSettings.macOS,
        windows: initializationSettings.windows,
        linux: LinuxInitializationSettings(
          defaultActionName: _localizations().openApp,
        ),
      ),
    );
    _initialized = true;
  }

  Future<void> _scheduleTimeSensitive(
    Future<void> Function(AndroidScheduleMode mode) schedule,
  ) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
      return;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await scheduleAndroidAlarm(
      canScheduleExact: () async => android?.canScheduleExactNotifications(),
      schedule: schedule,
    );
  }

  Future<void> scheduleFocusIntervalEnd({
    required DateTime expectedEndAt,
    required String title,
    required String body,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }

    final scheduled = tz.TZDateTime.from(expectedEndAt.toLocal(), tz.local);
    await _scheduleTimeSensitive(
      (mode) => _plugin.zonedSchedule(
        id: focusNotificationId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        androidScheduleMode: mode,
        notificationDetails: localizedDetails(focusDetails),
        payload: 'focus.interval.end',
      ),
    );
  }

  Future<void> scheduleReengagementReminder({
    required List<DateTime> scheduledDates,
    required NotificationCopy copy,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }

    final timeZone = await FlutterTimezone.getLocalTimezone();
    // Use one-shot requests so each week can have a different pair of days.
    await replaceReengagementReminders(
      scheduledDates: scheduledDates,
      location: tz.getLocation(timeZone.identifier),
      cancel: (id) => _plugin.cancel(id: id),
      schedule: (reminder) {
        final message = copy.returnMessageFor(reminder.scheduledDate);
        return _plugin.zonedSchedule(
          id: reminder.id,
          title: message.title,
          body: message.body,
          scheduledDate: reminder.scheduledDate,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: localizedDetails(reengagementDetails),
          payload: 'reengagement',
        );
      },
    );
  }

  Future<void> scheduleTaskStart({
    required String taskId,
    required DateTime startAt,
    required String title,
    required String body,
  }) async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }

    final id = taskStartNotificationId(taskId);
    final scheduled = tz.TZDateTime.from(startAt.toLocal(), tz.local);
    await _scheduleTimeSensitive(
      (mode) => _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        androidScheduleMode: mode,
        notificationDetails: localizedDetails(taskStartDetails),
        payload: '$taskStartPayloadPrefix$taskId',
      ),
    );
  }

  Future<void> requestNotificationPermissions() async {
    await initialize();
    if (kIsWeb) {
      return;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      case TargetPlatform.iOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      case TargetPlatform.macOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return;
    }
  }

  Future<void> cancelReengagementReminder() async {
    await initialize();
    if (kIsWeb) {
      return;
    }
    await cancelReengagementReminders((id) => _plugin.cancel(id: id));
  }

  Future<void> cancelFocusNotification() async {
    await initialize();
    if (kIsWeb) {
      return;
    }
    await _plugin.cancel(id: focusNotificationId);
  }

  Future<void> cancelTaskStart(String taskId) async {
    await initialize();
    if (kIsWeb) {
      return;
    }
    await _plugin.cancel(id: taskStartNotificationId(taskId));
  }

  Future<Set<String>> pendingTaskStartTaskIds() async {
    await initialize();
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      return const {};
    }
    final pending = await _plugin.pendingNotificationRequests();
    return {
      for (final request in pending)
        if (request.payload?.startsWith(taskStartPayloadPrefix) ?? false)
          request.payload!.substring(taskStartPayloadPrefix.length),
    };
  }

  static int taskStartNotificationId(String taskId) {
    var hash = 0x811c9dc5;
    for (final codeUnit in taskId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 100000 + hash;
  }

  static Future<void> replaceReengagementReminders({
    required List<DateTime> scheduledDates,
    required tz.Location location,
    required Future<void> Function(int id) cancel,
    required Future<void> Function(
      ({int id, tz.TZDateTime scheduledDate}) reminder,
    )
    schedule,
    Clock clock = const SystemClock(),
  }) async {
    await cancelReengagementReminders(cancel);
    var id = reengagementNotificationBaseId;
    for (final date in scheduledDates) {
      final scheduledDate = _localReminderDate(date, location);
      if (!scheduledDate.isAfter(clock.now())) continue;
      await schedule((id: id, scheduledDate: scheduledDate));
      id++;
    }
  }

  static Future<void> cancelReengagementReminders(
    Future<void> Function(int id) cancel,
  ) async {
    await cancel(reengagementNotificationId);
    for (var index = 0; index < _legacyReengagementReminderCount; index++) {
      await cancel(reengagementNotificationBaseId + index);
    }
  }
}
