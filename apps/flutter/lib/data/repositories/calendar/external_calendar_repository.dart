import 'package:pomodoist/domain/models/calendar/external_calendar.dart';

abstract interface class ExternalCalendarRepository {
  Future<List<ExternalCalendar>> load();
  Future<void> save(List<ExternalCalendar> sources);
  Future<List<ExternalCalendar>> deviceCalendars();
  Future<List<ExternalEvent>> read(
    ExternalCalendar source,
    CalendarWindow window,
  );
}
