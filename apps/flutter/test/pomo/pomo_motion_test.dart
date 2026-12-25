import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/domain/models/pomo/pomo_models.dart';
import 'package:pomodoist/ui/pomo/models/pomo_model_asset.dart';
import 'package:pomodoist/ui/pomo/models/pomo_morph_clips.dart';
import 'package:pomodoist/ui/pomo/models/pomo_motion.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;

void main() {
  late Duration now;
  late PomoMotion motion;
  void configure(
    PomoEmotion emotion, {
    bool idle = true,
    bool animated = true,
  }) {
    motion.configure(emotion: emotion, animated: animated, idle: idle);
  }

  PomoMotionFrame advance(int milliseconds) {
    now += Duration(milliseconds: milliseconds);
    return motion.sample();
  }

  setUp(() {
    now = Duration.zero;
    motion = PomoMotion(random: Random(39), clock: () => now);
    configure(PomoEmotion.calm);
  });

  test('a glance follows the pointer in both axes then releases attention', () {
    motion.look(const Offset(.8, -.6));
    final eyes = advance(240).joints['life.eyes']!;
    final point = eyes.transform3(Vector3(0, .31, .35));
    expect(point.x, greaterThan(0));
    expect(point.y, greaterThan(.31));
    motion.look(const Offset(-1, .6));
    final other = advance(250).joints['life.eyes']!;
    expect(other.transform3(Vector3(0, .31, .35)).x, lessThan(0));
    expect(advance(1300).joints, isEmpty);
    expect(motion.sample().next, greaterThan(const Duration(seconds: 1)));
  });

  test('hover samples share one glance and do not keep it alive', () {
    var starts = 0;
    motion.onInput = () => starts++;
    for (var i = 0; i < 80; i++) {
      motion.look(Offset(i / 100, -.15));
      advance(25);
    }
    expect(starts, 1);
    expect(motion.lookingAtPointer, isFalse);
    expect(motion.sample().joints, isEmpty);
    advance(1100);
    motion.look(const Offset(.4, 0));
    expect(starts, 2);
    expect(motion.lookingAtPointer, isTrue);
  });

  test('a drag interrupts a yawn and starts a fresh idle period on drop', () {
    expect(advance(120000).expression, PomoExpression.yawn);
    expect(advance(900).joints, contains('life.sway'));
    motion.lift(Offset.zero, null);
    expect(motion.gesture, isNull);
    expect(advance(125000).joints, contains('life.crown'));
    expect(motion.asleep, isFalse);
    motion.release();
    expect(advance(119000).emotion, PomoEmotion.calm);
    expect(advance(1000).expression, PomoExpression.yawn);
    motion.look(const Offset(-1, .2));
    expect(motion.yawning, isFalse);
    expect(advance(300).joints, contains('life.eyes'));
    expect(advance(2500).emotion, PomoEmotion.calm);
  });

  test('a tap eases into a full hop and cushions the landing', () {
    final clips = PomoMorphClips(
      ByteData.sublistView(
        decodePomoModel(
          File('assets/pomo/model/pomo.glb.gz').readAsBytesSync(),
        ),
      ),
    );
    const clip = 'surprised';
    final frames = [
      for (var i = 0; i <= 60; i++)
        clips.sampleBones(clip, i / 30, loop: false),
    ];
    final ground = frames.first['root']!.getTranslation().y;
    final heights = [
      for (final frame in frames) frame['root']!.getTranslation().y - ground,
    ];
    final peak = heights.reduce(max);
    final apex = heights.indexOf(peak);
    expect(heights[4], closeTo(0, .0001));
    expect(peak, closeTo(.045, .001));
    expect(apex / 30, inInclusiveRange(.55, .7));
    expect(heights[39], closeTo(0, .0001));
    for (var i = 1; i < heights.length; i++) {
      final step = heights[i] - heights[i - 1];
      expect(step.abs(), lessThan(.006));
      expect(i <= apex ? step : -step, greaterThanOrEqualTo(-.0001));
    }

    // At 30 fps these frames straddle takeoff, flight and touchdown.
    expect(frames[5]['root']!.entry(1, 1), lessThan(.99));
    expect(frames[apex]['root']!.entry(1, 1), closeTo(1, .001));
    expect(frames[34]['root']!.entry(1, 1), lessThan(.995));
    expect(frames[39]['root']!.entry(1, 1), closeTo(1, .001));
    final arm = frames.first['upper_arm.L']!;
    expect(
      (frames[apex]['upper_arm.L']! - arm).infinityNorm(),
      greaterThan(.5),
    );
    final face = clips.sample(clip, apex / 30, loop: false)['regular-body']!;
    expect(face[4], greaterThan(1.6));
  });

  test('a grab after idle starts at the visible pose, then leans', () {
    motion.sample();
    now += const Duration(seconds: 2);
    motion.lift(const Offset(20, -15), Offset.zero);
    final start = motion.sample().joints;
    for (final transform in start.values) {
      expect(transform.isIdentity(), isTrue);
    }
    final lean = advance(33).joints['life.sway']!;
    expect(lean.getTranslation().x, isNegative);
    expect(lean.getTranslation().x.abs(), lessThan(.003));
  });

  test(
    'native displacement changes the lean, feet and leaf follow-through',
    () {
      motion.lift(Offset.zero, Offset.zero);
      motion.move(const Offset(35, 0));
      final moving = advance(80).joints;
      final lean = moving['life.sway']!;
      expect(lean.getTranslation().x, isNegative);
      expect(moving['life.crown']!.entry(1, 0) * lean.entry(1, 0), isNegative);
      expect(moving['life.foot.L'], isNot(moving['life.foot.R']));
      expect(moving.keys, containsAll(['life.planted.L', 'life.planted.R']));
      motion.move(const Offset(-16000, 3800));
      final reverse = advance(80).joints;
      expect(reverse['life.sway']!.getTranslation().x, isPositive);
      for (final m in reverse.values) {
        expect(m.storage.every((v) => v.isFinite), isTrue);
        expect(m.determinant(), closeTo(1, .001));
      }
      motion.release();
      final landing = advance(80).joints['life.sway']!;
      expect(landing.getMaxScaleOnAxis(), greaterThan(1.02));
      motion.release();
      expect(
        advance(150).joints['life.sway']!.getTranslation().y,
        greaterThan(.04),
      );
      expect(advance(500).joints, isEmpty);
      expect(motion.dragging, isFalse);
    },
  );

  test('idle cues vary, yawn once, then rest until the pointer returns', () {
    final gestures = <String>{};
    final blinks = <Duration>[];
    var yawns = 0;
    for (var i = 0; i < 1400; i++) {
      final frame = motion.sample();
      if (frame.expression == PomoExpression.blink) blinks.add(now);
      if (frame.expression == PomoExpression.yawn) yawns++;
      if (frame.joints.containsKey('life.reach')) {
        gestures.add('scratch');
      } else if (frame.joints.containsKey('life.eyes')) {
        gestures.add('glance');
      } else if (!motion.yawning && frame.joints.containsKey('life.foot.L')) {
        gestures.add('shift');
      }
      if (frame.next == null) break;
      expect(frame.next!.inMicroseconds, isPositive);
      now += frame.next!;
      // Focus clock ticks, builds and scale changes must not restart idling.
      configure(PomoEmotion.calm);
    }
    expect(gestures, {'glance', 'shift', 'scratch'});
    expect(yawns, 1);
    expect(blinks.length, greaterThan(6));
    expect(blinks[2] - blinks[1], isNot(blinks[1] - blinks[0]));
    expect(now.inMilliseconds, inInclusiveRange(122400, 122500));
    expect(motion.sample().emotion, PomoEmotion.rest);
    expect(motion.sample().next, isNull);
    motion.look(const Offset(1, 0));
    expect(motion.sample().emotion, PomoEmotion.calm);
    expect(advance(220).joints, contains('life.eyes'));
  });

  test('focus and paused sessions cannot nap, scratch or yawn', () {
    configure(PomoEmotion.focus, idle: false);
    var sawMovement = false;
    for (var i = 0; i < 3000; i++) {
      final frame = advance(110);
      expect(frame.emotion, PomoEmotion.focus);
      expect(frame.expression, isNot(PomoExpression.yawn));
      expect(frame.joints, isNot(contains('life.reach')));
      sawMovement |= frame.joints.isNotEmpty;
    }
    expect(sawMovement, isTrue);
    configure(PomoEmotion.calm, idle: false);
    expect(advance(180000).emotion, PomoEmotion.calm);
    expect(motion.sample().next, isNull);
  });

  test(
    'events override sleep and a quiet change cancels motion even mid-drag',
    () {
      expect(advance(120000).expression, PomoExpression.yawn);
      configure(PomoEmotion.happy);
      expect(advance(600).emotion, PomoEmotion.happy);
      configure(PomoEmotion.calm);
      expect(advance(125000).emotion, PomoEmotion.rest);
      configure(PomoEmotion.focus);
      expect(motion.sample().emotion, PomoEmotion.focus);
      motion.lift(const Offset(1, 2), null);
      expect(advance(100).joints, isNotEmpty);
      configure(PomoEmotion.focus, animated: false);
      motion.look(const Offset(1, 0));
      motion.move(const Offset(15, 100));
      motion.release();
      expect(motion.sample().joints, isEmpty);
      expect(motion.sample().next, isNull);
      expect(motion.dragging, isFalse);
      configure(PomoEmotion.calm, animated: false);
      expect(advance(150000).emotion, PomoEmotion.calm);
      configure(PomoEmotion.calm);
      expect(motion.sample().joints, isEmpty);
      expect(motion.sample().next, isNotNull);
    },
  );

  test(
    'face tracks preserve clip weights and sample the same pose on interruption',
    () {
      final clips = PomoMorphClips(
        ByteData.sublistView(
          decodePomoModel(
            File('assets/pomo/model/pomo.glb.gz').readAsBytesSync(),
          ),
        ),
      );
      for (final (clip, mesh, start, expression) in [
        ('focus', 'thinking-body', 3.24, PomoExpression.blink),
        ('calm', 'regular-body', 9.6, PomoExpression.yawn),
      ]) {
        final track = clips.expressionTrack(clip, mesh, expression, start);
        final width = track.indices.length;
        for (var i = 0; i < track.weights.length ~/ width; i++) {
          final t = i / 60;
          final base = clips.sample(clip, start + t, loop: true);
          final original = [...base[mesh]!];
          clips.applyExpression(base, expression, t);
          for (var j = 0; j < width; j++) {
            final index = track.indices[j];
            final value = track.weights[i * width + j];
            expect(value, greaterThanOrEqualTo(original[index]));
            expect(base[mesh]![index], value);
          }
        }
        expect(
          track.weights.reduce(max),
          expression == PomoExpression.blink ? 1 : greaterThan(1),
        );
      }
    },
  );
}
