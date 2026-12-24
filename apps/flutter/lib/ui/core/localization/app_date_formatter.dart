import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pomodoist/domain/models/planning/numeric_date_parser.dart';
import 'package:pomodoist/domain/models/settings/app_date_format.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';

class AppDateFormatScope extends InheritedWidget {
  const AppDateFormatScope({
    required this.format,
    this.timeFormat = AppTimeFormat.automatic,
    this.weekStart = AppWeekStart.automatic,
    required super.child,
    super.key,
  });

  final AppDateFormat format;
  final AppTimeFormat timeFormat;
  final AppWeekStart weekStart;

  @override
  bool updateShouldNotify(AppDateFormatScope oldWidget) =>
      format != oldWidget.format ||
      timeFormat != oldWidget.timeFormat ||
      weekStart != oldWidget.weekStart;
}

/// Keeps automatic formatting at the call site so existing labels stay intact.
class AppDateFormatter {
  const AppDateFormatter(
    this.mode,
    this.material,
    this.locale, {
    this.timeFormat = AppTimeFormat.automatic,
    this.weekStart = AppWeekStart.automatic,
    this.system24Hours = false,
  });

  factory AppDateFormatter.of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppDateFormatScope>();
    return AppDateFormatter(
      scope?.format ?? AppDateFormat.automatic,
      MaterialLocalizations.of(context),
      Localizations.localeOf(context).toString(),
      timeFormat: scope?.timeFormat ?? AppTimeFormat.automatic,
      weekStart: scope?.weekStart ?? AppWeekStart.automatic,
      system24Hours: MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false,
    );
  }

  final AppTimeFormat timeFormat;
  final AppWeekStart weekStart;
  final bool system24Hours;

  int get firstWeekday => weekStart.resolve(pickerWeekStartsOn(material));

  bool get uses24Hours => switch (timeFormat) {
    AppTimeFormat.automatic => pickerUses24Hours(
      material,
      alwaysUse24HourFormat: system24Hours,
    ),
    AppTimeFormat.twelveHour => false,
    AppTimeFormat.twentyFourHour => true,
  };

  String time(TimeOfDay value) {
    if (timeFormat == AppTimeFormat.automatic) {
      return material.formatTimeOfDay(
        value,
        alwaysUse24HourFormat: system24Hours,
      );
    }
    final pattern = uses24Hours ? 'HH:mm' : 'h:mm a';
    return intl.DateFormat(
      pattern,
      locale,
    ).format(DateTime.utc(2000, 1, 1, value.hour, value.minute));
  }

  final AppDateFormat mode;
  final MaterialLocalizations material;
  final String locale;

  NumericDateOrder get inputOrder => inputOrderFor(mode, locale);

  static NumericDateOrder inputOrderFor(AppDateFormat mode, String locale) {
    switch (mode) {
      case AppDateFormat.dayMonthYear:
        return NumericDateOrder.dayMonthYear;
      case AppDateFormat.monthDayYear:
        return NumericDateOrder.monthDayYear;
      case AppDateFormat.yearMonthDay:
        return NumericDateOrder.yearMonthDay;
      case AppDateFormat.automatic:
      case AppDateFormat.longDate:
        // Local intl data initializes synchronously, even before Material loads.
        unawaited(initializeDateFormatting());
        final pattern = intl.DateFormat.yMd(locale).pattern!;
        final month = pattern.indexOf('M');
        final day = pattern.indexOf('d');
        if (pattern.indexOf('y') < month && pattern.indexOf('y') < day) {
          return NumericDateOrder.yearMonthDay;
        }
        return month < day
            ? NumericDateOrder.monthDayYear
            : NumericDateOrder.dayMonthYear;
    }
  }

  intl.DateFormat get _explicit => switch (mode) {
    AppDateFormat.dayMonthYear => intl.DateFormat('dd.MM.yyyy', locale),
    AppDateFormat.monthDayYear => intl.DateFormat('MM/dd/yyyy', locale),
    AppDateFormat.yearMonthDay => intl.DateFormat('yyyy-MM-dd', locale),
    AppDateFormat.longDate => intl.DateFormat.yMMMMd(locale),
    AppDateFormat.automatic => throw StateError(
      'Automatic uses Material localizations',
    ),
  };

  String format(DateTime date, {String Function()? automatic}) =>
      mode == AppDateFormat.automatic
      ? automatic?.call() ?? material.formatCompactDate(date)
      : _explicit.format(date);

  String formatTaskListDate(
    DateTime date,
    AppLocalizations l10n, {
    required DateTime now,
  }) {
    final localToday = now.toLocal();
    final localDay = date.toLocal();
    final today = DateTime(localToday.year, localToday.month, localToday.day);
    final day = DateTime(localDay.year, localDay.month, localDay.day);
    final offset = day.difference(today).inDays;
    return switch (offset) {
      -1 => l10n.yesterday,
      0 => l10n.today,
      1 => l10n.tomorrow,
      _ => format(
        day,
        automatic: () => intl.DateFormat.MMMMd(l10n.localeName).format(day),
      ),
    };
  }

  String get inputHint => mode == AppDateFormat.automatic
      ? material.dateHelpText
      : format(DateTime(2026, 11, 2));

  String formatWithTime(
    DateTime date, {
    required String Function() automatic,
    String Function()? automaticDate,
  }) {
    if (mode == AppDateFormat.automatic &&
        timeFormat == AppTimeFormat.automatic) {
      return automatic();
    }
    return '${format(date, automatic: automaticDate)} ${time(TimeOfDay.fromDateTime(date))}';
  }

  DateTime? parse(String text, {DateTime? now}) {
    final normalized = normalizeDateDigits(text.trim());
    if (RegExp(r'^[\d./-]+$').hasMatch(normalized)) {
      return parseNumericDate(
        normalized,
        order: inputOrder,
        today: now ?? DateTime.now(),
      );
    }
    if (mode == AppDateFormat.automatic) {
      return material.parseCompactDate(text.trim());
    }
    try {
      final date = _explicit.parseStrict(text.trim());
      return date.year >= 1 && date.year <= 9999 ? date : null;
    } on FormatException {
      return null;
    }
  }
}

bool pickerUses24Hours(
  MaterialLocalizations material, {
  required bool alwaysUse24HourFormat,
}) => switch (material.timeOfDayFormat(
  alwaysUse24HourFormat: alwaysUse24HourFormat,
)) {
  TimeOfDayFormat.h_colon_mm_space_a ||
  TimeOfDayFormat.a_space_h_colon_mm => false,
  _ => true,
};

// Material numbers Sunday as 0; ShadCalendar compares DateTime.weekday (1–7).
int pickerWeekStartsOn(MaterialLocalizations material) =>
    material.firstDayOfWeekIndex == 0
    ? DateTime.sunday
    : material.firstDayOfWeekIndex;
