import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:pomodoist/domain/models/account/account_auth_failure.dart';
import 'package:pomodoist/domain/models/account/captcha_security.dart';
import 'package:pomodoist/domain/models/app_flavor.dart';

typedef NativeLinkClock = DateTime Function();
typedef NativeRouteSink = void Function(String location);
typedef NativeLinkExpirySchedule =
    CaptchaTimeoutCancel Function(Duration timeout, void Function() callback);

final class NativeLinkCoordinator {
  NativeLinkCoordinator({
    required Future<Uri?> Function() loadInitialLink,
    required Stream<Uri> Function() loadLinkStream,
    FutureOr<void> Function()? disposeLinkSource,
    NativeLinkClock? now,
    NativeLinkExpirySchedule? scheduleFingerprintExpiry,
    this.duplicateWindow = const Duration(seconds: 2),
  }) : _loadInitialLink = loadInitialLink,
       _loadLinkStream = loadLinkStream,
       _disposeLinkSource = disposeLinkSource,
       _now = now ?? DateTime.now,
       _scheduleFingerprintExpiry =
           scheduleFingerprintExpiry ?? _scheduleNativeLinkExpiry;

  final Future<Uri?> Function() _loadInitialLink;
  final Stream<Uri> Function() _loadLinkStream;
  final FutureOr<void> Function()? _disposeLinkSource;
  final NativeLinkClock _now;
  final NativeLinkExpirySchedule _scheduleFingerprintExpiry;
  final Duration duplicateWindow;
  final StreamController<Uri> _captchaController =
      StreamController<Uri>.broadcast();
  StreamSubscription<Uri>? _subscription;
  NativeRouteSink? _routeSink;
  String? _pendingRoute;
  int _routeSinkGeneration = 0;
  String? _lastFingerprintDigest;
  DateTime? _lastHandledAt;
  CaptchaTimeoutCancel? _cancelFingerprintExpiry;
  int _fingerprintGeneration = 0;
  bool _prepared = false;
  bool _started = false;
  bool _disposed = false;

  Stream<Uri> get captchaCallbacks => _captchaController.stream;

  Future<void> prepare() async {
    if (_prepared || _disposed) return;
    _prepared = true;
    try {
      final initialLink = await _loadInitialLink();
      if (initialLink != null) _dispatch(initialLink);
    } on Object {
      // Initial link failures must not expose link contents through diagnostics.
    }
  }

  Future<void> start() async {
    if (_started || _disposed) return;
    if (!_prepared) {
      throw StateError('NativeLinkCoordinator.prepare must run first');
    }
    final subscription = _loadLinkStream().listen(
      _dispatch,
      onError: (Object error, StackTrace stackTrace) {},
    );
    _subscription = subscription;
    _started = true;
  }

  void Function() attachRouteSink(NativeRouteSink sink) {
    if (_disposed) return () {};
    final generation = ++_routeSinkGeneration;
    _routeSink = sink;
    final pendingRoute = _pendingRoute;
    _pendingRoute = null;
    if (pendingRoute != null) _deliverRoute(pendingRoute);
    return () {
      if (_routeSinkGeneration == generation) _routeSink = null;
    };
  }

  void _dispatch(Uri uri) {
    if (_disposed || _isDuplicate(uri)) return;
    if (isExactCaptchaCallbackUri(uri)) {
      _captchaController.add(uri);
      return;
    }
    final route = nativeRouteForLink(uri);
    if (route == null) return;
    _openRoute(route);
  }

  void returnToFocus() => _openRoute('/focus');

  void _openRoute(String route) {
    if (_disposed) return;
    if (_routeSink == null) {
      _pendingRoute = route;
    } else {
      _deliverRoute(route);
    }
  }

  bool _isDuplicate(Uri uri) {
    final now = _now();
    final fingerprint = nativeLinkFingerprint(uri);
    final lastHandledAt = _lastHandledAt;
    if (_lastFingerprintDigest == fingerprint &&
        lastHandledAt != null &&
        now.difference(lastHandledAt) <= duplicateWindow) {
      return true;
    }
    _clearFingerprint();
    _lastFingerprintDigest = fingerprint;
    _lastHandledAt = now;
    final generation = ++_fingerprintGeneration;
    _cancelFingerprintExpiry = _scheduleFingerprintExpiry(duplicateWindow, () {
      if (_disposed || generation != _fingerprintGeneration) return;
      _lastFingerprintDigest = null;
      _lastHandledAt = null;
      _cancelFingerprintExpiry = null;
    });
    return false;
  }

