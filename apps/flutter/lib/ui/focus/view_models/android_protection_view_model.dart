import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pomodoist/config/distraction_dependencies.dart';
import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';

/// Whether this build has an Android accessibility backend.
final androidProtectionAvailableProvider = Provider<bool>(
  (ref) => androidDistractionsAvailable,
);

/// Device-local Android app/site selection shown on the Focus screen.
final androidProtectionViewModelProvider =
    NotifierProvider<AndroidProtectionViewModel, AndroidProtectionSettings?>(
      AndroidProtectionViewModel.new,
    );

class AndroidProtectionViewModel extends Notifier<AndroidProtectionSettings?> {
  @override
  AndroidProtectionSettings? build() {
    if (!androidDistractionsAvailable) return null;
    return ref.watch(androidProtectionRepositoryProvider)?.state;
  }

  Future<void> _update({
    bool? appsEnabled,
    bool? sitesEnabled,
    Iterable<String>? packages,
    Iterable<String>? domains,
  }) async {
    final repository = ref.read(androidProtectionRepositoryProvider);
    if (repository == null) return;
    await repository.update(
      appsEnabled: appsEnabled,
      sitesEnabled: sitesEnabled,
      packages: packages,
      domains: domains,
    );
    state = repository.state;
    final coordinator = await ref.read(protectionCoordinatorProvider.future);
    await coordinator?.apply();
  }

  Future<void> setAppsEnabled(bool enabled) => _update(appsEnabled: enabled);

  Future<void> setSitesEnabled(bool enabled) => _update(sitesEnabled: enabled);

  Future<void> setPackages(Iterable<String> packages) =>
      _update(packages: packages);

  Future<void> setDomains(Iterable<String> domains) =>
      _update(domains: domains);

  /// Opens the system accessibility page and re-reads the service state.
  Future<void> openAccessibilitySettings() async {
    final opened = await ref
        .read(androidAccessibilityAccessProvider)
        .openSettings();
    if (!opened) throw StateError('Accessibility settings unavailable.');
    ref.invalidate(accessibilityEnabledProvider);
  }

  /// Launchable applications, sorted by label by the native backend.
  Future<List<AndroidInstalledApp>> installedApps() =>
      ref.read(androidAccessibilityAccessProvider).installedApps();
}

/// Accessibility service state is only read on Android; other platforms
/// report it as unavailable.
final accessibilityEnabledProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  if (!androidDistractionsAvailable) return false;
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  return ref.read(androidAccessibilityAccessProvider).accessibilityEnabled();
});

final androidProtectionAppliedProvider = Provider.autoDispose<bool>((ref) {
  final coordinator = ref.watch(protectionCoordinatorProvider).value;
  if (coordinator == null) return false;
  final subscription = coordinator.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(subscription.cancel);
  return coordinator.nativeApplied;
});

enum AndroidBlockingStatus { off, configured, needsAccess, active }

/// A saved switch is a preference. Only the native service can confirm a block.
final androidBlockingStatusProvider =
    Provider.autoDispose<AndroidBlockingStatus?>((ref) {
      if (!ref.watch(androidProtectionAvailableProvider)) return null;
      final settings = ref.watch(androidProtectionViewModelProvider);
      if (settings == null) return null;
      if (!settings.appsEnabled && !settings.sitesEnabled) {
        return AndroidBlockingStatus.off;
      }
      final access = ref.watch(accessibilityEnabledProvider);
      if (access.isLoading) return AndroidBlockingStatus.configured;
      if (access.value != true) return AndroidBlockingStatus.needsAccess;
      return ref.watch(androidProtectionAppliedProvider)
          ? AndroidBlockingStatus.active
          : AndroidBlockingStatus.configured;
    });
