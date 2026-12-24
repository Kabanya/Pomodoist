"""Tests for the release bundle architecture check."""

from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from tool.verify_desktop_arch import check_binary, verify


def elf(machine):
    header = bytearray(64)
    header[:6] = b"\x7fELF\x02\x01"
    header[18:20] = machine.to_bytes(2, "little")
    return header


def pe(machine):
    header = bytearray(64)
    header[:2] = b"MZ"
    header[60:64] = len(header).to_bytes(4, "little")
    return header + b"PE\0\0" + machine.to_bytes(2, "little")


class DesktopArchitectureTests(unittest.TestCase):
    def test_windows_arm64_requires_native_dll_and_elf_snapshot(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "data").mkdir()
            (root / "pomodoist.exe").write_bytes(pe(0xAA64))
            (root / "flutter_windows.dll").write_bytes(pe(0xAA64))
            (root / "data/app.so").write_bytes(elf(183))
            verify(root, "windows", "arm64")
            (root / "plugin.dll").write_bytes(pe(0x8664))
            with self.assertRaisesRegex(ValueError, "plugin.dll"):
                verify(root, "windows", "arm64")

    def test_linux_arm64_rejects_x64_library_and_runtime(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "lib").mkdir()
            for name in ("pomodoist", "lib/libflutter_linux_gtk.so", "lib/libapp.so"):
                (root / name).write_bytes(elf(183))
            verify(root, "linux", "arm64")
            (root / "lib/plugin.so.1").write_bytes(elf(62))
            with self.assertRaisesRegex(ValueError, "plugin.so.1"):
                verify(root, "linux", "arm64")
            image = root / "Pomodoist-aarch64.AppImage"
            image.write_bytes(elf(62))
            with self.assertRaisesRegex(ValueError, "AppImage"):
                check_binary(image, "linux", "arm64")
