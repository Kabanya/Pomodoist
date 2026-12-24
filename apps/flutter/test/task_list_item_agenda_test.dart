import 'package:pomodoist/config/task_preferences_dependencies.dart';
import 'package:pomodoist/domain/models/settings/task_preferences.dart';
import 'package:pomodoist/ui/tasks/view_models/task_branch_rows.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository.dart';
import 'package:pomodoist/data/repositories/focus/focus_repository.dart';
import 'support/test_app.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/utils/clock.dart';
import 'package:pomodoist/domain/models/focus/focus_models.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/tasks/widgets/task_list_item.dart';
import 'package:pomodoist/ui/core/localization/app_localizations.dart';

void main() {
  setUpAll(loadTestAppResources);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('map title tap opens rename with the caret at the end', (
    tester,
  ) async {
    final task = _task();
    await _pumpRow(
      tester,
      task: task,
      project: _project(),
      diagram: true,
      size: const Size(800, 600),
    );
    await tester.tap(find.text(task.content));
    await tester.pumpAndSettle();
    final editor = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('map-task-title-input')),
        matching: find.byType(EditableText),
      ),
    );
    expect(editor.focusNode.hasFocus, isTrue);
    expect(
      editor.controller.selection,
      TextSelection.collapsed(offset: task.content.length),
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

  testWidgets('mobile dividers balance the content above and below', (
    tester,
  ) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      for (final spacing in TaskRowSpacing.values) {
        for (final scale in [1.0, 2.0]) {
          SharedPreferences.setMockInitialValues({
            taskRowSpacingPreferenceKey: spacing.name,
          });
          final first = _task(
            id: 'first-${platform.name}-${spacing.name}-$scale',
            content: 'First task',
            schedule: TaskSchedule.allDay(DateTime(2026, 7, 10)),
          );
          final second = _task(
            id: 'second-${platform.name}-${spacing.name}-$scale',
            content: 'Second task',
          );
          await _pumpRow(
            tester,
            task: first,
            nextTask: second,
            project: _project(),
            showProject: false,
            textScale: scale,
            size: const Size(390, 500),
          );

          final divider = find.descendant(
            of: find.byKey(const Key('test-task-divider')),
            matching: find.byType(Divider),
          );
          final line = tester.getCenter(divider).dy;
          final before =
              line -
              tester
                  .getBottomLeft(
                    find.byKey(ValueKey('task-time-meta-${first.id}')),
                  )
                  .dy;
          final after = tester.getTopLeft(find.text('Second task')).dy - line;
          expect((before - after).abs(), lessThanOrEqualTo(2));
          expect(
            tester.getSize(find.byKey(const Key('test-task-divider'))).height,
            12,
          );
        }
      }

      final first = _task(
        id: 'plain-first-${platform.name}',
        content: 'First task',
      );
      final second = _task(
        id: 'plain-second-${platform.name}',
        content: 'Second task',
      );
      await _pumpRow(
        tester,
        task: first,
        nextTask: second,
        project: _project(),
        showProject: false,
        size: const Size(390, 500),
      );
      final divider = find.descendant(
        of: find.byKey(const Key('test-task-divider')),
        matching: find.byType(Divider),
      );
      final line = tester.getCenter(divider).dy;
      final before = line - tester.getBottomLeft(find.text('First task')).dy;
      final after = tester.getTopLeft(find.text('Second task')).dy - line;
      expect((before - after).abs(), lessThanOrEqualTo(2));
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('agenda row shows project color and within-day time', (
    tester,
  ) async {
    final task = _task(
      schedule: TaskSchedule.timed(
        start: DateTime(2026, 7, 10, 14),
        end: DateTime(2026, 7, 10, 14, 30),
      ),
      description: 'Agenda rows stay compact',
    );
    final project = _project(color: '#3B82F6');

    await _pumpRow(
      tester,
      task: task,
      project: project,
      presentation: TaskListItemPresentation.agenda,
      size: const Size(1000, 240),
    );

    expect(find.text('Work'), findsOneWidget);
    expect(find.text('14:00'), findsOneWidget);
    expect(find.text('Agenda rows stay compact'), findsNothing);
    expect(find.text('#'), findsOneWidget);
    final colorMarker = tester.widget<Text>(
      find.byKey(const Key('agenda-project-color')),
    );
    expect(colorMarker.style?.color, const Color(0xFF3B82F6));
    expect(
      tester.widget<Text>(find.text('Work')).style?.color,
      colorMarker.style?.color,
    );
  });

  testWidgets('agenda row does not duplicate a plain all-day date', (
    tester,
  ) async {
    await _pumpRow(
      tester,
      task: _task(schedule: TaskSchedule.allDay(DateTime(2026, 7, 10))),
      project: _project(),
      presentation: TaskListItemPresentation.agenda,
      size: const Size(1000, 240),
    );

    expect(find.text('Work'), findsOneWidget);
    expect(find.byKey(const Key('agenda-schedule-label')), findsNothing);
    expect(find.textContaining('July'), findsNothing);
    expect(find.byIcon(LucideIcons.calendarDays), findsNothing);
  });

  testWidgets('agenda actions adapt between desktop and narrow widths', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    SharedPreferences.setMockInitialValues({
      taskListStylePreferenceKey: 'classic',
    });
    const taskId = 'agenda-task';
    await _pumpRow(
      tester,
      task: _task(id: taskId),
      project: _project(),
      presentation: TaskListItemPresentation.agenda,
      size: const Size(1000, 240),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TaskListItem)),
    );
    await container
        .read(taskPreferencesRepositoryProvider)
        .setListStyle(TaskListStyle.classic);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('agenda-focus-slot-$taskId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('agenda-focus-action-$taskId')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('agenda-overflow-action-$taskId')),
      findsNothing,
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(
        find.byKey(const ValueKey('task-list-item-row-$taskId')),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('agenda-focus-action-$taskId')),
      findsOneWidget,
    );

    await mouse.moveTo(const Offset(1100, 300));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('agenda-focus-action-$taskId')),
      findsNothing,
    );

    final focus = tester.widget<Focus>(
      find.byKey(const ValueKey('agenda-row-focus-$taskId')),
    );
    focus.focusNode!.requestFocus();
    await tester.pumpAndSettle();
    expect(focus.focusNode!.hasFocus, isTrue);
    expect(
      find.byKey(const ValueKey('agenda-focus-action-$taskId')),
      findsOneWidget,
    );

    await tester.binding.setSurfaceSize(const Size(600, 240));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('agenda-focus-slot-$taskId')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('agenda-focus-action-$taskId')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('agenda-overflow-action-$taskId')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const ValueKey('agenda-overflow-action-$taskId')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start focus'), findsOneWidget);
    await mouse.removePointer();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('standard presentation remains the default', (tester) async {
    await _pumpRow(
      tester,
      task: _task(
        schedule: TaskSchedule.allDay(DateTime(2026, 7, 10)),
        description: 'Standard description',
      ),
      project: _project(),
      size: const Size(1000, 240),
    );

    expect(find.text('Standard description'), findsOneWidget);
    expect(find.byKey(const ValueKey('task-time-label-task')), findsOneWidget);
    expect(find.byTooltip('Start focus'), findsNothing);
    expect(find.byKey(const Key('agenda-project-label')), findsOneWidget);
    expect(find.byKey(const Key('agenda-schedule-label')), findsNothing);
    expect(
      find.byKey(const ValueKey('agenda-overflow-action-task')),
      findsNothing,
    );
  });

  testWidgets('timed rows color states and expose semantic status', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final schedule = TaskSchedule.timed(
      start: DateTime.utc(2026, 7, 10, 10),
      end: DateTime.utc(2026, 7, 10, 10, 30),
    );
    final cases = [
      (
        id: 'future',
        now: DateTime.utc(2026, 7, 10, 9, 59),
        expectedColor: AppTheme.light().extension<AppThemePalette>()!.info,
        expectedStatus: 'Upcoming',
        activeFocusTaskId: null,
        presentation: TaskListItemPresentation.standard,
      ),
      (
        id: 'current',
        now: DateTime.utc(2026, 7, 10, 10),
        expectedColor: AppTheme.light().extension<AppThemePalette>()!.warning,
        expectedStatus: 'In progress',
        activeFocusTaskId: null,
        presentation: TaskListItemPresentation.standard,
      ),
      (
        id: 'overdue',
        now: DateTime.utc(2026, 7, 10, 10, 30),
        expectedColor: AppTheme.light().extension<AppThemePalette>()!.accent,
        expectedStatus: 'Overdue',
        activeFocusTaskId: null,
        presentation: TaskListItemPresentation.standard,
      ),
      (
        id: 'completed',
        now: DateTime.utc(2026, 7, 10, 9, 59),
        expectedColor: AppTheme.light().extension<AppThemePalette>()!.mutedText,
        expectedStatus: 'Completed',
        activeFocusTaskId: null,
        presentation: TaskListItemPresentation.standard,
      ),
    ];

    for (final item in cases) {
      await _pumpRow(
        tester,
        task: _task(
          id: item.id,
          schedule: schedule,
          completed: item.id == 'completed',
        ),
        project: _project(),
        presentation: item.presentation,
        size: const Size(1000, 240),
        now: item.now,
        activeFocusTaskId: item.activeFocusTaskId,
      );

      expect(_timeLabelColor(tester, item.id), item.expectedColor);
      expect(
        tester
            .getSemantics(find.byKey(ValueKey('task-time-meta-${item.id}')))
            .label,
        contains(item.expectedStatus),
      );
    }
    semantics.dispose();
  });

  testWidgets('timed row refreshes at the schedule boundary', (tester) async {
    final ticker = StreamController<DateTime>.broadcast();
    addTearDown(ticker.close);
    final schedule = TaskSchedule.timed(
      start: DateTime.utc(2026, 7, 10, 10),
      end: DateTime.utc(2026, 7, 10, 10, 30),
    );
    await _pumpRow(
      tester,
      task: _task(id: 'boundary', schedule: schedule),
      project: _project(),
      size: const Size(1000, 240),
      now: DateTime.utc(2026, 7, 10, 9, 59),
      ticker: ticker.stream,
    );

    ticker.add(DateTime.utc(2026, 7, 10, 9, 59));
    await tester.pump();
    expect(
      _timeLabelColor(tester, 'boundary'),
      AppTheme.light().extension<AppThemePalette>()!.info,
    );

    ticker.add(DateTime.utc(2026, 7, 10, 10));
    await tester.pump();
    expect(
      _timeLabelColor(tester, 'boundary'),
      AppTheme.light().extension<AppThemePalette>()!.warning,
    );
  });
}

