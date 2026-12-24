part of 'reports_screen.dart';

// The Linux Impeller window can be single-sampled. Its offscreen layers
// support multisampling, so isolate just the curved geometry, not the text.
void _paintChart(
  Canvas canvas,
  Size size,
  void Function(Canvas, Size) draw, {
  double overflow = 0,
}) {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) {
    canvas.saveLayer((Offset.zero & size).inflate(overflow), Paint());
  } else {
    canvas.save();
  }
  try {
    draw(canvas, size);
  } finally {
    canvas.restore();
  }
}

String _durationLabel(BuildContext context, num seconds) {
  if (seconds > 0 && seconds < 60) return '<${context.l10n.durationMinutes(1)}';
  return formatFocusTime(context, seconds.round());
}

String _hourRange(BuildContext context, int hour, int span) {
  final dates = AppDateFormatter.of(context);
  String time(int h) => dates.time(TimeOfDay(hour: h % 24, minute: 0));
  return '${time(hour)} – ${time(hour + span)}';
}

class _ReportDashboard extends StatelessWidget {
  const _ReportDashboard({
    required this.report,
    required this.state,
    required this.viewModel,
  });
  final FocusReport report;
  final ReportsState state;
  final ReportsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.appColors;
    final dates = AppDateFormatter.of(context);
    final from = dates.format(
      report.start,
      automatic: () =>
          (report.start.year == report.end.year
                  ? intl.DateFormat.MMMd(dates.locale)
                  : intl.DateFormat.yMMMd(dates.locale))
              .format(report.start),
    );
    final to = dates.format(
      report.end,
      automatic: () => intl.DateFormat.yMMMd(dates.locale).format(report.end),
    );
    final trend = _ReportPanel(
      child: _Trend(report: report, viewModel: viewModel),
    );
    final projects = _ReportPanel(
      key: const Key('reports-project-focus'),
      child: _Projects(report: report, state: state, viewModel: viewModel),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!CompactShellHeading.isShown(context)) ...[
                  Text(
                    l.reportsFocusStats,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                ],
                Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          LucideIcons.calendarDays,
                          size: 16,
                          color: colors.secondaryText,
                        ),
                      ),
                      TextSpan(
                        text: report.start == report.end
                            ? '  $to'
                            : '  $from – $to',
                      ),
                    ],
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
                ),
              ],
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Wrap(
                  spacing: 2,
                  runSpacing: 4,
                  children: [
                    for (final period in ReportsProjectPeriod.values)
                      Semantics(
                        selected: state.projectPeriod == period,
                        child: ShadButton.ghost(
                          key: ValueKey(
                            'reports-project-period-${period.name}',
                          ),
                          height: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          backgroundColor: state.projectPeriod == period
                              ? colors.accentFill
                              : null,
                          hoverBackgroundColor: state.projectPeriod == period
                              ? colors.accentFill
                              : colors.surfaceHover,
                          onPressed: () => viewModel.setProjectPeriod(period),
                          child: Text(
                            switch (period) {
                              ReportsProjectPeriod.today => l.navToday,
                              ReportsProjectPeriod.lastSevenDays =>
                                l.browseSevenDays,
                              ReportsProjectPeriod.lastThirtyDays =>
                                l.habitDurationDays(30),
                              ReportsProjectPeriod.lastYear => l.reportsYear,
                              ReportsProjectPeriod.allTime => l.allTimeLabel,
                            },
                            style: TextStyle(
                              color: state.projectPeriod == period
                                  ? colors.onAccent
                                  : colors.primaryText,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 850 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [trend, const SizedBox(height: 16), projects],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 19, child: trend),
                const SizedBox(width: 16),
                Expanded(flex: 11, child: projects),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _ReportPanel(child: _WeekMap(report: report)),
      ],
    );
  }
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 14 : 20),
    decoration: BoxDecoration(
      color: context.appColors.surface,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.appColors.border),
    ),
    child: child,
  );
}

// Animate new filters, not unrelated summary refreshes or pointer movements.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.identity, required this.builder});
  final Object identity;
  final Widget Function(BuildContext, double) builder;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.duration(context, AppMotion.highlight);
    if (duration == Duration.zero) return builder(context, 1);
    return TweenAnimationBuilder<double>(
      key: ValueKey(identity),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      builder: (context, t, _) => builder(context, t),
    );
  }
}
