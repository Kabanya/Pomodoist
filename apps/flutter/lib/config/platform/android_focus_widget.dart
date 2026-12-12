import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/app_language.dart';
import 'package:pomodoist/config/focus_dependencies.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/data/repositories/distractions/android_protection_repository_impl.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository_impl.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/domain/models/app_flavor.dart' as flavor;
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/use_cases/platform/android_focus_widget_use_case.dart';
import 'package:pomodoist/ui/core/localization/app_locale.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';
import 'package:pomodoist/ui/focus/widgets/focus_preset_localizations.dart';

const _channel = MethodChannel('pomodoist/android_focus_widget');

final _actions = Provider(
  (ref) => AndroidFocusWidgetUseCase(
    ref.watch(focusRepositoryProvider),
    ref.watch(taskRepositoryProvider),
    ref.watch(lastFocusPresetIdProvider),
  ),
);

String _time(int seconds) {
  String two(int value) => value.toString().padLeft(2, '0');
  final hours = seconds ~/ 3600;
  return '${hours > 0 ? '$hours:' : ''}${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
}

Map<String, Object?> androidWidgetPayload(
  AndroidFocusSnapshot state,
  AppLocalizations strings,
  DateTime now,
) {
  final interval = state.interval;
  final preset = state.preset;
  final phase = state.isBreak ? strings.breakLabel : strings.focusTitle;
  final status = switch (interval?.status) {
    'paused' => strings.focusStatusPaused,
    'ready' => strings.readyLabel(phase),
    _ => phase,
  };
  final nextLong =
      preset != null &&
      preset.intervalsBeforeLongBreak > 0 &&
      state.ordinal % preset.intervalsBeforeLongBreak == 0;
  final next = switch (interval?.type) {
    null => strings.startFocus,
    'work' => strings.focusNextInterval(
      strings.breakLabel,
      _time(
        nextLong ? preset.longBreakSeconds : preset?.shortBreakSeconds ?? 300,
      ),
    ),
    _ when state.ordinal >= state.total => strings.commonDone,
    _ => strings.focusNextInterval(
      strings.focusTitle,
      _time(preset?.workSeconds ?? 1500),
    ),
  };
  final title = state.title?.trim();
  return {
    'link': '${flavor.appFlavor.urlScheme}://focus',
    'phase': status,
    'title': title == null || title.isEmpty
        ? preset?.displayName(strings) ?? 'Pomodoist'
        : title.characters.take(120).toString(),
    'next': next,
    'break': state.isBreak,
    'paused': interval?.status == 'paused',
    'ordinal': interval == null ? 0 : state.ordinal,
    'total': state.total,
    'end': state.end?.millisecondsSinceEpoch,
    'time': _time(state.seconds(now)),
    'command': state.command,
    'label': switch (interval?.status) {
      'running' =>
        state.command == null ? strings.focusPauseUnavailable : strings.pause,
      'paused' => strings.resume,
      'ready' => strings.startInterval,
      _ => strings.startFocus,
    },
  };
}

// No ticker subscription: publish only changes to the session, task or locale.
final _livePayload = Provider.autoDispose<Map<String, Object?>?>((ref) {
  final run = ref.watch(activeFocusRunProvider);
  final interval = ref.watch(activeFocusIntervalProvider);
  final presets = ref.watch(focusPresetsProvider);
  final id = run.value?.taskId;
  final task = id == null ? null : ref.watch(taskProvider(id)).value;
  final selected = ref.watch(lastFocusPresetIdProvider);
  final language = ref.watch(appLanguageProvider);
  if (!run.hasValue ||
      !interval.hasValue ||
      !presets.hasValue ||
      run.value?.id != interval.value?.runId) {
    return null;
  }
  final state = AndroidFocusSnapshot(
    run.value,
    interval.value,
    selectedFocusPresetOrDefault(
      presets.requireValue,
      run.value?.presetId ?? selected,
    ),
    task != null && !task.isDeleted && task.scopeId == null
        ? task.content
        : null,
  );
  return androidWidgetPayload(
    state,
    lookupAppLocalizations(resolveAppLocale(language)),
    DateTime.now(),
  );
});

final androidFocusWidgetProvider = Provider<void>((ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  _channel.setMethodCallHandler((call) async {
    if (call.method != 'command') throw MissingPluginException();
    final actions = ref.read(_actions);
    final strings = lookupAppLocalizations(
      resolveAppLocale(ref.read(appLanguageProvider)),
    );
    final state = await actions.execute(
      call.arguments as String,
      DateTime.now(),
    );
    return androidWidgetPayload(state, strings, DateTime.now());
  });
  ref.onDispose(() => _channel.setMethodCallHandler(null));
  ref.listen(_livePayload, (_, value) async {
    if (value == null) return;
    try {
      await _channel.invokeMethod<void>('update', value);
    } on MissingPluginException {
      // Engine detached.
    } on PlatformException {
      // A launcher failure must not block focus actions in the app.
    }
  }, fireImmediately: true);
});

/// The receiver creates a short-lived engine only when the UI is absent.
/// Use the same Drift database, owner checks, presets and notification scheduler.
/// No account login, navigation, or background polling is needed.
@pragma('vm:entry-point')
Future<void> androidFocusWidgetMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  Map<String, Object?>? payload;
  try {
    final command = await _channel.invokeMethod<String>('request');
    if (command == null) return;
    payload = await runBackgroundWidgetCommand(db, command);
  } finally {
    await db.close();
    await _channel.invokeMethod<void>('done', payload);
  }
}

Future<Map<String, Object?>> runBackgroundWidgetCommand(
  AppDatabase db,
  String command,
) async {
  final scope = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      // A detached engine has no audio UI or completion dialog to dispose.
      focusRepositoryProvider.overrideWith(
        (ref) => DriftFocusRepository(
          db,
          ref.watch(syncQueueRepositoryProvider),
          ref.watch(notificationSchedulerProvider),
        ),
      ),
    ],
  );
  try {
    if (await (db.select(db.users)..limit(1)).getSingleOrNull() == null) {
      await db.ensureSeedData();
    }
    await scope.read(focusPreferencesRepositoryProvider).ready;
    await scope.read(languageRepositoryProvider).ready;
    final actions = scope.read(_actions);
    final state = await actions.execute(command, DateTime.now());
    final strings = lookupAppLocalizations(
      resolveAppLocale(scope.read(appLanguageProvider)),
    );
    final now = DateTime.now();
    final payload = androidWidgetPayload(state, strings, now);
    final prefs = await scope.read(sharedPreferencesProvider.future);
    if (prefs != null) {
      final settings = StoredAndroidProtectionRepository(
        prefs,
        flavor: flavor.appFlavor.name,
      ).state;
      final active =
          !state.isBreak &&
          (state.end != null || state.interval?.status == 'paused');
      payload['protection'] = {
        'active': active,
        'expiry': (state.end ?? now.add(const Duration(minutes: 5)))
            .millisecondsSinceEpoch,
        'seconds': state.seconds(now),
        'apps': [
          if (settings.appsEnabled)
            for (final id in settings.packages) 'android:$id',
        ],
        'domains': settings.sitesEnabled ? settings.domains : <String>[],
      };
    }
    return payload;
  } finally {
    scope.dispose();
  }
}