  void _clearFingerprint() {
    _fingerprintGeneration += 1;
    _cancelFingerprintExpiry?.call();
    _cancelFingerprintExpiry = null;
    _lastFingerprintDigest = null;
    _lastHandledAt = null;
  }

  void _deliverRoute(String route) {
    try {
      _routeSink?.call(route);
    } on Object {
      // Native link handling must not expose link contents through diagnostics.
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _routeSink = null;
    _pendingRoute = null;
    _clearFingerprint();
    await _subscription?.cancel();
    _subscription = null;
    await _disposeLinkSource?.call();
    await _captchaController.close();
  }
}

String nativeLinkFingerprint(Uri uri) {
  return sha256.convert(utf8.encode(uri.toString())).toString();
}

CaptchaTimeoutCancel _scheduleNativeLinkExpiry(
  Duration timeout,
  void Function() callback,
) {
  final timer = Timer(timeout, callback);
  return timer.cancel;
}

String? nativeRouteForLink(Uri uri) {
  if (uri.scheme == appFlavor.urlScheme && uri.host == 'widget') {
    return appleWidgetRoute(uri);
  }
  if (_isExactFocusLink(uri)) return '/focus';
  if (_isExactGoogleCalendarConnectedLink(uri)) {
    return '/integrations/google-calendar';
  }
  if (_isExactCalendarConnectedLink(uri, 'outlook')) {
    return '/integrations/outlook-calendar';
  }
  if (_isExactPurchaseSuccessLink(uri)) {
    return '/purchase-success?source=stripe';
  }
  if (!_isLoginCallbackLink(uri)) return null;
  final recoveryLocation = passwordRecoveryCallbackLocation(uri);
  if (recoveryLocation != null) return recoveryLocation;
  final callbackReturnTo = accountAuthCallbackReturnTo(uri);
  final returnTo = callbackReturnTo != null
      ? _safeNativeReturnTo(callbackReturnTo)
      : '/settings';
  final authFailure = safeAccountAuthCallbackFailureValue(uri);
  return Uri(
    path: '/login-callback',
    queryParameters: {'returnTo': returnTo, 'authFailure': ?authFailure},
  ).toString();
}

String? appleWidgetRoute(Uri uri) {
  if (uri.scheme != appFlavor.urlScheme ||
      uri.host != 'widget' ||
      uri.path.isNotEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      uri.hasFragment ||
      uri.queryParametersAll.entries.any(
        (entry) =>
            !const {'screen', 'task'}.contains(entry.key) ||
            entry.value.length != 1,
      )) {
    return null;
  }
  final path = switch (uri.queryParameters['screen']) {
    'tasks' || 'day' => '/today',
    'habits' => '/habits',
    'progress' => '/reports',
    _ => null,
  };
  if (path == null) return null;
  final task = uri.queryParameters['task'];
  if (path != '/today' || task == null || task.isEmpty) return path;
  return Uri(path: path, queryParameters: {'task': task}).toString();
}

bool _isExactGoogleCalendarConnectedLink(Uri uri) =>
    _isExactCalendarConnectedLink(uri, 'google');

bool _isExactCalendarConnectedLink(Uri uri, String provider) {
  return uri.scheme == appFlavor.urlScheme &&
      uri.host == '$provider-calendar-connected' &&
      uri.path.isEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasPort &&
      !uri.hasQuery &&
      !uri.hasFragment;
}

bool _isExactPurchaseSuccessLink(Uri uri) {
  return uri.scheme == appFlavor.urlScheme &&
      uri.host == 'purchase-success' &&
      uri.path.isEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasPort &&
      !uri.hasQuery &&
      !uri.hasFragment;
}

bool _isExactFocusLink(Uri uri) {
  return uri.scheme == appFlavor.urlScheme &&
      uri.host == 'focus' &&
      uri.path.isEmpty &&
      uri.userInfo.isEmpty &&
      !uri.hasPort &&
      !uri.hasQuery &&
      !uri.hasFragment;
}

bool _isLoginCallbackLink(Uri uri) {
  return uri.scheme == appFlavor.urlScheme &&
      uri.host == 'login-callback' &&
      (uri.path.isEmpty || uri.path == '/') &&
      uri.userInfo.isEmpty &&
      !uri.hasPort;
}

String _safeNativeReturnTo(String value) {
  if (!value.startsWith('/') || value.startsWith('//')) return '/settings';
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.hasScheme ||
      uri.host.isNotEmpty ||
      uri.path == '/login-callback' ||
      uri.hasFragment) {
    return '/settings';
  }
  return uri.toString();
}
