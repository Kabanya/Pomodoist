import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/widgets/app_action_menu.dart';
import 'package:pomodoist/ui/tasks/widgets/project_localizations.dart';
import 'package:pomodoist/ui/tasks/widgets/project_picker.dart';

/// A single-project field. A special option (all projects or no project)
/// is selectable, while a placeholder for an unset value is not.
class ProjectSelect extends StatefulWidget {
  const ProjectSelect({
    required this.projects,
    required this.selectedId,
    required this.onChanged,
    this.specialOption,
    this.placeholder,
    this.enabled = true,
    this.expands = false,
    super.key,
  }) : assert(specialOption != null || placeholder != null);

  final Iterable<ProjectItem> projects;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final ProjectSpecialOption? specialOption;
  final String? placeholder;
  final bool enabled;
  final bool expands;

  @override
  State<ProjectSelect> createState() => _ProjectSelectState();
}

class _ProjectSelectState extends State<ProjectSelect> {
  final _popover = ShadPopoverController();
  final _focus = FocusNode();
  Rect? _trigger;

  @override
  void initState() {
    super.initState();
    _popover.addListener(_onToggle);
  }

  void _measure() {
    if (!mounted || !_popover.isOpen) return;
    final box = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || overlay == null) return;
    final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    if (_trigger != rect) setState(() => _trigger = rect);
  }

  void _onToggle() {
    if (_popover.isOpen) {
      _measure();
    } else {
      _focus.requestFocus();
      setState(() => _trigger = null);
    }
  }

  @override
  void didUpdateWidget(ProjectSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _popover.isOpen) _popover.hide();
  }

  @override
  void dispose() {
    _popover.removeListener(_onToggle);
    _popover.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final media = MediaQuery.of(context);
    final touch = projectPickerUsesTouch(context);
    final selected = widget.projects
        .where((p) => p.id == widget.selectedId)
        .firstOrNull;
    final label =
        selected?.displayName(context.l10n) ??
        widget.specialOption?.label ??
        widget.placeholder!;
    final open = _popover.isOpen;
    if (open) WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final viewport = Rect.fromLTRB(
      media.padding.left,
      media.padding.top,
      media.size.width - media.padding.right,
      media.size.height -
          math.max(media.padding.bottom, media.viewInsets.bottom),
    );
    final placement = actionMenuPlacement(_trigger ?? Rect.zero, viewport);
    final cramped = placement.maxHeight < 120;
    final height = cramped ? viewport.height - 44 : placement.maxHeight;
    return ShadPopover(
      controller: _popover,
      anchor: cramped
          ? ShadGlobalAnchor(Offset(viewport.center.dx, viewport.top + 12))
          : placement.anchor,
      padding: const EdgeInsets.all(8),
      decoration: ShadDecoration(
        color: colors.surface,
        border: ShadBorder.all(
          color: colors.border,
          radius: BorderRadius.circular(12),
        ),
      ),
      popover: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: math.max(1, viewport.width - 44),
          maxHeight: height.clamp(1.0, 420.0),
        ),
        child: ProjectPicker(
          projects: widget.projects,
          specialOption: widget.specialOption,
          selectedIds: {widget.selectedId},
          touchTargets: touch,
          onClose: _popover.hide,
          onSelected: (project) {
            _popover.hide();
            widget.onChanged(project?.id);
          },
        ),
      ),
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ProjectButton(
          label: label,
          open: open,
          enabled: widget.enabled,
          focusNode: _focus,
          onPressed: _popover.toggle,
          height: math.max(
            touch ? 48.0 : 44.0,
            media.textScaler.scale(16) + 20,
          ),
          expands: widget.expands,
          icon: selected == null
              ? Icon(
                  widget.specialOption?.icon ?? LucideIcons.folder,
                  size: 18,
                  color: colors.secondaryText,
                )
              : ProjectChoiceIcon(project: selected, size: 18),
        ),
      ),
    );
  }
}

/// Shared trigger for ordinary fields and the compact Quick Add toolbar.
class ProjectButton extends StatelessWidget {
  const ProjectButton({
    required this.label,
    required this.icon,
    required this.open,
    required this.enabled,
    required this.focusNode,
    required this.onPressed,
    required this.height,
    this.expands = false,
    this.compact = false,
    this.semanticLabel,
    this.showChevron = true,
    super.key,
  });

  final String label;
  final Widget icon;
  final bool open, enabled, expands, compact, showChevron;
  final String? semanticLabel;
  final FocusNode focusNode;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = Text(
      label,
      semanticsLabel: semanticLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.start,
    );
    return Semantics(
      expanded: open,
      child: ShadButton.outline(
        enabled: enabled,
        focusNode: focusNode,
        onPressed: onPressed,
        height: height,
        size: compact ? ShadButtonSize.sm : null,
        padding: compact ? null : const EdgeInsets.symmetric(horizontal: 12),
        expands: expands,
        foregroundColor: colors.primaryText,
        hoverForegroundColor: colors.primaryText,
        pressedForegroundColor: colors.primaryText,
        backgroundColor: colors.surface,
        hoverBackgroundColor: colors.surfaceHover,
        pressedBackgroundColor: colors.quickAddBackground(
          colors.info,
          emphasized: true,
        ),
        decoration: ShadDecoration(
          border: ShadBorder.all(
            color: open ? colors.info : colors.border,
            radius: BorderRadius.circular(8),
          ),
        ),
        leading: icon,
        trailing: showChevron
            ? Icon(
                open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: compact ? 12 : 16,
                color: colors.secondaryText,
              )
            : null,
        child: expands ? title : Flexible(child: title),
      ),
    );
  }
}
