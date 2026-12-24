import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/data/repositories/calendar/external_calendar_repository.dart';
import 'package:pomodoist/data/repositories/calendar/external_calendar_repository_impl.dart';
import 'package:pomodoist/data/services/external_calendar/calendar_reader.dart';
import 'package:pomodoist/data/services/local/custom_model_key_store.dart';

final externalCalendarRepositoryProvider = Provider<ExternalCalendarRepository>(
  (ref) {
    final client = ref.watch(accountClientProvider);
    final owner = ref.watch(
      accountAuthStateProvider.select((_) => client?.currentUserId),
    );
    return ExternalCalendarRepositoryImpl(
      CustomModelKeyStore(),
      CalendarReader(),
      owner,
    );
  },
);
