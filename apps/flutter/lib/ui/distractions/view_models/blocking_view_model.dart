import 'package:pomodoist/domain/models/billing/billing_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/config/providers.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/config/distraction_dependencies.dart';

final blockingPresetsExpandedProvider =
    NotifierProvider<BlockingPresetsExpanded, bool>(
      BlockingPresetsExpanded.new,
    );

class BlockingPresetsExpanded extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

enum RuleChange { assign, remove, undo }

typedef BlockingRule = ({String kind, String id, String action});

extension BlockingProfileRules on DistractionProfile {
  Iterable<BlockingRule> get rules sync* {
    for (final category in blockedCategories) {
      yield (kind: 'category', id: category, action: 'block');
    }
    for (final rule in overrides) {
      if (rule case {
        'kind': String kind,
        'id': String id,
        'action': String action,
      }) {
        yield (kind: kind, id: id, action: action);
      }
    }
  }
}

class BlockingEditorState {
  const BlockingEditorState({
    this.selectedPresetId,
    this.saving = false,
    this.error,
  });
  final String? selectedPresetId, error;
  final bool saving;
}

final blockingViewModelProvider =
    NotifierProvider.autoDispose<BlockingViewModel, BlockingEditorState>(
      BlockingViewModel.new,
    );

class BlockingViewModel extends Notifier<BlockingEditorState> {
  @override
  BlockingEditorState build() => const BlockingEditorState();

  void selectPreset(String id) => state = BlockingEditorState(
    selectedPresetId: id,
    saving: state.saving,
    error: state.error,
  );

  Future<bool> save(Future<void> Function() action) async {
    if (state.saving) return false;
    final keepAlive = ref.keepAlive();
    state = BlockingEditorState(
      selectedPresetId: state.selectedPresetId,
      saving: true,
    );
    try {
      await action();
      if (ref.mounted) {
        state = BlockingEditorState(selectedPresetId: state.selectedPresetId);
      }
      return true;
    } on Object catch (e) {
      if (ref.mounted) {
        state = BlockingEditorState(
          selectedPresetId: state.selectedPresetId,
          error: '$e',
        );
      }
      return false;
    } finally {
      keepAlive.close();
    }
  }

  Future<bool> setProfile(String presetId, String? profileId) => save(() async {
    (await ref
            .read(focusRepositoryProvider)
            .setPresetDistractionProfile(presetId, profileId))
        .getOrThrow();
  });

  Future<bool> setRule(
    String profileId,
    BlockingRule rule, {
    RuleChange change = RuleChange.assign,
  }) => _editProfile(profileId, (profile) {
    final remove = change == RuleChange.remove;
    if (rule.kind == 'category') {
      final categories = profile.blockedCategories.toSet();
      if (remove) {
        categories.remove(rule.id);
      } else {
        categories.add(rule.id);
      }
      return {'blockedCategories': categories.toList()};
    }
    final overrides = profile.overrides;
    bool matches(Map<String, dynamic> item) =>
        item['kind'] == rule.kind && item['id'] == rule.id;
    if (change == RuleChange.undo && overrides.any(matches)) return null;
    overrides.removeWhere(
      (item) => matches(item) && (!remove || item['action'] == rule.action),
    );
    if (!remove && rule.action != 'category') {
      overrides.add({'kind': rule.kind, 'id': rule.id, 'action': rule.action});
    }
    return {'overrides': overrides};
  });

  Future<bool> updateProfile(String id, Map<String, dynamic> patch) =>
      _editProfile(id, (_) => patch);

  Future<bool> _editProfile(
    String id,
    Map<String, dynamic>? Function(DistractionProfile) edit,
  ) => save(() async {
    final commands = ref.read(distractionRepositoryProvider)!;
    final current = commands.state.profiles.where((p) => p.id == id).first;
    final patch = edit(current);
    if (patch == null) return;
    await commands.saveProfile(
      DistractionProfile.fromJson({
        ...current.json,
        ...patch,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  });
}

enum AutomaticCategoryAction { wait, paywall, save }

AutomaticCategoryAction automaticCategoryAction(
  BillingState billing,
  bool enable,
) {
  if (!billing.hasActiveEntitlement &&
      (billing.loading || billing.error != null)) {
    return AutomaticCategoryAction.wait;
  }
  return enable && !billing.hasActiveEntitlement
      ? AutomaticCategoryAction.paywall
      : AutomaticCategoryAction.save;
}
