import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/compact_shell_layout.dart';
import 'package:pomodoist/ui/tasks/view_models/project_picker_options.dart';
import 'package:pomodoist/ui/tasks/widgets/project_icon.dart';
import 'package:pomodoist/ui/tasks/widgets/project_localizations.dart';

bool projectPickerUsesTouch(BuildContext context) =>
    usesCompactMobileLayout(context) ||
    switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };

typedef ProjectSpecialOption = ({String label, IconData icon});

class ProjectPicker extends StatefulWidget {
  const ProjectPicker({
    required this.projects,
    required this.onSelected,
    required this.onClose,
    this.selectedIds = const {},
    this.specialOption,
    this.disabledReason,
    this.depths,
    this.optionKey,
    this.touchTargets = false,
    super.key,
  });

  final Iterable<ProjectItem> projects;
  final Set<String?> selectedIds;
  final ProjectSpecialOption? specialOption;
  final String? Function(ProjectItem)? disabledReason;
  final Map<String, int>? depths;
  final Key Function(ProjectItem)? optionKey;
  final ValueChanged<ProjectItem?> onSelected;
  final VoidCallback onClose;
  final bool touchTargets;

  @override
  State<ProjectPicker> createState() => _ProjectPickerState();
}

class _ProjectPickerState extends State<ProjectPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _choose(ProjectItem? project) {
    if (_search.value.composing.isCollapsed) widget.onSelected(project);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !_search.value.composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onClose();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      node.enclosingScope?.nextFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      node.enclosingScope?.previousFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final projects = projectPickerOptions(
      widget.projects,
      _search.text,
      displayName: (project) => project.displayName(l10n),
      hierarchical: widget.depths != null,
    );
    final special = widget.specialOption;
    final showSpecial =
        special != null &&
        special.label.toLowerCase().contains(_search.text.trim().toLowerCase());
    final rowHeight = math.max(
      widget.touchTargets ? 48.0 : 44.0,
      MediaQuery.textScalerOf(context).scale(16) + 24,
    );

    Widget option(ProjectItem? project) {
      final label = project?.displayName(l10n) ?? special!.label;
      final selected = widget.selectedIds.contains(project?.id);
      final reason = project == null
          ? null
          : widget.disabledReason?.call(project);
      final depth = widget.depths?[project?.id] ?? 0;
      return Semantics(
        key: project == null
            ? null
            : widget.optionKey?.call(project) ?? ValueKey(project.id),
        selected: selected,
        child: Tooltip(
          message: reason ?? label,
          excludeFromSemantics: reason == null,
          child: ShadButton.ghost(
            height: rowHeight,
            expands: true,
            padding: EdgeInsetsDirectional.only(
              start: 12 + math.min(depth, 4) * 12.0,
              end: 12,
            ),
            gap: 12,
            enabled: reason == null,
            foregroundColor: colors.primaryText,
            hoverForegroundColor: colors.primaryText,
            pressedForegroundColor: colors.primaryText,
            backgroundColor: selected
                ? colors.quickAddBackground(colors.info)
                : colors.surface,
            hoverBackgroundColor: selected
                ? colors.quickAddBackground(colors.info, emphasized: true)
                : colors.surfaceHover,
            pressedBackgroundColor: colors.quickAddBackground(
              colors.info,
              emphasized: true,
            ),
            decoration: ShadDecoration(
              border: ShadBorder.all(
                color: Colors.transparent,
                radius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => _choose(project),
            leading: project == null
                ? Icon(special!.icon, size: 20, color: colors.secondaryText)
                : ProjectChoiceIcon(project: project),
            trailing: selected
                ? Icon(LucideIcons.check, size: 18, color: colors.info)
                : null,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.primaryText,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }

    return FocusScope(
      child: FocusTraversalGroup(
        policy: WidgetOrderTraversalPolicy(),
        child: Focus(
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShadInput(
                  controller: _search,
                  decoration: ShadDecoration(
                    color: colors.surfaceTint,
                    border: ShadBorder.all(
                      color: Colors.transparent,
                      radius: BorderRadius.circular(8),
                    ),
                  ),
                  autofocus: !widget.touchTargets,
                  leading: Icon(
                    LucideIcons.search,
                    size: 18,
                    color: colors.secondaryText,
                  ),
                  placeholder: Text(l10n.searchProjects),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (showSpecial) {
                      _choose(null);
                      return;
                    }
                    for (final project in projects) {
                      if (widget.disabledReason?.call(project) == null) {
                        _choose(project);
                        return;
                      }
                    }
                  },
                ),
                Divider(height: 16, color: colors.border),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showSpecial) option(null),
                        if (projects.isEmpty && !showSpecial)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              l10n.noProjects,
                              style: TextStyle(color: colors.secondaryText),
                            ),
                          ),
                        for (final project in projects) ...[
                          option(project),
                          if (project.id == inboxProjectId &&
                              projects.length > 1)
                            Divider(height: 8, color: colors.border),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProjectChoiceIcon extends StatelessWidget {
  const ProjectChoiceIcon({required this.project, this.size = 20, super.key});

  final ProjectItem project;
  final double size;

  @override
  Widget build(BuildContext context) => project.id == inboxProjectId
      ? Icon(
          LucideIcons.inbox,
          size: size,
          color: context.appColors.secondaryText,
        )
      : ProjectIconView(project: project, size: size);
}
