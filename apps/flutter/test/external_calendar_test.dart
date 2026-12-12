import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/external_calendar_dependencies.dart';
import 'package:pomodoist/data/repositories/calendar/external_calendar_repository_impl.dart';
import 'package:pomodoist/data/services/local/custom_model_key_store.dart';
import 'package:pomodoist/ui/tasks/view_models/external_calendar_view_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pomodoist/data/services/external_calendar/calendar_reader.dart';
import 'package:pomodoist/data/services/external_calendar/ical.dart';
import 'package:pomodoist/ui/tasks/view_models/calendar_view_model.dart';

const feed = r'''BEGIN:VCALENDAR
VERSION:2.0
BEGIN:VEVENT
UID:class
DTSTART;TZID=Europe/Berlin:20260323T090000
DTEND;TZID=Europe/Berlin:20260323T103000
RRULE:FREQ=WEEKLY;BYDAY=MO;COUNT=4
EXDATE;TZID=Europe/Berlin:20260406T090000
SUMMARY:Lecture\, Room
  42
BEGIN:VALARM
DURATION:PT10M
END:VALARM
END:VEVENT
BEGIN:VEVENT
UID:class
RECURRENCE-ID;TZID=Europe/Berlin:20260413T090000
DTSTART;TZID=Europe/Berlin:20260414T100000
DURATION:PT1H
SUMMARY:Moved
END:VEVENT
END:VCALENDAR''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final window = (
    start: DateTime.utc(2026, 3, 20),
    end: DateTime.utc(2026, 4, 30),
  );
  test(
    'UTC until includes the last wall-clock occurrence and skips future series',
    () {
      final events = parseCalendar('''BEGIN:VCALENDAR
BEGIN:VEVENT
DTSTART;TZID=Europe/Berlin:20260323T090000
RRULE:FREQ=WEEKLY;UNTIL=20260330T070000Z
END:VEVENT
BEGIN:VEVENT
DTSTART:20270501T100000Z
RRULE:FREQ=DAILY
END:VEVENT
END:VCALENDAR''', window);
      expect(events.map((e) => e.start.toUtc()), [
        DateTime.utc(2026, 3, 23, 8),
        DateTime.utc(2026, 3, 30, 7),
      ]);
    },
  );

  test(
    'sources are owner-scoped, deduplicated and removable, errors isolated',
    () async {
      final storage = CustomModelKeyStore(sessionOnly: true);
      final reader = CalendarReader(
        client: () => MockClient(
          (req) async => req.url.host == 'broken.example'
              ? http.Response('error', 500)
              : http.Response(feed, 200),
        ),
      );
      final repo = ExternalCalendarRepositoryImpl(storage, reader, 'user');
      const source = ExternalCalendar(
        ExternalCalendarKind.feed,
        'Classes',
        'https://example.org/a.ics',
      );
      const broken = ExternalCalendar(
        ExternalCalendarKind.feed,
        'Unavailable',
        'https://broken.example/a.ics',
      );
      await repo.save([broken]);
      final container = ProviderContainer(
        overrides: [externalCalendarRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final controller = container.read(externalCalendarsProvider.notifier);
      await container.read(externalCalendarsProvider.future);
      await controller.changeSource(source);
      await controller.changeSource(source);
      expect((await repo.load()).length, 2);
      expect(
        await ExternalCalendarRepositoryImpl(storage, reader, 'other').load(),
        isEmpty,
      );
      final provider = externalEventsProvider(window);
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      final result = await container.read(provider.future);
      expect(result.failed, ['Unavailable']);
      expect(result.events.length, 3);
      await controller.changeSource(source, remove: true);
      expect((await container.read(provider.future)).events, isEmpty);
      await controller.changeSource(broken, remove: true);
      expect(await repo.load(), isEmpty);
    },
  );

  test(
    'weekly timetable preserves wall time, exceptions, moves and folded titles',
    () {
      final events = parseCalendar(feed, window);
      expect(events.map((e) => e.title), [
        'Lecture, Room 42',
        'Lecture, Room 42',
        'Moved',
      ]);
      expect(events.map((e) => e.start.toUtc()), [
        DateTime.utc(2026, 3, 23, 8),
        DateTime.utc(2026, 3, 30, 7),
        DateTime.utc(2026, 4, 14, 8),
      ]);
      expect(events.last.end.toUtc(), DateTime.utc(2026, 4, 14, 9));
    },
  );

  test(
    'all-day events use exclusive local dates and cancelled events are absent',
    () {
      final events = parseCalendar('''BEGIN:VCALENDAR
