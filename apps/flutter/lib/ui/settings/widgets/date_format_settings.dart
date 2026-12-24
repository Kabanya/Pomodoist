import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadSelect, ShadOption;
import 'package:pomodoist/domain/models/settings/app_date_format.dart';
import 'package:pomodoist/ui/core/localization/app_date_formatter.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/view_models/app_date_format_view_model.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';

class DateFormatSettings extends ConsumerStatefulWidget {
  const DateFormatSettings({super.key});

  @override
  ConsumerState<DateFormatSettings> createState() => _DateFormatSettingsState();
}

class _DateFormatSettingsState extends ConsumerState<DateFormatSettings> {
  int _saveRevision = 0;

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(appDateFormatProvider);
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    String label(AppDateFormat format) => switch (format) {
      AppDateFormat.automatic => l10n.settingsDateFormatAutomatic,
      AppDateFormat.dayMonthYear => l10n.settingsDateFormatDayMonthYear,
      AppDateFormat.monthDayYear => l10n.settingsDateFormatMonthDayYear,
      AppDateFormat.yearMonthDay => l10n.settingsDateFormatYearMonthDay,
      AppDateFormat.longDate => l10n.settingsDateFormatLong,
    };
    String example(AppDateFormat format) => AppDateFormatter(
      format,
      material,
      locale,
    ).format(DateTime(2026, 11, 2));

    Widget choice<T extends Enum>({
      required String title,
      required T current,
      required List<T> options,
      required String Function(T) describe,
      required Future<void> Function(T) save,
    }) {
      Widget text(T option) =>
          Text(describe(option), maxLines: 1, overflow: TextOverflow.ellipsis);
      return SettingsRow(
        title: title,
        control: ShadSelect<T>(
          key: ValueKey((current, locale, _saveRevision)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          initialValue: current,
          options: [
            for (final option in options)
              ShadOption(value: option, child: text(option)),
          ],
          selectedOptionBuilder: (_, option) => text(option),
          onChanged: (value) {
            if (value != null) _save(save(value));
          },
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsRow(
          title: l10n.settingsDateFormatTitle,
          subtitle: l10n.settingsDateFormatSubtitle,
          control: ShadSelect<AppDateFormat>(
            key: ValueKey((selected, locale, _saveRevision)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            initialValue: selected,
            options: [
              for (final format in AppDateFormat.values)
                ShadOption(
                  value: format,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          example(format),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          label(format),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            selectedOptionBuilder: (context, format) => Text(
              format == AppDateFormat.automatic
                  ? '${label(format)} · ${example(format)}'
                  : example(format),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onChanged: (format) {
              if (format != null) {
                _save(
                  ref.read(appDateFormatProvider.notifier).setFormat(format),
                );
              }
            },
          ),
        ),
        choice<AppTimeFormat>(
          title: l10n.settingsTimeFormatTitle,
          current: ref.watch(appTimeFormatProvider),
          options: AppTimeFormat.values,
          describe: (mode) => mode == AppTimeFormat.automatic
              ? l10n.settingsDateFormatAutomatic
              : AppDateFormatter(
                  selected,
                  material,
                  locale,
                  timeFormat: mode,
                ).time(const TimeOfDay(hour: 16, minute: 30)),
          save: ref.read(appTimeFormatProvider.notifier).setFormat,
        ),
        choice<AppWeekStart>(
          title: l10n.settingsWeekStartTitle,
          current: ref.watch(appWeekStartProvider),
          options: AppWeekStart.values,
          describe: (day) => day == AppWeekStart.automatic
              ? l10n.settingsDateFormatAutomatic
              : DateFormat.EEEE(
                  locale,
                ).format(DateTime.utc(2024, 1, day.index)),
          save: ref.read(appWeekStartProvider.notifier).setFormat,
        ),
      ],
    );
  }

  void _save(Future<void> write) {
    // Restore the persisted selection if the write failed.
    saveSetting(
      context,
      write.whenComplete(() {
        if (mounted) setState(() => _saveRevision++);
      }),
    );
  }
}
