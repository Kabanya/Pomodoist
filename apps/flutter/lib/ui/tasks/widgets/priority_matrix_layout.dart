import 'dart:math' as math;

/// Space used inside a wide priority quadrant. The footer only consumes a
/// row when the complete list would exceed the available space or three rows.
class PriorityMatrixLayout {
  const PriorityMatrixLayout({
    required this.rowMinimum,
    required this.divider,
    required this.header,
  });

  final double rowMinimum;
  final double divider;
  final double header;

  static const footer = 44.0;
  static const stripe = 3.0;
  static const border = 1.0;
  static const previewLimit = 3;

  double get chrome => header + stripe + 2 * border + 1;
  double get minimumHeight => chrome + rowMinimum + footer;

  int slots(double height) =>
      math.max(1, ((height + divider) / (rowMinimum + divider)).floor());

  int previewCount(int total, double quadrantHeight) {
    final available = quadrantHeight - chrome;
    if (total <= previewLimit && total <= slots(available)) return total;
    return math.min(previewLimit, slots(available - footer));
  }

  double rowHeight(double height, {required bool expanded}) {
    final count = expanded
        ? slots(height)
        : math.min(previewLimit, slots(height));
    return ((height - (count - 1) * divider) / count)
        .clamp(rowMinimum, math.max(rowMinimum, 78.0))
        .toDouble();
  }
}
