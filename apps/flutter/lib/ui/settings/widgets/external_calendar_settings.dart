import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pomodoist/ui/core/localization/app_l10n.dart';
import 'package:pomodoist/ui/core/themes/app_theme.dart';
import 'package:pomodoist/ui/settings/widgets/settings_components.dart';
import 'package:pomodoist/ui/tasks/view_models/external_calendar_view_model.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadButton, ShadInput;

class ExternalCalendarSettings extends ConsumerStatefulWidget {
  const ExternalCalendarSettings({super.key});
  @override
  ConsumerState<ExternalCalendarSettings> createState() =>
      _ExternalCalendarSettingsState();
}

class _ExternalCalendarSettingsState
    extends ConsumerState<ExternalCalendarSettings> {
  final _name = TextEditingController();
  final _url = TextEditingController();
  final _user = TextEditingController();
  final _password = TextEditingController();
  ExternalCalendarKind? _kind;
  List<ExternalCalendar>? _device;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final field in [_name, _url, _user, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  void _reset() {
    for (final field in [_name, _url, _user, _password]) {
      field.clear();
    }
    _error = null;
    _device = null;
    _kind = null;
  }

  Future<void> _select(ExternalCalendarKind kind) async {
    setState(() {
      _reset();
      _kind = kind;
      _busy = kind == ExternalCalendarKind.android;
    });
    if (!_busy) return;
    try {
      final rows = await ref
          .read(externalCalendarsProvider.notifier)
          .deviceCalendars();
      if (mounted) _device = rows;
    } catch (_) {
      if (mounted) _error = context.l10n.externalDeviceError;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(ExternalCalendar source, {bool remove = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(externalCalendarsProvider.notifier)
          .changeSource(source, remove: remove);
      if (mounted) _reset();
    } catch (_) {
      if (mounted) {
        _error = remove
            ? context.l10n.calendarSaveFailed
            : context.l10n.externalReadError;
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final sources = ref.watch(externalCalendarsProvider);
    final labels = {
      ExternalCalendarKind.feed: 'iCal (.ics)',
      ExternalCalendarKind.calDav: 'CalDAV · Nextcloud',
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ExternalCalendarKind.android: 'Android · DAVx⁵',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsRow(
          title: t.externalCalendars,
          subtitle: kIsWeb ? t.externalCalendarWeb : t.externalCalendarHint,
          control: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in labels.entries)
                ShadButton.outline(
                  enabled: !_busy && sources.hasValue,
                  onPressed: () => _select(entry.key),
                  child: Text(entry.value),
                ),
            ],
          ),
        ),
        if (_busy || sources.isLoading) const LinearProgressIndicator(),
        if (sources.hasError)
          TextButton(
            onPressed: () => ref.invalidate(externalCalendarsProvider),
            child: Text(t.commonRetry),
          ),
        for (final source
            in sources.asData?.value ?? const <ExternalCalendar>[])
          SettingsRow(
            title: source.name,
            subtitle: labels[source.kind],
            control: ShadButton.outline(
              enabled: !_busy && _kind == null,
              onPressed: () => _save(source, remove: true),
              child: Text(t.disconnect),
            ),
          ),
        if (_kind != null) ...[
          Text(labels[_kind]!, style: Theme.of(context).textTheme.titleSmall),
          if (_kind == ExternalCalendarKind.android) ...[
            if (_device?.isEmpty == true) Text(t.externalDeviceError),
            for (final source in _device ?? const <ExternalCalendar>[])
              SettingsRow(
                title: source.name,
                control: ShadButton.outline(
                  enabled: !_busy,
                  onPressed: () => _save(source),
                  child: Text(t.commonAdd),
                ),
              ),
          ] else ...[
            const SizedBox(height: 8),
            ShadInput(
              controller: _name,
              enabled: !_busy,
              placeholder: Text(t.externalName),
            ),
            const SizedBox(height: 8),
            ShadInput(
              controller: _url,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableSuggestions: false,
              placeholder: Text(
                _kind == ExternalCalendarKind.feed
                    ? 'https://…/calendar.ics'
                    : 'https://…/remote.php/dav/calendars/user/calendar/',
              ),
            ),
            if (_kind == ExternalCalendarKind.calDav) ...[
              const SizedBox(height: 8),
              ShadInput(
                controller: _user,
                enabled: !_busy,
                autocorrect: false,
                placeholder: Text(t.externalUsername),
              ),
              const SizedBox(height: 8),
              ShadInput(
                controller: _password,
                enabled: !_busy,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                placeholder: Text(t.externalPassword),
              ),
            ],
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton.outline(
                enabled: !_busy,
                onPressed: () => setState(_reset),
                child: Text(t.commonCancel),
              ),
              if (_kind != ExternalCalendarKind.android)
                ShadButton(
                  enabled: !_busy,
                  onPressed: () {
                    final url = _url.text.trim();
                    final name = _name.text.trim();
                    _save(
                      ExternalCalendar(
                        _kind!,
                        name.isEmpty ? (Uri.tryParse(url)?.host ?? '') : name,
                        url,
                        username: _user.text.trim(),
                        password: _password.text,
                      ),
                    );
                  },
                  child: Text(t.commonAdd),
                ),
            ],
          ),
        ],
        if (_error != null)
          Text(
            _error!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.appColors.error),
          ),
      ],
    );
  }
}
