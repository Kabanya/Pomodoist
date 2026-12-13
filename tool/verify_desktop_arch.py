"""Reject mismatched native executables and libraries before release upload."""

import argparse
from pathlib import Path


def check_binary(path: Path, platform: str, arch: str) -> None:
    with path.open("rb") as binary:
        header = binary.read(64)
        # Dart's AOT snapshot is an ELF file even on Windows.
        if platform == "windows" and path.suffix != ".so":
            if len(header) != 64 or header[:2] != b"MZ":
                raise ValueError(f"{path}: invalid DOS header")
            binary.seek(int.from_bytes(header[60:64], "little"))
            pe = binary.read(6)
            if pe[:4] != b"PE\0\0":
                raise ValueError(f"{path}: invalid PE signature")
            machine = int.from_bytes(pe[4:6], "little")
            expected = {"arm64": 0xAA64, "x64": 0x8664}[arch]
        else:
            if len(header) != 64 or header[:6] != b"\x7fELF\x02\x01":
                raise ValueError(f"{path}: expected little-endian ELF64")
            machine = int.from_bytes(header[18:20], "little")
            expected = {"arm64": 183, "x64": 62}[arch]
        if machine != expected:
            raise ValueError(f"{path}: expected {platform}-{arch}, got machine {machine:#x}")


def verify(bundle: Path, platform: str, arch: str) -> None:
    if platform == "windows":
        files = {bundle / "pomodoist.exe", bundle / "flutter_windows.dll",
                 bundle / "data/app.so"}
        files.update(bundle.glob("*.dll"))
        files.update(bundle.glob("*.exe"))
    else:
        files = {bundle / "pomodoist", bundle / "lib/libflutter_linux_gtk.so",
                 bundle / "lib/libapp.so"}
        files.update((bundle / "lib").rglob("*.so*"))
        if (bundle / "pomodoist_gguf").exists():
            files.add(bundle / "pomodoist_gguf")
    for path in sorted(files):
        check_binary(path, platform, arch)
    print(f"Verified {len(files)} binaries for {platform}-{arch}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=("linux", "windows"))
    parser.add_argument("arch", choices=("arm64", "x64"))
    parser.add_argument("bundle", type=Path)
    parser.add_argument("--appimage", type=Path)
    args = parser.parse_args()
    verify(args.bundle, args.platform, args.arch)
    if args.appimage:
        check_binary(args.appimage, "linux", args.arch)
