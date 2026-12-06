#!/usr/bin/env python3
"""Package the desktop-paired Pomodoist Focus browser extension."""

import argparse
import json
import os
from pathlib import Path
import re
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile


EXTENSION = Path(__file__).resolve().parent
REPO = EXTENSION.parents[1]
FLUTTER = REPO / "apps/flutter"
STORES = ("chrome", "edge", "firefox")
WEBSITES = ["http://*/*", "https://*/*"]
BLOCK_PAGE = ["blocked.html", "blocked.css", "focus-still.webp", "src/blocked.js", "src/i18n.js"]
SCRIPTS = ["src/browser-focus.js", "src/browser-pair.js", "src/guard.js", "src/protection.js"]
FLAVORS = {"production": "", "staging": " (Staging)", "development": " (Development)"}


def app_version(version=None):
    if version is None:
        pubspec = (FLUTTER / "pubspec.yaml").read_text(encoding="utf-8")
        match = re.search(r"^version:[ \t]+([^\s#]+)", pubspec, re.MULTILINE)
        version = match[1] if match else ""
    # Flutter normalizes macOS build names before Xcode sees them, removing the
    # prerelease marker: "1.2.3-rc.1" becomes "1.2.3.1". Keep the three
    # marketing-version components so the extension version stays valid.
    match = re.fullmatch(r"(\d+\.\d+\.\d+)(?:\.\d+)*(?:-[\w.-]+)?\+(\d+)", version)
    if not match:
        raise ValueError("Expected an app version in the form 1.2.3+4 or 1.2.3-rc.1+4.")
    parts = [int(part) for part in match[1].split(".")] + [int(match[2])]
    if not any(parts) or max(parts) > 65535:
        raise ValueError("Browser extension version components must fit in 16 bits.")
    return ".".join(map(str, parts))


def manifest_for(browser, version, flavor):
    name = "Pomodoist Focus" + FLAVORS[flavor]
    icons = {size: f"icons/{size}.png" for size in (16, 32, 48, 128)}
    manifest = {
        "manifest_version": 3,
        "name": name,
        "version": version,
        "default_locale": "en",
        "description": "__MSG_browser_focus_description__",
        "icons": icons,
        "action": {"default_title": name, "default_icon": icons},
        "permissions": ["storage", "tabs", "scripting", "alarms", "declarativeNetRequestWithHostAccess"],
        "host_permissions": WEBSITES,
        "content_scripts": [
            {"matches": ["http://127.0.0.1/browser/setup*"], "js": ["src/browser-pair.js"],
             "run_at": "document_start"},
            {"matches": WEBSITES, "js": ["src/guard.js"], "all_frames": True,
             "run_at": "document_start"},
        ],
        "web_accessible_resources": [{"resources": BLOCK_PAGE, "matches": WEBSITES}],
        "content_security_policy": {"extension_pages": (
            "default-src 'self'; script-src 'self'; object-src 'none'; style-src 'self'; "
            "img-src 'self'; connect-src ws://127.0.0.1:*; base-uri 'none'; form-action 'none'"
        )},
    }
    if browser in ("chrome", "edge"):
        manifest["minimum_chrome_version"] = "120"
        manifest["background"] = {"service_worker": "src/browser-focus.js", "type": "module"}
    else:
        manifest["background"] = {"page": "browser-background.html", "persistent": False}
    if browser == "firefox":
        manifest["browser_specific_settings"] = {"gecko": {
            "id": f"browser-focus{'' if flavor == 'production' else '-' + flavor}@pomodoist.com",
            "strict_min_version": "140.0",
            "data_collection_permissions": {"required": ["none"]},
        }}
    return manifest


def write_package(destination, browser, version, flavor):
    files = {name: EXTENSION / name for name in BLOCK_PAGE + SCRIPTS if name != "focus-still.webp"}
    for locale in (EXTENSION / "_locales").glob("*/messages.json"):
        files[locale.relative_to(EXTENSION).as_posix()] = locale
    suffix = "" if flavor == "production" else f"-{flavor.title()}"
    icon_set = FLUTTER / f"macos/Runner/Assets.xcassets/AppIcon{suffix}.appiconset"
    for size in (16, 32, 128):
        files[f"icons/{size}.png"] = icon_set / f"app_icon_{size}.png"
    files.update({
        "LICENSE": REPO / "LICENSE",
        "icons/48.png": FLUTTER / f"android/app/src/{flavor}/res/mipmap-mdpi/ic_launcher.png",
        "focus-still.webp": FLUTTER / "assets/pomo/focus-still.webp",
    })
    for name, source in files.items():
        target = destination / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(source.read_bytes())

    browser_name = {"chrome": "Chrome", "edge": "Edge", "firefox": "Firefox", "safari": "Safari"}[browser]
    (destination / "src/browser-config.js").write_text(
        f"export const browserName = {json.dumps(browser_name)};\n", encoding="utf-8"
    )
    if browser in ("firefox", "safari"):
        (destination / "browser-background.html").write_text(
            '<!doctype html><html lang="en"><head><meta charset="utf-8">'
            '<script type="module" src="src/browser-focus.js"></script></head></html>\n',
            encoding="utf-8",
        )
    sha = os.environ.get("GITHUB_SHA", "")
    ref = sha if re.fullmatch(r"[a-f0-9]{40}", sha) else "main"
    (destination / "SOURCE.txt").write_text(
        "Pomodoist Focus browser extension (AGPL-3.0-only)\n"
        f"Source and build instructions: https://github.com/Kabanya/Pomodoist/tree/{ref}/apps/chrome-extension\n",
        encoding="utf-8",
    )
    (destination / "manifest.json").write_text(
        json.dumps(manifest_for(browser, version, flavor), indent=2) + "\n", encoding="utf-8"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--browser", choices=("all", *STORES, "safari"), default="all")
    parser.add_argument("--flavor", choices=FLAVORS, default="production")
    parser.add_argument("--app-version", help="Override the app version from pubspec.yaml (e.g. 1.2.3+4).")
    parser.add_argument("--output-dir", type=Path, default=REPO / "build/browser-focus")
    parser.add_argument("--safari-resources", type=Path, help="Write Safari files directly to an Xcode bundle.")
    args = parser.parse_args()
    if args.safari_resources is not None and args.browser != "safari":
        parser.error("--safari-resources requires --browser safari.")
    try:
        version = app_version(args.app_version)
        if args.safari_resources is not None:
            write_package(args.safari_resources, "safari", version, args.flavor)
            return
        args.output_dir.mkdir(parents=True, exist_ok=True)
        browsers = STORES if args.browser == "all" else (args.browser,)
        for browser in browsers:
            with TemporaryDirectory(prefix=".pomodoist-focus-", dir=args.output_dir) as staging:
                staging = Path(staging)
                package = staging / "package"
                write_package(package, browser, version, args.flavor)
                filename = f"pomodoist-focus-{browser}.zip"
                with ZipFile(staging / filename, "w", compression=ZIP_DEFLATED) as archive:
                    for path in sorted(package.rglob("*")):
                        if path.is_file():
                            archive.write(path, path.relative_to(package).as_posix())
                destination = args.output_dir / filename
                (staging / filename).replace(destination)
                print(destination)
    except (OSError, ValueError) as error:
        parser.exit(1, f"Browser Focus packaging failed: {error}\n")


if __name__ == "__main__":
    main()
