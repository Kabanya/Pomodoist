#!/usr/bin/env python3
"""Check the unsigned F-Droid artifact using Android SDK tools and the ZIP contents."""
import os
from pathlib import Path
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[2]
ANDROID = '{http://schemas.android.com/apk/res/android}'
CALLBACKS = {'login-callback', 'captcha-callback', 'google-calendar-connected',
             'outlook-calendar-connected', 'focus', 'purchase-success'}


def check_manifest(xml: str, version: str) -> None:
    manifest = ET.fromstring(xml)
    name, code = version.rsplit('+', 1)
    if (manifest.get('package') != 'com.finchforge.pomodoist.fdroid'
            or manifest.get(ANDROID + 'versionName') != name
            or manifest.get(ANDROID + 'versionCode') != code):
        raise ValueError(f'Expected the F-Droid package at {version}')
    app = manifest.find('application')
    if app is None or app.get(ANDROID + 'label') != 'Pomodoist F-Droid' or app.get(ANDROID + 'debuggable') == 'true':
        raise ValueError('Expected a non-debuggable Pomodoist F-Droid application')
    if 'com.android.vending.BILLING' in xml or 'io.sentry.' in xml:
        raise ValueError('Unexpected Play Billing permission or Sentry component')
    links = {(item.get(ANDROID + 'scheme'), item.get(ANDROID + 'host'))
             for item in app.findall('./*/intent-filter/data')}
    if links != {('pomodoist-fdroid', host) for host in CALLBACKS}:
        raise ValueError(f'Unexpected Android callback registrations: {links}')


def check_files(names: list[str]) -> None:
    for name in names:
        if (name.startswith('assets/flutter_assets/assets/pomo/model/')
                or re.match(r'lib/[^/]+/lib(?:sentry|filament|thermion)', name)
                or re.fullmatch(r'META-INF/[^/]+\.(?:RSA|DSA|EC|SF)', name, re.I)):
            raise ValueError(f'Unexpected APK entry: {name}')
    abis = {name.split('/')[1] for name in names if name.startswith('lib/') and name.endswith('/libapp.so')}
    if not abis or any(f'lib/{abi}/libsqlite3.so' not in names for abi in abis):
        raise ValueError('Missing app or SQLite native library')


def main(apk: Path) -> None:
    sdk = Path(os.environ.get('ANDROID_HOME') or os.environ['ANDROID_SDK_ROOT'])
    analyzer = next(sdk.glob('cmdline-tools/*/bin/apkanalyzer'), None)
    if not analyzer:
        sys.exit('Install the Android SDK command-line tools for apkanalyzer.')
    version = next(line.split()[1] for line in (ROOT / 'apps/flutter/pubspec.yaml').read_text().splitlines()
                   if line.startswith('version:'))
    xml = subprocess.check_output([analyzer, 'manifest', 'print', apk], text=True)
    check_manifest(xml, version)
    with zipfile.ZipFile(apk) as archive:
        check_files(archive.namelist())
    result = subprocess.run([sdk / 'build-tools/36.0.0/apksigner', 'verify', apk],
                            text=True, capture_output=True)
    # A missing SDK, broken JVM or malformed signature must never count as a pass.
    if result.returncode != 1 or 'ERROR: Missing META-INF/MANIFEST.MF' not in result.stderr:
        sys.exit(f'Expected an unsigned APK. apksigner returned {result.returncode}: {result.stderr}')
    print(f'Verified unsigned Pomodoist F-Droid {version} and its Android callbacks.')


if __name__ == '__main__':
    main(Path(sys.argv[1]))
