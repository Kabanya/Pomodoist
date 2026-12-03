import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show LucideIcons, ShadButton, ShadDialog, ShadInput, ShadSwitch;

import 'package:pomodoist/config/android_protection_dependencies.dart';
import 'package:pomodoist/config/distraction_dependencies.dart';
import 'package:pomodoist/data/services/platform/distraction_native_gateway.dart';
import 'package:pomodoist/domain/models/distractions/android_protection_settings.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';

/// Android-only Focus controls for native application and website blocking.
class FocusAndroidControls extends ConsumerStatefulWidget {
  const FocusAndroidControls({super.key});

  @override
  ConsumerState<FocusAndroidControls> createState() =>
      _FocusAndroidControlsState();
}

class _FocusAndroidControlsState extends ConsumerState<FocusAndroidControls> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    if (!androidDistractionsAvailable) return const SizedBox.shrink();
    final settings = ref.watch(androidProtectionViewModelProvider);
    if (settings == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final access = ref.watch(accessibilityEnabledProvider);
    final enabled = access.value == true;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ShadSwitch(
                  key: const Key('focus-block-distracting-apps'),
                  value: settings.appsEnabled,
                  enabled: !_busy,
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 14, 0, 14),
                  duration: AppMotion.duration(context, AppMotion.state),
                  label: Text(l10n.focusBlockDistractingApps),
                  onChanged: (value) => unawaited(_setApps(value)),
                ),
                ShadButton.ghost(
                  height: 44,
                  onPressed: _busy
                      ? null
                      : () => unawaited(_chooseApps(settings)),
                  leading: const Icon(LucideIcons.appWindow, size: 16),
                  child: Text(l10n.focusChooseBlockedApps),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ShadSwitch(
                  key: const Key('focus-block-distracting-sites-android'),
                  value: settings.sitesEnabled,
                  enabled: !_busy,
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 14, 0, 14),
                  duration: AppMotion.duration(context, AppMotion.state),
                  label: Text(l10n.focusBlockDistractingSites),
                  onChanged: (value) => unawaited(_setSites(value)),
                ),
                ShadButton.ghost(
                  height: 44,
                  onPressed: _busy
                      ? null
                      : () => unawaited(_editSites(settings)),
                  leading: const Icon(LucideIcons.settings, size: 16),
                  child: Text(l10n.focusWebsiteSettings),
                ),
              ],
            ),
            if (settings.appsEnabled || settings.sitesEnabled) ...[
              if (!access.isLoading && !enabled)
                _Status(
                  l10n.focusAccessibilityRequired,
                  action: l10n.focusAccessibilityEnable,
                  onPressed: _busy ? null : () => unawaited(_enableAccess()),
                )
              else if (enabled)
                _Status(l10n.focusAccessibilityReady),
            ],
            if (_error case final error?) _Status(error, error: true),
          ],
        ),
      ),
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

  Future<void> _enableAccess() => _perform(() async {
    final coordinator = await ref.read(protectionCoordinatorProvider.future);
    final opened =
        await coordinator?.native.openAccessibilitySettings() ?? false;
    if (!opened) throw StateError('Accessibility settings unavailable.');
    ref.invalidate(accessibilityEnabledProvider);
  }, context.l10n.focusAccessibilityError);

  Future<void> _chooseApps(AndroidProtectionSettings settings) async {
    final coordinator = await ref.read(protectionCoordinatorProvider.future);
    final apps = await coordinator?.native.installedApps() ?? const [];
    if (!mounted) return;
    final selected = await showDialog<Set<String>>(
      context: context,
      builder: (_) => _AppsDialog(apps: apps, selected: settings.packages),
    );
    if (selected == null || !mounted) return;
    await _perform(
      () => ref
          .read(androidProtectionViewModelProvider.notifier)
          .setPackages(selected),
      context.l10n.focusAndroidSaveError,
    );
  }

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

  final List<DistractionNativeApp> apps;
  final Set<String> selected;

  @override
  State<_AppsDialog> createState() => _AppsDialogState();
}

class _AppsDialogState extends State<_AppsDialog> {
  late final _selected = {...widget.selected};
  late final _apps = [...widget.apps]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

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
                    final package = app.id.substring('android:'.length);
                    return CheckboxListTile(
                      key: Key('focus-blocked-app-${app.id}'),
                      dense: true,
                      value: _selected.contains(package),
                      title: Text(app.name),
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
          ShadButton.outline(
            key: const Key('focus-enable-accessibility'),
            height: 36,
            onPressed: onPressed,
            child: Text(label),
          ),
      ],
    ),
  );
}
