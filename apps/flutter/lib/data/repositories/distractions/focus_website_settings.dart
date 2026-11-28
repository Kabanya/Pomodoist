import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';

/// Device-only settings shared across local and signed-in Focus.
final class FocusWebsiteSettings {
  FocusWebsiteSettings(this._preferences, {required String flavor})
    : _key = 'focus.websites.v1.$flavor' {
    final raw = _preferences.getString(_key);
    if (raw == null) return;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      _enabled = saved['enabled'] == true;
      _hasEnabled = saved['hasEnabled'] == true || _enabled;
      final domains = saved['domains'];
      if (domains is List) {
        _domains = _normalizeDomains(domains.cast<String>());
      }
    } on FormatException {
      // An invalid list falls back to the starter domains.
    } on TypeError {
      // Older or invalid field types are ignored.
    }
  }

  static const starterDomains = [
    'youtube.com',
    'youtu.be',
    'tiktok.com',
    'instagram.com',
    'x.com',
    'twitter.com',
  ];

  final SharedPreferences _preferences;
  final String _key;
  Future<void> _tail = Future.value();
  bool _enabled = false;
  bool _hasEnabled = false;
  List<String> _domains = starterDomains;

  bool get enabled => _enabled;
  List<String> get domains => _domains;

  /// Returns whether this is the first time the toggle was enabled.
  Future<bool> update({
    bool? enabled,
    Iterable<String>? domains,
    required bool Function() canDisable,
  }) async {
    final updating = _tail.then((_) async {
      if (enabled == false && !canDisable()) {
        throw StateError('Finish strict Focus before switching off blocking.');
      }
      final nextEnabled = enabled ?? _enabled;
      final nextDomains = domains == null
          ? _domains
          : _normalizeDomains(domains);
      final firstEnable = nextEnabled && !_hasEnabled;
      final nextHasEnabled = _hasEnabled || nextEnabled;
      final saved = await _preferences.setString(
        _key,
        jsonEncode({
          'enabled': nextEnabled,
          'hasEnabled': nextHasEnabled,
          'domains': nextDomains,
        }),
      );
      if (!saved) throw StateError('Website settings could not be saved.');
      _enabled = nextEnabled;
      _hasEnabled = nextHasEnabled;
      _domains = nextDomains;
      return firstEnable;
    });
    _tail = updating.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return updating;
  }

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
