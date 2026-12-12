enum ExternalCalendarKind { feed, calDav, android }

typedef CalendarWindow = ({DateTime start, DateTime end});

/// Calendar dates and floating times are local. End is exclusive.
class ExternalEvent {
  const ExternalEvent(this.title, this.start, this.end, {this.allDay = false});
  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;

  bool overlaps(CalendarWindow window) =>
      start.isBefore(window.end) && end.isAfter(window.start);
}

class ExternalCalendar {
  const ExternalCalendar(
    this.kind,
    this.name,
    this.address, {
    this.username = '',
    this.password = '',
  });

  final ExternalCalendarKind kind;
  final String name;
  final String address;
  final String username;
  final String password;

  factory ExternalCalendar.fromJson(Map<String, dynamic> data) =>
      ExternalCalendar(
        ExternalCalendarKind.values.byName(data['kind']),
        data['name'],
        data['address'],
        username: data['username'],
        password: data['password'],
      );

  Map<String, String> toJson() => {
    'kind': kind.name,
    'name': name,
    'address': address,
    'username': username,
    'password': password,
  };
}
