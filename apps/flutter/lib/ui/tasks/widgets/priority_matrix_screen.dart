import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/widgets/compact_shell_layout.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/tasks/view_models/priority_matrix_view_model.dart';
import 'package:pomodoist/ui/tasks/view_models/task_branch_rows.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/action_feedback.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/tasks/widgets/priority_matrix_layout.dart';
import 'package:pomodoist/ui/tasks/widgets/task_branch_widgets.dart'
    show usesTouchTaskInteraction;
import 'package:pomodoist/ui/tasks/widgets/quick_add_dialog.dart';
import 'package:pomodoist/ui/tasks/widgets/task_list_item.dart';
import 'package:pomodoist/ui/tasks/widgets/task_motion.dart';
import 'package:pomodoist/ui/tasks/widgets/task_selection_region.dart';

class PriorityMatrixScreen extends ConsumerStatefulWidget {
  const PriorityMatrixScreen({super.key});

  @override
  ConsumerState<PriorityMatrixScreen> createState() =>
      _PriorityMatrixScreenState();
}

class _PriorityMatrixScreenState extends ConsumerState<PriorityMatrixScreen> {
  int? _selectedPriority;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final matrix = ref.watch(priorityMatrixViewModelProvider);
    return TaskMotionScope(
      builder: (context, motion) {
        final buckets = ref
            .read(priorityMatrixViewModelProvider.notifier)
            .bucketsWithRetained(motion.retainedTasks);
        return SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context);
              final layout = PriorityMatrixLayout(
                rowMinimum: math.max(48, scale.scale(24) + scale.scale(20)),
                divider: usesTouchTaskInteraction ? 12 : 1,
                header: math.max(56, scale.scale(24) + 20),
              );
              final compact =
                  constraints.maxWidth - 24 < 760 ||
                  usesCompactMobileLayout(context) ||
                  constraints.maxHeight <
                      2 * layout.minimumHeight + scale.scale(64) + 60;
              final heading = CompactShellHeading.isShown(context)
                  ? null
                  : Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        compact ? 20 : 16,
                        20,
                        8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.navPriorityMatrix,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          if (!compact &&
                              constraints.maxHeight >= scale.scale(540)) ...[
                            const SizedBox(height: 4),
                            Text(
                              l10n.priorityMatrixSubtitle,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: context.appColors.secondaryText,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    );
              Widget withHeading(Widget child) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?heading,
                  Expanded(child: child),
                ],
              );
              return matrix.tasks.when(
                data: (_) {
                  if (!compact) {
                    return withHeading(
                      _PriorityMatrix(
                        layout: layout,
                        buckets: buckets,
                        tasksById: matrix.tasksById,
                      ),
                    );
                  }
                  final selected =
                      _selectedPriority ??
                      matrixPriorities.firstWhere(
                        (priority) =>
                            matrix.buckets[priority]?.isNotEmpty ?? false,
                        orElse: () => 1,
                      );
                  return TaskSelectionRegion(
                    scopeKey: selected,
                    visibleTasks:
                        matrix.buckets[selected] ?? const <TaskItem>[],
                    child: CustomScrollView(
                      slivers: [
                        if (heading != null) SliverToBoxAdapter(child: heading),
                        _compactList(
                          context,
                          matrix,
                          selected,
                          buckets[selected]!,
                        ),
                      ],
                    ),
                  );
                },
                loading: () => withHeading(
                  const Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => withHeading(
                  Center(child: Text(l10n.failedToLoadTasks(error))),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _compactList(
    BuildContext context,
    PriorityMatrixState matrix,
    int selected,
    List<TaskItem> tasks,
  ) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _CompactPriorityOverview(
            buckets: matrix.buckets,
            selected: selected,
            onSelect: (priority) =>
                setState(() => _selectedPriority = priority),
            tasksById: matrix.tasksById,
            onDrop: (taskId, priority) =>
                unawaited(_updatePriority(context, ref, taskId, priority)),
          ),
        ),
        if (tasks.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  context.l10n.noTasksHere,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.appColors.secondaryText,
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            sliver: SliverList.separated(
              itemCount: tasks.length,
              itemBuilder: (context, index) => TaskListItem(
                key: ValueKey(tasks[index].id),
                task: tasks[index],
                enableSubtaskDrop: false,
              ),
              separatorBuilder: (context, index) => TaskListDivider(
                previousRow: VisibleTaskRow(task: tasks[index], depth: 0),
              ),
            ),
          ),
      ],
    );
  }
}

