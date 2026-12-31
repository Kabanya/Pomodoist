import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/config/account_providers.dart';
import 'package:pomodoist/data/services/platform/native_link_coordinator.dart';
import 'package:pomodoist/domain/models/app_flavor.dart';
import 'package:pomodoist/domain/models/account/captcha_security.dart';

void main() {
  const fdroid = bool.fromEnvironment('POMODOIST_FDROID');
  const scheme = fdroid ? 'pomodoist-fdroid' : 'pomodoist';
  const other = fdroid ? 'pomodoist' : 'pomodoist-fdroid';

  test('Android distribution accepts only its own native callbacks', () {
    expect(
      AppFlavor.production.displayName,
      fdroid ? 'Pomodoist F-Droid' : 'Pomodoist',
    );
    expect(
      pomodoistLoginRedirectFor(isWeb: false, baseUri: Uri.base),
      '$scheme://login-callback',
    );
    for (final host in [
      'login-callback',
      'focus',
      'google-calendar-connected',
      'outlook-calendar-connected',
      'purchase-success',
    ]) {
      expect(
        nativeRouteForLink(Uri.parse('$scheme://$host')),
        isNotNull,
        reason: host,
      );
      expect(
        nativeRouteForLink(Uri.parse('$other://$host')),
        isNull,
        reason: host,
      );
    }
    expect(AppFlavor.staging.urlScheme, 'pomodoist-stg');
    expect(AppFlavor.development.urlScheme, 'pomodoist-dev');
  });

  test('Android distribution resolves to its own CAPTCHA callback', () {
    expect(
      AppFlavor.production.applicationId,
      fdroid ? 'com.finchforge.pomodoist.fdroid' : 'com.finchforge.pomodoist',
    );
    expect(
      pomodoistCaptchaCallbackTarget.toString(),
      fdroid
          ? 'pomodoist-fdroid://captcha-callback'
          : 'pomodoist://captcha-callback',
    );
    expect(isExactCaptchaReturnTarget('pomodoist://captcha-callback'), !fdroid);
    expect(
      isExactCaptchaReturnTarget('pomodoist-fdroid://captcha-callback'),
      fdroid,
    );
  });
}