Color? _timeLabelColor(WidgetTester tester, String taskId) => tester
    .widget<Text>(
      find
          .descendant(
            of: find.byKey(ValueKey('task-time-label-$taskId')),
            matching: find.byType(Text),
          )
          .first,
    )
    .style
    ?.color;

Future<void> _pumpRow(
  WidgetTester tester, {
  required TaskItem task,
  required ProjectItem project,
  required Size size,
  TaskItem? nextTask,
  bool showProject = true,
  bool diagram = false,
  double textScale = 1,
  TaskListItemPresentation presentation = TaskListItemPresentation.standard,
  DateTime? now,
  String? activeFocusTaskId,
  Stream<DateTime>? ticker,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      key: ValueKey('task-list-row-scope-${task.id}'),
      overrides: [
        if (!showProject)
          projectsProvider.overrideWith(
            (ref) => Stream.value(const <ProjectItem>[]),
          ),
        taskRepositoryProvider.overrideWithValue(_StubTaskRepository()),
        focusRepositoryProvider.overrideWithValue(_StubFocusRepository()),
        focusPresetsProvider.overrideWith(
          (ref) => Stream.value(const <FocusPresetItem>[]),
        ),
        clockProvider.overrideWithValue(FixedClock(now ?? DateTime.utc(2026))),
        taskTimeTickerProvider.overrideWith(
          (ref) => ticker ?? Stream.value(now ?? DateTime.utc(2026)),
        ),
        activeFocusRunProvider.overrideWith(
          (ref) => Stream.value(
            activeFocusTaskId == null
                ? null
                : _activeFocusRun(activeFocusTaskId),
          ),
        ),
      ],
      child: MaterialApp(
        builder: testAppBuilder,
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            alwaysUse24HourFormat: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: SizedBox(
              width: double.infinity,
              child: nextTask == null
                  ? TaskListItem(
                      task: task,
                      diagram: diagram,
                      project: showProject ? project : null,
                      presentation: presentation,
                      enableSubtaskDrop: false,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TaskListItem(
                          task: task,
                          project: showProject ? project : null,
                          enableSubtaskDrop: false,
                        ),
                        TaskListDivider(
                          key: const Key('test-task-divider'),
                          previousRow: VisibleTaskRow(task: task, depth: 0),
                          nextRow: VisibleTaskRow(task: nextTask, depth: 0),
                        ),
                        TaskListItem(
                          task: nextTask,
                          project: showProject ? project : null,
                          enableSubtaskDrop: false,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

TaskItem _task({
  String id = 'task',
  String content = 'Plan launch',
  TaskSchedule? schedule,
  String? description,
  bool completed = false,
}) {
  final now = DateTime.utc(2026);
  return TaskItem(
    id: id,
    userId: 'user',
    content: content,
    description: description,
    projectId: 'work',
    priority: 4,
    dueJson: schedule?.toJsonString(),
    status: completed ? 'completed' : 'open',
    completedFocusIntervals: 0,
    totalFocusSeconds: 0,
    orderKey: id,
    isDeleted: false,
    createdAt: now,
    updatedAt: now,
  );
}

FocusRunItem _activeFocusRun(String taskId) {
  final now = DateTime.utc(2026, 7, 10, 10);
  return FocusRunItem(
    id: 'run-$taskId',
    userId: 'user',
    taskId: taskId,
    projectId: 'work',
    presetId: 'preset',
    status: 'paused',
    startedAt: now,
    targetWorkIntervals: 1,
    completedWorkIntervals: 0,
    createdAt: now,
    updatedAt: now,
  );
}

ProjectItem _project({String? color}) {
  final now = DateTime.utc(2026);
  return ProjectItem(
    id: 'work',
    userId: 'user',
    name: 'Work',
    color: color,
    orderKey: 'work',
    createdAt: now,
    updatedAt: now,
  );
}

class _StubTaskRepository implements TaskRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _StubFocusRepository implements FocusRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
