import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/repositories/distractions/focus_website_settings.dart';
import 'package:pomodoist/data/repositories/distractions/live_focus_repository.dart';
import 'package:pomodoist/data/services/distractions/focus_wire.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../testing/fakes/fake_focus_repository.dart';
import '../../../../testing/models/focus_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences preferences;
  late FocusWebsiteSettings settings;
  late FakeFocusRepository local;
  late LiveFocusRepository repository;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    settings = FocusWebsiteSettings(preferences, flavor: 'development');
    local = FakeFocusRepository()..presets = [focusPresetPomodoro()];
    now = focusFixtureNow;
    repository = LiveFocusRepository(
      local: local,
      remote: null,
      owner: 'local',
      deviceId: 'desktop',
      preferences: preferences,
      websiteSettings: settings,
      clock: () => now,
    );
    addTearDown(repository.dispose);
  });

  test('normalizes domains and remembers a deliberate empty list', () async {
    expect(settings.enabled, isFalse);
    expect(
      settings.domains,
      containsAll([
        'youtube.com',
        'youtu.be',
        'tiktok.com',
        'instagram.com',
        'x.com',
        'twitter.com',
      ]),
    );
    await repository.configureWebsiteProtection(
      domains: [' HTTPS://Example.com/optional-path ', 'example.com'],
    );
    expect(settings.domains, ['example.com']);
    await expectLater(
      repository.configureWebsiteProtection(domains: ['invalid']),
      throwsFormatException,
    );
    expect(settings.domains, ['example.com']);
    await repository.configureWebsiteProtection(domains: []);
    expect(
      FocusWebsiteSettings(preferences, flavor: 'development').domains,
      isEmpty,
    );
  });

  test(
    'first-enable signal survives turning the switch off and reopening',
    () async {
      expect(
        await repository.configureWebsiteProtection(enabled: true),
        isTrue,
      );
      expect(
        await repository.configureWebsiteProtection(enabled: false),
        isFalse,
      );
      final restored = FocusWebsiteSettings(preferences, flavor: 'development');
      expect(restored.enabled, isFalse);
      expect(
        await restored.update(enabled: true, canDisable: () => true),
        isFalse,
      );
      expect(restored.enabled, isTrue);
    },
  );

  test(
    'signed-out work uses the local list through pause and releases on detach',
    () async {
      local.activeRun = buildFocusRun(
        taskId: 'private-task',
        note: 'private-note',
      );
      local.activeInterval = buildFocusInterval(
        taskId: 'private-task',
        status: 'paused',
        pausedAt: now,
      );
      await repository.start();
      expect(repository.localMode, isTrue);
      expect(repository.browserProtection, isNull);

      await repository.configureWebsiteProtection(enabled: true);
      final browser = repository.browserProtection!;
      expect(browser['status'], 'paused');
      expect(browser['phase'], 'work');
      expect(_rules(browser).keys, containsAll(['youtu.be', 'twitter.com']));
      final payload = jsonEncode(browser);
      expect(payload, isNot(contains('private-task')));
      expect(payload, isNot(contains('private-note')));
      expect(browser, isNot(contains('owner')));

      await repository.configureWebsiteProtection(domains: []);
      expect(repository.browserProtection, isNull);
      await repository.configureWebsiteProtection(domains: ['example.com']);
      expect(repository.browserProtection, isNotNull);
      repository.detached = true;
      expect(repository.browserProtection, isNull);
    },
  );

  test(
    'quick blocking releases on ready, short-break, long-break, and expired states',
    () async {
      await repository.configureWebsiteProtection(enabled: true);
      repository.session = _session();
      expect(repository.browserProtection, isNotNull);
      for (final (phase, status) in [
        ('work', 'ready'),
        ('shortBreak', 'running'),
        ('shortBreak', 'paused'),
        ('longBreak', 'running'),
      ]) {
        repository.session = _session(phase: phase, status: status);
        expect(repository.browserProtection, isNull, reason: '$phase/$status');
      }
      repository.session = _session();
      now = now.add(const Duration(minutes: 5));
      expect(repository.browserProtection, isNull);
    },
  );

  test(
    'profile rules preserve explicit allows and omit private application rules',
    () async {
      repository.session = _session(profileId: 'work');
      repository.profiles = [
        _profile(
          overrides: [
            {
              'kind': 'domain',
              'id': 'education.youtube.com',
              'action': 'allow',
            },
            {
              'kind': 'app',
              'id': 'linux:private-application',
              'action': 'block',
            },
          ],
        ),
      ];
      repository.assignments = [
        _assignment('news.youtube.com', 'unclassified'),
        _assignment('example.com', 'video'),
      ];
      expect(repository.protection, isNotNull);
      expect(repository.browserProtection, isNull);

      await repository.configureWebsiteProtection(enabled: true);
      final browser = repository.browserProtection!;
      final rules = _rules(browser);
      final profile = DistractionProfile.fromJson(
        browser['profile'] as Map<String, dynamic>,
      );
      expect(
        profile.blocks('domain', 'youtube.com', rules['youtube.com']!),
        isTrue,
      );
      expect(
        profile.blocks('domain', 'news.youtube.com', rules['youtube.com']!),
        isTrue,
      );
      expect(
        profile.blocks(
          'domain',
          'education.youtube.com',
          rules['youtube.com']!,
        ),
        isFalse,
      );
      expect(
        profile.blocks('domain', 'example.com', rules['example.com']!),
        isTrue,
      );
      expect(rules, isNot(contains('news.youtube.com')));
      expect(jsonEncode(browser), isNot(contains('private-application')));

      await repository.configureWebsiteProtection(enabled: false);
      expect(repository.browserProtection, isNull);
      expect(repository.protection, isNotNull);
    },
  );

  test(
    'pause preferences and strict exit are respected by the standalone switch',
    () async {
      await repository.configureWebsiteProtection(enabled: true);
      repository.profiles = [
        _profile(blockOnPause: false, blockOnShortBreak: true),
      ];
      repository.session = _session(phase: 'shortBreak', profileId: 'work');
      repository.assignments = [_assignment('example.com', 'video')];
      expect(_rules(repository.browserProtection!), {'example.com': 'video'});

      repository.session = _session(status: 'paused', profileId: 'work');
      expect(repository.browserProtection, isNull);

      repository.session = _session(
        status: 'paused',
        profileId: 'work',
        strict: true,
      );
      expect(repository.browserProtection, isNotNull);
      await expectLater(
        repository.configureWebsiteProtection(enabled: false),
        throwsStateError,
      );
      expect(settings.enabled, isTrue);
      await repository.configureWebsiteProtection(domains: ['example.net']);
      expect(
        _rules(repository.browserProtection!).keys,
        contains('example.net'),
      );
      repository.session = null;
      await repository.configureWebsiteProtection(enabled: false);
      expect(settings.enabled, isFalse);
    },
  );
}

