import 'package:pomodoist/domain/models/calendar/external_calendar.dart';
import 'package:rrule/rrule.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

typedef _Property = ({String? zone, String value});
typedef _Event = Map<String, List<_Property>>;

bool _ready = false;

// Recurrences advance in the source's wall clock, including across DST.
// UTC fields here represent civil time until _local converts each occurrence.
DateTime _wall(String value) => DateTime.parse(
  value.endsWith('Z')
      ? value
      : value.length == 8
      ? '${value}T000000Z'
      : '${value}Z',
);

DateTime _local(DateTime wall, String? zone) {
  if (zone == 'UTC') return wall.toLocal();
  if (zone == null) {
    return DateTime(
      wall.year,
      wall.month,
      wall.day,
      wall.hour,
      wall.minute,
      wall.second,
    );
  }
  if (!_ready) {
    zones.initializeTimeZones();
    _ready = true;
  }
  return tz.TZDateTime(
    tz.getLocation(zone),
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
    wall.second,
  ).toLocal();
}

DateTime _date(_Property p) => _local(_wall(p.value), p.zone);

Iterable<_Event> _components(String text) sync* {
  final lines = text
      .replaceAll(RegExp(r'\r?\n[ \t]'), '')
      .split(RegExp(r'\r?\n'));
  _Event? event;
  bool opened = false, closed = false;
  var depth = 0;
  for (final line in lines) {
    final colon = line.indexOf(':');
    if (colon < 1) continue;
    final key = line.substring(0, colon);
    final value = line.substring(colon + 1);
    final name = key.split(';').first.toUpperCase();
    if (name == 'BEGIN') {
      if (event != null) {
        depth++;
      } else if (value == 'VCALENDAR') {
        opened = true;
      } else if (value == 'VEVENT') {
        event = {};
      }
    } else if (name == 'END') {
      if (depth > 0) {
        depth--;
      } else if (value == 'VEVENT' && event != null) {
        yield event;
        event = null;
      } else if (value == 'VCALENDAR') {
        closed = true;
      }
    } else if (event != null && depth == 0) {
      final zone = RegExp(
        r';TZID="?([^";]+)',
        caseSensitive: false,
      ).firstMatch(key)?.group(1);
      (event[name] ??= []).add((
        zone: value.endsWith('Z') ? 'UTC' : zone,
        value: value,
      ));
    }
  }
  if (!opened || !closed || event != null) {
    throw const FormatException('Invalid calendar');
  }
}

Duration _duration(String value) {
  final match = RegExp(
    r'^P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$',
  ).firstMatch(value);
  if (match == null) throw const FormatException('Invalid duration');
  int number(int index) => int.parse(match[index] ?? '0');
  return Duration(
    days: number(1) * 7 + number(2),
    hours: number(3),
    minutes: number(4),
    seconds: number(5),
  );
}

Iterable<DateTime> _dates(List<_Property>? properties) sync* {
  if (properties == null) return;
  for (final p in properties) {
    for (final value in p.value.split(',')) {
      yield _local(_wall(value), p.zone);
    }
  }
}

List<ExternalEvent> parseCalendar(String text, CalendarWindow window) {
  final events = _components(text).toList();
  final overrides = <String, Set<DateTime>>{};
  for (final event in events) {
    final original = event['RECURRENCE-ID']?.first;
    final id = event['UID']?.first.value;
    if (original != null && id != null) {
      (overrides[id] ??= {}).add(_date(original));
    }
  }
  final output = <ExternalEvent>[];
  for (final event in events) {
    if (event['STATUS']?.first.value == 'CANCELLED') continue;
    final from = event['DTSTART']?.first;
    if (from == null) continue;
    final start = _date(from);
    final allDay = from.value.length == 8;
    final until = event['DTEND']?.first;
    final duration = event['DURATION']?.first.value;
    final length = until != null
        ? (allDay
              ? _wall(until.value).difference(_wall(from.value))
              : _date(until).difference(start))
        : duration != null
        ? _duration(duration)
        : Duration(days: allDay ? 1 : 0);
    final title = (event['SUMMARY']?.first.value ?? '').replaceAllMapped(
      RegExp(r'\\([nN,;\\])'),
      (m) => m[1]!.toLowerCase() == 'n' ? ' ' : m[1]!,
    );
    final excluded = _dates(event['EXDATE']).toSet();
    if (!event.containsKey('RECURRENCE-ID')) {
      excluded.addAll(overrides[event['UID']?.first.value] ?? const {});
    }
    final starts = {start, ..._dates(event['RDATE'])};
    for (final rule in event['RRULE'] ?? const <_Property>[]) {
      // Reject very high-frequency expansions before iterating an untrusted feed.
      if (!RegExp(
            r'(^|;)FREQ=(DAILY|WEEKLY|MONTHLY|YEARLY)(;|$)',
          ).hasMatch(rule.value) ||
          RegExp(
            r'(^|;)(INTERVAL=0+($|;)|BYSECOND=|BYMINUTE=)',
          ).hasMatch(rule.value)) {
        throw const FormatException('Unsupported frequency');
      }
      const margin = Duration(days: 2);
      final first = _wall(from.value);
      final lower = window.start.toUtc().subtract(length).subtract(margin);
      final upper = window.end.toUtc().add(margin);
      if (!first.isBefore(upper)) continue;
      // UNTIL is inclusive and may be UTC even when DTSTART is in a named zone.
      final parts = rule.value.split(';');
      final limit = parts.where((p) => p.startsWith('UNTIL=')).firstOrNull;
      final raw = limit?.substring(6);
      final cutoff = raw == null
          ? null
          : _local(_wall(raw), raw.endsWith('Z') ? 'UTC' : from.zone);
      if (limit != null) parts.remove(limit);
      final recurrence = RecurrenceRule.fromString('RRULE:${parts.join(';')}');
      final times = recurrence.getInstances(
        start: first,
        after: lower.isAfter(first) ? lower : null,
        before: upper,
      );
      for (final time in times) {
        final local = _local(time, from.zone);
        if (cutoff != null && local.isAfter(cutoff)) break;
        starts.add(local);
        if (starts.length > 5000) {
          throw const FormatException('Too many instances');
        }
      }
    }
    for (final time in starts) {
      if (excluded.contains(time)) continue;
      final end = allDay
          ? DateTime(time.year, time.month, time.day + length.inDays)
          : time.add(
              length > Duration.zero ? length : const Duration(minutes: 1),
            );
      final item = ExternalEvent(title, time, end, allDay: allDay);
      if (item.overlaps(window)) output.add(item);
      if (output.length > 10000) throw const FormatException('Too many events');
    }
  }
  return output;
}