BEGIN:VEVENT
DTSTART;VALUE=DATE:20260329
DTEND;VALUE=DATE:20260331
END:VEVENT
BEGIN:VEVENT
DTSTART:20260329T101500Z
STATUS:CANCELLED
END:VEVENT
END:VCALENDAR''', window);
      expect(events.single.allDay, isTrue);
      expect(events.single.start, DateTime(2026, 3, 29));
      expect(events.single.end, DateTime(2026, 3, 31));
    },
  );

  test(
    'webcal loads over HTTPS without credentials and rejects non-calendar data',
    () async {
      final reader = CalendarReader(
        client: () => MockClient((request) async {
          expect(request.url.scheme, 'https');
          expect(request.headers.containsKey('Authorization'), isFalse);
          expect(request.method, 'GET');
          return http.Response('<html>login</html>', 200);
        }),
      );
      await expectLater(
        reader.read(
          const ExternalCalendar(
            ExternalCalendarKind.feed,
            'Test',
            'webcal://example.org/a.ics',
          ),
          window,
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'CalDAV uses a bounded read-only REPORT and parses namespaced calendar-data',
    () async {
      final reader = CalendarReader(
        client: () => MockClient((request) async {
          expect(request.method, 'REPORT');
          expect(request.headers['Depth'], '1');
          expect(
            request.headers['Authorization'],
            'Basic ${base64Encode(utf8.encode("abc:token"))}',
          );
          expect(
            request.body,
            contains('start="20260320T000000Z" end="20260430T000000Z"'),
          );
          return http.Response(
            '''<d:multistatus xmlns:d="DAV:" xmlns:x="urn:ietf:params:xml:ns:caldav">
        <d:response><d:propstat><d:prop><x:calendar-data><![CDATA[$feed]]></x:calendar-data></d:prop></d:propstat></d:response>
        </d:multistatus>''',
            207,
          );
        }),
      );
      final events = await reader.read(
        const ExternalCalendar(
          ExternalCalendarKind.calDav,
          'Test',
          'https://example.org/calendar/',
          username: 'abc',
          password: 'token',
        ),
        window,
      );
      expect(events.length, 3);
    },
  );

  test('never sends credentials over an insecure transport', () async {
    final reader = CalendarReader(
      client: () => MockClient((_) async => fail('No request expected')),
    );
    await expectLater(
      reader.read(
        const ExternalCalendar(
          ExternalCalendarKind.calDav,
          'Test',
          'http://example.org/',
          username: 'abc',
          password: 'token',
        ),
        window,
      ),
      throwsFormatException,
    );
  });

  test(
    'selected Android calendar, all-day dates, padded range and filtering',
    () async {
      const channel = MethodChannel('pomodoist/device_calendars');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'calendars') {
          return [
            {'id': '42', 'name': 'DAVx⁵'},
          ];
        }
        expect(call.method, 'events');
        expect(call.arguments['id'], '42');
        return [
          for (final day in [10, 23])
            {
              'title': 'Test',
              'start': DateTime.utc(2026, 3, day).millisecondsSinceEpoch,
              'end': DateTime.utc(2026, 3, day + 1).millisecondsSinceEpoch,
              'allDay': true,
            },
        ];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final reader = CalendarReader();
      final calendars = await reader.deviceCalendars();
      final items = await reader.read(calendars.single, window);
      expect(items.single.start, DateTime(2026, 3, 23));
    },
  );

  test('spanning events split into lanes without adding tasks', () {
    final days = buildCalendarPresentation(
      [],
      [],
      DateTime(2026, 3, 23),
      CalendarMode.week,
      firstWeekday: 1,
    ).days;
    final events = [
      ExternalEvent('A', DateTime(2026, 3, 23, 23), DateTime(2026, 3, 24, 1)),
      ExternalEvent('B', DateTime(2026, 3, 24), DateTime(2026, 3, 24, 2)),
    ];
    expect(CalendarAgenda(days.first, events).timed.single.endMinutes, 1440);
    final second = CalendarAgenda(days[1], events);
    expect(second.lanes.map((e) => e.$2), [0, 1]);
    expect(second.lanes.first.$3, 2);
    expect(days[1].tasks, isEmpty);
  });
}
