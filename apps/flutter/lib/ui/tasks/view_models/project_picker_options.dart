import 'package:pomodoist/domain/models/tasks/task_models.dart';

/// Dart compares strings by code unit. Place Russian ё after е and before ж.
String _sortKey(String name) =>
    name.trim().toLowerCase().replaceAll('ё', 'е\uffff');

/// Only for menus. Navigation and drag targets keep their manual order.
List<ProjectItem> alphabeticalProjects(Iterable<ProjectItem> projects) {
  final items = projects.toList();
  final keys = {for (final p in items) p.id: _sortKey(p.name)};
  return items..sort((a, b) {
    if (a.id == b.id) return 0;
    if (a.id == inboxProjectId) return -1;
    if (b.id == inboxProjectId) return 1;
    final order = keys[a.id]!.compareTo(keys[b.id]!);
    return order == 0 ? a.id.compareTo(b.id) : order;
  });
}

List<ProjectItem> projectPickerOptions(
  Iterable<ProjectItem> projects,
  String query, {
  required String Function(ProjectItem) displayName,
  bool hierarchical = false,
}) {
  final search = query.trim().toLowerCase();
  final matches = projects.where(
    (project) =>
        project.name.toLowerCase().contains(search) ||
        displayName(project).toLowerCase().contains(search),
  );
  // Move targets already come in alphabetized, depth-first order.
  return hierarchical ? matches.toList() : alphabeticalProjects(matches);
}
