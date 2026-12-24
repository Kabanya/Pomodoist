import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/domain/models/tasks/task_models.dart';
import 'package:pomodoist/domain/models/planning/quick_add_parser.dart';

typedef QuickAddState = ({
  String draft,
  String description,
  AsyncValue<String?> result,
});
final quickAddViewModelProvider = NotifierProvider.autoDispose
    .family<QuickAddViewModel, QuickAddState, Object>(QuickAddViewModel.new);

class QuickAddViewModel extends Notifier<QuickAddState> {
  QuickAddViewModel(this.identity);
  final Object identity;
  @override
  QuickAddState build() =>
      (draft: '', description: '', result: const AsyncData(null));

  void updateDraft(String value, {String? description}) {
    if (state.result.isLoading) return;
    final comment = description ?? state.description;
    if (state.draft == value &&
        state.description == comment &&
        state.result is AsyncData) {
      return;
    }
    state = (draft: value, description: comment, result: const AsyncData(null));
  }

  void clearDraft() {
    if (state.draft.isEmpty &&
        state.description.isEmpty &&
        state.result is AsyncData) {
      return;
    }
    state = (draft: '', description: '', result: const AsyncData(null));
  }

  Future<String?> submit({
    int? priority,
    DateTime? defaultDate,
    String? projectId,
    String? kanbanStatusId,
    String? labelId,
  }) async {
    final input = state.draft.trim();
    if (state.result.isLoading || input.isEmpty) return null;
    state = (
      draft: state.draft,
      description: state.description,
      result: const AsyncLoading(),
    );
    final service = ref.read(quickAddUseCaseProvider);
    try {
      final created = (await service.createTask(
        input,
        description: state.description,
        priority: priority,
        defaultDate: defaultDate,
        projectId: projectId,
        kanbanStatusId: kanbanStatusId,
        labelId: labelId,
      )).getOrThrow();
      if (ref.mounted) {
        state = (draft: '', description: '', result: AsyncData(created));
      }
      return created;
    } catch (error, stackTrace) {
      if (ref.mounted) {
        state = (
          draft: state.draft,
          description: state.description,
          result: AsyncError(error, stackTrace),
        );
      }
      return null;
    }
  }
}

typedef QuickAddInputState = ({
  List<ProjectItem> projects,
  List<LabelItem> labels,
  String hint,
});
final quickAddInputViewModelProvider =
    NotifierProvider.autoDispose<QuickAddInputViewModel, QuickAddInputState>(
      QuickAddInputViewModel.new,
    );

class QuickAddInputViewModel extends Notifier<QuickAddInputState> {
  @override
  QuickAddInputState build() => (
    projects: List.unmodifiable(
      ref.watch(projectsProvider).value ?? const <ProjectItem>[],
    ),
    labels: List.unmodifiable(
      ref.watch(labelsProvider).value ?? const <LabelItem>[],
    ),
    hint: ref.watch(quickAddHintTextProvider),
  );
  Iterable<QuickAddSuggestion> suggestions(TextEditingValue value) {
    final token = ActiveQuickAddToken.from(value);
    if (token == null) return const [];
    final query = token.query.toLowerCase();
    final names = isQuickAddProjectMarker(token.marker)
        ? state.projects
              .where((p) => p.id != inboxProjectId && !p.isArchived)
              .map((p) => p.name)
        : state.labels.map((l) => l.name);
    // A fully typed name needs no completion. Keep unfinished quotes and
    // edits inside a token eligible for suggestions.
    final completeToken =
        value.selection.extentOffset == token.end &&
        !value.text.startsWith('"', token.start + 1);
    final matches = <QuickAddSuggestion>[];
    for (final name in names) {
      final normalized = name.toLowerCase();
      if (completeToken && normalized == query) return const [];
      if (matches.length < 6 && normalized.startsWith(query)) {
        matches.add(QuickAddSuggestion(token.marker, name));
      }
    }
    return matches;
  }
}

class ActiveQuickAddToken {
  const ActiveQuickAddToken({
    required this.marker,
    required this.query,
    required this.start,
    required this.end,
  });

  final String marker;
  final String query;
  final int start;
  final int end;

  static ActiveQuickAddToken? from(TextEditingValue value) {
    final selection = value.selection;
    if (!selection.isValid || !selection.isCollapsed) {
      return null;
    }
    final text = value.text;
    final cursor = selection.baseOffset;
    if (cursor < 0 || cursor > text.length) {
      return null;
    }
    var start = cursor;
    while (start > 0 && text[start - 1].trim().isNotEmpty) {
      start--;
    }
    var end = cursor;
    while (end < text.length && text[end].trim().isNotEmpty) {
      end++;
    }
    final beforeCursor = text.substring(start, cursor);
    if (beforeCursor.isEmpty) {
      return null;
    }
    final marker = beforeCursor[0];
    if (!isQuickAddProjectMarker(marker) && marker != '@') {
      return null;
    }
    final query = beforeCursor.length > 1 && beforeCursor[1] == '"'
        ? beforeCursor.substring(2)
        : beforeCursor.substring(1);
    return ActiveQuickAddToken(
      marker: marker,
      query: query,
      start: start,
      end: end,
    );
  }
}

class QuickAddSuggestion {
  const QuickAddSuggestion(this.marker, this.name);

  final String marker;
  final String name;
}

String quickAddTokenValue(String name) {
  return RegExp(r'[\s"\\]').hasMatch(name)
      ? quickAddQuotedMetadataValue(name)
      : name;
}
