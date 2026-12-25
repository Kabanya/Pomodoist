import 'dart:math' as math;
import 'dart:ui' show Offset, VoidCallback;

import 'package:pomodoist/domain/models/pomo/pomo_models.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4;

enum PomoGesture { glance, shift, scratch, yawn }

enum PomoExpression {
  blink(.21),
  yawn(2.4);

  const PomoExpression(this.seconds);
  final double seconds;

  double eyelids(double elapsed) => this == blink
      ? _pulse(elapsed, .075, .095, seconds)
      : _pulse(elapsed, .67, 1.94, seconds);

  double mouth(double elapsed) =>
      this == yawn ? 1.45 * _pulse(elapsed, .95, 1.36, 2.25) : 0;
}

double _ease(double t) {
  final u = t.clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

double _pulse(double t, double rise, double hold, double end) =>
    _ease(t / rise) * _ease((end - t) / (end - hold));

/// Only the procedural joints are posed here. The authored glTF clips keep
/// running on the renderer's clock, including while Dart sleeps between cues.
typedef PomoMotionFrame = ({
  PomoEmotion emotion,
  Map<String, Matrix4> joints,
  PomoExpression? expression,
  Duration? next,
});

class PomoMotion {
  PomoMotion({math.Random? random, Duration Function()? clock})
    : _random = random ?? math.Random(),
      _clock = clock ?? (Stopwatch()..start()).elapsedTime;

  final math.Random _random;
  final Duration Function() _clock;
  double get _now => _clock().inMicroseconds / 1e6;
  VoidCallback? onInput;

  static const _never = double.infinity;
  static const _sleepAfter = 120.0;
  static const _frame = 1 / 30;
  PomoEmotion _emotion = PomoEmotion.calm;
  bool _animated = false, _idle = false;
  double _blinkAt = _never, _gestureAt = _never, _yawnAt = _never;
  final _remaining = <PomoGesture>[];
  PomoGesture? _gesture, _lastGesture;
  PomoGesture? get gesture => _gesture;
  bool get yawning => _gesture == PomoGesture.yawn;
  double _started = 0, _sign = 1, _strength = 1;
  bool _asleep = false;
  bool get asleep => _asleep;
  bool get _attentive => _idle || _emotion == PomoEmotion.focus;
  double _between(double low, double high) =>
      low + (high - low) * _random.nextDouble();

  Offset _target = Offset.zero, _gaze = Offset.zero;
  double _lookAt = -_never, _lastSample = 0;
  bool get lookingAtPointer => _now - _lookAt < 1.5;
  bool _dragging = false;
  bool get dragging => _dragging;
  double _liftAt = -_never, _dropAt = -_never, _movedAt = 0;
  Offset _velocity = Offset.zero, _inertia = Offset.zero;
  Offset? _position;

  void configure({
    required PomoEmotion emotion,
    required bool animated,
    required bool idle,
  }) {
    idle = idle && emotion == PomoEmotion.calm;
    if (_emotion == emotion && _animated == animated && _idle == idle) return;
    _emotion = emotion;
    _animated = animated;
    if (idle != _idle) _remaining.clear();
    _idle = idle;
    final now = _now;
    _asleep = false;
    _gesture = null;
    _lookAt = -_never;
    _gaze = Offset.zero;
    _blinkAt = _gestureAt = _yawnAt = _never;
    if (!animated || emotion == PomoEmotion.sad) {
      _dragging = false;
      _liftAt = _dropAt = -_never;
      _inertia = _velocity = Offset.zero;
      _position = null;
    }
    if (animated && _attentive) _plan(now);
  }

  void _plan(double now) {
    _blinkAt = now + _between(3.9, 6.4);
    _gestureAt = now + (_idle ? _between(5, 9) : _between(8, 15));
    _yawnAt = _idle ? now + _sleepAfter : _never;
  }

  /// Coordinates are relative to the pet's center in units of its radius.
  /// A stationary pointer never holds the gaze or repeatedly wakes the pet.
  void look(Offset direction) {
    if (!_animated || !_attentive || _dragging) return;
    final now = _now;
    final waking = _asleep || _gesture == PomoGesture.yawn;
    if (_idle) _yawnAt = now + _sleepAfter;
    if (waking) {
      _asleep = false;
      _gesture = null;
      _plan(now);
    }
    _target = direction.distance > 1
        ? direction / direction.distance
        : direction;
    if (!waking && now - _lookAt < 3) return;
    _lookAt = now;
    _gestureAt = math.max(_gestureAt, now + 3);
    onInput?.call();
  }

  void lift(Offset delta, Offset? position) {
    if (!_animated || _emotion == PomoEmotion.sad || _dragging) return;
    _dragging = true;
    _asleep = false;
    _gesture = null;
    _lookAt = _dropAt = -_never;
    _liftAt = _movedAt = _now;
    _position = position;
    _velocity = delta / math.max(12, delta.distance);
    onInput?.call();
  }

  /// Use native window displacement, never a local delta fed back into a
  /// moving surface. Cap large steps at display boundaries.
  void move(Offset position) {
    if (!_dragging || _position == position) return;
    final previous = _position;
    _position = position;
    if (previous == null) return;
    final now = _now;
    final dt = (now - _movedAt).clamp(1 / 60, .12);
    final speed = (position - previous) / (dt * 850);
    _velocity = speed / math.max(1, speed.distance);
    _movedAt = now;
  }

  void release() {
    if (!_dragging) return;
    _dragging = false;
    _position = null;
    _dropAt = _now;
    if (_attentive) _plan(_dropAt);
    onInput?.call();
  }

  void _start(double now) {
    // All three idle gestures occur before any repeats. Focus stays subtle.
    if (_remaining.isEmpty) {
      _remaining
        ..addAll([
          PomoGesture.glance,
          PomoGesture.shift,
          if (_idle) PomoGesture.scratch,
        ])
        ..shuffle(_random);
      if (_remaining.last == _lastGesture) {
        _remaining.insert(0, _remaining.removeLast());
      }
    }
    _gesture = _lastGesture = _remaining.removeLast();
    _sign = _random.nextBool() ? 1 : -1;
    _strength = _between(.74, 1);
    _started = now;
    _gestureAt = now + (_idle ? _between(10, 18) : _between(15, 26));
  }

  PomoMotionFrame sample() {
    final now = _now;
    final dt = (now - _lastSample).clamp(0.0, .1);
    _lastSample = now;
    final joints = <String, Matrix4>{};
    PomoExpression? expression;
    var next = _never;
    if (_animated && !_dragging && _attentive && !_asleep) {
      if (now >= _yawnAt + PomoExpression.yawn.seconds) {
        _asleep = true;
        _gesture = null;
      } else if (now >= _yawnAt) {
        if (_gesture != PomoGesture.yawn) {
          _gesture = PomoGesture.yawn;
          _started = now;
          _yawnAt = now;
          expression = PomoExpression.yawn;
        }
      } else {
        if (now >= _blinkAt) {
          if (_yawnAt - now > .5) expression = PomoExpression.blink;
          _blinkAt = now + _between(4.4, 8.5);
        }
        if (now >= _gestureAt && _yawnAt - now > 3) _start(now);
        next = math.min(_blinkAt, _yawnAt);
        if (_gestureAt < _yawnAt - 3) next = math.min(next, _gestureAt);
      }
    }
    if (_animated && (_dragging || now - _dropAt < .7)) {
      _carry(joints, now, dt);
      next = now + _frame;
    } else if (_animated && !_asleep && _attentive) {
      final look = _pulse(now - _lookAt, .12, .68, 1.25);
      _gaze = Offset.lerp(_gaze, _target * look, 1 - math.exp(-dt * 22))!;
      if (lookingAtPointer || _gesture != null) {
        _pose(joints, now);
        next = now + _frame;
      }
    }
    return (
      emotion: _asleep ? PomoEmotion.rest : _emotion,
      joints: joints,
      expression: expression,
      next: next.isFinite
          ? Duration(microseconds: (math.max(.001, next - now) * 1e6).round())
          : null,
    );
  }

  void _pose(Map<String, Matrix4> joints, double now) {
    final t = now - _started;
    var look = _gaze;
    var lean = 0.0, tilt = 0.0, shift = 0.0;
    final amount = _sign * _strength * (_idle ? 1 : .46);
    switch (_gesture) {
      case PomoGesture.glance:
        look += Offset(amount, -.32) * _pulse(t, .2, .82, 1.45);
      case PomoGesture.shift:
        lean = amount * _pulse(t, .65, 1.4, 2.25);
        shift = .031 * lean;
      case PomoGesture.scratch:
        final reach = _pulse(t, .61, 1.62, 2.24);
        final rub = _pulse(t, .75, 1.49, 1.66) * math.sin(t * 18);
        lean = -.92 * reach;
        look += Offset(.6, -.78) * reach;
        // The elbow follows an arc around the left shoulder. The short
        // upward reach brings the hand to the temple before the two rubs.
        joints['life.reach'] = Matrix4.identity()
          ..translateByDouble(
            .335 + .026 * reach,
            .16 + .15 * reach + .014 * rub,
            .07 + .041 * reach,
            1,
          )
          ..rotateZ(2.19 * reach + .09 * rub)
          ..translateByDouble(-.335, -.16, -.07, 1);
      case PomoGesture.yawn:
        tilt = -.19 * _pulse(t, 1.03, 1.36, 2.2);
        lean = .55 * _pulse(t, .9, 1.36, 2.38);
      case null:
        break;
    }
    if (t >= 2.3 && _gesture != PomoGesture.yawn) _gesture = null;
    look = look / math.max(1, look.distance);
    if (look.distance > .001) {
      // Rotate the eye patches along the curved face instead of sliding
      // them through the surface. The brows share this transform.
      joints['life.eyes'] = Matrix4.identity()
        ..translateByDouble(0, .31, 0, 1)
        ..rotateY(.077 * look.dx)
        ..rotateX(.052 * look.dy)
        ..translateByDouble(0, -.31, 0, 1);
    }
    if (lean != 0 || tilt != 0 || look.distance > .001) {
      joints['life.sway'] = Matrix4.identity()
        ..translateByDouble(shift, 0, 0, 1)
        ..rotateY(.085 * look.dx)
        ..rotateX(tilt + .053 * look.dy)
        ..rotateZ(-.058 * lean);
      if (lean != 0) {
        _feet(joints, 0, .043 * lean, 0);
      }
    }
  }

  void _carry(Map<String, Matrix4> joints, double now, double dt) {
    final age = now - _liftAt;
    final drop = now - _dropAt;
    final pickup = _ease(age / .14);
    final lift = pickup * (1 - _ease(drop / .28));
    final target = _dragging
        ? _velocity * math.exp(-math.max(0, now - _movedAt - .05) * 10)
        : Offset.zero;
    // Time spent idle before the grab must not accelerate the first frame.
    final carried = math.min(dt, age);
    _inertia = Offset.lerp(_inertia, target, 1 - math.exp(-carried * 13))!;
    final x = _inertia.dx * pickup, y = _inertia.dy * pickup;
    final impact = _pulse(drop, .075, .09, .18);
    final rebound = _pulse(drop - .09, .13, .14, .31);
    final settle = _pulse(drop - .36, .06, .07, .19);
    final squash = .082 * impact - .029 * rebound + .018 * settle;
    final swing = math.sin(age * 10) * lift;
    final spring = _dragging ? 0.0 : math.exp(-drop * 8) * math.sin(drop * 24);
    joints['life.sway'] = Matrix4.identity()
      ..translateByDouble(
        -.033 * x,
        .021 * lift + .024 * y + .048 * rebound - .5 * squash,
        0,
        1,
      )
      ..rotateZ(-.19 * x + .035 * swing)
      ..rotateX(.12 * y)
      ..scaleByDouble(1 + .5 * squash, 1 - squash, 1 + .5 * squash, 1);
    joints['life.crown'] = Matrix4.identity()
      ..translateByDouble(0, .59, 0, 1)
      ..rotateZ(.33 * x + .074 * swing)
      ..rotateX(-.32 * y + .36 * spring)
      ..translateByDouble(0, -.59, 0, 1);
    _feet(joints, lift, -.39 * x, .28 * swing + .25 * spring);
  }

  void _feet(
    Map<String, Matrix4> joints,
    double lift,
    double roll,
    double swing,
  ) {
    for (final (side, sign) in [('L', 1.0), ('R', -1.0)]) {
      for (final planted in [false, true]) {
        final x = .135 * sign;
        final y = planted ? .16 : .02;
        final z = planted ? 0.0 : .03;
        joints['life.${planted ? 'planted' : 'foot'}.$side'] =
            Matrix4.identity()
              ..translateByDouble(x, y, z, 1)
              ..rotateZ(roll + sign * .18 * lift)
              ..rotateX(swing * sign - .16 * lift)
              ..translateByDouble(-x, -y, -z, 1);
      }
    }
  }
}

extension on Stopwatch {
  Duration elapsedTime() => elapsed;
}
