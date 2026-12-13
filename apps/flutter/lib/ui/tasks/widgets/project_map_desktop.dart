import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons, ShadSwitch;
import 'package:pomodoist/domain/models/tasks/project_colors.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/compact_shell_layout.dart';
import 'package:pomodoist/ui/tasks/view_models/project_tree_data.dart';
import 'package:pomodoist/ui/tasks/view_models/task_subtask_progress.dart';
import 'project_color_picker.dart';
import 'project_icon.dart';
import 'project_localizations.dart';
import 'task_branch_widgets.dart';

bool usesDesktopProjectMap(BuildContext context) =>
    !usesTouchTaskInteraction &&
    !usesCompactMobileLayout(context) &&
    CompactShellHeading.menuActionOf(context) == null;

class DesktopMapToolbar extends StatelessWidget {
  const DesktopMapToolbar({
    required this.tabs,
    required this.showCompleted,
    required this.onCompleted,
    required this.fullscreenButton,
    this.archivedOnly,
    this.onArchive,
    super.key,
  });
  final Widget tabs, fullscreenButton;
  final bool showCompleted;
  final ValueChanged<bool> onCompleted;
  final bool? archivedOnly;
  final ValueChanged<bool>? onArchive;

  @override
  Widget build(BuildContext context) {
    Widget filter(
      String label,
      bool value,
      ValueChanged<bool> change, {
      Key? key,
    }) => MergeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => change(!value),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox.square(
                dimension: 44,
                child: Center(
                  child: ShadSwitch(key: key, value: value, onChanged: change),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          tabs,
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              filter(
                context.l10n.projectShowCompleted,
                showCompleted,
                onCompleted,
              ),
              if (archivedOnly != null)
                filter(
                  context.l10n.archivedProjectsOnly,
                  archivedOnly!,
                  onArchive!,
                  key: const Key('projects-archived-switch'),
                ),
              fullscreenButton,
            ],
          ),
        ],
      ),
    );
  }
}

/// In the catalog, an outer project owns the color of its entire branch.
Map<String, Color> projectMapColors(ProjectTreeData tree) {
  final colors = <String, Color>{};
  for (final key in tree.visibleKeys) {
    final node = tree.nodes[key]!;
    if (node.isCatalogRoot) continue;
    final project = node.project;
    colors[key] =
        project != null &&
            (tree.rootKey != projectCatalogRootKey ||
                node.parentKey == tree.rootKey)
        ? projectColorValue(effectiveProjectColor(project))
        : colors[node.parentKey]!;
  }
  return colors;
}

bool isMapBranchLabel(ProjectTreeNode node, bool catalog) =>
    node.task != null ||
    (catalog && !node.isCatalogRoot && node.parentKey != projectCatalogRootKey);

TextStyle _projectTitle(TextTheme theme) =>
    theme.titleMedium!.copyWith(fontWeight: FontWeight.w700);

TextStyle _countStyle(TextTheme theme) => AppTheme.monoTextStyle.copyWith(
  fontSize: theme.bodySmall!.fontSize,
  height: 1.4,
);

/// Match the title and metadata widths of the desktop rows. Reserve action
/// slots even when hidden, so hovering never changes the map's geometry.
Size desktopMapNodeSize(
  ProjectTreeNode node,
  String title,
  TextTheme theme,
  TextScaler scaler,
  TextDirection direction, {
  required bool catalog,
}) {
  final task = node.task;
  final hub = node.isCatalogRoot;
  final branchLabel = isMapBranchLabel(node, catalog);
  final toggle = !hub && node.parentKey != null && node.children.isNotEmpty;
  final chrome = hub ? 80.0 : (task == null ? 112.0 : 88.0) + (toggle ? 44 : 0);
  final minText = scaler.scale(
    hub
        ? 108
        : task == null
        ? 100
        : 76,
  );
  final maxText = scaler.scale(task == null ? 160 : 212);
  final painter = TextPainter(
    text: TextSpan(
      text: title,
      style: task == null ? _projectTitle(theme) : theme.bodyLarge,
    ),
    textScaler: scaler,
    textDirection: direction,
    maxLines: 3,
    ellipsis: '…',
  )..layout(maxWidth: maxText);
  final width = (painter.width.ceilToDouble() + 4).clamp(minText, maxText);
  final titleHeight = painter.height.ceilToDouble();
  painter.dispose();
  final hasMeta =
      task == null ||
      node.progress.total > 0 ||
      task.schedule != null ||
      task.durationSeconds != null ||
      task.estimatedFocusIntervals != null;
  final meta = hasMeta ? scaler.scale(20) + 2 : 0;
  final bar = !catalog && task == null ? 8 : 0;
  final empty = hub && node.children.isEmpty ? scaler.scale(40) : 0;
  return Size(
    width + chrome,
    math.max(
      branchLabel ? 52.0 : 76.0,
      titleHeight + meta + bar + empty + (branchLabel ? 8 : 20),
    ),
  );
}

