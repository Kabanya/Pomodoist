import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:pomodoist/data/repositories/distractions/android_protection_repository.dart';
import 'package:pomodoist/data/services/platform/distraction_native_gateway.dart';
import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';
import 'package:pomodoist/domain/models/distractions/distraction_defaults.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';

final class StoredAndroidProtectionRepository
    implements AndroidProtectionRepository {
  StoredAndroidProtectionRepository(this._preferences, {required String flavor})
    : _key = 'focus.android.v1.$flavor',
      _state = _read(_preferences, 'focus.android.v1.$flavor');

  final SharedPreferences _preferences;
  final String _key;
  AndroidProtectionSettings _state;

  @override
  AndroidProtectionSettings get state => _state;

  @override
  Future<void> update({
    bool? appsEnabled,
    bool? sitesEnabled,
    Iterable<String>? packages,
    Iterable<String>? domains,
  }) async {
    final nextPackages = packages == null
        ? _state.packages
        : {
            for (final value in packages)
              if (_isPackageId(value.trim())) value.trim(),
          };
    final nextDomains = domains == null
        ? _state.domains
        : _normalizeDomains(domains);
    final next = AndroidProtectionSettings(
      appsEnabled: appsEnabled ?? _state.appsEnabled,
      sitesEnabled: sitesEnabled ?? _state.sitesEnabled,
      packages: nextPackages,
      domains: nextDomains,
    );
    final saved = await _preferences.setString(
      _key,
      jsonEncode({
        'appsEnabled': next.appsEnabled,
        'sitesEnabled': next.sitesEnabled,
        'packages': next.packages.toList()..sort(),
        'domains': next.domains,
      }),
    );
    if (!saved) {
      throw StateError('Android blocking settings could not be saved.');
    }
    _state = next;
  }

  static AndroidProtectionSettings _read(
    SharedPreferences preferences,
    String key,
  ) {
    final raw = preferences.getString(key);
    if (raw == null) return const AndroidProtectionSettings();
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      final packages = saved['packages'];
      final domains = saved['domains'];
      return AndroidProtectionSettings(
        appsEnabled: saved['appsEnabled'] == true,
        sitesEnabled: saved['sitesEnabled'] == true,
        packages: packages is List
            ? {
                for (final value in packages)
                  if (value is String && _isPackageId(value)) value,
              }
            : const {},
        domains: domains is List
            ? _normalizeDomains(domains.whereType<String>())
            : defaultBlockedDomains,
      );
    } on FormatException {
      // A malformed list falls back to the defaults.
    } on TypeError {
      // Older or invalid field types are ignored.
    }
    return const AndroidProtectionSettings();
  }

  static bool _isPackageId(String value) =>
      value.length <= 255 &&
      RegExp(r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$').hasMatch(value);

  static List<String> _normalizeDomains(Iterable<String> domains) {
    final normalized = <String>{};
    for (final entry in domains) {
      final host = normalizeDomain(entry.trim());
      if (host == null) throw const FormatException('Invalid website domain.');
      normalized.add(host);
    }
    return List.unmodifiable(normalized);
  }
}

/// Native accessibility service access for the Android Focus controls.
final class GatewayAndroidAccessibility implements AndroidAccessibilityAccess {
  GatewayAndroidAccessibility(this._gateway);

  final DistractionNativeGateway _gateway;

  @override
  Future<bool> accessibilityEnabled() => _gateway.accessibilityEnabled();

  @override
  Future<bool> openSettings() => _gateway.openAccessibilitySettings();

  @override
  Future<List<AndroidInstalledApp>> installedApps() async => [
    for (final app in await _gateway.installedApps())
      AndroidInstalledApp(
        package: app.id.substring(app.id.indexOf(':') + 1),
        label: app.name,
      ),
  ];
}
