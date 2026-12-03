import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pomodoist/config/distraction_dependencies.dart';
import 'package:pomodoist/config/focus_dependencies.dart';
import 'package:pomodoist/domain/models/app_flavor.dart';
import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';

/// Device-local Android app/site selection shown on the Focus screen.
final androidProtectionViewModelProvider =
    NotifierProvider<AndroidProtectionViewModel, AndroidProtectionSettings?>(
      AndroidProtectionViewModel.new,
    );

class AndroidProtectionViewModel extends Notifier<AndroidProtectionSettings?> {
  @override
  AndroidProtectionSettings? build() {
    if (!androidDistractionsAvailable) return null;
    final preferences = ref.watch(sharedPreferencesProvider).value;
    if (preferences == null) return null;
    return AndroidProtectionSettings.read(preferences, flavor: appFlavor.name);
  }

  Future<void> _update({
    bool? appsEnabled,
    bool? sitesEnabled,
    Iterable<String>? packages,
    Iterable<String>? domains,
  }) async {
    final settings = state;
    if (settings == null) return;
    await settings.update(
      appsEnabled: appsEnabled,
      sitesEnabled: sitesEnabled,
      packages: packages,
      domains: domains,
    );
    state = settings.copy();
    final coordinator = await ref.read(protectionCoordinatorProvider.future);
    await coordinator?.apply();
  }

  Future<void> setAppsEnabled(bool enabled) => _update(appsEnabled: enabled);

  Future<void> setSitesEnabled(bool enabled) => _update(sitesEnabled: enabled);

  Future<void> setPackages(Iterable<String> packages) =>
      _update(packages: packages);

  Future<void> setDomains(Iterable<String> domains) =>
      _update(domains: domains);
}

/// Accessibility service state is only read on Android; other platforms
/// report it as unavailable.
final accessibilityEnabledProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  if (!androidDistractionsAvailable) return false;
  final coordinator = await ref.watch(protectionCoordinatorProvider.future);
  return await coordinator?.native.accessibilityEnabled() ?? false;
});

@visibleForTesting
bool androidProtectionUsesNativeBackend(TargetPlatform platform) =>
    platform == TargetPlatform.android;
