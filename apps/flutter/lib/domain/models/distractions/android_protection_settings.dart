import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/data/repositories/distractions/focus_website_settings.dart';

/// Device-local Android protection settings.
///
/// Android has no browser bridge: the native accessibility service enforces
/// both application and website rules while Focus protects the current phase.
/// Keeping the selection on-device mirrors the desktop website switch and keeps
/// working without an account.
final class AndroidProtectionSettings {
  AndroidProtectionSettings._(this._preferences, {required String flavor})
    : _flavor = flavor,
      _key = 'focus.android.v1.$flavor';

  factory AndroidProtectionSettings.read(
    SharedPreferences preferences, {
    required String flavor,
  }) {
    final settings = AndroidProtectionSettings._(preferences, flavor: flavor);
    final raw = preferences.getString(settings._key);
    if (raw == null) return settings;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      settings._appsEnabled = saved['appsEnabled'] == true;
      settings._sitesEnabled = saved['sitesEnabled'] == true;
      final packages = saved['packages'];
      if (packages is List) {
        settings._packages = {
          for (final value in packages)
            if (value is String && _isPackageId(value)) value,
        };
      }
      final domains = saved['domains'];
      if (domains is List) {
        settings._domains = _normalizeDomains(domains.whereType<String>());
      }
    } on FormatException {
      // A malformed list falls back to the defaults.
    } on TypeError {
      // Older or invalid field types are ignored.
    }
    return settings;
  }

  final SharedPreferences _preferences;
  final String _flavor;
  final String _key;
  bool _appsEnabled = false;
  bool _sitesEnabled = false;
  Set<String> _packages = {};
  List<String> _domains = FocusWebsiteSettings.starterDomains;

  bool get appsEnabled => _appsEnabled;
  bool get sitesEnabled => _sitesEnabled;
  Set<String> get packages => _packages;
  List<String> get domains => _domains;

  AndroidProtectionSettings copy() {
    final settings = AndroidProtectionSettings._(_preferences, flavor: _flavor);
    settings
      .._appsEnabled = _appsEnabled
      .._sitesEnabled = _sitesEnabled
      .._packages = _packages
      .._domains = _domains;
    return settings;
  }

  Future<void> update({
    bool? appsEnabled,
    bool? sitesEnabled,
    Iterable<String>? packages,
    Iterable<String>? domains,
  }) async {
    final nextApps = appsEnabled ?? _appsEnabled;
    final nextSites = sitesEnabled ?? _sitesEnabled;
    final nextPackages = packages == null
        ? _packages
        : {
            for (final value in packages)
              if (_isPackageId(value.trim())) value.trim(),
          };
    final nextDomains = domains == null ? _domains : _normalizeDomains(domains);
    final saved = await _preferences.setString(
      _key,
      jsonEncode({
        'appsEnabled': nextApps,
        'sitesEnabled': nextSites,
        'packages': nextPackages.toList()..sort(),
        'domains': nextDomains,
      }),
    );
    if (!saved) {
      throw StateError('Android blocking settings could not be saved.');
    }
    _appsEnabled = nextApps;
    _sitesEnabled = nextSites;
    _packages = nextPackages;
    _domains = nextDomains;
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
