part of 'reports_screen.dart';

Color _projectColor(BuildContext context, ProjectFocusSummary project) =>
    project.project == null
    ? context.appColors.mutedText
    : parseThemeColor(effectiveProjectColor(project.project!))!;

String _projectName(BuildContext context, ProjectFocusSummary project) {
  final l10n = context.l10n;
  if (project.projectId == null) return l10n.reportsNoProject;
  if (project.name == null) return l10n.reportsUnknownProject;
  return project.isUnavailable
      ? l10n.reportsUnavailableName(project.name!)
      : project.name!;
}

String _taskTitle(BuildContext context, TaskFocusSummary task) {
  final l10n = context.l10n;
  if (task.taskId == null) return l10n.reportsNoTask;
  if (task.name == null) return l10n.reportsUnknownTask;
  return task.canOpen ? task.name! : l10n.reportsUnavailableName(task.name!);
}

Widget _taskRow(BuildContext context, TaskFocusSummary task) => LayoutBuilder(
  builder: (context, constraints) {
    final title = Text(
      _taskTitle(context, task),
      textAlign: TextAlign.start,
      style: task.canOpen ? null : Theme.of(context).textTheme.bodySmall,
    );
    final time = Text(
      formatFocusTime(context, task.totalFocusSeconds),
      style: AppTheme.monoTextStyle.copyWith(
        color: context.appColors.secondaryText,
      ),
    );
    if (constraints.maxWidth < 480 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, const SizedBox(height: 4), time],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        const SizedBox(width: 16),
        time,
      ],
    );
  },
);

class _Projects extends StatefulWidget {
  const _Projects({
    required this.report,
    required this.state,
    required this.viewModel,
  });
  final FocusReport report;
  final ReportsState state;
  final ReportsViewModel viewModel;
  @override
  State<_Projects> createState() => _ProjectsState();
}

class _ProjectsState extends State<_Projects> {
  int? hovering;
  bool showAll = false;

