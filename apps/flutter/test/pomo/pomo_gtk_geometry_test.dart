import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/ui/pomo/widgets/pomo_geometry.dart';

void main() {
  test('a mapped Wayland popup keeps the same parent throughout resizing', () {
    const area = Rect.fromLTWH(-1920, 32, 1920, 1048);
    const panel = Size(320, 256);
    for (final center in [
      area.center,
      area.topLeft + const Offset(184, 184),
      area.bottomRight - const Offset(184, 184),
    ]) {
      PomoFrame place(int percent, {bool preview = true}) => PomoFrame.place(
        PomoLayout(percent / 100),
        area,
        center: center,
        gtk: true,
        reserveSpace: preview,
      );
      final initial = place(100);
      final popup = PomoLayout.panelPosition(area, initial.content, panel);
      final relative = popup - initial.window.topLeft;
      for (var percent = 25; percent <= 250; percent += 5) {
        final frame = place(percent);
        expect(frame.window, initial.window, reason: '$percent% at $center');
        expect(frame.window.topLeft + relative, popup);
        expect(frame.window.intersect(area), frame.window);
        expect(frame.content.intersect(frame.window), frame.content);
        expect(frame.content, place(percent, preview: false).window);
        final local = PomoLayout(percent / 100);
        final regions = frame.layout.regions(true);
        expect(
          regions,
          orderedEquals([
            for (final r in local.regions(true))
              rectMoreOrLessEquals(r.shift(frame.layout.origin)),
          ]),
        );
        expect(
          frame.window.topLeft + frame.layout.pet.center,
          offsetMoreOrLessEquals(
            local.position(area, saved: center - local.pet.center) +
                local.pet.center,
          ),
        );
      }
    }
  });

  test('clamping and GTK rounding never become the next resize anchor', () {
    const area = Rect.fromLTWH(0, 0, 1280, 720);
    final initial = PomoFrame.place(PomoLayout(1), area, gtk: true);
    var frame = initial;
    for (final percent in [105, 110, 125, 165, 250, 95, 55, 25, 100]) {
      frame = PomoFrame.place(
        PomoLayout.fitting(percent / 100, area.size),
        area,
        center: frame.anchor,
        gtk: true,
        reserveSpace: true,
      );
      expect(frame.content.intersect(frame.window), frame.content);
      expect(frame.window.intersect(area), frame.window);
    }
    expect(frame.content, initial.window);
  });

  test(
    'GTK geometry settles in integer logical pixels at fractional scales',
    () {
      final layout = PomoLayout(1.1);
      final snapped = PomoLayout.gtkBounds(
        const Offset(10.4, 20.6) & layout.size,
        const Rect.fromLTWH(0, 0, 1920, 1080),
      );
      expect(snapped.topLeft, const Offset(10, 21));
      expect(snapped.width, layout.size.width.ceilToDouble());
      expect(snapped.height, layout.size.height.ceilToDouble());
      expect(
        PomoLayout.matchesWindowBounds(snapped, snapped, pixelRatio: 2),
        true,
      );
      expect(
        PomoLayout.gtkBounds(snapped, const Rect.fromLTWH(0, 0, 1920, 1080)),
        snapped,
      );
    },
  );
  test(
    'rounding keeps the entire native window within a reserved work area',
    () {
      const area = Rect.fromLTWH(-1920, 32, 1920, 1048);
      final snapped = PomoLayout.gtkBounds(
        const Rect.fromLTWH(-360.8, 880.6, 360.8, 199.4),
        area,
      );
      expect(snapped.right, lessThanOrEqualTo(area.right));
      expect(snapped.bottom, lessThanOrEqualTo(area.bottom));
      expect(snapped.width, 361);
      expect(snapped.height, 200);
    },
  );
}
