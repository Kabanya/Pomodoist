// Run from the repository root with tool/macos/run-resource-profile.sh.
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multiview_desktop/multiview_desktop.dart';
import 'package:pomodoist/config/pomo_dependencies.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/domain/models/pomo/pomo_models.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/ui/core/widgets/pomodoist_app.dart';
import 'package:pomodoist/ui/pomo/view_models/pomo_controller.dart';
import 'package:pomodoist/ui/pomo/view_models/pomo_window_host.dart';
import 'package:pomodoist/ui/pomo/widgets/pomo_frame_scheduler_native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thermion_flutter/thermion_flutter.dart' as t;
// shortcut: uses Thermion 0.5.0 scheduler diagnostics; revisit on renderer upgrades.
// ignore: implementation_imports
import 'package:thermion_flutter/src/platform/src/frame_scheduler.dart';

final _frames = <FrameTiming>[];
final _errors = <String>[];
var _recording = false;
var _mode = 'hidden';

Future<void> main() async {
  if (!kProfileMode) {
    throw StateError('Use --profile for resource measurements');
  }
  WidgetsFlutterBinding.ensureInitialized();
  // The platform mock and temporary database keep measurements off user data.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({'onboarding.completed.v1': true});
  final directory = await Directory.systemTemp.createTemp('pomo-resource-');
  final database = AppDatabase(
    NativeDatabase(File('${directory.path}/app.db')),
  );
  final container = ProviderContainer(
    overrides: [
      ...pomoOverrides,
      appDatabaseProvider.overrideWithValue(database),
    ],
  );
  FlutterError.onError = (details) {
    _errors.add(details.exceptionAsString());
    FlutterError.presentError(details);
  };
  SchedulerBinding.instance.addTimingsCallback((frames) {
    if (_recording) _frames.addAll(frames);
  });
  registerExtension('ext.pomodoist.resourceProfile', (_, parameters) async {
    if (parameters['mode'] case final String mode) {
      if (!{'hidden', 'animated', 'static'}.contains(mode)) {
        throw ArgumentError.value(mode, 'mode');
      }
      _mode = mode;
      await container
          .read(pomoPreferencesProvider)
          .update(
            (p) => p.copyWith(
              enabled: mode != 'hidden',
              dismissed: false,
              focusOnly: false,
              quiet: mode == 'static',
              reduceMotion: parameters['reduceMotion'] == 'true',
              scale: double.tryParse(parameters['scale'] ?? '') ?? 1,
            ),
          );
      if (double.tryParse(parameters['scale'] ?? '') case final double scale) {
        await container.read(pomoControllerProvider).changeScale(scale);
      }
      await Future<void>.delayed(
        Duration(
          milliseconds: int.tryParse(parameters['settleMs'] ?? '') ?? 1000,
        ),
      );
    }
    bool? lifecycleStopped;
    if (parameters['testLifecycle'] case final String state) {
      WidgetsBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.values.byName(state),
      );
      lifecycleStopped =
          !FrameScheduler.instance.isActive || FrameScheduler.instance.isPaused;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    final controller = container.read(pomoControllerProvider);
    if (parameters['pose'] case final String pose) {
      controller.reactions.clear();
      controller.reactions.emotion = PomoEmotion.values.byName(pose);
      // The fixture pins a pose without an expiring decorative reaction.
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      controller.notifyListeners();
      await Future<void>.delayed(
        Duration(
          milliseconds: int.tryParse(parameters['poseDelayMs'] ?? '') ?? 1000,
        ),
      );
    }
    if (parameters['holdTeardownMs'] case final String milliseconds) {
      t.FilamentApp.instance!.onBeforeDestroy(
        () => Future<void>.delayed(
          Duration(milliseconds: int.parse(milliseconds)),
        ),
      );
    }
    Map<String, Object>? capture;
    if (parameters['capture'] == 'true') {
      t.ThermionWidgetInternal? surface;
      void findSurface(Element element) {
        if (element.widget is t.ThermionWidgetInternal) {
          surface = element.widget as t.ThermionWidgetInternal;
        }
        element.visitChildren(findSurface);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(findSurface);
      final view = surface!.view;
      final app = t.FilamentApp.instance!;
      final chain = app.renderManager.getAttachedSwapChains(view).first;
      final viewport = await view.getViewport();
      final pause = !FrameScheduler.instance.isPaused;
      if (pause) t.ThermionFlutterPlugin.instance.pauseFrameScheduler();
      try {
        final deadline = DateTime.now().add(const Duration(seconds: 10));
        while (FrameScheduler.instance.isRendering) {
          if (DateTime.now().isAfter(deadline)) {
            throw StateError('Native frame did not drain before capture');
          }
          await Future<void>.delayed(const Duration(milliseconds: 1));
        }
        final pixels = await app.capture(
          chain,
          view: view,
          render: parameters['renderCapture'] != 'false',
          captureRenderTarget: true,
          pixelDataType: t.PixelDataType.UBYTE,
        );
        capture = {
          'width': viewport.width,
          'height': viewport.height,
          'rgba': base64Encode(pixels.single.$2),
        };
      } finally {
        if (pause) {
          t.ThermionFlutterPlugin.instance.resumeFrameScheduler();
          if (controller.animated &&
              WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.inactive) {
            syncInactivePomoFrames(visible: true);
          }
        }
      }
    }
    if (parameters['record'] == 'true') {
      _frames.clear();
      _recording = true;
    } else if (parameters['record'] == 'false') {
      _recording = false;
    }
    final widgets = <String, int>{};
    void visit(Element element) {
      final name = element.widget.runtimeType.toString();
      widgets[name] = (widgets[name] ?? 0) + 1;
      element.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    final motion = (controller.host as PomoWindowHost).motion;
    return ServiceExtensionResponse.result(
      jsonEncode({
        'mode': _mode,
        'engineAlive': t.FilamentApp.instance != null,
        'lifecycleStopped': ?lifecycleStopped,
        'capture': ?capture,
        'pid': pid,
        'visible': controller.visible,
        'animated': controller.animated,
        'emotion': controller.emotion.name,
        'motion': {
          'gesture': motion.gesture?.name,
          'asleep': motion.asleep,
          'lookingAtPointer': motion.lookingAtPointer,
          'dragging': motion.dragging,
        },
        'error': controller.error?.toString(),
        'flutterErrors': _errors,
        'nativeScheduler': {
          'active': FrameScheduler.instance.isActive,
          'paused': FrameScheduler.instance.isPaused,
          'scheduledFrames': FrameScheduler.instance.scheduledFrameCount,
        },
        'lifecycle': WidgetsBinding.instance.lifecycleState?.name,
        'widgets': {
          for (final name in [
            'TodayScreen',
            'OnboardingScreen',
            '_StartupLoading',
            '_StartupError',
            'PomoModel',
            'Texture',
          ])
            name: widgets[name] ?? 0,
        },
        'views': [
          for (final view in PlatformDispatcher.instance.views)
            {
              'id': view.viewId,
              'width': view.physicalSize.width,
              'height': view.physicalSize.height,
              'dpr': view.devicePixelRatio,
            },
        ],
        'frames': [
          for (final frame in _frames)
            {
              'buildUs': frame.buildDuration.inMicroseconds,
              'rasterUs': frame.rasterDuration.inMicroseconds,
              'totalUs': frame.totalSpan.inMicroseconds,
            },
        ],
      }),
    );
  });
  runMultiApp(
    home: (_, _) => const PomodoistApp(),
    globalScope: (child) => UncontrolledProviderScope(
      container: container,
      child: PomoRuntime(child: child),
    ),
    config: MultiAppConfig(
      globalWindowOptions: const WindowOptions(
        titleBarStyle: TitleBarStyle.normal,
        windowButtonVisibility: true,
      ),
      macosParams: const MacosPlatformParams(
        closeAppAfterLastWindowClosed: false,
      ),
    ),
  );
}
