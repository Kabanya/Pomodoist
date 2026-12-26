import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:shadcn_ui/shadcn_ui.dart' as shad;
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/distractions/view_models/blocking_view_model.dart';
import 'package:pomodoist/ui/distractions/view_models/distraction_view_model.dart';
import 'package:pomodoist/ui/distractions/widgets/distraction_settings.dart';

class BlockingRules extends riverpod.ConsumerStatefulWidget {
  const BlockingRules({super.key, required this.profile, required this.onAdd});

  final DistractionProfile profile;
  final ValueChanged<String> onAdd;

  @override
  riverpod.ConsumerState<BlockingRules> createState() => _BlockingRulesState();
}

class _BlockingRulesState extends riverpod.ConsumerState<BlockingRules> {
  BlockingRule? removed;

  Future<void> _change(BlockingRule rule, {required bool undo}) async {
    final saved = await ref
        .read(blockingViewModelProvider.notifier)
        .setRule(
          widget.profile.id,
          rule,
          change: undo ? RuleChange.undo : RuleChange.remove,
        );
    if (saved && mounted) setState(() => removed = undo ? null : rule);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final busy = ref.watch(blockingViewModelProvider).saving;
    final resources = ref.watch(distractionViewModelProvider).resources;
    final rules = widget.profile.rules.toList();
    Widget group(String title, String action) {
      final items = rules.where((r) => r.action == action);
      final last = removed;
      final content = Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final rule in items)
                  _RuleChip(
                    key: ValueKey(rule),
                    rule: rule,
                    resources: resources,
                    onPressed: busy ? null : () => _change(rule, undo: false),
                  ),
                Tooltip(
                  message: '${l.commonAdd} · $title',
                  child: shad.ShadButton.outline(
                    key: Key('blocking-add-$action'),
                    height: 44,
                    width: items.isEmpty ? null : 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: busy ? null : () => widget.onAdd(action),
                    leading: items.isEmpty
                        ? const Icon(shad.LucideIcons.plus, size: 16)
                        : null,
                    child: items.isEmpty
                        ? Text(l.commonAdd)
                        : const Icon(shad.LucideIcons.plus, size: 18),
                  ),
                ),
              ],
            ),
            if (last != null && last.action == action)
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.blockingRuleRemoved} · ${_label(context, last, resources)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    shad.ShadButton.ghost(
                      height: 44,
                      onPressed: busy ? null : () => _change(last, undo: true),
                      child: Text(l.commonUndo),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
      final resizeDuration = AppMotion.duration(context, AppMotion.state);
      if (resizeDuration == Duration.zero) return content;
      return AnimatedSize(
        alignment: AlignmentDirectional.topStart,
        duration: resizeDuration,
        curve: AppMotion.curve,
        child: content,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group(l.blockingWhatToClose, 'block'),
        group(l.blockingWhatToKeep, 'allow'),
      ],
    );
  }
}

class BlockingAddRules extends riverpod.ConsumerStatefulWidget {
  const BlockingAddRules({
    super.key,
    required this.profile,
    required this.allow,
    required this.onResources,
  });
  final DistractionProfile profile;
  final bool allow;
  final VoidCallback onResources;

  @override
  riverpod.ConsumerState<BlockingAddRules> createState() =>
      _BlockingAddRulesState();
}

class _BlockingAddRulesState extends riverpod.ConsumerState<BlockingAddRules> {
  final domain = TextEditingController();
  bool sites = false;
  bool invalid = false;
  String get action => widget.allow ? 'allow' : 'block';

  @override
  void dispose() {
    domain.dispose();
    super.dispose();
  }

  Future<void> _addSite() async {
    final id = normalizeDomain(domain.text.trim());
    setState(() => invalid = id == null);
    if (id == null) return;
    final saved = await ref.read(blockingViewModelProvider.notifier).setRule(
      widget.profile.id,
      (kind: 'domain', id: id, action: action),
    );
    if (saved && mounted) domain.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final busy = ref.watch(blockingViewModelProvider).saving;
    final resources = ref.watch(distractionViewModelProvider).resources;
    final rules = widget.profile.rules.toSet();
    final vm = ref.read(blockingViewModelProvider.notifier);
    Widget pick(BlockingRule rule) {
      final selected = rules.contains(rule);
      return _RuleChip(
        rule: rule,
        resources: resources,
        selected: selected,
        onPressed: busy || selected
            ? null
            : () => vm.setRule(widget.profile.id, rule),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.allow) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final showSites in [false, true])
                Semantics(
                  selected: sites == showSites,
                  child: shad.ShadButton.ghost(
                    height: 44,
                    backgroundColor: sites == showSites
                        ? context.appColors.surfaceTint
                        : null,
                    onPressed: () => setState(() => sites = showSites),
                    child: Text(
                      showSites ? l.blockingSites : l.blockingCategories,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (!widget.allow && !sites)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in distractionCategories.where(
                (id) => id != 'unclassified',
              ))
                pick((kind: 'category', id: id, action: action)),
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: l.distractionAddSite,
                  child: shad.ShadInput(
                    controller: domain,
                    placeholder: const Text('youtube.com'),
                    keyboardType: TextInputType.url,
                    enabled: !busy,
                    onSubmitted: (_) => _addSite(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: l.distractionAddSite,
                child: shad.ShadButton.outline(
                  height: 44,
                  width: 44,
                  padding: EdgeInsets.zero,
                  onPressed: busy ? null : _addSite,
                  child: const Icon(shad.LucideIcons.plus, size: 18),
                ),
              ),
            ],
          ),
          if (invalid)
            Text(
              l.distractionInvalidDomain,
              style: TextStyle(color: context.appColors.error),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final rule in {
                for (final r in rules.where((r) => r.kind != 'category'))
                  (kind: r.kind, id: r.id, action: action),
                for (final r in resources.values.take(12))
                  (kind: r.kind, id: r.id, action: action),
              })
                pick(rule),
            ],
          ),
          const SizedBox(height: 12),
          shad.ShadButton.ghost(
            height: 48,
            onPressed: busy ? null : widget.onResources,
            child: Flexible(child: Text(l.distractionResources)),
          ),
        ],
      ],
    );
  }
}

