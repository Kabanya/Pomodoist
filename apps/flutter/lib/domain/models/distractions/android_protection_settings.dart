import 'package:pomodoist/domain/models/distractions/distraction_defaults.dart';

/// Device-local Android protection selection.
///
/// Android has no browser bridge: the native accessibility service enforces
/// both application and website rules while Focus protects the current phase.
/// Keeping the selection on-device mirrors the desktop website switch and keeps
/// working without an account.
final class AndroidProtectionSettings {
  const AndroidProtectionSettings({
    this.appsEnabled = false,
    this.sitesEnabled = false,
    this.packages = const {},
    this.domains = defaultBlockedDomains,
  });

  final bool appsEnabled;
  final bool sitesEnabled;
  final Set<String> packages;
  final List<String> domains;

  AndroidProtectionSettings copyWith({
    bool? appsEnabled,
    bool? sitesEnabled,
    Set<String>? packages,
    List<String>? domains,
  }) => AndroidProtectionSettings(
    appsEnabled: appsEnabled ?? this.appsEnabled,
    sitesEnabled: sitesEnabled ?? this.sitesEnabled,
    packages: packages ?? this.packages,
    domains: domains ?? this.domains,
  );
}

/// A launchable Android application offered in the Focus app picker.
final class AndroidInstalledApp {
  const AndroidInstalledApp({required this.package, required this.label});

  final String package;
  final String label;
}
