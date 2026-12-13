import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/ui/tasks/widgets/priority_matrix_layout.dart';

void main() {
  const normal = PriorityMatrixLayout(rowMinimum: 48, divider: 1, header: 56);

  test('short lists can use the space otherwise reserved for Show all', () {
    final threeRows =
        normal.chrome + 3 * normal.rowMinimum + 2 * normal.divider;
    expect(normal.previewCount(0, threeRows), 0);
    expect(normal.previewCount(3, threeRows), 3);
    expect(normal.previewCount(3, threeRows - 1), 2);
    expect(normal.previewCount(4, threeRows), 2);
    expect(normal.previewCount(4, threeRows + PriorityMatrixLayout.footer), 3);
    expect(normal.previewCount(200, 1500), 3);
  });

  test(
    'preview rows fit with separators and a footer at every usable height',
    () {
      for (final layout in [
        normal,
        const PriorityMatrixLayout(rowMinimum: 62, divider: 12, header: 72),
      ]) {
        for (var height = layout.minimumHeight; height < 800; height += 0.5) {
          final count = layout.previewCount(10, height);
          final space = height - layout.chrome - PriorityMatrixLayout.footer;
          final extent = layout.rowHeight(space, expanded: false);
          expect(count, inInclusiveRange(1, 3));
          expect(extent, greaterThanOrEqualTo(layout.rowMinimum));
          expect(
            extent * count + (count - 1) * layout.divider,
            lessThanOrEqualTo(space + 0.001),
          );
        }
      }
    },
  );

  test('expanded lists use the space freed by the footer', () {
    const height = 300.0;
    final space = height - normal.chrome;
    expect(normal.previewCount(12, height), 3);
    final row = normal.rowHeight(space, expanded: true);
    expect(row * 4 + 3 * normal.divider, lessThanOrEqualTo(space));
    expect(row, greaterThanOrEqualTo(normal.rowMinimum));
  });
}
