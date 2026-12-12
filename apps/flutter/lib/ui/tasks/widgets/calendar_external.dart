part of 'calendar_screen.dart';

class _ExternalCard extends StatelessWidget {
  const _ExternalCard(this.event, {this.grid = false});
  final ExternalEvent event;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    String time(DateTime date) =>
        _calendarTime(context, date.hour * 60 + date.minute);
    final range = event.allDay
        ? context.l10n.allDay
        : '${time(event.start)}–${time(event.end)}';
    final title = event.title.isEmpty
        ? context.l10n.externalEvent
        : event.title;
    final label = '$range · $title';
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: '${context.l10n.externalCalendars}, $label',
        excludeSemantics: true,
        child: Container(
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: colors.surfaceTint,
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(
            grid ? title : label,
            maxLines: grid ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: colors.primaryText),
          ),
        ),
      ),
    );
  }
}

class _CalendarFeeds extends InheritedWidget {
  const _CalendarFeeds({
    required this.days,
    required this.status,
    required super.child,
  });
  final Map<DateTime, CalendarAgenda> days;
  final Widget status;
  static _CalendarFeeds of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CalendarFeeds>()!;
  @override
  bool updateShouldNotify(_CalendarFeeds oldWidget) =>
      days != oldWidget.days || status != oldWidget.status;
}
