import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/distraction_dependencies.dart';

final class FocusWebsiteState {
  const FocusWebsiteState({
    required this.enabled,
    required this.canTurnOff,
    required this.domains,
    required this.canConnect,
    required this.supportsSafariSetup,
    required this.browsers,
  });

  final bool enabled;
  final bool canTurnOff;
  final List<String> domains;
  final bool canConnect;
  final bool supportsSafariSetup;
  final List<({String name, bool applied})> browsers;
}

final focusWebsiteViewModelProvider =
    NotifierProvider.autoDispose<FocusWebsiteViewModel, FocusWebsiteState?>(
      FocusWebsiteViewModel.new,
    );

class FocusWebsiteViewModel extends Notifier<FocusWebsiteState?> {
  @override
  FocusWebsiteState? build() {
    if (!desktopDistractionsAvailable) return null;
    final service = ref.watch(protectionCoordinatorProvider).value;
    final settings = service?.focus.websiteSettings;
    if (service == null || settings == null) return null;
    final subscription = service.changes.listen((_) => ref.invalidateSelf());
    ref.onDispose(subscription.cancel);
    return FocusWebsiteState(
      enabled: settings.enabled,
      canTurnOff: service.focus.canTurnOffWebsiteProtection,
      domains: settings.domains,
      canConnect: service.browserAvailable,
      supportsSafariSetup: defaultTargetPlatform == TargetPlatform.macOS,
      browsers: service.connectedBrowsers,
    );
  }

  Future<void> setEnabled(bool enabled) async {
    final service = ref.read(protectionCoordinatorProvider).value;
    if (service == null) throw StateError('Website protection is unavailable.');
    await service.setWebsiteProtectionEnabled(enabled);
  }

  Future<void> setDomains(List<String> domains) async {
    final service = ref.read(protectionCoordinatorProvider).value;
    if (service == null) throw StateError('Website protection is unavailable.');
    await service.focus.configureWebsiteProtection(domains: domains);
  }

  Future<void> connectBrowser() async {
    final service = ref.read(protectionCoordinatorProvider).value;
    if (service == null) throw StateError('Website protection is unavailable.');
    await service.openBrowserSetup();
  }

  Future<void> openSafariSettings() async {
    final service = ref.read(protectionCoordinatorProvider).value;
    if (service == null) throw StateError('Website protection is unavailable.');
    await service.openSafariExtensionSettings();
  }
}
