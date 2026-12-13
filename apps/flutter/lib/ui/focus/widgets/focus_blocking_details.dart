import 'package:flutter/material.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

class FocusBlockingDetails extends StatefulWidget {
  const FocusBlockingDetails({
    required this.minimal,
    required this.children,
    super.key,
  });

  final bool minimal;
  final List<Widget> children;

  @override
  State<FocusBlockingDetails> createState() => _FocusBlockingDetailsState();
}

class _FocusBlockingDetailsState extends State<FocusBlockingDetails> {
  bool _expanded = false;

  @override
  void didUpdateWidget(FocusBlockingDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.minimal) _expanded = false;
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (!_expanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_expanded) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: AppMotion.duration(context, AppMotion.state),
        curve: AppMotion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.minimal)
          Semantics(
            expanded: _expanded,
            child: IconButton(
              tooltip: context.l10n.distractionTitle,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              color: _expanded
                  ? context.appColors.accent
                  : context.appColors.secondaryText,
              onPressed: _toggle,
              icon: const Icon(LucideIcons.lock, size: 18),
            ),
          ),
        if (!widget.minimal || _expanded) ...widget.children,
      ],
    );
  }
}
