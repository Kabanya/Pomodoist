"""Rebuild Pomo's environment map with NumPy and Filament's cmgen.

Run from apps/flutter with cmgen on PATH or pass --cmgen /path/to/cmgen.
This is an offline lighting tool. Only the filtered cubemap ships in the app.
"""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

import numpy as np


# Adapt the three area lights from the Blender master's Calm scene to glTF
# axes. Each entry gives position, panel width, linear color and radiance.
PANELS = (
    ((2.3, 2.7, 3), 2.8, (1, .96, .91), 18.9),
    ((-2.5, 1, 2), 3, (1, .96, .92), 2.2525),
    ((-.8, 2.1, -1.8), 2.5, (1, 1, 1), 6.256),
)

# Widen the panels for softer reflections while keeping their power constant.
SPREAD = 1.08
WARM_WHITE = (1, 1, .92)


def studio():
    height = 256
    longitude, latitude = np.meshgrid(
        (np.arange(2 * height) + .5) / height * np.pi - np.pi,
        np.pi / 2 - (np.arange(height) + .5) / height * np.pi,
    )
    # cmgen mirrors its input. Keep the key light on the viewer's right.
    rays = np.stack((-np.sin(longitude) * np.cos(latitude), np.sin(latitude),
                     np.cos(longitude) * np.cos(latitude)), axis=-1)
    light = np.broadcast_to((.35, .285, .21), rays.shape).copy()
    for position, width, color, radiance in PANELS:
        distance = np.linalg.norm(position)
        axis = position / distance
        right = np.cross((0, 1, 0), axis)
        right /= np.linalg.norm(right)
        up = np.cross(axis, right)
        # A soft-edged square subtends the same angle as a finite diffuser.
        radius = np.maximum(1e-8, rays @ axis) * width * .5 * SPREAD / distance
        weight = np.exp(-((rays @ right / radius) ** 6 + (rays @ up / radius) ** 6))
        light += weight[:, :, None] * np.array(color) * WARM_WHITE * radiance / SPREAD**2
    return light


def write_radiance(path, light):
    height, width, _ = light.shape
    # Radiance RGBE stores a shared exponent per pixel.
    _, exponent = np.frexp(light.max(axis=2))
    rgbe = np.empty((height, width, 4), dtype=np.uint8)
    rgbe[:, :, :3] = light * np.exp2(8 - exponent[:, :, None])
    rgbe[:, :, 3] = exponent + 128
    with path.open('wb') as out:
        out.write(f'#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y {height} +X {width}\n'.encode())
        out.write(rgbe.tobytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--cmgen', default='cmgen')
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as work:
        source = Path(work) / 'studio.hdr'
        output = Path(work) / 'studio'
        write_radiance(source, studio())
        subprocess.run([args.cmgen, '--quiet', '--size=64', '--ibl-min-lod-size=4',
                        '--format=ktx', f'--deploy={output}', source], check=True)
        target = Path(__file__).resolve().parents[2] / 'assets/pomo/model/studio.ktx'
        shutil.copyfile(output / 'studio_ibl.ktx', target)


if __name__ == '__main__':
    main()