String _label(
  BuildContext context,
  BlockingRule rule,
  Map<String, ResourceAssignment> resources,
) => switch (rule.kind) {
  'category' => distractionCategoryLabel(context, rule.id),
  'app' => resources['app:${rule.id}']?.name ?? rule.id,
  _ => rule.id,
};

class _RuleChip extends StatelessWidget {
  const _RuleChip({
    super.key,
    required this.rule,
    required this.resources,
    required this.onPressed,
    this.selected,
  });
  final BlockingRule rule;
  final Map<String, ResourceAssignment> resources;
  final VoidCallback? onPressed;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = _label(context, rule, resources);
    final category = rule.kind == 'category';
    final (symbol, tone) = switch (rule.id) {
      'social' => (shad.LucideIcons.users, colors.quickAddNoteColor),
      'messaging' => (shad.LucideIcons.messagesSquare, colors.info),
      'video' => (shad.LucideIcons.video, colors.overdue),
      'music' => (shad.LucideIcons.music, colors.quickAddNoteColor),
      'games' => (shad.LucideIcons.gamepad2, colors.info),
      'news' => (shad.LucideIcons.newspaper, colors.warning),
      'shopping' => (shad.LucideIcons.shoppingBag, colors.warning),
      'education' => (shad.LucideIcons.graduationCap, colors.success),
      'development' => (shad.LucideIcons.code, colors.info),
      'productivity' => (shad.LucideIcons.briefcase, colors.quickAddNoteColor),
      _ => (shad.LucideIcons.shapes, colors.secondaryText),
    };
    final picking = selected != null;
    final foreground = category
        ? colors.quickAddStyle(tone).color
        : colors.primaryText;
    final body = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 12),
        if (category)
          Icon(symbol, size: 16, color: foreground)
        else
          _resourceIcon(label, colors),
        const SizedBox(width: 8),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ),
        ),
        if (picking)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Icon(
              selected! ? shad.LucideIcons.check : shad.LucideIcons.plus,
              size: 16,
              color: foreground,
            ),
          )
        else
          IconButton(
            key: Key('blocking-remove-${rule.kind}:${rule.id}'),
            tooltip: '${context.l10n.commonDelete} · $label',
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            onPressed: onPressed,
            icon: const Icon(shad.LucideIcons.x, size: 16),
            color: foreground,
          ),
      ],
    );
    final duration = AppMotion.duration(context, AppMotion.state);
    return TweenAnimationBuilder<double>(
      duration: duration,
      curve: AppMotion.curve,
      tween: Tween(begin: .96, end: 1),
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Material(
        animationDuration: duration,
        color: category ? colors.quickAddBackground(tone) : colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: category ? colors.quickAddBorder(tone) : colors.border,
          ),
        ),
        child: picking
            ? Semantics(
                selected: selected,
                button: true,
                child: InkWell(
                  onTap: onPressed,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: body,
                  ),
                ),
              )
            : body,
      ),
    );
  }

  Widget _resourceIcon(String label, AppThemePalette colors) {
    final key = label.toLowerCase().replaceFirst(RegExp(r'^www[.]'), '');
    if (const {
      'slack',
      'telegram',
      'discord',
      'twitch.tv',
      'youtube.com',
      'music.youtube.com',
    }.contains(key)) {
      return shad.SvgPicture.asset(
        'assets/branding/blocking/$key.svg',
        width: 16,
        height: 16,
      );
    }
    return Icon(
      rule.kind == 'app' ? shad.LucideIcons.appWindow : shad.LucideIcons.globe,
      size: 16,
      color: colors.secondaryText,
    );
  }
}