class ProjectMapHub extends StatelessWidget {
  const ProjectMapHub({required this.node, super.key});
  final ProjectTreeNode node;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context).textTheme;
    final title = context.l10n.searchAllProjects;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 40,
            child: CircularProgressIndicator(
              value: _fraction(node.progress),
              color: colors.accent,
              backgroundColor: colors.border,
              strokeCap: StrokeCap.round,
              strokeWidth: 5,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: title,
                  child: Text(
                    title,
                    style: _projectTitle(theme),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _MapCount(node.progress),
                if (node.children.isEmpty)
                  Text(
                    context.l10n.noProjects,
                    style: theme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

double _fraction(TaskSubtaskProgress progress) =>
    progress.total == 0 ? 0 : progress.completed / progress.total;

class _MapCount extends StatelessWidget {
  const _MapCount(this.progress);
  final TaskSubtaskProgress progress;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: progress.label,
    child: Text(
      progress.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _countStyle(
        Theme.of(context).textTheme,
      ).copyWith(color: context.appColors.secondaryText),
    ),
  );
}

class DesktopMapProject extends StatelessWidget {
  const DesktopMapProject({
    required this.node,
    required this.color,
    required this.catalog,
    required this.showActions,
    required this.onOpen,
    required this.onAdd,
    required this.menu,
    required this.disclosure,
    super.key,
  });
  final ProjectTreeNode node;
  final Color color;
  final bool catalog, showActions;
  final VoidCallback? onOpen, onAdd;
  final Widget? menu, disclosure;

  @override
  Widget build(BuildContext context) {
    final project = node.project!;
    final nested = isMapBranchLabel(node, catalog);
    final colors = context.appColors;
    final title = project.displayName(context.l10n);
    final sign = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: nested ? Colors.transparent : color.withValues(alpha: .12),
      ),
      child: Center(
        child: Icon(
          nested ? LucideIcons.folder : projectIconData(project.icon),
          size: nested ? 20 : 24,
          color: color,
        ),
      ),
    );
    final bar = LinearProgressIndicator(
      value: _fraction(node.progress),
      minHeight: 5,
      color: catalog ? color : colors.accent,
      backgroundColor: colors.border,
      borderRadius: BorderRadius.circular(4),
    );
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 44,
              child: onAdd == null
                  ? sign
                  : Tooltip(
                      message: context.l10n.addTask,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: onAdd,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            sign,
                            if (showActions)
                              PositionedDirectional(
                                bottom: 0,
                                end: 0,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.accentFill,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      LucideIcons.plus,
                                      size: 14,
                                      color: colors.onAccent,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InkWell(
                onTap: onOpen,
                hoverColor: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tooltip(
                      message: title,
                      child: Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: _projectTitle(Theme.of(context).textTheme),
                      ),
                    ),
                    if (catalog && !nested)
                      Row(
                        children: [
                          Expanded(child: bar),
                          const SizedBox(width: 8),
                          Flexible(child: _MapCount(node.progress)),
                        ],
                      )
                    else ...[
                      _MapCount(node.progress),
                      if (!nested) ...[const SizedBox(height: 3), bar],
                    ],
                  ],
                ),
              ),
            ),
            if (menu != null)
              SizedBox.square(
                dimension: 44,
                child: Opacity(
                  opacity: showActions ? 1 : 0,
                  alwaysIncludeSemantics: true,
                  child: menu,
                ),
              ),
            ?disclosure,
          ],
        ),
      ),
    );
  }
}
