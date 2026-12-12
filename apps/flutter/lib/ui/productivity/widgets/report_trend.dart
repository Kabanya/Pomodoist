part of 'reports_screen.dart';

class _Trend extends StatefulWidget {
  const _Trend({required this.report, required this.viewModel});
  final FocusReport report;
  final ReportsViewModel viewModel;
  @override
  State<_Trend> createState() => _TrendState();
}

class _TrendState extends State<_Trend> {
  int? cursor;
  bool focused = false;

  @override
  void didUpdateWidget(_Trend oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report != widget.report) cursor = null;
  }

  void _select(int? index) {
    if (index != cursor) setState(() => cursor = index);
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final l = context.l10n;
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final selected = report.selected;
    final grouping = switch (report.grouping) {
      ReportGrouping.hour => l.reportsHours,
      ReportGrouping.day => l.reportsDays,
      ReportGrouping.week => l.reportsWeeks,
      ReportGrouping.month => l.reportsMonths,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          spacing: 6,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      LucideIcons.timer,
                      color: colors.accent,
                      size: 17,
                    ),
                  ),
                  TextSpan(text: '  ${l.focusTime}'),
                ],
              ),
              style: text.titleMedium,
            ),
            if (selected != null)
              ShadButton.ghost(
                height: 0,
                padding: const EdgeInsets.all(8),
                backgroundColor: colors.accentTint,
                onPressed: () =>
                    widget.viewModel.filterProject(selected.projectId),
                trailing: const Icon(LucideIcons.x, size: 15),
                child: Text(
                  _projectName(context, selected),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (report.dayCount > 1 || report.grouping != ReportGrouping.hour)
              ShadButton.outline(
                height: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                onPressed: widget.viewModel.toggleGrouping,
                trailing: const Icon(LucideIcons.arrowLeftRight, size: 14),
                child: Text(grouping),
              )
            else
              Text(grouping, style: text.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          label: _durationLabel(context, report.duration),
          excludeSemantics: true,
          child: TweenAnimationBuilder<double>(
            duration: AppMotion.duration(context, AppMotion.highlight),
            curve: AppMotion.curve,
            tween: Tween(begin: 0.0, end: report.duration.toDouble()),
            builder: (context, value, _) => Text(
              _durationLabel(context, value),
              style: text.displayMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -1.6,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 18,
          runSpacing: 4,
          children: [
            Text(
              '${l.reportsSessions} · ${MaterialLocalizations.of(context).formatDecimal(report.intervals)}',
              style: text.bodyMedium,
            ),
            Text(
              '${l.reportsDailyAverage} · ${_durationLabel(context, report.average)}',
              style: text.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (report.intervals == 0)
          SizedBox(
            height: 202,
            child: Center(
              child: Text(l.reportsNoProjectFocus, style: text.bodyMedium),
            ),
          )
        else
          _plot(context),
      ],
    );
  }

  Widget _plot(BuildContext context) {
    final r = widget.report;
    final values = r.buckets.map((b) => b.seconds).toList();
    final peak = values.reduce(math.max);
    final index = cursor ?? values.indexOf(peak);
    final locale = Localizations.localeOf(context).toString();
    final month = intl.DateFormat.MMM(locale);
    final short = intl.DateFormat.MMMd(locale);
    String labelAt(int i) {
      final bucket = r.buckets[i];
      final title = r.grouping == ReportGrouping.hour
          ? _hourRange(context, i, 1)
          : bucket.start == bucket.end
          ? formatLocalDate(context, bucket.start)
          : '${formatLocalDate(context, bucket.start)} – ${formatLocalDate(context, bucket.end)}';
      return '$title   ·   ${_durationLabel(context, bucket.seconds)}';
    }

    final label = labelAt(index);
    String tick(FocusBucket b) => switch (r.grouping) {
      ReportGrouping.hour => AppDateFormatter.of(
        context,
      ).time(TimeOfDay(hour: b.start.hour, minute: 0)),
      ReportGrouping.day =>
        values.length == 7
            ? _weekdayLabel(context, b.start)
            : short.format(b.start),
      ReportGrouping.week => short.format(b.start),
      ReportGrouping.month => month.format(b.start),
    };
    final step = const [
      60,
      300,
      600,
      900,
      1200,
      1800,
      3600,
      7200,
      10800,
      14400,
      18000,
      21600,
      28800,
      36000,
      54000,
      72000,
      90000,
      108000,
      144000,
      180000,
      270000,
      360000,
    ].firstWhere((s) => s * 4 >= peak, orElse: () => (peak / 4).ceil());
    final colors = context.appColors;
    final small = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: colors.secondaryText);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final x = values.length == 1 ? .5 : index / (values.length - 1);
    void stepBy(int delta) =>
        _select((index + delta).clamp(0, values.length - 1));
    return Semantics(
      label: context.l10n.focusTime,
      value: label,
      increasedValue: index < values.length - 1 ? labelAt(index + 1) : null,
      decreasedValue: index > 0 ? labelAt(index - 1) : null,
      onIncrease: index < values.length - 1 ? () => stepBy(1) : null,
      onDecrease: index > 0 ? () => stepBy(-1) : null,
      child: Focus(
        onFocusChange: (v) => setState(() => focused = v),
        onKeyEvent: (_, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.arrowRight) {
            stepBy(rtl ? -1 : 1);
          } else if (key == LogicalKeyboardKey.arrowLeft) {
            stepBy(rtl ? 1 : -1);
          } else if (key == LogicalKeyboardKey.escape) {
            _select(null);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: focused ? Border.all(color: colors.accent) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ExcludeSemantics(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional(2 * x - 1, 0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primaryText,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        label,
                        style: small?.copyWith(
                          color: colors.surface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 154 + 12 * scale,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (int i = 4; i >= 0; i--)
                            Text(
                              i == 0
                                  ? '0'
                                  : i * step % 3600 == 0
                                  ? context.l10n.durationHoursMinutes(
                                      i * step ~/ 3600,
                                      0,
                                    )
                                  : _durationLabel(context, i * step),
                              style: small,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) {
                          void move(Offset p) {
                            final pos = (p.dx / c.maxWidth).clamp(0.0, 1.0);
                            _select(
                              ((rtl ? 1 - pos : pos) * (values.length - 1))
                                  .round(),
                            );
                          }

                          return MouseRegion(
                            cursor: SystemMouseCursors.precise,
                            onHover: (e) => move(e.localPosition),
                            onExit: (_) => _select(null),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (e) => move(e.localPosition),
                              onHorizontalDragUpdate: (e) =>
                                  move(e.localPosition),
                              child: _Reveal(
                                identity: (
                                  r.start,
                                  r.end,
                                  r.grouping,
                                  r.selected == null,
                                  r.selected?.projectId,
                                ),
                                builder: (context, t) => CustomPaint(
                                  size: Size(c.maxWidth, 150),
                                  painter: _TrendPainter(
                                    values,
                                    step * 4,
                                    colors,
                                    rtl,
                                    index,
                                    Curves.easeInOutCubic.transform(t),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, c) {
                    final n = (c.maxWidth / (100 * scale)).floor().clamp(
                      1,
                      math.min(8, values.length),
                    );
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (int i = 0; i < n; i++)
                          Flexible(
                            child: Text(
                              tick(
                                r.buckets[n == 1
                                    ? index
                                    : (i * (values.length - 1) / (n - 1))
                                          .round()],
                              ),
                              style: small,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(
    this.values,
    this.ceiling,
    this.palette,
    this.rtl,
    this.index,
    this.progress,
  );
  final List<int> values;
  final int ceiling, index;
  final bool rtl;
  final AppThemePalette palette;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) =>
      _paintChart(canvas, size, _draw, overflow: 12);

  void _draw(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (w <= 0) return;
    if (rtl) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final grid = Paint()..color = palette.border;
    for (int j = 0; j <= 4; j++) {
      final y = j * h / 4;
      for (double x = 0; x < w; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 4, y), grid);
      }
    }
    final dx = w / math.max(1, values.length - 1);
    Offset point(int i) => Offset(
      values.length == 1 ? w / 2 : dx * i,
      h * (1 - values[i] / ceiling),
    );
    final curve = Path()..moveTo(0, point(0).dy);
    if (values.length == 1) curve.lineTo(w, point(0).dy);
    for (int i = 1; i < values.length; i++) {
      final a = point(i - 1), b = point(i);
      curve.cubicTo(a.dx + .4 * dx, a.dy, b.dx - .4 * dx, b.dy, b.dx, b.dy);
    }
    final accent = palette.accent;
    var line = curve;
    var tip = point(index);
    if (progress < 1) {
      final metric = curve.computeMetrics().first;
      final distance = metric.length * progress;
      line = metric.extractPath(0, distance);
      tip = metric.getTangentForOffset(distance)?.position ?? point(0);
    }
    canvas.drawPath(
      Path.from(line)
        ..lineTo(progress < 1 ? tip.dx : w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: .28),
            accent.withValues(alpha: .015),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    if (progress < 1) {
      _tomato(canvas, tip);
      return;
    }
    final pos = point(index);
    grid.color = accent.withValues(alpha: .65);
    for (var y = pos.dy; y < h; y += 7) {
      canvas.drawLine(
        Offset(pos.dx, y),
        Offset(pos.dx, math.min(h, y + 4)),
        grid,
      );
    }
    _tomato(canvas, pos);
  }

  void _tomato(Canvas canvas, Offset p) {
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.drawCircle(Offset.zero, 11, Paint()..color = palette.surface);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 16),
      Paint()..color = palette.accent,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -6)
        ..quadraticBezierTo(-3, -11, -7, -9)
        ..lineTo(-2, -6)
        ..lineTo(-4, -4)
        ..lineTo(0, -5)
        ..lineTo(5, -4)
        ..lineTo(3, -7)
        ..lineTo(7, -10)
        ..quadraticBezierTo(3, -11, 0, -6),
      Paint()..color = palette.success,
    );
    canvas.drawCircle(
      const Offset(-4, -2),
      1.6,
      Paint()..color = palette.surface.withValues(alpha: .72),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      index != oldDelegate.index ||
      ceiling != oldDelegate.ceiling ||
      rtl != oldDelegate.rtl ||
      palette != oldDelegate.palette ||
      !listEquals(values, oldDelegate.values);
}
