part of 'calendar_view_model.dart';

class AgendaSlot {
  AgendaSlot.task(CalendarEvent event)
    : task = event,
      external = null,
      startMinutes = event.startMinutes,
      endMinutes = event.endMinutes;
  AgendaSlot.external(ExternalEvent event, this.startMinutes, this.endMinutes)
    : task = null,
      external = event;

  final CalendarEvent? task;
  final ExternalEvent? external;
  final int startMinutes;
  final int endMinutes;
}

/// External events participate in layout only, never selection or task actions.
class CalendarAgenda {
  CalendarAgenda(CalendarDay day, List<ExternalEvent> events) {
    final date = day.date;
    final next = DateTime(date.year, date.month, date.day + 1);
    timed.addAll(day.events.map(AgendaSlot.task));
    for (final event in events) {
      if (!event.overlaps((start: date, end: next))) continue;
      external.add(event);
      if (event.allDay) {
        allDay.add(event);
      } else {
        final start = event.start.isBefore(date)
            ? 0
            : event.start.hour * 60 + event.start.minute;
        final end = !event.end.isBefore(next)
            ? 1440
            : event.end.hour * 60 +
                  event.end.minute +
                  (event.end.second > 0 ? 1 : 0);
        timed.add(
          AgendaSlot.external(event, start, end.clamp(start + 1, 1440)),
        );
      }
    }
    if (external.isNotEmpty) {
      timed.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    }
  }

  final external = <ExternalEvent>[];
  final allDay = <ExternalEvent>[];
  final timed = <AgendaSlot>[];
  Iterable<(AgendaSlot, int, int)> get lanes =>
      calendarLanes(timed, (s) => s.startMinutes, (s) => s.endMinutes);
}
