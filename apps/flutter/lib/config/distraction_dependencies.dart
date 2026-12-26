import 'package:pomodoist/domain/models/tasks/task_blocking.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:pomodoist/config/task_blocking_dependencies.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:app_account/app_account.dart' show AccountAppId;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' hide appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/config/ai_quota_dependencies.dart';
import 'package:pomodoist/config/focus_dependencies.dart';
import 'package:pomodoist/config/shared_focus_effects.dart';
import 'package:pomodoist/data/services/local/focus_adoption_service.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository_impl.dart';
import 'package:pomodoist/data/repositories/distractions/live_focus_repository.dart';
import 'package:pomodoist/data/repositories/distractions/focus_website_settings.dart';
import 'package:pomodoist/data/repositories/distractions/distraction_repository.dart';
import 'package:pomodoist/config/distraction_repository.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/config/distraction_protection_coordinator.dart';
import 'package:pomodoist/data/services/platform/distraction_native_gateway.dart';
import 'package:pomodoist/domain/models/app_flavor.dart';

bool get desktopDistractionsAvailable =>
    !kIsWeb &&
    [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ].contains(defaultTargetPlatform);

/// Platforms with a native Focus protection backend.
bool get nativeDistractionsAvailable =>
    desktopDistractionsAvailable ||
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

bool get androidDistractionsAvailable =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Native bridge shared by the protection coordinator and lightweight state
/// reads, so reading accessibility state does not start protection work.
final distractionNativeGatewayProvider = Provider<DistractionNativeGateway>(
  (ref) => DistractionNativeGateway(),
);

bool get mobileBlockingProfiles =>
    androidDistractionsAvailable ||
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

final _focusWebsiteSettingsProvider = Provider<FocusWebsiteSettings?>((ref) {
  if (!desktopDistractionsAvailable) return null;
  final preferences = ref.watch(sharedPreferencesProvider).value;
  return preferences == null
      ? null
      : FocusWebsiteSettings(preferences, flavor: appFlavor.name);
});

/// Device-local Android app and site selection. `null` until preferences or
/// the Android native backend is available.
final androidProtectionRepositoryProvider =
    Provider<AndroidProtectionRepository?>((ref) {
      if (!androidDistractionsAvailable) return null;
      final preferences = ref.watch(sharedPreferencesProvider).value;
      return preferences == null
          ? null
          : StoredAndroidProtectionRepository(
              preferences,
              flavor: appFlavor.name,
            );
    });

/// Read-only native accessibility access used by the Focus controls.
final androidAccessibilityAccessProvider = Provider<AndroidAccessibilityAccess>(
  (ref) =>
      GatewayAndroidAccessibility(ref.watch(distractionNativeGatewayProvider)),
);

final liveFocusRepositoryProvider = Provider<LiveFocusRepository>((ref) {
  ref.watch(
    accountAuthStateProvider.select(
      (state) => (state.value?.signedIn, state.value?.session?.userId),
    ),
  );
  final account = ref.watch(accountClientProvider);
  final owner = account?.currentUserId ?? 'local';
  final prefs = ref.watch(sharedPreferencesProvider).value;
  final device = prefs?.getString('distractions.deviceId') ?? const Uuid().v4();
  if (prefs != null) {
    unawaited(prefs.setString('distractions.deviceId', device));
  }
  final profilesOnly = !nativeDistractionsAvailable;
  final repository = LiveFocusRepository(
    local: ref.watch(localFocusRepositoryProvider),
    profilesOnly: profilesOnly,
    owner: owner,
    deviceId: device,
    preferences: prefs,
    websiteSettings: ref.watch(_focusWebsiteSettingsProvider),
    requireTaskFocus: (taskId) async =>
        (await ref.read(taskBlockingRepositoryProvider).policy())
            .availability(taskId)
            .requireFocus(),
    onServerOwned: profilesOnly
        ? null
        : ref.watch(serverOwnedFocusRunIdsProvider).add,
    adoptionHistory: (runId, currentId) => exportFocusAdoptionHistory(
      ref.read(appDatabaseProvider),
      runId,
      currentId,
    ),
    onTransition: profilesOnly
        ? null
        : ref.watch(sharedFocusEffectsProvider(owner)).transition,
    onAdopted: (runId) =>
        acknowledgeAdoptedFocusRun(ref.read(appDatabaseProvider), runId),
    remote: account?.currentUserId == null
        ? null
        : (command) async {
            if (account?.currentUserId != owner) {
              throw StateError('The account session has changed.');
            }
            final client = ref.read(accountOverviewSupabaseClientProvider);
            late Object? value;
            try {
              value = await client.rpc(
                'pomodoist_focus',
                params: {'p_command': command},
              );
            } on PostgrestException catch (error) {
              if (error.message == 'task_blocked') {
                throw TaskBlockedException.fromServer(error.details);
              }
              rethrow;
            }
            if (account?.currentUserId != owner) {
              throw StateError('The account session has changed.');
            }
            return Map<String, dynamic>.from(value as Map);
          },
  );
  if (prefs != null) unawaited(repository.start());
  if (repository.profilesOnly) {
    ref.onResume(() => unawaited(repository.refresh()));
  }
  final hints = account?.currentUserId == null
      ? null
      : account
            ?.syncHints(appId: AccountAppId.pomodoist)
            .listen((_) => unawaited(repository.refresh()));
  ref.onDispose(() {
    unawaited(hints?.cancel() ?? Future.value());
    unawaited(repository.dispose());
  });
  return repository;
});