  @override
  void didUpdateWidget(_Projects oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report != widget.report) hovering = null;
    if (oldWidget.state.projectPeriod != widget.state.projectPeriod) {
      showAll = false;
    }
  }

  void _hover(int? index) {
    if (index != hovering) setState(() => hovering = index);
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final projects = report.projects;
    final l = context.l10n;
    final theme = Theme.of(context).textTheme;
    final total = report.allProjectsDuration;
    final selected = projects.indexWhere((p) => p == report.selected);
    final active = hovering ?? selected;
    final colors = context.appColors;
    final fractions = [
      for (final p in projects)
        if (total > 0) p.totalFocusSeconds / total,
    ];
    int? hit(Offset pos) {
      final v = pos - const Offset(76, 76);
      if (v.distance < 46 || v.distance > 76) return null;
      final ratio = ((v.direction + math.pi / 2) / (2 * math.pi)) % 1;
      double end = 0;
      for (var i = 0; i < fractions.length; i++) {
        end += fractions[i];
        if (ratio < end) return i;
      }
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.reportsTimeByProject, style: theme.titleMedium),
            Text(_durationLabel(context, total), style: theme.bodySmall),
          ],
        ),
        if (total > 0) ...[
          const SizedBox(height: 8),
          Center(
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onHover: (event) => _hover(hit(event.localPosition)),
              onExit: (_) => _hover(null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (event) {
                  final i = hit(event.localPosition);
                  if (i != null) {
                    widget.viewModel.filterProject(projects[i].projectId);
                  }
                },
                child: SizedBox.square(
                  dimension: 152,
                  child: _Reveal(
                    identity: widget.state.projectPeriod,
                    builder: (context, t) => CustomPaint(
                      painter: _DistributionPainter(
                        fractions,
                        [for (final p in projects) _projectColor(context, p)],
                        active,
                        AppMotion.curve.transform(t),
                      ),
                      child: Center(
                        child: active < 0
                            ? Transform.scale(
                                scale: .8 + .2 * AppMotion.curve.transform(t),
                                child: Image.asset(
                                  'assets/pomo/happy-still.webp',
                                  width: 98,
                                  height: 98,
                                  excludeFromSemantics: true,
                                  errorBuilder: (_, _, _) => Icon(
                                    LucideIcons.timer,
                                    color: colors.accent,
                                    size: 40,
                                  ),
                                ),
                              )
                            : SizedBox(
                                width: 88,
                                height: 76,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${report.shares[active]}%',
                                      style: theme.headlineSmall?.merge(
                                        AppTheme.monoTextStyle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (projects.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(l.reportsNoProjectFocus, style: theme.bodySmall),
          ),
        for (var i = 0; i < projects.length; i++)
          if (showAll || i < 4 || i == selected) _row(context, projects[i], i),
        if (projects.length > 4)
          ShadButton.ghost(
            onPressed: () => setState(() => showAll = !showAll),
            child: Text(showAll ? l.collapseProjects : l.expandProjects),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, ProjectFocusSummary p, int i) {
    final report = widget.report;
    final expanded = widget.state.expandedProjectIds.contains(p.projectId);
    final selected = p == report.selected;
    final colors = context.appColors;
    final text = Theme.of(context).textTheme;
    final label = _projectName(context, p);
    return Column(
      key: ValueKey(p.projectId),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: MouseRegion(
                onEnter: (_) => _hover(i),
                onExit: (_) => _hover(null),
                child: Semantics(
                  selected: selected,
                  hint: context.l10n.reportsFilterProject,
                  child: ShadButton.ghost(
                    expands: true,
                    width: double.infinity,
                    height: 0,
                    backgroundColor: selected ? colors.accentTint : null,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 6,
                    ),
                    onPressed: () =>
                        widget.viewModel.filterProject(p.projectId),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final name = Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _projectColor(context, p),
                              ),
                              child: const SizedBox.square(dimension: 9),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                label,
                                style: text.bodyMedium,
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ],
                        );
                        final time = Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 14,
                          children: [
                            Text(
                              _durationLabel(context, p.totalFocusSeconds),
                              style: AppTheme.monoTextStyle.copyWith(
                                fontSize: 12,
                                color: colors.primaryText,
                              ),
                            ),
                            if (report.allProjectsDuration > 0)
                              Text(
                                '${report.shares[i]}%',
                                semanticsLabel: context.l10n
                                    .reportsProjectShare(
                                      MaterialLocalizations.of(
                                        context,
                                      ).formatDecimal(report.shares[i]),
                                    ),
                                style: text.bodySmall,
                              ),
                          ],
                        );
                        if (c.maxWidth < 230 ||
                            MediaQuery.textScalerOf(context).scale(14) > 17) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [name, const SizedBox(height: 4), time],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 5, child: name),
                            const SizedBox(width: 6),
                            Expanded(flex: 6, child: time),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              expanded: expanded,
              child: IconButton(
                tooltip: '${context.l10n.commandSearchTasks} · $label',
                onPressed: () => widget.viewModel.toggleProject(p.projectId),
                icon: Icon(
                  expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
        if (expanded)
          for (final task in p.tasks)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: task.canOpen
                  ? ShadButton.ghost(
                      width: double.infinity,
                      expands: true,
                      height: 0,
                      padding: const EdgeInsets.all(10),
                      onPressed: () => openTaskDetails(context, task.taskId!),
                      child: _taskRow(context, task),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(10),
                      child: _taskRow(context, task),
                    ),
            ),
      ],
    );
  }
}

class _DistributionPainter extends CustomPainter {
  _DistributionPainter(this.parts, this.colors, this.active, this.progress);
  final List<double> parts;
  final List<Color> colors;
  final int active;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) => _paintChart(canvas, size, _draw);

  void _draw(Canvas canvas, Size size) {
    final bounds = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide * .405,
    );
    const turn = 2 * math.pi;
    var start = 0.0;
    for (var i = 0; i < parts.length; i++) {
      final span = parts[i] * turn;
      final gap = parts[i] == 1 ? 0.0 : math.min(span * .2, .041);
      final sweep = math.min(span, progress * turn - start) - gap;
      if (sweep > 0) {
        canvas.drawArc(
          bounds,
          start - math.pi / 2 + gap / 2,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = active == i ? 19 : 15
            ..color = active < 0 || active == i
                ? colors[i]
                : colors[i].withValues(alpha: .28),
        );
      }
      start += span;
    }
  }

  @override
  bool shouldRepaint(_DistributionPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      active != oldDelegate.active ||
      !listEquals(parts, oldDelegate.parts) ||
      !listEquals(colors, oldDelegate.colors);
}