Map<String, String> _rules(Map<String, dynamic> snapshot) => {
  for (final assignment in snapshot['assignments'] as List)
    assignment['id'] as String: assignment['category'] as String,
};

Map<String, dynamic> _session({
  String phase = 'work',
  String status = 'running',
  bool strict = false,
  String? profileId,
}) => {
  'id': 'run-1',
  'revision': 2,
  'profileId': profileId,
  'preset': {'strictMode': strict},
  'protectionExpiresAt': focusFixtureNow
      .add(const Duration(minutes: 5))
      .toIso8601String(),
  'run': runWire(buildFocusRun()),
  'interval': intervalWire(
    buildFocusInterval(
      type: phase,
      status: status,
      pausedAt: status == 'paused' ? focusFixtureNow : null,
    ),
  ),
};

DistractionProfile _profile({
  List<Map<String, String>> overrides = const [],
  bool blockOnPause = true,
  bool blockOnShortBreak = false,
}) => DistractionProfile.fromJson({
  'id': 'work',
  'name': 'Work',
  'blockedCategories': ['video'],
  'blockOnPause': blockOnPause,
  'blockOnShortBreak': blockOnShortBreak,
  'overrides': overrides,
});

ResourceAssignment _assignment(String domain, String category) =>
    ResourceAssignment.fromJson({
      'id': domain,
      'kind': 'domain',
      'category': category,
      'source': 'manual',
    });
