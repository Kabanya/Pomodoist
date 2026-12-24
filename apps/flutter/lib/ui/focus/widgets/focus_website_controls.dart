import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/domain/models/distractions/distraction_models.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_motion.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/focus/view_models/focus_website_view_model.dart';
import 'package:pomodoist/ui/focus/widgets/focus_blocking_details.dart';
import 'package:shadcn_ui/shadcn_ui.dart'
    show
        LucideIcons,
        ShadButton,
        ShadDialog,
        ShadInput,
        ShadSwitch,
        showShadDialog;

class FocusWebsiteControls extends ConsumerStatefulWidget {
  const FocusWebsiteControls({this.minimal = false, super.key});

  final bool minimal;

  @override
  ConsumerState<FocusWebsiteControls> createState() =>
      _FocusWebsiteControlsState();
}

class _FocusWebsiteControlsState extends ConsumerState<FocusWebsiteControls> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(focusWebsiteViewModelProvider);
    if (settings == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final locked = settings.enabled && !settings.canTurnOff;
    final browsers = settings.browsers;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: FocusBlockingDetails(
          minimal: widget.minimal,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                ShadSwitch(
                  key: const Key('focus-block-distracting-sites'),
                  value: settings.enabled,
                  enabled: !_busy && !locked,
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 14, 0, 14),
                  duration: AppMotion.duration(context, AppMotion.state),
                  label: Text(l10n.focusBlockDistractingSites),
                  onChanged: (value) => unawaited(_setEnabled(value)),
                ),
                ShadButton.ghost(
                  height: 44,
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          showShadDialog<void>(
                            context: context,
                            builder: (_) =>
                                _WebsiteDialog(domains: settings.domains),
                          ),
                        ),
                  leading: const Icon(LucideIcons.settings, size: 16),
                  child: Text(l10n.focusWebsiteSettings),
                ),
                if (settings.enabled && browsers.isEmpty && settings.canConnect)
                  ShadButton.ghost(
                    height: 44,
                    onPressed: _busy
                        ? null
                        : () => unawaited(
                            _perform(
                              ref
                                  .read(focusWebsiteViewModelProvider.notifier)
                                  .connectBrowser,
                              () => l10n.focusWebsiteSetupError,
                            ),
                          ),
                    child: Text(l10n.focusWebsiteConnectBrowser),
                  ),
              ],
            ),
            if (locked) _WebsiteStatusText(l10n.focusWebsiteStrictLocked),
            if (settings.enabled && browsers.isEmpty)
              _WebsiteStatusText(
                settings.canConnect
                    ? l10n.focusWebsiteBrowserRequired
                    : l10n.focusWebsiteSetupError,
              ),
            if (browsers.isNotEmpty) _BrowserStatuses(browsers: browsers),
            if (_error case final error?)
              _WebsiteStatusText(error, error: true),
          ],
        ),
      ),
    );
  }

  Future<void> _setEnabled(bool enabled) {
    final l10n = context.l10n;
    return _perform(
      () =>
          ref.read(focusWebsiteViewModelProvider.notifier).setEnabled(enabled),
      () => enabled && ref.read(focusWebsiteViewModelProvider)?.enabled == true
          ? l10n.focusWebsiteSetupError
          : l10n.focusWebsiteSaveError,
    );
  }

  Future<void> _perform(
    Future<void> Function() action,
    String Function() failureMessage,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object {
      if (mounted) setState(() => _error = failureMessage());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _WebsiteDialog extends ConsumerStatefulWidget {
  const _WebsiteDialog({required this.domains});

  final List<String> domains;

  @override
  ConsumerState<_WebsiteDialog> createState() => _WebsiteDialogState();
}

class _WebsiteDialogState extends ConsumerState<_WebsiteDialog> {
  late final _domains = TextEditingController(text: widget.domains.join('\n'));
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _domains.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(focusWebsiteViewModelProvider);
    final viewModel = ref.read(focusWebsiteViewModelProvider.notifier);
    return ShadDialog(
      title: Text(l10n.focusBlockDistractingSites),
      description: Text(l10n.focusWebsiteLocalDescription),
      constraints: const BoxConstraints(maxWidth: 480),
      scrollable: true,
      actions: [
        ShadButton.outline(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ShadButton(
          onPressed: _busy || state == null ? null : () => unawaited(_save()),
          child: Text(l10n.commonSave),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.focusWebsiteDomainInstructions),
          const SizedBox(height: 8),
          Semantics(
            label: l10n.focusWebsiteSettings,
            child: ShadInput(
              controller: _domains,
              enabled: !_busy,
              minLines: 4,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ),
          const SizedBox(height: 12),
          _BrowserStatuses(
            browsers: state?.browsers ?? const [],
            alignment: WrapAlignment.start,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ShadButton.outline(
                onPressed: _busy || state?.canConnect != true
                    ? null
                    : () => unawaited(_openSetup(viewModel.connectBrowser)),
                child: Text(l10n.focusWebsiteConnectBrowser),
              ),
              if (state?.supportsSafariSetup == true)
                ShadButton.outline(
                  onPressed: _busy
                      ? null
                      : () =>
                            unawaited(_openSetup(viewModel.openSafariSettings)),
                  child: Text(l10n.focusWebsiteSafariSettings),
                ),
            ],
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            _WebsiteStatusText(error, error: true),
          ],
        ],
      ),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final domains = _domains.text
        .split('\n')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList();
    if (domains.any((entry) => normalizeDomain(entry) == null)) {
      setState(() => _error = l10n.focusWebsiteInvalidDomain);
      return;
    }
    await _perform(() async {
      await ref
          .read(focusWebsiteViewModelProvider.notifier)
          .setDomains(domains);
      if (mounted) Navigator.of(context).pop();
    }, l10n.focusWebsiteSaveError);
  }

  Future<void> _openSetup(Future<void> Function() launch) =>
      _perform(launch, context.l10n.focusWebsiteSetupError);

  Future<void> _perform(Future<void> Function() action, String error) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _WebsiteStatusText extends StatelessWidget {
  const _WebsiteStatusText(this.text, {this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: error ? context.appColors.error : context.appColors.secondaryText,
    ),
  );
}

class _BrowserStatuses extends StatelessWidget {
  const _BrowserStatuses({
    required this.browsers,
    this.alignment = WrapAlignment.center,
  });

  final List<({String name, bool applied})> browsers;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    if (browsers.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        alignment: alignment,
        spacing: 12,
        runSpacing: 4,
        children: [
          for (final browser in browsers)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  browser.applied ? LucideIcons.shieldCheck : LucideIcons.link,
                  color: browser.applied
                      ? context.appColors.primaryText
                      : context.appColors.secondaryText,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: _WebsiteStatusText(
                    browser.applied
                        ? l10n.focusWebsiteApplied(browser.name)
                        : l10n.focusWebsiteConnected(browser.name),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
