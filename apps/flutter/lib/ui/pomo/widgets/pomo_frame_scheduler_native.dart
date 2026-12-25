import 'dart:async';
import 'dart:io';

// Thermion 0.5.0 has no public way to resume after hidden → inactive.
// ignore: implementation_imports
import 'package:thermion_flutter/src/platform/src/frame_scheduler.dart';

/// Only Pomo owns the renderer. Keep the existing frame callback and avoid
/// changing app-wide focus just because the utility window is still visible.
void syncInactivePomoFrames({required bool visible}) {
  final scheduler = FrameScheduler.instance;
  if (!visible) {
    scheduler.pause();
    return;
  }
  // Linux keeps its Flutter-synced callback registered while hidden. The
  // other desktop embedders stop theirs and need to register it again.
  if (!scheduler.isActive && (Platform.isMacOS || Platform.isWindows)) {
    unawaited(scheduler.start());
  }
  if (scheduler.isPaused) scheduler.resume();
}
