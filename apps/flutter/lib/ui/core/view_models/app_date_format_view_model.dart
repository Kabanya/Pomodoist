import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/domain/models/settings/app_date_format.dart';

final appDateFormatProvider =
    NotifierProvider<AppDateFormatController, AppDateFormat>(
      AppDateFormatController.new,
    );

final appTimeFormatProvider =
    NotifierProvider<FormatPreference<AppTimeFormat>, AppTimeFormat>(
      () => FormatPreference('app.timeFormat', AppTimeFormat.values),
    );

final appWeekStartProvider =
    NotifierProvider<FormatPreference<AppWeekStart>, AppWeekStart>(
      () => FormatPreference('app.weekStart', AppWeekStart.values),
    );

class AppDateFormatController extends FormatPreference<AppDateFormat> {
  AppDateFormatController()
    : super(appDateFormatPreferenceKey, AppDateFormat.values);
}

class FormatPreference<T extends Enum> extends Notifier<T> {
  FormatPreference(this.key, this.options);
  final String key;
  final List<T> options;

  late Future<void> ready;
  bool _edited = false;
  Future<void> _writes = Future.value();

  @override
  T build() {
    ready = _load();
    return options.first;
  }

  Future<void> _load() async {
    try {
      final saved = (await ref.read(preferencesRepositoryProvider).read([
        key,
      ])).getOrThrow();
      if (ref.mounted && !_edited) {
        state = options.firstWhere(
          (option) => option.name == saved[key],
          orElse: () => options.first,
        );
      }
    } catch (error) {
      debugPrint('Could not load $key: $error');
    }
  }

  Future<void> setFormat(T format) {
    final repository = ref.read(preferencesRepositoryProvider);
    final writing = _writes.then((_) async {
      (await repository.write({key: format.name})).getOrThrow();
      _edited = true;
      if (ref.mounted) state = format;
    });
    _writes = writing.catchError((Object _) {});
    return writing;
  }
}
