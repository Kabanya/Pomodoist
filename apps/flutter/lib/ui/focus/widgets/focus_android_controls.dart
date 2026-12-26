import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show LucideIcons, ShadButton, ShadDialog, ShadInput, ShadSwitch;

import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/focus/view_models/android_protection_view_model.dart';

/// Android-only Focus controls for native application and website blocking.
class FocusAndroidControls extends ConsumerStatefulWidget {
  const FocusAndroidControls({super.key}) : _inSheet = false;
  const FocusAndroidControls.inSheet({super.key}) : _inSheet = true;

  final bool _inSheet;

  @override
  ConsumerState<FocusAndroidControls> createState() =>
      _FocusAndroidControlsState();
}

class _FocusAndroidControlsState extends ConsumerState<FocusAndroidControls> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(androidBlockingStatusProvider);
    if (status == null) return const SizedBox.shrink();
    final settings = ref.watch(androidProtectionViewModelProvider)!;
    final l10n = context.l10n;
    final sheet = widget._inSheet;
    final divider = Divider(height: 1, color: context.appColors.border);

    return Padding(
      padding: EdgeInsets.only(top: sheet ? 0 : 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: sheet
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        children: [
          _selection(
            switchKey: const Key('focus-block-distracting-apps'),
            icon: LucideIcons.appWindow,
            title: l10n.blockingApps,
            count: settings.packages.length,
            action: l10n.focusChooseBlockedApps,
            onEdit: () => _chooseApps(settings),
            switchLabel: l10n.focusBlockDistractingApps,
            value: settings.appsEnabled,
            onChanged: _setApps,
          ),
          if (sheet) divider else const SizedBox(height: 4),
          _selection(
            switchKey: const Key('focus-block-distracting-sites-android'),
            icon: sheet ? LucideIcons.globe : LucideIcons.settings,
            title: l10n.focusBlockingSites,
            count: settings.domains.length,
            action: l10n.focusWebsiteSettings,
            onEdit: () => _editSites(settings),
            switchLabel: l10n.focusBlockDistractingSites,
            value: settings.sitesEnabled,
            onChanged: _setSites,
          ),
          if (sheet && status == AndroidBlockingStatus.needsAccess) ...[
            divider,
            _AccessRow(onPressed: _busy ? null : _enableAccess),
          ] else if (status == AndroidBlockingStatus.needsAccess)
            _Status(
              l10n.focusAccessibilityRequired,
              action: l10n.focusAccessibilityEnable,
              onPressed: _busy ? null : _enableAccess,
            )
          else if (status == AndroidBlockingStatus.active)
            _Status(l10n.focusAccessibilityReady),
          if (_error case final error?) _Status(error, error: true),
        ],
      ),
    );
  }

  Widget _selection({
    required Key switchKey,
    required IconData icon,
    required String title,
    required int count,
    required String action,
    required VoidCallback onEdit,
    required String switchLabel,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final toggle = ShadSwitch(
      key: switchKey,
      value: value,
      enabled: !_busy,
      padding: const EdgeInsetsDirectional.fromSTEB(8, 14, 0, 14),
      duration: AppMotion.duration(context, AppMotion.state),
      label: widget._inSheet ? null : Text(switchLabel),
      onChanged: onChanged,
    );
    if (!widget._inSheet) {
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          toggle,
          _InlineAction(
            icon: icon,
            label: action,
            onPressed: _busy ? null : onEdit,
          ),
        ],
      );
    }

    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            enabled: !_busy,
            child: InkWell(
              onTap: _busy ? null : onEdit,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: colors.primaryText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        semanticsLabel: action,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.merge(AppTheme.monoTextStyle)
                          .copyWith(color: colors.secondaryText),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? LucideIcons.chevronLeft
                          : LucideIcons.chevronRight,
                      size: 18,
                      color: colors.secondaryText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Enlarge the switch target without intercepting taps on the list.
        MergeSemantics(
          child: Semantics(
            label: switchLabel,
            enabled: !_busy,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _busy ? null : () => onChanged(!value),
              child: SizedBox.square(
                dimension: 48,
                child: Center(child: toggle),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _setApps(bool value) => _perform(
    () => ref
        .read(androidProtectionViewModelProvider.notifier)
        .setAppsEnabled(value),
    context.l10n.focusAndroidSaveError,
  );

  Future<void> _setSites(bool value) => _perform(
    () => ref
        .read(androidProtectionViewModelProvider.notifier)
        .setSitesEnabled(value),
    context.l10n.focusAndroidSaveError,
  );

  Future<void> _enableAccess() => _perform(
    () => ref
        .read(androidProtectionViewModelProvider.notifier)
        .openAccessibilitySettings(),
    context.l10n.focusAccessibilityError,
  );

  Future<void> _chooseApps(AndroidProtectionSettings settings) =>
      _perform(() async {
        final model = ref.read(androidProtectionViewModelProvider.notifier);
        final apps = await model.installedApps();
        if (!mounted) return;
        final selected = await showDialog<Set<String>>(
          context: context,
          builder: (_) => _AppsDialog(apps: apps, selected: settings.packages),
        );
        if (selected != null && mounted) await model.setPackages(selected);
      }, context.l10n.focusAndroidSaveError);

  Future<void> _editSites(AndroidProtectionSettings settings) async {
    final domains = await showDialog<List<String>>(
      context: context,
      builder: (_) => _AndroidSitesDialog(domains: settings.domains),
    );
    if (domains == null || !mounted) return;
    await _perform(
      () => ref
          .read(androidProtectionViewModelProvider.notifier)
          .setDomains(domains),
      context.l10n.focusWebsiteSaveError,
    );
  }

  Future<void> _perform(
    Future<void> Function() action,
    String failureMessage,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object {
      if (mounted) setState(() => _error = failureMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _AppsDialog extends StatefulWidget {
  const _AppsDialog({required this.apps, required this.selected});

  final List<AndroidInstalledApp> apps;
  final Set<String> selected;

  @override
  State<_AppsDialog> createState() => _AppsDialogState();
}

class _AppsDialogState extends State<_AppsDialog> {
  late final _selected = {...widget.selected};
  late final _apps = [...widget.apps]
    ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      title: Text(l10n.focusChooseBlockedApps),
      description: Text(l10n.focusBlockedAppsDescription),
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ShadButton(
          key: const Key('focus-blocked-apps-save'),
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(l10n.commonSave),
        ),
      ],
      child: _apps.isEmpty
          ? Text(l10n.focusNoInstalledApps)
          : SizedBox(
              height: 420,
              child: Material(
                type: MaterialType.transparency,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _apps.length,
                  itemBuilder: (context, index) {
                    final app = _apps[index];
                    final package = app.package;
                    return CheckboxListTile(
                      key: Key('focus-blocked-app-$package'),
                      dense: true,
                      value: _selected.contains(package),
                      title: Text(app.label),
                      subtitle: Text(package),
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          _selected.add(package);
                        } else {
                          _selected.remove(package);
                        }
                      }),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

class _AndroidSitesDialog extends StatefulWidget {
  const _AndroidSitesDialog({required this.domains});

  final List<String> domains;

  @override
  State<_AndroidSitesDialog> createState() => _AndroidSitesDialogState();
}

class _AndroidSitesDialogState extends State<_AndroidSitesDialog> {
  late final _domains = TextEditingController(text: widget.domains.join('\n'));
  String? _error;

  @override
  void dispose() {
    _domains.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShadDialog(
      title: Text(l10n.focusBlockDistractingSites),
      description: Text(l10n.focusWebsiteLocalDescription),
      constraints: const BoxConstraints(maxWidth: 480),
      scrollable: true,
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ShadButton(
          key: const Key('focus-android-sites-save'),
          onPressed: _save,
          child: Text(l10n.commonSave),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.focusWebsiteDomainInstructions),
          const SizedBox(height: 8),
          ShadInput(
            controller: _domains,
            minLines: 4,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: context.appColors.error),
            ),
          ],
        ],
      ),
    );
  }

  void _save() {
    final entries = _domains.text
        .split('\n')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList();
    if (entries.any((entry) => normalizeDomain(entry) == null)) {
      setState(() => _error = context.l10n.focusWebsiteInvalidDomain);
      return;
    }
    Navigator.of(context).pop(entries);
  }
}

class _AccessRow extends StatelessWidget {
  const _AccessRow({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.circleAlert,
                size: 22,
                color: colors.secondaryText,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  l10n.focusBlockingNoAccess,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: colors.secondaryText),
                ),
              ),
            ],
          ),
          Tooltip(
            message: l10n.focusAccessibilityRequired,
            child: FilledButton(
              key: const Key('focus-enable-accessibility'),
              onPressed: onPressed,
              child: Text(l10n.focusBlockingAllow),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineAction extends StatelessWidget {
  const _InlineAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: 16),
    label: Text(label, textAlign: TextAlign.center),
    style: TextButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      foregroundColor: Theme.of(context).colorScheme.primary,
    ),
  );
}

class _Status extends StatelessWidget {
  const _Status(this.text, {this.action, this.onPressed, this.error = false});

  final String text;
  final String? action;
  final VoidCallback? onPressed;
  final bool error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: error
                ? context.appColors.error
                : context.appColors.secondaryText,
          ),
        ),
        if (action case final label?)
          OutlinedButton(
            key: const Key('focus-enable-accessibility'),
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(label, textAlign: TextAlign.center),
          ),
      ],
    ),
  );
}