class _ProtectionLifetime {
  Future<void> shutdown = Future.value();
}

final _protectionLifetimeProvider = Provider((ref) => _ProtectionLifetime());

final protectionCoordinatorProvider = FutureProvider<ProtectionCoordinator?>((
  ref,
) async {
  if (!nativeDistractionsAvailable) return null;
  final focus = ref.watch(liveFocusRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider).value;
  if (prefs == null) return null;
  final lifetime = ref.read(_protectionLifetimeProvider);
  await lifetime.shutdown;
  if (!ref.mounted) return null;
  final asset = await rootBundle.load('assets/pomo/focus-still.webp');
  final codec = await ui.instantiateImageCodec(
    asset.buffer.asUint8List(),
    targetWidth: 160,
  );
  final frame = await codec.getNextFrame();
  final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  if (!ref.mounted) return null;
  final db = ref.read(appDatabaseProvider);
  final native = ref.watch(distractionNativeGatewayProvider);
  final service = ProtectionCoordinator(
    focus: focus,
    native: native,
    flavor: appFlavor.name,
    preferences: prefs,
    mascotImage: png?.buffer.asUint8List(),
    taskTitle: (id) async => (await (db.select(
      db.tasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull())?.content,
    android: androidDistractionsAvailable,
    returnToFocus: () async {
      ref.read(nativeLinkCoordinatorProvider)?.returnToFocus();
      await native.showFocusWindow();
    },
  );
  final starting = service.start();
  ref.onDispose(() {
    lifetime.shutdown = () async {
      try {
        await starting;
      } on Object {
        /* Cleanup also follows failed startup. */
      }
      await service.dispose();
    }();
  });
  await starting;
  return service;
});

final distractionRepositoryProvider = Provider<DistractionRepository?>((ref) {
  if (mobileBlockingProfiles) {
    if (ref.watch(sharedPreferencesProvider).value == null) return null;
  } else if (desktopDistractionsAvailable) {
    ref.watch(protectionCoordinatorProvider);
  } else {
    return null;
  }
  final focus = ref.watch(liveFocusRepositoryProvider);
  final repository = CoordinatedDistractionRepository(
    focus,
    protection: () => mobileBlockingProfiles
        ? null
        : ref.read(protectionCoordinatorProvider).value,
    classifyResource: (resource) async {
      final account = ref.read(accountClientProvider);
      if (account?.currentUserId != focus.owner) {
        throw StateError('Sign in to classify resources.');
      }
      final response = await account!.invokeFunction(
        'pomodoist-ai',
        body: {
          'apiVersion': 1,
          'command': {
            'type': 'resource.classify',
            'resource': {
              'kind': resource.kind,
              'id': resource.id,
              'name': resource.name,
              if (resource.json['platform'] != null)
                'platform': resource.json['platform'],
            },
          },
        },
      );
      if (account.currentUserId != focus.owner) {
        throw StateError('The account session has changed.');
      }
      ref.invalidate(aiQuotaRepositoryProvider);
      final data = Map<String, dynamic>.from(response.data as Map);
      if (data['ok'] != true || data['assignment'] is! Map) {
        throw StateError('The resource could not be classified.');
      }
      return ResourceAssignment.fromJson(
        Map<String, dynamic>.from(data['assignment']),
      );
    },
  );
  if (mobileBlockingProfiles) return repository;
  repository.automatic =
      focus.preferences?.getBool('distractions.automatic.${focus.owner}') ==
      true;
  final attempted = <String>{};
  bool classifying = false;
  Future<void> classifyNew() async {
    if (classifying ||
        !repository.automatic ||
        !focus.online ||
        ref.read(accountOverviewProvider).value?.profile.isPro != true) {
      return;
    }
    classifying = true;
    try {
      final known = {
        for (final r in [
          ...?ref.read(protectionCoordinatorProvider).value?.inventory,
          ...focus.assignments,
        ])
          '${r.kind}:${r.id}': r,
      };
      for (final resource in known.values) {
        final key = '${resource.kind}:${resource.id}';
        if (!ref.mounted || !repository.automatic) break;
        if (resource.category != 'unclassified' || !attempted.add(key)) {
          continue;
        }
        try {
          await repository.classify(resource);
        } on Object catch (e) {
          focus.error = e.toString();
          focus.notify();
        }
      }
    } finally {
      classifying = false;
    }
  }

  final subscription = focus.changes.listen((_) => unawaited(classifyNew()));
  ref.listen(accountOverviewProvider, (_, next) => unawaited(classifyNew()));
  ref.onDispose(subscription.cancel);
  unawaited(Future<void>.microtask(classifyNew));
  return repository;
});
