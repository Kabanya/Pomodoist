const appDateFormatPreferenceKey = 'app.dateFormat';

enum AppDateFormat {
  automatic,
  dayMonthYear,
  monthDayYear,
  yearMonthDay,
  longDate;

  static AppDateFormat fromStorageValue(Object? value) => values.firstWhere(
    (format) => format.name == value,
    orElse: () => automatic,
  );
}

enum AppTimeFormat { automatic, twelveHour, twentyFourHour }

enum AppWeekStart {
  automatic,
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  // Explicit values follow DateTime.weekday (Monday = 1).
  int resolve(int fallback) => this == automatic ? fallback : index;

  Iterable<int> get days =>
      Iterable.generate(7, (i) => (resolve(DateTime.monday) - 1 + i) % 7 + 1);

  DateTime startOfWeek(DateTime day, {int fallback = DateTime.monday}) =>
      DateTime(
        day.year,
        day.month,
        day.day - (day.weekday - resolve(fallback)) % 7,
      );
}
