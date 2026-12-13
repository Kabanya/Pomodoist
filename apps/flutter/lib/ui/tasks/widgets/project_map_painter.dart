import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pomodoist/ui/tasks/view_models/project_tree_data.dart';
import 'package:pomodoist/ui/tasks/view_models/project_tree_layout.dart';
import 'project_map_desktop.dart';

class ProjectMapGrid extends CustomPainter {
  const ProjectMapGrid(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double y = 12; y < size.height; y += 24) {
      for (double x = 12; x < size.width; x += 24) {
        canvas.drawCircle(Offset(x, y), .85, paint);
      }
    }
  }

  @override
  bool shouldRepaint(ProjectMapGrid oldDelegate) => oldDelegate.color != color;
}

class ProjectMapConnections extends CustomPainter {
  const ProjectMapConnections(
    this.layout,
    this.tree,
    this.border,
    this.branchColors,
    this.rtl,
  );
  final ProjectTreeLayout layout;
  final ProjectTreeData tree;
  final Color border;
  final Map<String, Color>? branchColors;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final desktop = branchColors != null;
    final catalog = desktop && tree.rootKey == projectCatalogRootKey;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = catalog ? 1.6 : 1;
    final left = <String>{};
    for (final (parent, child) in layout.edges) {
      final a = layout.rects[parent]!, b = layout.rects[child]!;
      final hub = catalog && parent == tree.rootKey;
      final toLeft = hub
          ? b.center.dx < a.center.dx
          : catalog
          ? left.contains(parent)
          : rtl;
      if (toLeft) left.add(child);
      final dir = toLeft ? -1.0 : 1.0;
      final inline = desktop && tree.nodes[parent]!.task != null;
      final underline = catalog && isMapBranchLabel(tree.nodes[child]!, true);
      paint.color = catalog
          ? branchColors![child]!.withValues(alpha: .8)
          : border;
      final end = Offset(
        toLeft ? b.right : b.left,
        underline ? b.bottom : b.center.dy,
      );
      final path = Path();
      if (inline) {
        // Indented subtasks share a rail under the parent title.
        final x = end.dx - dir * 16;
        path
          ..moveTo(x, a.bottom)
          ..lineTo(x, end.dy - 10)
          ..quadraticBezierTo(x, end.dy, end.dx, end.dy);
      } else {
        final underParent =
            catalog && isMapBranchLabel(tree.nodes[parent]!, true);
        var start = Offset(
          toLeft ? a.left : a.right,
          underParent ? a.bottom : a.center.dy,
        );
        if (hub && (a.center.dy - b.center.dy).abs() > a.height) {
          start = Offset(
            a.center.dx + dir * a.width * .28,
            b.center.dy < a.center.dy ? a.top : a.bottom,
          );
        }
        final middle = (start.dx + end.dx) / 2;
        path.moveTo(start.dx, start.dy);
        if (catalog) {
          path.cubicTo(
            hub ? start.dx : middle,
            start.dy,
            middle,
            end.dy,
            end.dx,
            end.dy,
          );
        } else {
          final delta = end.dy - start.dy;
          final radius = desktop ? math.min(10.0, delta.abs() / 2) : 0.0;
          path
            ..lineTo(middle - dir * radius, start.dy)
            ..quadraticBezierTo(
              middle,
              start.dy,
              middle,
              start.dy + delta.sign * radius,
            )
            ..lineTo(middle, end.dy - delta.sign * radius)
            ..quadraticBezierTo(middle, end.dy, middle + dir * radius, end.dy)
            ..lineTo(end.dx, end.dy);
        }
      }
      if (underline) path.lineTo(toLeft ? b.left : b.right, b.bottom);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(ProjectMapConnections old) =>
      old.layout != layout ||
      old.tree != tree ||
      old.border != border ||
      old.branchColors != branchColors ||
      old.rtl != rtl;
}
