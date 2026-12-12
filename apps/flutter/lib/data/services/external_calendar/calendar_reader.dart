import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pomodoist/domain/models/calendar/external_calendar.dart';
import 'package:xml/xml.dart';

import 'ical.dart';

class CalendarReader {
  CalendarReader({http.Client Function()? client})
    : _client = client ?? http.Client.new;
  final http.Client Function() _client;
  static const _channel = MethodChannel('pomodoist/device_calendars');

  Future<List<ExternalCalendar>> deviceCalendars() async {
    final rows = await _channel.invokeListMethod<Map>('calendars');
    return [
      for (final row in rows!)
        ExternalCalendar(ExternalCalendarKind.android, row['name'], row['id']),
    ];
  }

  Future<List<ExternalEvent>> read(
    ExternalCalendar source,
    CalendarWindow window,
  ) async {
    if (source.kind == ExternalCalendarKind.android) {
      final rows = await _channel.invokeListMethod<Map>('events', {
        'id': source.address,
        'start': window.start
            .subtract(const Duration(days: 1))
            .millisecondsSinceEpoch,
        'end': window.end.add(const Duration(days: 1)).millisecondsSinceEpoch,
      });
      return rows!.map(deviceEvent).where((e) => e.overlaps(window)).toList();
    }

    final client = _client();
    try {
      final data = await _download(
        client,
        source,
        window,
      ).timeout(const Duration(seconds: 20));
      return await compute(_parse, (data, source.kind, window));
    } finally {
      client.close();
    }
  }

  static Future<String> _download(
    http.Client client,
    ExternalCalendar source,
    CalendarWindow window,
  ) async {
    final dav = source.kind == ExternalCalendarKind.calDav;
    var url = Uri.parse(source.address);
    if (!dav && url.scheme == 'webcal') url = url.replace(scheme: 'https');
    if (url.scheme != 'https' ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty ||
        url.hasFragment) {
      throw const FormatException('Expected an HTTPS calendar URL');
    }
    final request = http.Request(dav ? 'REPORT' : 'GET', url)
      ..followRedirects = false;
    if (dav) {
      if (source.username.isEmpty ||
          source.username.contains(':') ||
          source.password.isEmpty) {
        throw const FormatException('Missing credentials');
      }
      final basic = base64Encode(
        utf8.encode('${source.username}:${source.password}'),
      );
      request.headers['Authorization'] = 'Basic $basic';
      request.headers['Depth'] = '1';
      request.headers['Content-Type'] = 'application/xml; charset=utf-8';
      request.body =
          '''<?xml version="1.0" encoding="utf-8"?>
<C:calendar-query xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:caldav">
  <D:prop><C:calendar-data/></D:prop>
  <C:filter><C:comp-filter name="VCALENDAR"><C:comp-filter name="VEVENT">
    <C:time-range start="${_stamp(window.start)}" end="${_stamp(window.end)}"/>
  </C:comp-filter></C:comp-filter></C:filter>
</C:calendar-query>''';
    }
    final response = await client.send(request);
    if (response.statusCode != (dav ? 207 : 200)) {
      throw const FormatException('Calendar request failed');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > 8 * 1024 * 1024) {
        throw const FormatException('Calendar too large');
      }
      bytes.add(chunk);
    }
    return utf8.decode(bytes.takeBytes());
  }

  static String _stamp(DateTime value) =>
      "${value.toUtc().toIso8601String().split('.').first.replaceAll(RegExp('[-:]'), '')}Z";

  static List<ExternalEvent> _parse(
    (String, ExternalCalendarKind, CalendarWindow) args,
  ) {
    final (data, kind, window) = args;
    if (kind == ExternalCalendarKind.feed) return parseCalendar(data, window);
    final root = XmlDocument.parse(data).rootElement;
    if (root.name.local != 'multistatus') {
      throw const FormatException('Invalid CalDAV response');
    }
    final events = <ExternalEvent>[];
    for (final row in root.childElements.where(
      (e) => e.name.local == 'response',
    )) {
      final parts = row.descendantElements.where(
        (e) => e.name.local == 'calendar-data',
      );
      if (parts.isEmpty) throw const FormatException('Missing calendar data');
      for (final part in parts) {
        events.addAll(parseCalendar(part.innerText, window));
      }
    }
    return events;
  }

  static ExternalEvent deviceEvent(Map row) {
    final allDay = row['allDay'] as bool;
    DateTime date(String key) {
      final value = DateTime.fromMillisecondsSinceEpoch(
        row[key],
        isUtc: allDay,
      );
      // CalendarContract stores all-day dates at midnight UTC.
      return allDay ? DateTime(value.year, value.month, value.day) : value;
    }

    final start = date('start');
    final end = date('end');
    return ExternalEvent(
      row['title'],
      start,
      end.isAfter(start) ? end : start.add(const Duration(minutes: 1)),
      allDay: allDay,
    );
  }
}
