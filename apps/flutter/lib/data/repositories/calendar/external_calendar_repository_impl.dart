import 'dart:convert';

import 'package:pomodoist/data/services/external_calendar/calendar_reader.dart';
import 'package:pomodoist/data/services/local/custom_model_key_store.dart';
import 'package:pomodoist/domain/models/calendar/external_calendar.dart';
import 'external_calendar_repository.dart';

class ExternalCalendarRepositoryImpl implements ExternalCalendarRepository {
  ExternalCalendarRepositoryImpl(this._storage, this._reader, String? owner)
    : _key = 'externalCalendars.v1.${owner ?? "guest"}';

  final CustomModelKeyStore _storage;
  final CalendarReader _reader;
  final String _key;

  @override
  Future<List<ExternalCalendar>> load() async {
    final json = await _storage.read(_key);
    if (json == null) return [];
    return [
      for (final row in jsonDecode(json) as List)
        ExternalCalendar.fromJson(row),
    ];
  }

  @override
  Future<void> save(List<ExternalCalendar> sources) =>
      _storage.write(_key, sources.isEmpty ? null : jsonEncode(sources));

  @override
  Future<List<ExternalCalendar>> deviceCalendars() => _reader.deviceCalendars();

  @override
  Future<List<ExternalEvent>> read(
    ExternalCalendar source,
    CalendarWindow window,
  ) => _reader.read(source, window);
}
