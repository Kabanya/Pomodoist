part of 'reports_screen.dart';

class _WeekMap extends StatefulWidget {
  const _WeekMap({required this.report});
  final FocusReport report;
  @override
  State<_WeekMap> createState() => _WeekMapState();
}

class _WeekMapState extends State<_WeekMap> {
  int? locked, hovered;
  @override
  void didUpdateWidget(_WeekMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.start != widget.report.start ||
        oldWidget.report.end != widget.report.end) {
      locked = null;
      hovered = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final l = context.l10n;
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final dates = AppDateFormatter.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final span = c.maxWidth < 730 * scale ? 2 : 1;
        final cols = 24 ~/ span;
        final peak = r.peak(span);
        final maxCell = peak == null ? 0.0 : r.cell(peak.day, peak.hour, span);
        final maxHour = List.generate(
          cols,
          (i) => r.hourAverage(i * span, span),
        ).reduce(math.max);
        final bestDay = r.daily.reduce(math.max);
        final label = text.bodySmall?.copyWith(color: colors.secondaryText);
        final highlight = hovered ?? locked;
        bool faded(int h) => highlight != null && h ~/ 6 != (highlight + 1) % 4;
        Color shade(double amount) => amount <= 0
            ? colors.surfaceTint
            : Color.lerp(colors.accentTint, colors.accent, amount.clamp(0, 1))!;
        final week = List.generate(7, (i) => (i + dates.firstWeekday - 1) % 7);
        final minWidth = scale * (span == 1 ? 730 : 300);
        final width = math.max(c.maxWidth, minWidth);
        final showBars = width >= 650 * scale;
        final dayWidth = (showBars ? 48.0 : 35.0) * scale;
        final averageWidth = (showBars ? 148.0 : 68.0) * scale;
        final cellWidth = (width - dayWidth - averageWidth) / cols;
        final tickWidth = (dates.uses24Hours ? 56.0 : 90.0) * scale;
        final step = const [
          1,
          2,
          3,
          4,
          6,
          12,
          24,
        ].firstWhere((n) => n * cellWidth >= tickWidth, orElse: () => cols);
        final ticks = cols ~/ step;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 10,
              spacing: 10,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l.reportsWeekMap, style: text.titleLarge),
                    if (peak != null)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.accentTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Icon(
                                    LucideIcons.sparkles,
                                    size: 15,
                                    color: colors.accent,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      '  ${l.reportsPeak} · ${formatWeekday(context, peak.day + 1)} ${_hourRange(context, peak.hour, span)}',
                                ),
                              ],
                            ),
                            style: text.bodySmall?.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (peak != null)
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.durationMinutes(0), style: label),
                      for (int i = 0; i < 6; i++)
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: shade(i / 5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      Text(_durationLabel(context, maxCell), style: label),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              span == 1 ? l.reportsHourHint : l.reportsTwoHourHint,
              style: label,
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(width: dayWidth),
                        for (int i = 0; i < cols; i++)
                          Expanded(
                            child: Tooltip(
                              message:
                                  '${_hourRange(context, i * span, span)} · ${_durationLabel(context, r.hourAverage(i * span, span))}',
                              child: SizedBox(
                                height: 36,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: _Reveal(
                                    identity: (
                                      r.start,
                                      r.end,
                                      r.selected == null,
                                      r.selected?.projectId,
                                      span,
                                      i,
                                    ),
                                    builder: (context, t) {
                                      final value = r.hourAverage(
                                        i * span,
                                        span,
                                      );
                                      final fraction = maxHour == 0
                                          ? 0.0
                                          : value / maxHour;
                                      return Container(
                                        width: cellWidth * .56,
                                        height:
                                            34 *
                                            fraction *
                                            AppMotion.curve.transform(t),
                                        decoration: BoxDecoration(
                                          color: faded(i * span)
                                              ? colors.surfaceHover
                                              : shade(fraction == 1 ? 1 : .32),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(4),
                                              ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        SizedBox(
                          width: averageWidth,
                          child: Text(
                            l.reportsDailyAverage,
                            style: label,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    for (final day in week)
                      Row(
                        children: [
                          SizedBox(
                            width: dayWidth,
                            child: Text(
                              formatWeekday(context, day + 1),
                              style: label?.copyWith(
                                color: bestDay > 0 && r.daily[day] == bestDay
                                    ? colors.accent
                                    : colors.secondaryText,
                              ),
                            ),
                          ),
                          for (int i = 0; i < cols; i++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.all(
                                  cellWidth < 25 ? 1.3 : 2,
                                ),
                                child: _MapCell(
                                  identity: (
                                    r.start,
                                    r.end,
                                    r.selected == null,
                                    r.selected?.projectId,
                                    span,
                                  ),
                                  day: day,
                                  hour: i * span,
                                  span: span,
                                  seconds: r.cell(day, i * span, span),
                                  available: r.weekdays[day] > 0,
                                  peak:
                                      day == peak?.day &&
                                      i * span == peak?.hour,
                                  shade: shade(
                                    maxCell == 0
                                        ? 0
                                        : r.cell(day, i * span, span) / maxCell,
                                  ),
                                  faded: faded(i * span),
                                ),
                              ),
                            ),
                          SizedBox(
                            width: averageWidth,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 10,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (showBars) ...[
                                    Expanded(
                                      child: _ReportBar(
                                        fraction: bestDay == 0
                                            ? 0
                                            : r.daily[day] / bestDay,
                                        color: shade(
                                          r.daily[day] == bestDay ? 1 : .64,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  SizedBox(
                                    width: (showBars ? 72 : 56) * scale,
                                    child: Text(
                                      r.weekdays[day] == 0
                                          ? '—'
                                          : _durationLabel(
                                              context,
                                              r.daily[day],
                                            ),
                                      textAlign: TextAlign.end,
                                      style: AppTheme.monoTextStyle.copyWith(
                                        fontSize: 11,
                                        color: colors.primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: dayWidth,
                        end: averageWidth,
                        top: 6,
                      ),
                      child: Row(
                        children: [
                          for (int j = 0; j < ticks; j++)
                            Expanded(
                              child: Text(
                                dates.time(
                                  TimeOfDay(hour: j * step * span, minute: 0),
                                ),
                                style: label,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),
            _parts(context, c.maxWidth, scale),
          ],
        );
      },
    );
  }

  Widget _parts(BuildContext context, double width, double scale) {
    final r = widget.report;
    final l = context.l10n;
    final colors = context.appColors;
    final names = [
      l.calendarMorning,
      l.calendarAfternoon,
      l.calendarEvening,
      l.habitPeriodNight,
    ];
    const icons = [
      LucideIcons.sunrise,
      LucideIcons.sun,
      LucideIcons.sunset,
      LucideIcons.moon,
    ];
    final max = r.parts.reduce(math.max);
    final n = width > 800 * scale
        ? 4
        : width > 310 * scale
        ? 2
        : 1;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < 4; i++)
          SizedBox(
            width: (width - (n - 1) * 8) / n,
            child: MouseRegion(
              onEnter: (_) => setState(() => hovered = i),
              onExit: (_) => setState(() => hovered = null),
              child: Tooltip(
                message:
                    '${_hourRange(context, ((i + 1) % 4) * 6, 6)} · ${l.reportsDailyAverage}',
                child: Semantics(
                  selected: locked == i,
                  child: ShadButton.ghost(
                    height: 0,
                    expands: true,
                    width: double.infinity,
                    backgroundColor: locked == i ? colors.accentTint : null,
                    padding: const EdgeInsets.all(10),
                    onPressed: () => setState(() {
                      locked = locked == i ? null : i;
                      hovered = null;
                    }),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Icon(
                                      icons[i],
                                      size: 16,
                                      color: colors.accent,
                                    ),
                                  ),
                                  TextSpan(text: '  ${names[i]}'),
                                ],
                              ),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              _durationLabel(context, r.parts[i]),
                              style: AppTheme.monoTextStyle.copyWith(
                                fontSize: 12,
                                color: colors.primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _ReportBar(
                          fraction: max == 0 ? 0 : r.parts[i] / max,
                          color: colors.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MapCell extends StatelessWidget {
  const _MapCell({
    required this.identity,
    required this.day,
    required this.hour,
    required this.span,
    required this.seconds,
    required this.available,
    required this.peak,
    required this.shade,
    required this.faded,
  });
  final Object identity;
  final int day, hour, span;
  final double seconds;
  final bool available, peak, faded;
  final Color shade;
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final message =
        '${formatWeekday(context, day + 1, full: true)} · ${_hourRange(context, hour, span)} · ${available ? _durationLabel(context, seconds) : "—"}';
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      child: _Reveal(
        identity: identity,
        builder: (context, t) {
          final p = AppMotion.curve.transform(
            ((t - hour / 54 - day / 30) / .36).clamp(0.0, 1.0),
          );
          return Transform.scale(
            scale: .35 + .65 * p,
            child: Container(
              height: 26,
              decoration: BoxDecoration(
                color: Color.lerp(
                  colors.surface,
                  shade,
                  p *
                      (faded
                          ? .2
                          : available
                          ? 1
                          : .38),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: peak
                  ? Center(
                      child: Icon(
                        LucideIcons.star,
                        size: 13,
                        color: colors.surface,
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _ReportBar extends StatelessWidget {
  const _ReportBar({required this.fraction, required this.color});
  final double fraction;
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: TweenAnimationBuilder<double>(
      duration: AppMotion.duration(context, AppMotion.highlight),
      curve: AppMotion.curve,
      tween: Tween(begin: 0.0, end: fraction),
      builder: (context, t, _) => LinearProgressIndicator(
        value: t,
        minHeight: 7,
        color: color,
        backgroundColor: context.appColors.surfaceTint,
      ),
    ),
  );
}
