"""Check the installable Pomodoist Focus archives and Safari bundle resources."""

import json
import os
from pathlib import Path
import plistlib
import re
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile


SOURCE = Path(__file__).resolve().parents[1]
ROOT = SOURCE.parents[1]
sys.path.insert(0, str(SOURCE))

import package_focus  # noqa: E402
MACOS = ROOT / "apps/flutter/macos"
WEB_HOSTS = ["http://*/*", "https://*/*"]


def xcode_references(obj, key):
    values = re.search(rf"\b{key} = \((.*?)\);", obj, re.DOTALL)[1]
    return re.findall(r"\b[0-9A-F]{24}\b", values)


class PackageFocusTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        directory = TemporaryDirectory(prefix="pomodoist-focus-tests-")
        cls.addClassCleanup(directory.cleanup)
        cls.output = Path(directory.name)
        subprocess.run(
            [sys.executable, str(SOURCE / "package_focus.py"), "--output-dir", directory.name],
            check=True,
            env={**os.environ, "GITHUB_SHA": "a" * 40, "SUPABASE_URL": "", "SUPABASE_ANON_KEY": ""},
        )

    def assert_web_extension(self, manifest):
        self.assertEqual(manifest["manifest_version"], 3)
        self.assertEqual(manifest["host_permissions"], WEB_HOSTS)
        self.assertCountEqual(manifest["permissions"], [
            "storage", "tabs", "scripting", "alarms", "declarativeNetRequestWithHostAccess",
        ])
        csp = manifest["content_security_policy"]["extension_pages"].split(";")
        self.assertIn("connect-src ws://127.0.0.1:*", [rule.strip() for rule in csp])
        scripts = {entry["js"][0]: entry for entry in manifest["content_scripts"]}
        pairing = scripts["src/browser-pair.js"]
        self.assertEqual(pairing["matches"], ["http://127.0.0.1/browser/setup*"])
        self.assertEqual(pairing["run_at"], "document_start")
        self.assertFalse(pairing.get("all_frames", False))
        guard = scripts["src/guard.js"]
        self.assertEqual(guard["matches"], WEB_HOSTS)
        self.assertEqual(guard["run_at"], "document_start")
        self.assertTrue(guard["all_frames"])
        self.assertIn("blocked.html", manifest["web_accessible_resources"][0]["resources"])

    def test_app_version_accepts_flutter_normalized_prerelease(self):
        self.assertEqual(package_focus.app_version("1.2.1-rc.3+138"), "1.2.1.138")
        self.assertEqual(package_focus.app_version("1.2.1.3+138"), "1.2.1.138")

    def test_store_archives_contain_only_focus_resources(self):
        locale_files = sorted((SOURCE / "_locales").glob("*/messages.json"))
        expected_files = {
            *(f"icons/{size}.png" for size in (16, 32, 48, 128)),
            "manifest.json", "focus-still.webp", "LICENSE", "SOURCE.txt",
            "blocked.css", "blocked.html", "src/blocked.js", "src/browser-config.js",
            "src/browser-focus.js", "src/browser-pair.js", "src/guard.js", "src/i18n.js", "src/protection.js",
            *(path.relative_to(SOURCE).as_posix() for path in locale_files),
        }
        version = re.search(r"^version: (\d+\.\d+\.\d+)(?:-[^+ ]+)?\+(\d+)",
                            (ROOT / "apps/flutter/pubspec.yaml").read_text(), re.MULTILINE)
        for browser, browser_name in (("chrome", "Chrome"), ("edge", "Edge"), ("firefox", "Firefox")):
            with self.subTest(browser=browser), ZipFile(self.output / f"pomodoist-focus-{browser}.zip") as archive:
                contents = expected_files | ({"browser-background.html"} if browser == "firefox" else set())
                self.assertCountEqual(archive.namelist(), contents)
                self.assertIsNone(archive.testzip())
                manifest = json.loads(archive.read("manifest.json"))
                self.assert_web_extension(manifest)
                self.assertEqual(manifest["name"], "Pomodoist Focus")
                self.assertEqual(manifest["version"], f"{version[1]}.{version[2]}")
                self.assertIn(f'"{browser_name}"', archive.read("src/browser-config.js").decode())
                self.assertIn("a" * 40, archive.read("SOURCE.txt").decode())
                self.assertEqual(archive.read("focus-still.webp"),
                                 (ROOT / "apps/flutter/assets/pomo/focus-still.webp").read_bytes())
                for size, filename in manifest["icons"].items():
                    png = archive.read(filename)
                    self.assertEqual(struct.unpack(">II", png[16:24]), (int(size), int(size)))
                for locale in locale_files:
                    messages = json.loads(archive.read(locale.relative_to(SOURCE).as_posix()))
                    self.assertTrue(messages["browser_focus_description"]["message"])
                if browser == "firefox":
                    gecko = manifest["browser_specific_settings"]["gecko"]
                    self.assertEqual(gecko["id"], "browser-focus@pomodoist.com")
                    self.assertEqual(gecko["strict_min_version"], "140.0")
                    self.assertEqual(gecko["data_collection_permissions"]["required"], ["none"])
                    self.assertEqual(manifest["background"], {"page": "browser-background.html", "persistent": False})
                    self.assertIn(b'<script type="module" src="src/browser-focus.js">',
                                  archive.read("browser-background.html"))
                else:
                    self.assertEqual(manifest["minimum_chrome_version"], "120")
                    self.assertEqual(manifest["background"], {"service_worker": "src/browser-focus.js", "type": "module"})
                    self.assertNotIn("browser_specific_settings", manifest)

    def test_runner_embeds_safari_bundle_and_packages_its_resources(self):
        project = (MACOS / "Runner.xcodeproj/project.pbxproj").read_text()
        objects = dict(re.findall(r"^\t\t([0-9A-F]{24})(?: /\* [^\n]+? \*/)? = \{\n(.*?)^\t\t\};$",
                                  project, re.MULTILINE | re.DOTALL))
        runner = next(obj for obj in objects.values() if "isa = PBXNativeTarget;" in obj and "name = Runner;" in obj)
        extension_id, extension = next((object_id, obj) for object_id, obj in objects.items()
                                       if "isa = PBXNativeTarget;" in obj
                                       and "name = PomodoistBrowserFocusExtension;" in obj)
        self.assertIn('productType = "com.apple.product-type.app-extension";', extension)
        self.assertTrue(any(f"target = {extension_id} " in objects[dep] for dep in xcode_references(runner, "dependencies")))

        product = re.search(r"productReference = ([0-9A-F]{24})", extension)[1]
        embed = next(objects[phase] for phase in xcode_references(runner, "buildPhases")
                     if "dstSubfolderSpec = 13;" in objects[phase])
        build_files = dict(re.findall(r"^\t\t([0-9A-F]{24})[^\n]+?isa = PBXBuildFile; fileRef = ([0-9A-F]{24})",
                                      project, re.MULTILINE))
        self.assertIn(product, [build_files[entry] for entry in xcode_references(embed, "files")])

        def configurations(target):
            config_list = re.search(r"buildConfigurationList = ([0-9A-F]{24})", target)[1]
            return {re.search(r'\bname = "?([^";]+)"?;', objects[config])[1]: objects[config]
                    for config in xcode_references(objects[config_list], "buildConfigurations")}

        runner_configs = configurations(runner)
        extension_configs = configurations(extension)
        self.assertEqual(extension_configs.keys(), runner_configs.keys())
        common_config = (MACOS / "PomodoistBrowserFocus/BrowserFocus.xcconfig").read_text()
        self.assertIn("CODE_SIGN_ENTITLEMENTS = PomodoistBrowserFocus/PomodoistBrowserFocus.entitlements", common_config)
        self.assertIn("ENABLE_HARDENED_RUNTIME = YES", common_config)
        project_config = re.search(r"^\t\t([0-9A-F]{24}) /\* BrowserFocus\.xcconfig \*/ = \{isa = PBXFileReference;",
                                   project, re.MULTILINE)[1]
        default_id = "com.finchforge.pomodoist"
        for name, config in extension_configs.items():
            with self.subTest(configuration=name):
                runner_id = re.search(r"PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);", runner_configs[name])
                safari_id = re.search(r"PRODUCT_BUNDLE_IDENTIFIER = ([^;\n]+)[;\n]", config + common_config)
                self.assertEqual(safari_id[1], f"{runner_id[1] if runner_id else default_id}.browserfocus")
                self.assertIn(f"baseConfigurationReference = {project_config} ", config)

        info = plistlib.loads((MACOS / "PomodoistBrowserFocus/Info.plist").read_bytes())
        self.assertEqual(info["NSExtension"]["NSExtensionPointIdentifier"], "com.apple.Safari.web-extension")
        entitlements = plistlib.loads((MACOS / "PomodoistBrowserFocus/PomodoistBrowserFocus.entitlements").read_bytes())
        self.assertEqual(entitlements, {"com.apple.security.app-sandbox": True})

        phase = next(objects[phase] for phase in xcode_references(extension, "buildPhases")
                     if "isa = PBXShellScriptBuildPhase;" in objects[phase])
        script = json.loads(re.search(r'(?:^|\n)\s+shellScript = ("[^\n]+");', phase)[1])
        resources = "PomodoistBrowserFocusExtension.appex/Contents/Resources"
        subprocess.run(["/bin/sh", "-c", script], check=True, env={
            **os.environ,
            "SRCROOT": str(MACOS),
            "TARGET_BUILD_DIR": str(self.output),
            "UNLOCALIZED_RESOURCES_FOLDER_PATH": resources,
            "POMODOIST_BROWSER_FOCUS_FLAVOR": "staging",
            # Flutter turns "2.3.4-rc.1" into "2.3.4.1" before Xcode runs this phase.
            "MARKETING_VERSION": "2.3.4.1",
            "CURRENT_PROJECT_VERSION": "42",
        })
        packaged = self.output / resources
        manifest = json.loads((packaged / "manifest.json").read_text())
        self.assert_web_extension(manifest)
        self.assertEqual(manifest["name"], "Pomodoist Focus (Staging)")
        self.assertEqual(manifest["version"], "2.3.4.42")
        self.assertEqual(manifest["background"], {"page": "browser-background.html", "persistent": False})
        self.assertIn('"Safari"', (packaged / "src/browser-config.js").read_text())
        self.assertTrue((packaged / "src/browser-focus.js").is_file())
        self.assertTrue((packaged / "src/browser-pair.js").is_file())


if __name__ == "__main__":
    unittest.main()
