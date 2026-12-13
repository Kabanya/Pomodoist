import 'dart:math' as math;
import 'dart:ui';
import 'project_tree_data.dart';

class ProjectTreeLayout {
  const ProjectTreeLayout(this.size, this.rects, this.edges);
  final Size size;
  final Map<String, Rect> rects;
  final List<(String, String)> edges;
}

/// Lay out in logical coordinates, then mirror the entire result for RTL.
/// Vertical spans are computed bottom-up so even deeply nested tasks need no
/// recursive traversal. Only top-level catalog branches can switch sides.
ProjectTreeLayout layoutProjectTree(
  ProjectTreeData tree,
  Map<String, Size> sizes, {
  bool rtl = false,
  bool desktop = true,
  Size viewport = Size.zero,
}) {
  final root = tree.rootKey;
  if (!tree.nodes.containsKey(root)) {
    return const ProjectTreeLayout(Size.zero, {}, []);
  }
  final catalog = desktop && root == projectCatalogRootKey;
  final margin = desktop ? 20.0 : 28.0;
  final children = tree.visibleChildren;
  bool inline(String key) => desktop && tree.nodes[key]!.task != null;
  double gap(String key) => !desktop
      ? 28
      : inline(key)
      ? 4
      : catalog
      ? 16
      : 12;
  final spans = <String, double>{};
  double extent(List<String> keys, double spacing) =>
      keys.fold(0.0, (v, k) => v + spans[k]!) +
      math.max(0, keys.length - 1) * spacing;

  for (final key in tree.visibleKeys.reversed) {
    final list = children(key);
    final height = sizes[key]!.height;
    final below = extent(list, gap(key));
    spans[key] = inline(key) && list.isNotEmpty
        ? height + gap(key) + below
        : math.max(height, below);
  }

  final rects = <String, Rect>{};
  final edges = <(String, String)>[];
  final tops = <String, double>{};
  final left = <String>{};
  final rootSize = sizes[root]!;
  rects[root] = Rect.fromCenter(
    center: Offset.zero,
    width: rootSize.width,
    height: rootSize.height,
  );
  void stack(
    String parent,
    List<String> list,
    double top,
    double spacing, {
    required bool toLeft,
  }) {
    for (final child in list) {
      if (toLeft) left.add(child);
      tops[child] = top;
      top += spans[child]! + spacing;
      edges.add((parent, child));
    }
  }

  final branches = children(root);
  if (catalog) {
    // Preserve project order across rows, and keep a branch on its side when
    // siblings expand or collapse. Use spare height for air around the hub.
    for (final side in [0, 1]) {
      final keys = [
        for (var i = side; i < branches.length; i += 2) branches[i],
      ];
      final spacing = keys.length < 2
          ? 0.0
          : ((viewport.height - 2 * margin - extent(keys, 0)) /
                    (keys.length - 1))
                .clamp(44.0, 156.0);
      stack(root, keys, -extent(keys, spacing) / 2, spacing, toLeft: side == 1);
    }
  } else {
    stack(
      root,
      branches,
      -extent(branches, gap(root)) / 2,
      gap(root),
      toLeft: false,
    );
  }

  var bounds = rects[root]!;
  for (final key in tree.visibleKeys.skip(1)) {
    final parent = tree.nodes[key]!.parentKey!;
    final from = rects[parent]!;
    final size = sizes[key]!;
    final toLeft = left.contains(key);
    final space = !desktop
        ? 64.0
        : catalog && parent == root
        ? 48.0
        : 32.0;
    final x = inline(parent)
        ? (toLeft ? from.right - 32 - size.width : from.left + 32)
        : (toLeft ? from.left - space - size.width : from.right + space);
    final y = tops[key]! + (inline(key) ? 0 : (spans[key]! - size.height) / 2);
    final rect = Offset(x, y) & size;
    rects[key] = rect;
    bounds = bounds.expandToInclude(rect);
    final list = children(key);
    final top = inline(key)
        ? rect.bottom + gap(key)
        : rect.center.dy - extent(list, gap(key)) / 2;
    stack(key, list, top, gap(key), toLeft: toLeft);
  }

  final width = math.max(viewport.width, bounds.width + 2 * margin);
  final height = math.max(viewport.height, bounds.height + 2 * margin);
  final spare = math.max(0.0, width - bounds.width - 2 * margin);
  // Center the hub whenever both sides fit, otherwise use the available width
  // before making the canvas scrollable.
  final dx = catalog
      ? margin -
            bounds.left +
            (width / 2 + bounds.left - margin).clamp(0.0, spare)
      : width / 2 - bounds.center.dx;
  final offset = Offset(dx, height / 2 - bounds.center.dy);
  Rect place(Rect rect) {
    final r = rect.shift(offset);
    return rtl ? Rect.fromLTWH(width - r.right, r.top, r.width, r.height) : r;
  }

  return ProjectTreeLayout(Size(width, height), {
    for (final entry in rects.entries) entry.key: place(entry.value),
  }, edges);
}
