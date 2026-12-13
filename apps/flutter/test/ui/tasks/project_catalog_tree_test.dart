import 'dart:ui';
import 'package:pomodoist/ui/tasks/widgets/project_map_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/domain/models/tasks/project_hierarchy.dart';
import 'package:pomodoist/ui/tasks/view_models/project_tree_data.dart';
import 'package:pomodoist/ui/tasks/view_models/project_tree_layout.dart';
import '../../../testing/models/task_fixtures.dart';

void main() {
  final projects = [
    buildProject(id: inboxProjectId),
    buildProject(id: 'alpha', name: 'Alpha', orderKey: 'a'),
    buildProject(id: 'nested', name: 'Nested', parentId: 'alpha'),
    buildProject(id: 'beta', name: 'Beta', orderKey: 'b'),
    buildProject(id: 'archive', name: 'Archive', isArchived: true),
    buildProject(id: 'archild', parentId: 'alpha', isArchived: true),
    buildProject(id: 'orphan', parentId: 'archive'),
  ];
  final tasks = [
    buildTask(id: 'one', projectId: 'alpha', content: 'Unrelated'),
    buildTask(id: 'two', projectId: 'nested', content: 'Find needle'),
    buildTask(
      id: 'three',
      projectId: 'nested',
      parentId: 'two',
      content: 'Needle child',
    ),
    buildTask(
      id: 'done',
      projectId: 'alpha',
      content: 'Completed needle',
      status: 'completed',
    ),
    buildTask(id: 'archtask', projectId: 'archive'),
    buildTask(id: 'inbox', projectId: inboxProjectId),
  ];
  ProjectTreeData data({
    String search = '',
    bool archive = false,
    bool completed = false,
    Map<String, bool> expansion = const {},
  }) => projectTreeData(
    null,
    projects,
    tasks,
    search: search,
    archivedOnly: archive,
    showCompleted: completed,
    expansion: expansion,
  );

  test(
    'catalog has a virtual root and reachable independent project trees',
    () {
      final tree = data();
      expect(tree.nodes[tree.rootKey]!.isCatalogRoot, true);
      expect(tree.nodes[tree.rootKey]!.project, isNull);
      expect(
        tree.nodes[tree.rootKey]!.children,
        containsAll(['p:alpha', 'p:beta', 'p:orphan']),
      );
      expect(tree.nodes['p:orphan']!.parentKey, tree.rootKey);
      expect(tree.nodes.keys, isNot(contains('p:$inboxProjectId')));
      expect(tree.nodes.keys, isNot(contains('p:archive')));
      expect(tree.nodes[tree.rootKey]!.progress.total, 4);
      expect(tree.nodes[tree.rootKey]!.progress.completed, 1);
      expect(tree.visibleKeys, contains('t:one'));
      expect(tree.visibleKeys.toSet(), tree.nodes.keys.toSet());
    },
  );
  test('catalog opens deep task branches and respects saved collapse', () {
    final deepTasks = [
      ...tasks,
      buildTask(id: 'four', projectId: 'nested', parentId: 'three'),
    ];
    final open = projectTreeData(null, projects, deepTasks);
    expect(open.visibleKeys, containsAll(['t:two', 't:three', 't:four']));
    expect(open.visibleKeys, isNot(contains('t:done')));
    final closed = projectTreeData(
      null,
      projects,
      deepTasks,
      expansion: {'t:two': false},
    );
    expect(closed.visibleKeys, contains('t:two'));
    expect(closed.visibleKeys, isNot(contains('t:three')));
    expect(closed.visibleKeys, isNot(contains('t:four')));
    expect(closed.nodes.keys.toSet(), open.nodes.keys.toSet());
    expect(
      closed.nodes[closed.rootKey]!.progress.total,
      open.nodes[open.rootKey]!.progress.total,
    );
    expect(
      data(expansion: {'p:nested': false}).visibleKeys,
      isNot(contains('t:two')),
    );
    expect(data(completed: true).visibleKeys, contains('t:done'));
  });
  test(
    'task search keeps ancestors, reveals paths, and does not persist expansion',
    () {
      final expansion = {'p:alpha': false, 'p:nested': false, 't:two': false};
      final tree = data(search: 'NEEDLE', expansion: expansion);
      expect(tree.nodes.keys.toSet(), {
        tree.rootKey,
        'p:alpha',
        'p:nested',
        't:two',
        't:three',
      });
      expect(tree.visibleKeys.toSet(), tree.nodes.keys.toSet());
      expect(tree.visibleKeys.length, tree.nodes.length);
      expect(tree.nodes[tree.rootKey]!.progress.total, 4);
      expect(
        data(expansion: expansion).visibleKeys,
        isNot(contains('p:nested')),
      );
      expect(data(search: 'needle', completed: true).nodes, contains('t:done'));
      expect(tree.movesEnabled, false);
    },
  );
  test(
    'project match includes contents and empty match keeps an empty root',
    () {
      final tree = data(search: 'ALPHA');
      expect(
        tree.nodes.keys,
        containsAll(['p:alpha', 'p:nested', 't:one', 't:two', 't:three']),
      );
      expect(tree.nodes.keys, isNot(contains('p:beta')));
      expect(data(search: 'not found').nodes.length, 1);
    },
  );
  test('archive promotes filtered parents and disables structural moves', () {
    final tree = data(archive: true);
    expect(tree.nodes[tree.rootKey]!.children.toSet(), {
      'p:archive',
      'p:archild',
    });
    expect(tree.nodes.keys, contains('t:archtask'));
    expect(tree.movesEnabled, false);
    expect(canMoveProjectDiagramNode(tree, 't:archtask'), false);
  });
  test(
    'cycles and missing parents remain reachable without duplicate nodes',
    () {
      final tree = projectTreeData(
        null,
        [
          buildProject(id: 'a', parentId: 'b'),
          buildProject(id: 'b', parentId: 'a'),
          buildProject(id: 'c', parentId: 'missing'),
        ],
        [
          buildTask(id: 'x', projectId: 'a', parentId: 'y'),
          buildTask(id: 'y', projectId: 'a', parentId: 'x'),
        ],
        search: '',
      );
      expect(tree.nodes.keys, containsAll(['p:a', 'p:b', 'p:c', 't:x', 't:y']));
      expect(tree.visibleKeys.length, tree.visibleKeys.toSet().length);
    },
  );
  test(
    'only project moves can target catalog root; root sibling reorder works',
    () {
      final tree = data();
      expect(
        projectDiagramDrop(
          tree,
          'p:nested',
          tree.rootKey,
          ProjectDropPosition.inside,
        )!.parentId,
        isNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          't:one',
          tree.rootKey,
          ProjectDropPosition.inside,
        ),
        isNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          'p:beta',
          'p:alpha',
          ProjectDropPosition.before,
        )!.beforeId,
        'alpha',
      );
      expect(
        projectDiagramDrop(
          data(search: 'Alpha'),
          'p:nested',
          'p:alpha',
          ProjectDropPosition.inside,
        ),
        isNull,
      );
      expect(canMoveProjectDiagramNode(tree, tree.rootKey), false);
    },
  );
  test(
    'project matches retain descendants even when an earlier task also matches',
    () {
      final tree = projectTreeData(
        null,
        [buildProject(id: 'p', name: 'Match')],
        [
          buildTask(id: 'a', projectId: 'p', content: 'Match'),
          buildTask(id: 'b', projectId: 'p', parentId: 'a', content: 'Other'),
          buildTask(id: 'c', projectId: 'p', parentId: 'b', content: 'Other'),
        ],
        search: 'match',
      );
      expect(tree.nodes.keys, containsAll(['t:a', 't:b', 't:c']));
    },
  );
  test(
    'shared roots may move as personal links but shared descendants cannot escape',
    () {
      final tree = projectTreeData(null, [
        buildProject(id: 'personal'),
        buildProject(id: 'shared', scopeId: 's', canEdit: false),
        buildProject(id: 'shared-child', parentId: 'shared', scopeId: 's'),
        buildProject(id: 'locked', canEdit: false),
      ], []);
      expect(
        projectDiagramDrop(
          tree,
          'p:shared',
          tree.rootKey,
          ProjectDropPosition.inside,
        ),
        isNotNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          'p:shared',
          'p:personal',
          ProjectDropPosition.before,
        ),
        isNotNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          'p:shared-child',
          tree.rootKey,
          ProjectDropPosition.inside,
        ),
        isNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          'p:shared-child',
          'p:personal',
          ProjectDropPosition.before,
        ),
        isNull,
      );
      expect(
        projectDiagramDrop(
          tree,
          'p:locked',
          tree.rootKey,
          ProjectDropPosition.inside,
        ),
        isNull,
      );
    },
  );
  test(
    'an empty catalog and a project without subprojects both have finite layouts',
    () {
      for (final tree in [
        projectTreeData(null, [], []),
        projectTreeData(
          null,
          [buildProject(id: 'p')],
          [buildTask(id: 't', projectId: 'p')],
        ),
      ]) {
        final layout = layoutProjectTree(tree, {
          for (final key in tree.visibleKeys) key: const Size(304, 180),
        });
        expect(layout.size.isFinite, true);
        expect(layout.rects.keys.toSet(), tree.visibleKeys.toSet());
      }
    },
  );
  test(
    'catalog map covers every visible node without overlaps and mirrors RTL',
    () {
      final tree = data(search: 'alpha');
      final sizes = {
        for (final key in tree.visibleKeys)
          key: Size(440, key.length * 20.0 + 150),
      };
      final layout = layoutProjectTree(tree, sizes);
      final rtl = layoutProjectTree(tree, sizes, rtl: true);
      expect(layout.rects.keys.toSet(), tree.visibleKeys.toSet());
      final rects = layout.rects.values.toList();
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(rects[i].overlaps(rects[j]), false);
        }
      }
      for (final key in layout.rects.keys) {
        expect(
          rtl.rects[key]!.left,
          closeTo(layout.size.width - layout.rects[key]!.right, .01),
        );
      }
    },
  );

  test(
    'desktop catalog fans out around a central hub and preserves sides on collapse',
    () {
      final projects = [
        for (var i = 0; i < 4; i++) buildProject(id: 'p$i', orderKey: '$i'),
        buildProject(id: 'inner', parentId: 'p1'),
      ];
      final tasks = [
        buildTask(id: 'a', projectId: 'inner'),
        buildTask(id: 'b', projectId: 'inner', parentId: 'a'),
      ];
      const viewport = Size(1700, 760);
      for (final expanded in [true, false]) {
        final tree = projectTreeData(
          null,
          projects,
          tasks,
          expansion: {'p:p1': expanded},
        );
        final sizes = {
          for (final k in tree.visibleKeys) k: const Size(190, 64),
        };
        final layout = layoutProjectTree(tree, sizes, viewport: viewport);
        final r = layout.rects;
        final center = r[tree.rootKey]!;
        expect(center.center, viewport.center(Offset.zero));
        expect(r['p:p0']!.left, greaterThan(center.right));
        expect(r['p:p1']!.right, lessThan(center.left));
        expect(r['p:p2']!.top, greaterThan(r['p:p0']!.bottom));
        expect(r['p:p3']!.top, greaterThan(r['p:p1']!.bottom));
        expect(layout.edges.length, tree.visibleKeys.length - 1);
        expect(r.containsKey('p:inner'), expanded);
        if (expanded) {
          expect(r['p:inner']!.right, lessThan(r['p:p1']!.left));
          expect(r['t:a']!.right, lessThan(r['p:inner']!.left));
          expect(r['t:b']!.right, lessThan(r['t:a']!.right));
          expect(r['t:b']!.top, greaterThan(r['t:a']!.bottom));
          final colors = projectMapColors(tree);
          expect(colors['t:b'], colors['p:p1']);
          expect(colors['p:inner'], colors['p:p1']);
        }
        final mobile = layoutProjectTree(tree, sizes, desktop: false);
        for (final child in tree.visibleChildren(tree.rootKey)) {
          expect(
            mobile.rects[child]!.left,
            greaterThan(mobile.rects[tree.rootKey]!.right),
          );
        }
      }
    },
  );

  test(
    'asymmetric catalog stays within the canvas at narrow and wide sizes',
    () {
      final tree = data();
      final sizes = {
        for (final key in tree.visibleKeys)
          key: Size(key.length * 38, key.length * 13),
      };
      for (final viewport in [const Size(540, 320), const Size(1880, 1200)]) {
        final normal = layoutProjectTree(tree, sizes, viewport: viewport);
        final mirrored = layoutProjectTree(
          tree,
          sizes,
          viewport: viewport,
          rtl: true,
        );
        expect(normal.size.width, greaterThanOrEqualTo(viewport.width));
        expect(normal.size.height, greaterThanOrEqualTo(viewport.height));
        for (final entry in normal.rects.entries) {
          final r = entry.value;
          expect((Offset.zero & normal.size).contains(r.topLeft), isTrue);
          expect((Offset.zero & normal.size).contains(r.bottomRight), isTrue);
          expect(
            mirrored.rects[entry.key]!.right,
            closeTo(normal.size.width - r.left, .001),
          );
          for (final other in normal.rects.entries) {
            if (other.key != entry.key) {
              expect(r.overlaps(other.value), isFalse);
            }
          }
        }
      }
    },
  );
}
