import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/repositories/projects/project_repository_impl.dart';
import 'package:pomodoist/data/repositories/tasks/task_repository_impl.dart';
import 'package:pomodoist/data/services/local/database/app_database.dart';
import 'package:pomodoist/data/services/local/outbox_service.dart';
import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';
import 'package:pomodoist/domain/use_cases/quick_add/quick_add_use_case.dart';

void main() {
  late AppDatabase db;
  late DriftProjectRepository projects;
  late QuickAddUseCase quickAdd;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureSeedData();
    final outbox = DriftOutboxService(db);
    projects = DriftProjectRepository(db, outbox);
    quickAdd = QuickAddUseCase(
      parser: const QuickAddParser(),
      taskRepository: DriftTaskRepository(db, outbox),
      projectRepository: projects,
    );
  });

  for (final name in ['Child', 'cHiLd', 'Parent']) {
    test('Quick Add reuses #$name without changing the hierarchy', () async {
      final parentId = (await projects.createProject('Parent')).getOrThrow();
      final childId = (await projects.createProject(
        'Child',
        parentId: parentId,
      )).getOrThrow();
      final before = await db.select(db.projects).get();

      (await quickAdd.createTask('Test #$name')).getOrThrow();

      final task = await db.select(db.tasks).getSingle();
      expect(task.content, 'Test');
      expect(task.projectId, name == 'Parent' ? parentId : childId);
      final after = await db.select(db.projects).get();
      expect(after, hasLength(before.length));
      expect(after.singleWhere((p) => p.id == childId).parentId, parentId);
    });
  }

  test('Quick Add creates a top-level project for an unknown name', () async {
    (await quickAdd.createTask('Test #Fresh')).getOrThrow();

    final project = (await projects.findByName('Fresh')).getOrThrow()!;
    expect(project.parentId, isNull);
    final task = await db.select(db.tasks).getSingle();
    expect(task.projectId, project.id);
  });
}
