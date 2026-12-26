import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/distraction_dependencies.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository_impl.dart';
import 'package:pomodoist/ui/focus/view_models/android_protection_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Access extends Fake implements AndroidAccessibilityAccess {
  bool enabled = false;
  int opened = 0;

  @override
  Future<bool> accessibilityEnabled() async => enabled;

  @override
  Future<bool> openSettings() async {
    opened++;
    return true;
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('no shield without an Android backend', () {
    final container = ProviderContainer(
      overrides: [androidProtectionAvailableProvider.overrideWithValue(false)],
    );
    addTearDown(container.dispose);
    expect(container.read(androidBlockingStatusProvider), isNull);
  });

  test(
    'the shield follows selection, access on resume and applied rules',
    () async {
      final platform = debugDefaultTargetPlatformOverride;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = platform);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = StoredAndroidProtectionRepository(
        preferences,
        flavor: 'test',
      );
      final access = _Access();
      var applied = false;
      final container = ProviderContainer(
        overrides: [
          androidProtectionRepositoryProvider.overrideWithValue(repository),
          androidAccessibilityAccessProvider.overrideWithValue(access),
          protectionCoordinatorProvider.overrideWith((ref) async => null),
          androidProtectionAppliedProvider.overrideWith((ref) => applied),
        ],
      );
      addTearDown(container.dispose);
      final status = container.listen(androidBlockingStatusProvider, (_, _) {});
      addTearDown(status.close);
      final model = container.read(androidProtectionViewModelProvider.notifier);
      expect(status.read(), AndroidBlockingStatus.off);

      await model.setPackages(['org.example.chat']);
      await model.setDomains([
        'example.org',
        'example.org',
        'news.example.org',
      ]);
      await model.setAppsEnabled(true);
      await container.read(accessibilityEnabledProvider.future);
      expect(status.read(), AndroidBlockingStatus.needsAccess);
      expect(access.opened, 0);
      await model.openAccessibilitySettings();
      expect(access.opened, 1);
      await container.read(accessibilityEnabledProvider.future);
      expect(status.read(), AndroidBlockingStatus.needsAccess);

      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      access.enabled = true;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await container.read(accessibilityEnabledProvider.future);
      expect(status.read(), AndroidBlockingStatus.configured);

      applied = true;
      container.invalidate(androidProtectionAppliedProvider);
      expect(status.read(), AndroidBlockingStatus.active);
      await model.setSitesEnabled(true);
      await model.setAppsEnabled(false);
      expect(status.read(), AndroidBlockingStatus.active);

      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      access.enabled = false;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await container.read(accessibilityEnabledProvider.future);
      expect(status.read(), AndroidBlockingStatus.needsAccess);
      await model.setSitesEnabled(false);
      expect(status.read(), AndroidBlockingStatus.off);
      final saved = StoredAndroidProtectionRepository(
        preferences,
        flavor: 'test',
      ).state;
      expect(saved.packages, {'org.example.chat'});
      expect(saved.domains, ['example.org', 'news.example.org']);
    },
  );
}
