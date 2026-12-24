"""Contracts for the isolated F-Droid dependency manifest."""
import contextlib
import io
import re
from unittest.mock import patch
from pathlib import Path
import unittest

import render_fdroid_metadata
from verify_fdroid import check_files, check_manifest
from prepare_fdroid import fdroid_lock, fdroid_pubspec, patch_purchase_source, without_android_plugin

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / 'apps/flutter'


class FDroidDependenciesTest(unittest.TestCase):
    def test_fdroid_manifest_uses_local_purchase_adapter_and_source_sqlite(self):
        manifest = fdroid_pubspec((APP / 'pubspec.yaml').read_text())
        self.assertIn('    path: third_party/fdroid/in_app_purchase', manifest)
        self.assertNotIn('in_app_purchase: ^', manifest)
        self.assertIn('      path: third_party/fdroid/sqlite/sqlite3.c', manifest)
        self.assertIn('    path: third_party/fdroid/thermion_flutter', manifest)
        self.assertIn('    path: third_party/fdroid/sentry_flutter', manifest)
        self.assertIn('      skip_native_build: true', manifest)
        self.assertNotIn('assets/pomo/model/', manifest)
        self.assertIn('assets/pomo/greeting-still.webp', manifest)

    def test_lock_repoints_adapters_and_removes_only_the_play_plugin(self):
        original = (APP / 'pubspec.lock').read_text()
        updated, _ = fdroid_lock(original)
        self.assertNotIn('in_app_purchase_android:', updated)
        self.assertRegex(updated, r'in_app_purchase:\n(?:.*\n){4}    source: path')
        # Compare all other dependency entries, including their hashes.
        def other_packages(lock):
            return re.sub(
                r'^  (?:in_app_purchase(?:_android)?|thermion_flutter|sentry_flutter):\n(?:^    .*\n)+', '', lock,
                flags=re.MULTILINE,
            )
        self.assertEqual(other_packages(updated), other_packages(original))

    def test_sentry_overlay_removes_only_android_and_detects_plugin_drift(self):
        ios = '      ios:\n        pluginClass: SentryFlutterPlugin\n'
        spec = '      android:\n        pluginClass: SentryFlutterPlugin\n        package: io.sentry.flutter\n' + ios
        self.assertEqual(without_android_plugin('sentry_flutter', spec), ios)
        with self.assertRaises(ValueError):
            without_android_plugin('sentry_flutter', ios)

    def test_patch_keeps_storekit_and_rejects_native_android_purchases(self):
        manifest = (
            '    platforms:\n      android:\n'
            '        default_package: in_app_purchase_android\n'
            '      ios:\n        default_package: in_app_purchase_storekit\n'
            'dependencies:\n  in_app_purchase_android: ^0.5.0\n'
        )
        source = (
            "import 'package:in_app_purchase_android/in_app_purchase_android.dart';\n"
            '      InAppPurchaseAndroidPlatform.registerPlatform();\n'
            '      InAppPurchaseStoreKitPlatform.registerPlatform();\n'
        )
        standalone_manifest, standalone_source = patch_purchase_source(manifest, source)
        self.assertNotIn('in_app_purchase_android', standalone_manifest)
        self.assertIn('default_package: in_app_purchase_storekit', standalone_manifest)
        self.assertNotIn('InAppPurchaseAndroidPlatform', standalone_source)
        self.assertIn('throw UnsupportedError(', standalone_source)
        self.assertIn('InAppPurchaseStoreKitPlatform.registerPlatform();', standalone_source)


class FDroidRecipeTest(unittest.TestCase):
    def render(self, version, *args):
        commit = 'a' * 40
        source = [commit, f'version: {version}', '{"flutter":"3.47.0"}',
                  (ROOT / 'tool/android/fdroid-metadata.yml.in').read_text()]
        with patch.object(render_fdroid_metadata, 'git', side_effect=source), \
                patch('sys.argv', ['render_fdroid_metadata.py', *args]), \
                contextlib.redirect_stdout(io.StringIO()) as output, \
                contextlib.redirect_stderr(io.StringIO()):
            render_fdroid_metadata.main()
        return output.getvalue()

    def test_test_recipe_preserves_release_candidate_version_and_revision(self):
        recipe = self.render('1.2.1-rc.5+140', '--test', 'HEAD')
        self.assertIn('versionName: 1.2.1-rc.5', recipe)
        self.assertIn('versionCode: 140', recipe)
        self.assertIn('commit: ' + 'a' * 40, recipe)
        self.assertIn('flutter@3.47.0', recipe)
        self.assertIn('POMODOIST_RELEASE=$$COMMIT$$', recipe)

    def test_submission_requires_matching_stable_tag(self):
        self.assertIn('CurrentVersion: 1.2.1\n', self.render('1.2.1+141', 'v1.2.1'))
        for source, tag in [('1.2.1-rc.5+140', 'v1.2.1'), ('1.2.1+141', 'v1.2.0'),
                            ('1.2.1-rc.5+140', 'v1.2.1-rc.5'), ('1.2.1+141', 'HEAD')]:
            with self.subTest(source=source, tag=tag), self.assertRaises(SystemExit):
                self.render(source, tag)


class FDroidArtifactTest(unittest.TestCase):
    def test_manifest_rejects_mixed_channels_and_unwanted_components(self):
        data = ''.join(f'<data android:scheme="pomodoist-fdroid" android:host="{host}"/>'
                       for host in ('login-callback', 'captcha-callback', 'focus', 'purchase-success',
                                    'google-calendar-connected', 'outlook-calendar-connected'))
        xml = f"""<manifest xmlns:android="http://schemas.android.com/apk/res/android"
            package="com.finchforge.pomodoist.fdroid" android:versionName="1.2.1-rc.5" android:versionCode="140">
            <application android:label="Pomodoist F-Droid">
              <activity><intent-filter>{data}</intent-filter></activity>
            </application></manifest>"""
        check_manifest(xml, '1.2.1-rc.5+140')
        for change in (xml.replace('pomodoist-fdroid', 'pomodoist', 1),
                       xml.replace('140', '141'), xml.replace('fdroid"', 'prod"'),
                       xml.replace('<application ', '<application android:debuggable="true" '),
                       xml.replace('<activity>', '<provider android:name="io.sentry.Provider"/><activity>'),
                       xml.replace('<application ', '<uses-permission android:name="com.android.vending.BILLING"/><application ')):
            with self.assertRaises(ValueError):
                check_manifest(change, '1.2.1-rc.5+140')

    def test_apk_requires_sqlite_and_excludes_native_sdks_and_desktop_assets(self):
        files = ['lib/arm64-v8a/libapp.so', 'lib/arm64-v8a/libsqlite3.so']
        check_files(files)
        for extra in ('lib/arm64-v8a/libsentry-android.so', 'lib/x86_64/libapp.so',
                      'assets/flutter_assets/assets/pomo/model/pomo.glb.gz',
                      'lib/arm64-v8a/libfilament.so', 'META-INF/RELEASE.RSA'):
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                check_files([*files, extra])