class _PriorityMatrix extends ConsumerStatefulWidget {
  const _PriorityMatrix({
    required this.layout,
    required this.buckets,
    required this.tasksById,
  });

  final PriorityMatrixLayout layout;
  final Map<int, List<TaskItem>> buckets;
  final Map<String, TaskItem> tasksById;

  @override
  ConsumerState<_PriorityMatrix> createState() => _PriorityMatrixState();
}

class _PriorityMatrixState extends ConsumerState<_PriorityMatrix> {
  final _expanded = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final axisStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: context.appColors.secondaryText,
      fontWeight: FontWeight.w600,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final axisWidth = math.max(36.0, scaler.scale(20) + 8);
    final axisHeight = scaler.scale(20) + 8;
    const gap = 12.0;
    Widget axis(String id, String label) => Center(
      child: Text(
        label,
        key: Key('priority-matrix-axis-$id'),
        style: axisStyle,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = (constraints.maxHeight - axisHeight - gap) / 2;
          final visibleTasks = <TaskItem>[];
          final panels = <Widget>[];
          for (final priority in matrixPriorities) {
            final tasks = widget.buckets[priority]!;
            final preview = widget.layout.previewCount(tasks.length, height);
            final canExpand = tasks.length > preview;
            final expanded = canExpand && _expanded.contains(priority);
            final count = expanded ? tasks.length : preview;
            // Exit animations still occupy a slot, but are never selectable.
            visibleTasks.addAll(
              tasks
                  .take(count)
                  .where((task) => widget.tasksById.containsKey(task.id)),
            );
            panels.add(
              Expanded(
                child: _PriorityQuadrant(
                  priority: priority,
                  layout: widget.layout,
                  tasks: tasks,
                  visibleCount: count,
                  tasksById: widget.tasksById,
                  expanded: expanded,
                  onToggle: !canExpand
                      ? null
                      : () => setState(() {
                          if (expanded) {
                            _expanded.remove(priority);
                          } else {
                            _expanded.add(priority);
                          }
                        }),
                  onPriorityChanged: (id) =>
                      unawaited(_updatePriority(context, ref, id, priority)),
                ),
              ),
            );
          }

          Widget pair(int first, String id, String label) => Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: axisWidth,
                  child: RotatedBox(quarterTurns: 3, child: axis(id, label)),
                ),
                panels[first],
                const SizedBox(width: gap),
                panels[first + 1],
              ],
            ),
          );

          return TaskSelectionRegion(
            visibleTasks: visibleTasks,
            child: Column(
              children: [
                SizedBox(
                  height: axisHeight,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: axisWidth,
                      bottom: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: axis('urgent', l10n.priorityMatrixAxisUrgent),
                        ),
                        const SizedBox(width: gap),
                        Expanded(
                          child: axis(
                            'not-urgent',
                            l10n.priorityMatrixAxisNotUrgent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                pair(0, 'important', l10n.priorityMatrixAxisImportant),
                const SizedBox(height: gap),
                pair(2, 'not-important', l10n.priorityMatrixAxisNotImportant),
              ],
            ),
          );
        },
      ),
    );
  }
}

Future<void> _updatePriority(
  BuildContext context,
  WidgetRef ref,
  String taskId,
  int priority,
) async {
  try {
    await ref
        .read(priorityMatrixViewModelProvider.notifier)
        .setPriority(taskId, priority);
    if (context.mounted) {
      TaskMotionScope.maybeOf(context)?.landed({taskId});
      unawaited(playHaptic(AppHapticCue.light));
    }
  } catch (_) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.taskActionFailedCount(1))),
    );
  }
}

class _CompactPriorityOverview extends StatelessWidget {
  const _CompactPriorityOverview({
    required this.buckets,
    required this.selected,
    required this.onSelect,
    required this.tasksById,
    required this.onDrop,
  });

