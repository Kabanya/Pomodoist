import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';

/// Persisted device-local Android Focus selection.
///
/// [state] is the current snapshot. [update] persists the next snapshot and
/// throws when the local store rejects it.
abstract interface class AndroidProtectionRepository {
  AndroidProtectionSettings get state;

  Future<void> update({
    bool? appsEnabled,
    bool? sitesEnabled,
    Iterable<String>? packages,
    Iterable<String>? domains,
  });
}

/// Read-only hooks into the native accessibility service used by the Focus
/// controls. Kept separate from [AndroidProtectionRepository] so settings can
/// load without starting native protection work.
abstract interface class AndroidAccessibilityAccess {
  Future<bool> accessibilityEnabled();

  Future<bool> openSettings();

  Future<List<AndroidInstalledApp>> installedApps();
}
