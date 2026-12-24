import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/external_calendar_dependencies.dart';
import 'package:pomodoist/domain/models/calendar/external_calendar.dart';

export 'package:pomodoist/domain/models/calendar/external_calendar.dart';

final externalCalendarsProvider =
    AsyncNotifierProvider<ExternalCalendars, List<ExternalCalendar>>(
      ExternalCalendars.new,
    );

class ExternalCalendars extends AsyncNotifier<List<ExternalCalendar>> {
  @override
  Future<List<ExternalCalendar>> build() =>
      ref.watch(externalCalendarRepositoryProvider).load();

  Future<List<ExternalCalendar>> deviceCalendars() =>
      ref.read(externalCalendarRepositoryProvider).deviceCalendars();

  Future<void> changeSource(
    ExternalCalendar source, {
    bool remove = false,
  }) async {
    final repository = ref.read(externalCalendarRepositoryProvider);
    final current = state.requireValue;
    if (!remove) {
      final now = DateTime.now();
      await repository.read(source, (
        start: now,
        end: now.add(const Duration(days: 7)),
      ));
    }
    final next = [
      for (final item in current)
        if (item.kind != source.kind ||
            item.address != source.address ||
            item.username != source.username)
          item,
      if (!remove) source,
    ];
    if (!ref.mounted || !identical(current, state.value)) {
      throw StateError('Calendar list changed');
    }
    await repository.save(next);
    if (ref.mounted && identical(current, state.value)) state = AsyncData(next);
  }
}

typedef CalendarRead = ({List<ExternalEvent> events, List<String> failed});

final externalEventsProvider = FutureProvider.autoDispose
    .family<CalendarRead, CalendarWindow>((ref, window) async {
      final repository = ref.watch(externalCalendarRepositoryProvider);
      final sources = await ref.watch(externalCalendarsProvider.future);
      final events = <ExternalEvent>[];
      final failed = <String>[];
      if (sources.isNotEmpty && ref.mounted) {
        final timer = Timer(const Duration(minutes: 15), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
        await Future.wait(
          sources.map((source) async {
            try {
              events.addAll(await repository.read(source, window));
            } catch (_) {
              failed.add(source.name);
            }
          }),
        );
      }
      events.sort((a, b) => a.start.compareTo(b.start));
      return (events: events, failed: failed);
    });