  final Map<int, List<TaskItem>> buckets;
  final int selected;
  final ValueChanged<int> onSelect;
  final Map<String, TaskItem> tasksById;
  final void Function(String taskId, int priority) onDrop;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = _priorityColor(selected, colors);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                for (final pair in const [(1, 2), (3, 4)]) ...[
                  if (pair.$1 == 3) const SizedBox(height: 6),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final priority in [pair.$1, pair.$2]) ...[
                          if (priority == pair.$2) const SizedBox(width: 6),
                          Expanded(
                            child: DragTarget<String>(
                              onWillAcceptWithDetails: (details) {
                                final task = tasksById[details.data];
                                return task != null &&
                                    priorityBucket(task.priority) != priority;
                              },
                              onAcceptWithDetails: (details) =>
                                  onDrop(details.data, priority),
                              builder: (context, candidates, _) =>
                                  _PriorityTile(
                                    priority: priority,
                                    count: buckets[priority]!.length,
                                    stacked:
                                        constraints.maxWidth < 334 ||
                                        MediaQuery.textScalerOf(
                                              context,
                                            ).scale(14) >
                                            17 ||
                                        buckets[priority]!.length >= 100,
                                    selected: selected == priority,
                                    accepting: candidates.isNotEmpty,
                                    onTap: () => onSelect(priority),
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Divider(height: 1, color: colors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              _PriorityBadge(priority: selected),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _title(context, selected),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: const Key('priority-matrix-add'),
                tooltip: context.l10n.addTask,
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(44),
                  foregroundColor: color,
                  backgroundColor: color.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () =>
                    showQuickAddDialog(context, defaultPriority: selected),
                icon: const Icon(LucideIcons.plus, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriorityTile extends StatelessWidget {
  const _PriorityTile({
    required this.priority,
    required this.count,
    required this.selected,
    required this.accepting,
    required this.stacked,
    required this.onTap,
  });
  final int priority;
  final int count;
  final bool selected;
  final bool accepting;
  final bool stacked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = _priorityColor(priority, colors);
    final theme = Theme.of(context).textTheme;
    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(
        color: accepting || selected ? color : Colors.transparent,
        width: 1.5,
      ),
    );
    final badge = _PriorityBadge(priority: priority);
    final counter = Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primaryText.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('$count', style: theme.labelMedium),
    );
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _title(context, priority),
          style: theme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          _meaning(context, priority),
          key: Key('priority-matrix-meaning-p$priority'),
          style: theme.labelSmall?.copyWith(color: colors.secondaryText),
        ),
      ],
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        key: Key('priority-matrix-quadrant-p$priority'),
        color: Color.alphaBlend(
          color.withValues(alpha: accepting ? 0.18 : 0.08),
          colors.surface,
        ),
        shape: border,
        child: InkWell(
          customBorder: border,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [badge, counter],
                      ),
                      const SizedBox(height: 4),
                      caption,
                    ],
                  )
                : Row(
                    children: [
                      badge,
                      const SizedBox(width: 6),
                      Expanded(child: caption),
                      const SizedBox(width: 4),
                      counter,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});
  final int priority;

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority, context.appColors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'P$priority',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PriorityQuadrant extends StatelessWidget {
  const _PriorityQuadrant({
    required this.priority,
    required this.layout,
    required this.tasks,
    required this.visibleCount,
    required this.tasksById,
    required this.expanded,
    required this.onToggle,
    required this.onPriorityChanged,
  });

  final int priority;
  final PriorityMatrixLayout layout;
  final List<TaskItem> tasks;
  final int visibleCount;
  final Map<String, TaskItem> tasksById;
  final bool expanded;
  final VoidCallback? onToggle;
  final ValueChanged<String> onPriorityChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final priorityColor = _priorityColor(priority, colors);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final title = _title(context, priority);
    // Keep the preview available when the selection bars take vertical space.
    final selecting = TaskSelectionScope.maybeOf(context)?.active ?? false;
    final headerToggle = onToggle != null && (expanded || selecting);
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        final task = tasksById[details.data];
        return task != null && priorityBucket(task.priority) != priority;
      },
      onAcceptWithDetails: (details) => onPriorityChanged(details.data),
      builder: (context, candidateData, rejectedData) {
        final accepting = candidateData.isNotEmpty;
        return AnimatedContainer(
          key: Key('priority-matrix-quadrant-p$priority'),
          duration: AppMotion.duration(context, AppMotion.hover),
          curve: AppMotion.curve,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: accepting
                ? Color.alphaBlend(
                    priorityColor.withValues(alpha: .10),
                    colors.surface,
                  )
                : colors.surface,
            border: Border.all(
              color: accepting || expanded
                  ? priorityColor.withValues(alpha: .72)
                  : colors.border,
              width: PriorityMatrixLayout.border,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: PriorityMatrixLayout.stripe,
                child: ColoredBox(color: priorityColor),
              ),
              SizedBox(
                height: layout.header,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, end: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: priorityColor.withValues(alpha: .10),
                          border: Border.all(
                            color: priorityColor.withValues(alpha: .32),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'P$priority',
                          style: text.labelLarge?.copyWith(
                            color: priorityColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${tasks.length}',
                          style: text.labelMedium?.copyWith(
                            color: colors.mutedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (headerToggle)
                        IconButton(
                          key: Key(
                            expanded
                                ? 'priority-matrix-collapse-p$priority'
                                : 'priority-matrix-show-all-p$priority',
                          ),
                          tooltip: expanded
                              ? l10n.priorityMatrixCollapse
                              : l10n.priorityMatrixShowAll(tasks.length),
                          onPressed: onToggle,
                          color: priorityColor,
                          icon: Icon(
                            expanded
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: 18,
                          ),
                        ),
                      IconButton(
                        key: Key('priority-matrix-add-p$priority'),
                        tooltip: l10n.addTask,
                        onPressed: () => showQuickAddDialog(
                          context,
                          defaultPriority: priority,
                        ),
                        icon: const Icon(LucideIcons.plus, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: colors.border),
              Expanded(
                child: visibleCount == 0
                    ? Center(
                        child: Text(
                          l10n.noTasksHere,
                          style: text.bodyMedium?.copyWith(
                            color: colors.mutedText,
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final rowHeight = layout.rowHeight(
                            constraints.maxHeight,
                            expanded: expanded,
                          );
                          return ListView.separated(
                            key: ValueKey(expanded),
                            padding: EdgeInsets.zero,
                            primary: false,
                            itemCount: visibleCount,
                            itemBuilder: (context, index) => TaskListItem(
                              key: ValueKey(tasks[index].id),
                              task: tasks[index],
                              enableSubtaskDrop: false,
                              matrixRowHeight: rowHeight,
                            ),
                            separatorBuilder: (context, index) => const Padding(
                              padding: EdgeInsetsDirectional.only(start: 10),
                              child: TaskListDivider(),
                            ),
                          );
                        },
                      ),
              ),
              if (!headerToggle && onToggle != null)
                SizedBox(
                  height: PriorityMatrixLayout.footer,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: Key('priority-matrix-show-all-p$priority'),
                      onTap: onToggle,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: colors.border)),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 48,
                            end: 12,
                          ),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.priorityMatrixShowAll(tasks.length),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelLarge?.copyWith(
                                    color: colors.secondaryText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                LucideIcons.chevronDown,
                                size: 16,
                                color: colors.secondaryText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

Color _priorityColor(int priority, AppThemePalette colors) {
  return switch (priority) {
    1 => colors.overdue,
    2 => colors.warning,
    3 => colors.info,
    _ => colors.mutedText,
  };
}

String _title(BuildContext context, int priority) {
  final l10n = context.l10n;
  return switch (priority) {
    1 => l10n.priorityMatrixP1Title,
    2 => l10n.priorityMatrixP2Title,
    3 => l10n.priorityMatrixP3Title,
    _ => l10n.priorityMatrixP4Title,
  };
}

String _meaning(BuildContext context, int priority) {
  final l10n = context.l10n;
  final importance = priority <= 2
      ? l10n.priorityMatrixAxisImportant
      : l10n.priorityMatrixAxisNotImportant;
  final urgency = priority == 1 || priority == 3
      ? l10n.priorityMatrixAxisUrgent
      : l10n.priorityMatrixAxisNotUrgent;
  return '$importance / $urgency';
}
