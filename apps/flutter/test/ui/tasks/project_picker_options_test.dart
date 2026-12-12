import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/ui/tasks/view_models/project_picker_options.dart';
import 'package:pomodoist/ui/tasks/view_models/timeline_project_layout.dart';

import '../../../testing/models/task_fixtures.dart';

void main() {
  test(
    'sorts menu copies by name ignoring case, with Inbox pinned and ё after е',
    () {
      final projects = [
        buildProject(id: '1', name: 'Журнал'),
        buildProject(id: '2', name: 'Ёлка'),
        buildProject(id: '3', name: 'еда'),
        buildProject(id: '4', name: 'Beta'),
        buildProject(id: '5', name: 'alpha'),
        buildProject(id: '6', name: '  Дом'),
        buildProject(id: inboxProjectId, name: 'Inbox'),
      ];
      expect(alphabeticalProjects(projects).map((p) => p.id), [
        inboxProjectId,
        '5',
        '4',
        '6',
        '3',
        '2',
        '1',
      ]);
      expect(projects.map((p) => p.id), [
        '1',
        '2',
        '3',
        '4',
        '5',
        '6',
        inboxProjectId,
      ]);
    },
  );

  test('search keeps parent and child order only in a tree', () {
    final projects = [
      buildProject(id: 'p', name: 'Проект Я'),
      buildProject(id: 'c', name: 'Проект А', parentId: 'p'),
      buildProject(id: 'a', name: 'Проект Б'),
      buildProject(id: 'other', name: 'Работа'),
    ];
    Iterable<String> ids(bool hierarchical) => projectPickerOptions(
      projects,
      ' ПРОЕКТ ',
      displayName: (p) => p.name,
      hierarchical: hierarchical,
    ).map((p) => p.id);
    expect(ids(false), ['c', 'a', 'p']);
    expect(ids(true), ['p', 'c', 'a']);
  });

  test(
    'timeline menu sorts active projects without reordering timeline rows',
    () {
      final projects = [
        buildProject(id: 'w', name: 'Work', orderKey: '1', isFavorite: true),
        buildProject(id: 'h', name: 'Home', orderKey: '2', isFavorite: true),
        buildProject(id: 'archived', isArchived: true),
        buildProject(id: 'deleted', isDeleted: true),
        buildProject(id: inboxProjectId),
      ];
      expect(activeTimelineProjectMenuItems(projects).map((p) => p.id), [
        'h',
        'w',
      ]);
      expect(
        buildTimelineProjectRows(
          projects: projects,
          tasks: const [],
          collapsedProjectIds: const {},
          temporarilyVisibleProjectIds: const {},
        ).map((row) => row.project.id),
        [inboxProjectId, 'w', 'h'],
      );
    },
  );
}
