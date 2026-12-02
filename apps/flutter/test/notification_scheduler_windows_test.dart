import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/services/notifications/notification_scheduler.dart';
import 'package:pomodoist/domain/models/app_flavor.dart';
import 'package:pomodoist/domain/models/notifications/notification_copy.dart';
import 'package:pomodoist/utils/clock.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz_data.initializeTimeZones);

  tearDown(() => setAppFlavor(buildTimeAppFlavor ?? AppFlavor.production));

  group('Android reengagement scheduling', () {
    const timeZoneChannel = MethodChannel('flutter_timezone');
    const notificationsChannel = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    final messenger = binding.defaultBinaryMessenger;
    late String deviceZone;
    late List<MethodCall> scheduled;

    setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

    setUp(() {
      final previousTarget = debugDefaultTargetPlatformOverride;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      deviceZone = 'Europe/Berlin';
      scheduled = [];
      messenger.setMockMethodCallHandler(
        timeZoneChannel,
        (_) async => deviceZone,
      );
      messenger.setMockMethodCallHandler(notificationsChannel, (call) async {
        if (call.method == 'zonedSchedule') scheduled.add(call);
        return call.method == 'initialize' ? true : null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(timeZoneChannel, null);
        messenger.setMockMethodCallHandler(notificationsChannel, null);
        notificationsChannel.setMethodCallHandler(null);
        debugDefaultTargetPlatformOverride = previousTarget;
      });
    });

    test('a second replacement uses the new device timezone', () async {
      final scheduler = NotificationScheduler();
      final date = DateTime(DateTime.now().year + 1, 3, 29, 20, 30);
      for (final zone in ['Europe/Berlin', 'America/New_York']) {
        deviceZone = zone;
        await scheduler.scheduleReengagementReminder(
          scheduledDates: [date],
          copy: const NotificationCopy.english(),
        );
        expect(scheduled.last.arguments['timeZoneName'], zone);
        expect(
          scheduled.last.arguments['scheduledDateTime'],
          endsWith('T20:30:00'),
        );
      }
      expect(scheduled, hasLength(2));
    });

    test('an expired slot does not prevent scheduling later slots', () async {
      final scheduler = NotificationScheduler();
      await scheduler.scheduleReengagementReminder(
        scheduledDates: [
          DateTime(2000, 1, 1, 20, 30),
          DateTime(DateTime.now().year + 1, 3, 29, 20, 30),
        ],
        copy: const NotificationCopy.english(),
      );
      expect(scheduled, hasLength(1));
      expect(scheduled.single.arguments['id'], 43000);
    });
  });

  test(
    'Reengagement dates keep the local time across daylight saving',
    () async {
      final berlin = tz.getLocation('Europe/Berlin');
      final scheduled = <tz.TZDateTime>[];
      await NotificationScheduler.replaceReengagementReminders(
        scheduledDates: [
          DateTime(2026, 3, 25, 20, 30),
          DateTime(2026, 3, 29, 20, 30),
        ],
        location: berlin,
        clock: FixedClock(DateTime.utc(2026, 3, 25)),
        cancel: (_) async {},
        schedule: (reminder) async => scheduled.add(reminder.scheduledDate),
      );

      expect(scheduled, [
        tz.TZDateTime(berlin, 2026, 3, 25, 20, 30),
        tz.TZDateTime(berlin, 2026, 3, 29, 20, 30),
      ]);
      expect(scheduled.first.timeZoneOffset, const Duration(hours: 1));
      expect(scheduled.last.timeZoneOffset, const Duration(hours: 2));
    },
  );

  test('Windows notifications use the Pomodoist package identity', () {
    final windows = NotificationScheduler.initializationSettings.windows;

    expect(windows, isNotNull);
    expect(windows!.appName, AppFlavor.production.displayName);
    expect(windows.appUserModelId, AppFlavor.production.applicationId);
    expect(windows.guid, AppFlavor.production.windowsToastGuid);

    expect(NotificationScheduler.focusDetails.windows, isNotNull);
    expect(NotificationScheduler.reengagementDetails.windows, isNotNull);
    expect(NotificationScheduler.taskStartDetails.windows, isNotNull);
  });

  test('Windows notifications follow the running flavor identity', () {
    for (final flavor in AppFlavor.values) {
      setAppFlavor(flavor);
      final windows = NotificationScheduler.initializationSettings.windows;

      expect(windows!.appName, flavor.displayName, reason: flavor.name);
      expect(windows.appUserModelId, flavor.applicationId, reason: flavor.name);
      expect(windows.guid, flavor.windowsToastGuid, reason: flavor.name);
    }
  });

  test('Reminder replacement cancels the whole range first', () async {
    final legacyIds = [43, for (var id = 43000; id <= 43029; id++) id];
    final pending = {42, ...legacyIds, 44000};
    final canceled = <int>[];

    await NotificationScheduler.replaceReengagementReminders(
      scheduledDates: [
        DateTime(2026, 10, 24, 20, 30),
        DateTime(2026, 10, 28, 20, 30),
      ],
      location: tz.UTC,
      clock: FixedClock(DateTime.utc(2026, 10, 24)),
      cancel: (id) async {
        canceled.add(id);
        pending.remove(id);
      },
      schedule: (reminder) async {
        expect(canceled, legacyIds);
        pending.add(reminder.id);
      },
    );

    expect(pending, {42, 43000, 43001, 44000});
  });
}
