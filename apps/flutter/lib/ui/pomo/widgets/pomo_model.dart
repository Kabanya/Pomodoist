import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:pomodoist/domain/models/pomo/pomo_models.dart';
import 'package:pomodoist/ui/pomo/models/pomo_model_asset.dart';
import 'package:pomodoist/ui/pomo/models/pomo_motion.dart';
import 'package:pomodoist/ui/pomo/models/pomo_morph_clips.dart';
import 'package:pomodoist/ui/pomo/widgets/pomo_frame_scheduler_stub.dart'
    if (dart.library.ffi) 'package:pomodoist/ui/pomo/widgets/pomo_frame_scheduler_native.dart';
import 'package:pomodoist/ui/pomo/widgets/pomo_texture_surface.dart';
import 'package:thermion_flutter/thermion_flutter.dart' as t;
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

/// A persistent native 3D scene; changing size or emotion keeps its GPU resources.
class PomoModel extends StatefulWidget {
  const PomoModel({
    required this.emotion,
    required this.animated,
    required this.motion,
    required this.idle,
    super.key,
  });

  final PomoEmotion emotion;
  final bool animated;
  final PomoMotion motion;
  final bool idle;

  @override
  State<PomoModel> createState() => _PomoModelState();
}

class _PomoModelState extends State<PomoModel>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static Future<void> _previousRelease = Future<void>.value();
  final _swapChains = <t.SwapChain>[];
  late final AnimationController _variant = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: widget.emotion == PomoEmotion.focus ? 1 : 0,
  )..addListener(_schedule);
  late final Future<void> _initializing;
  Future<void>? _updating;
  Future<void>? _releasing;
  t.ThermionViewer? _viewer;
  t.ThermionAsset? _asset;
  late t.ThermionAsset _instance;
  final _bones = <String, (int, t.ThermionEntity)>{};
  final _controls = <String, t.ThermionEntity>{};
  Map<String, Matrix4> _appliedJoints = {};
  Map<String, Matrix4> _returnFrom = {};
  final _returnClock = Stopwatch();
  bool _wasDragging = false, _wasIdle = false;
  Timer? _cue;
  (PomoExpression, double)? _expression;
  bool? _thinkingVisible;
  late Map<String, dynamic> _clips;
  List<String> _names = [];
  late PomoMorphClips _morphs;
  final _meshEntities = <String, t.ThermionEntity>{};
  final _morphEntities = <t.ThermionEntity>{};
  final _clipClock = Stopwatch();
  Map<String, List<double>>? _morphFrom;
  double _transitionSeconds = 0;
  bool _transitionBlinks = false;
  PomoEmotion? _appliedEmotion;
  bool? _appliedAnimated;
  bool _dirty = false;
  bool _ready = false;
  bool _failed = false;
  bool _surfaceReady = false;
  VoidCallback? _notifyTexture;
  (int, int)? _viewport;

  @override
  void initState() {
    super.initState();
    widget.motion.onInput = _schedule;
    _initializing = _initialize();
  }

  Future<void> _initialize() async {
    await _previousRelease;
    try {
      final manifest =
          jsonDecode(
                await rootBundle.loadString('assets/pomo/model/manifest.json'),
              )
              as Map<String, dynamic>;
      _clips = manifest['clips'] as Map<String, dynamic>;
      final viewer = _viewer = await t.ThermionFlutterPlugin.createViewer();
      _swapChains.addAll(
        viewer.app.renderManager.getAttachedSwapChains(viewer.view),
      );
      if (!mounted) return;
      WidgetsBinding.instance.addObserver(this);
      viewer.app.setTargetFramerate(30);
      await viewer.setAntiAliasing(false, true, false);
      await viewer.setBackgroundColor(0, 0, 0, 0);
      final camera = await viewer.getActiveCamera();
      await camera.lookAt(Vector3(0, .2, 3.8), focus: Vector3(0, -.025, 0));
      await camera.setProjection(
        t.Projection.Orthographic,
        -.64,
        .64,
        -.64,
        .64,
        .1,
        20,
      );
      // Match the broad reflections in the Blender stills without a skybox.
      await viewer.loadIbl(
        'asset://assets/pomo/model/studio.ktx',
        intensity: 24000,
      );
      final packed = await rootBundle.load('assets/pomo/model/pomo.glb.gz');
      final bytes = await compute(
        decodePomoModel,
        packed.buffer.asUint8List(packed.offsetInBytes, packed.lengthInBytes),
      );
      if (!mounted) return;
      _morphs = PomoMorphClips(ByteData.sublistView(bytes));
      final asset = _asset = await viewer.loadGltfFromBuffer(bytes);
      _instance = asset.isInstance ? asset : await asset.getInstance(0);
      final bones = await _instance.getBones();
      final boneNames = await _instance.getBoneNames();
      for (var i = 0; i < bones.length; i++) {
        final name = boneNames[i];
        if (name.startsWith('life.')) {
          _controls[name] = bones[i];
        } else {
          _bones[name] = (i, bones[i]);
        }
      }
      _names = await asset.getGltfAnimationNames();
      if (!PomoEmotion.values.every(
        (emotion) =>
            _names.contains(emotion.name) && _clips.containsKey(emotion.name),
      )) {
        throw StateError('Pomo model is missing an emotion');
      }
      final materials = await asset.getMaterialInstancesAsMap();
      for (final entry in materials.entries) {
        final name = viewer.app.getNameForEntity(entry.key) ?? '';
        if (!name.startsWith('thinking-') && !name.startsWith('regular-')) {
          throw StateError('Unknown Pomo mesh: $name');
        }
        _meshEntities[name] = entry.key;
        await asset.setVisibilityLayer(
          entry.key,
          name.startsWith('thinking-')
              ? t.VisibilityLayers.LAYER_4
              : t.VisibilityLayers.LAYER_3,
        );
        for (final material in entry.value) {
          await material.setDepthWriteEnabled(true);
        }
      }
      await asset.releaseSourceData();
      if (!mounted) return;
      setState(() => _ready = true);
      _schedule();
    } catch (error, stack) {
      _report(error, stack);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_surfaceReady || !widget.animated || _failed) return;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
      case AppLifecycleState.paused:
        syncInactivePomoFrames(visible: false);
      case AppLifecycleState.inactive:
        syncInactivePomoFrames(visible: true);
      case AppLifecycleState.resumed:
        break;
    }
  }

  @override
  void didUpdateWidget(PomoModel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion) {
      oldWidget.motion.onInput = null;
      widget.motion.onInput = _schedule;
    }
    if (oldWidget.emotion != widget.emotion ||
        oldWidget.idle != widget.idle ||
        oldWidget.motion != widget.motion ||
        oldWidget.animated != widget.animated) {
      _schedule();
    }
  }

  void _schedule() {
    _dirty = true;
    if (!_ready || !_surfaceReady || !mounted || _failed || _updating != null) {
      return;
    }
    _updating = _sync().whenComplete(() {
      _updating = null;
      if (_dirty && mounted && !_failed) _schedule();
    });
  }

  Future<void> _prepareTransition(PomoEmotion emotion, bool animated) async {
    final manager = _viewer!.app.animationManager;
    final previous = _appliedEmotion;
    final seconds =
        emotion == PomoEmotion.focus ||
            previous == PomoEmotion.focus ||
            _variant.value > 0
        ? .7
        : .25;
    final blend = animated && _appliedAnimated == true && previous != null;
    final blink = (emotion == PomoEmotion.focus) != (_variant.value >= .5);
    final boneFrom = <String, Matrix4>{
      if (blend)
        for (final entry in _bones.entries)
          entry.key: _viewer!.app.transformManager
              .getLocalTransform(entry.value.$2)
              .clone(),
    };
    await manager.removeBoneAnimationComponent(_instance);
    for (final entity in _morphEntities) {
      manager.removeMorphAnimationComponent(entity);
    }
    _morphEntities.clear();
    Map<String, List<double>>? from;
    if (blend) {
      final elapsed = _clipClock.elapsedMicroseconds / 1000000;
      from = _morphs.sample(
        previous.name,
        elapsed,
        loop: _clips[previous.name]['loop'] as bool,
      );
      if (_morphFrom != null && elapsed < _transitionSeconds) {
        from = PomoMorphClips.blend(
          _morphFrom!,
          from,
          Curves.easeInOut.transform(elapsed / _transitionSeconds),
        );
        if (_transitionBlinks) {
          _morphs.applyBlink(
            from,
            PomoMorphClips.transitionBlink(elapsed / _transitionSeconds),
          );
        }
      }
      if (_expression case (final expression, final started)) {
        _morphs.applyExpression(from, expression, elapsed - started);
      }
      // Let the jump finish after the crossfade. Keep the blink and the
      // hand swap on the usual transition clock.
      final trackSeconds = emotion == PomoEmotion.surprised
          ? PomoMorphClips.tapIntroSeconds
          : seconds;
      final frameCount = (trackSeconds * 60).ceil() + 1;
      double progress(int i) => (i / (seconds * 60)).clamp(0.0, 1.0);
      final frames = [
        for (var i = 0; i < frameCount; i++)
          PomoMorphClips.blend(
            from,
            _morphs.sample(
              emotion.name,
              i / 60,
              loop: _clips[emotion.name]['loop'] as bool,
            ),
            Curves.easeInOut.transform(progress(i)),
          ),
      ];
      if (blink) {
        for (var i = 0; i < frameCount; i++) {
          _morphs.applyBlink(
            frames[i],
            PomoMorphClips.transitionBlink(progress(i)),
          );
        }
      }
      for (final name in from.keys) {
        final entity = _meshEntities[name]!;
        final count = from[name]!.length;
        if (!manager.setMorphAnimation(
          entity,
          [for (final frame in frames) ...frame[name]!],
          List.generate(count, (i) => i),
          count,
          frames.length,
          1000 / 60,
        )) {
          throw StateError('Cannot blend Pomo morphs: $name');
        }
        _morphEntities.add(entity);
      }
      if (!await manager.addBoneAnimationComponent(_instance)) {
        throw StateError('Cannot animate Pomo bones');
      }
      final poses = [
        for (var i = 0; i < frameCount; i++)
          _morphs.sampleBones(
            emotion.name,
            i / 60,
            loop: _clips[emotion.name]['loop'] as bool,
          ),
      ];
      // Snapshot the visible skeleton so an interrupted transition never restarts its old clip.
      for (final entry in _bones.entries) {
        if (!await manager.addBoneAnimation(
          _instance,
          0,
          entry.value.$1,
          [
            for (var i = 0; i < frameCount; i++)
              ...PomoMorphClips.blendBone(
                boneFrom[entry.key]!,
                poses[i][entry.key]!,
                Curves.easeInOut.transform(progress(i)),
              ).storage,
          ],
          frameCount,
          1000 / 60,
          maxDelta: 1,
        )) {
          throw StateError('Cannot blend Pomo bone: ${entry.key}');
        }
      }
    }
    _expression = null;
    _morphFrom = from;
    _transitionSeconds = blend ? seconds : 0;
    _transitionBlinks = blend && blink;
    if (!mounted) return;
    final target = emotion == PomoEmotion.focus ? 1.0 : 0.0;
    _variant.value = _variant.value >= .5 ? 1 : 0;
    if (blend) {
      unawaited(
        _variant.animateTo(
          target,
          duration: Duration(microseconds: (seconds * 1000000).round()),
          curve: Curves.easeInOut,
        ),
      );
    } else {
      _variant.value = target;
    }
    _clipClock
      ..reset()
      ..start();
  }

  // An event can interrupt a raised hand or a turn halfway through the
  // gesture. Ease the extra joints out alongside the native clip transition.
  Map<String, Matrix4> _pose(PomoMotionFrame frame, bool changing) {
    final dragging = widget.motion.dragging;
    final interrupted =
        changing || (dragging && !_wasDragging) || (_wasIdle && !widget.idle);
    _wasDragging = dragging;
    _wasIdle = widget.idle;
    if (interrupted) {
      _returnFrom = widget.animated ? _appliedJoints : const {};
      _returnClock
        ..stop()
        ..reset();
      if (_returnFrom.isNotEmpty) _returnClock.start();
    }
    if (_returnFrom.isEmpty) return frame.joints;
    final progress = _returnClock.elapsedMicroseconds / 220000;
    if (progress >= 1) {
      _returnFrom = const {};
      _returnClock.stop();
      return frame.joints;
    }
    final alpha = Curves.easeInOut.transform(progress);
    return {
      ...frame.joints,
      for (final joint in _returnFrom.entries)
        joint.key: PomoMorphClips.blendBone(
          joint.value,
          frame.joints[joint.key] ?? Matrix4.identity(),
          alpha,
        ),
    };
  }

  Future<void> _applyJoints(Map<String, Matrix4> pose) async {
    if (_appliedJoints.isEmpty && pose.isEmpty) return;
    final transforms = _viewer!.app.transformManager;
    // Only the extra, unkeyed controls change. Render-thread writes also
    // work with Linux's native frame loop, which bypasses Dart frame hooks.
    await Future.wait([
      for (final name in {..._appliedJoints.keys, ...pose.keys})
        if (pose[name] != _appliedJoints[name])
          transforms.setTransformAsync(
            _controls[name]!,
            pose[name] ?? Matrix4.identity(),
          ),
    ]);
    _appliedJoints = pose;
  }

  void _express(PomoEmotion emotion, PomoExpression expression) {
    final start = _clipClock.elapsedMicroseconds / 1e6;
    if (start < _transitionSeconds) return;
    final name = emotion == PomoEmotion.focus
        ? 'thinking-body'
        : 'regular-body';
    final entity = _meshEntities[name]!;
    final track = _morphs.expressionTrack(
      emotion.name,
      name,
      expression,
      start,
    );
    if (!_viewer!.app.animationManager.setMorphAnimation(
      entity,
      track.weights,
      track.indices,
      track.indices.length,
      track.weights.length ~/ track.indices.length,
      1000 / 60,
    )) {
      throw StateError('Cannot animate Pomo expression');
    }
    _morphEntities.add(entity);
    _expression = (expression, start);
  }

  Future<void> _sync() async {
    final viewer = _viewer!;
    final asset = _asset!;
    try {
      while (_dirty && mounted && !_failed) {
        _dirty = false;
        _cue?.cancel();
        final animated = widget.animated;
        widget.motion.configure(
          emotion: widget.emotion,
          animated: animated,
          idle: widget.idle,
        );
        final frame = widget.motion.sample();
        final emotion = frame.emotion;
        // Pomo owns this engine; Quiet must also stop texture notifications.
        if (!animated) t.ThermionFlutterPlugin.instance.pauseFrameScheduler();
        final changing =
            _appliedEmotion != emotion ||
            _appliedAnimated != animated ||
            (_expression?.$1 == PomoExpression.yawn && !widget.motion.yawning);
        final pose = _pose(frame, changing);
        final delay = _returnFrom.isEmpty
            ? frame.next
            : const Duration(milliseconds: 33);
        _cue = delay == null ? null : Timer(delay, _schedule);
        final needsRender =
            changing ||
            _viewport != null ||
            _thinkingVisible != (_variant.value >= .5);
        await _applyJoints(pose);
        if (!mounted) return;
        if (changing) {
          final index = _names.indexOf(emotion.name);
          final clip = _clips[emotion.name] as Map<String, dynamic>;
          _variant.stop();
          await viewer.setRendering(false);
          await _prepareTransition(emotion, animated);
          if (!mounted) return;
          if (animated) {
            if (_appliedAnimated != true) await asset.addAnimationComponent();
            await asset.playGltfAnimation(
              index,
              loop: clip['loop'] as bool,
              crossfade: _transitionSeconds,
            );
          } else {
            await viewer.setRendering(false);
            if (_appliedAnimated == true) {
              await asset.removeAnimationComponent();
            }
            await asset.setGltfAnimationTime(
              index,
              // The original surprise still catches both feet in midair.
              emotion == PomoEmotion.surprised
                  ? PomoMorphClips.tapStillSeconds
                  : (clip['stillSeconds'] as num).toDouble(),
            );
          }
          _appliedEmotion = emotion;
          _appliedAnimated = animated;
        }
        if (frame.expression case final expression?) {
          _express(emotion, expression);
        }
        if (!needsRender) continue;
        final thinking = _variant.value >= .5;
        if (_thinkingVisible != thinking) {
          await viewer.setRendering(false);
          await viewer.setLayerVisibility(
            t.VisibilityLayers.LAYER_3,
            !thinking,
          );
          await viewer.setLayerVisibility(t.VisibilityLayers.LAYER_4, thinking);
          _thinkingVisible = thinking;
        }
        if (!mounted) return;
        final viewport = _viewport;
        if (viewport != null) {
          _viewport = null;
          await viewer.view.setViewport(viewport.$1, viewport.$2);
        }
        if (_surfaceReady) {
          if (animated) {
            await viewer.setRendering(true);
            t.ThermionFlutterPlugin.instance.resumeFrameScheduler();
            if (mounted &&
                _surfaceReady &&
                WidgetsBinding.instance.lifecycleState ==
                    AppLifecycleState.inactive) {
              syncInactivePomoFrames(visible: true);
            }
          } else {
            await viewer.renderSingleFrame();
            if (mounted) _notifyTexture?.call();
          }
        }
      }
    } catch (error, stack) {
      _report(error, stack);
    }
  }

  void _report(Object error, StackTrace stack) {
    if (!mounted) return;
    _cue?.cancel();
    setState(() => _failed = true);
    _variant.stop();
    unawaited(_release());
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'Pomo 3D',
        context: ErrorDescription('while loading or updating the Pomo model'),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cue?.cancel();
    widget.motion.onInput = null;
    widget.motion.configure(
      emotion: widget.emotion,
      animated: false,
      idle: false,
    );
    _variant.dispose();
    unawaited(_release());
    super.dispose();
  }

  Future<void> _release() =>
      _releasing ??= _previousRelease = _disposeScene().catchError(
        (Object error, StackTrace stack) => FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'Pomo 3D cleanup',
          ),
        ),
      );

  Future<void> _disposeScene() async {
    Object? firstError;
    StackTrace? firstStack;
    Future<void> cleanup(Future<void> Function() action) async {
      try {
        await action();
      } catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
      }
    }

    await cleanup(() => _initializing);
    await cleanup(() async => await _updating);
    final viewer = _viewer;
    if (viewer != null) {
      await cleanup(() => viewer.setRendering(false));
      await cleanup(
        () =>
            t.ThermionFlutterPlugin.instance.destroyTextureForView(viewer.view),
      );
      await cleanup(() => viewer.dispose());
      for (final swapChain in _swapChains) {
        await cleanup(() async {
          if (viewer.app.renderManager.getAttachedViews(swapChain).isEmpty) {
            await viewer.app.destroySwapChain(swapChain);
          }
        });
      }
      await cleanup(
        () => t.ThermionFlutterPlugin.instance.onViewerDisposed(viewer.view),
      );
    }
    // Also release an engine left by a failed createViewer call.
    final app = viewer?.app ?? t.FilamentApp.instance;
    if (!kIsWeb && app != null) await cleanup(() => app.destroy());
    _viewer = null;
    _asset = null;
    _swapChains.clear();
    if (firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStack!);
    }
  }

  Widget _fallback() => Image.asset(
    'assets/pomo/${widget.emotion.name}-still.webp',
    fit: BoxFit.contain,
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: !_ready || _failed
        ? _fallback()
        : t.ThermionWidgetInternal(
            view: _viewer!.view,
            onTextureUpdated: (descriptor) {
              if (!mounted) return;
              _surfaceReady = descriptor != null;
              _notifyTexture = descriptor == null
                  ? null
                  : () {
                      if (!descriptor.destroyed) {
                        descriptor.markTextureFrameAvailable();
                      }
                    };
              if (descriptor == null) {
                _cue?.cancel();
                return;
              }
              _viewport = (descriptor.width, descriptor.height);
              _schedule();
            },
            surfaceWidgetBuilder: (descriptor, _) => descriptor == null
                ? _fallback()
                : PomoTextureSurface(
                    child: Texture(
                      textureId: descriptor.flutterTextureId,
                      filterQuality: FilterQuality.low,
                    ),
                  ),
          ),
  );
}
