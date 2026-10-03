# -*- coding: utf-8 -*-
"""Builds the app icons and the in-app logo from assets/branding/logo_source.png.

Run from mobile/:  python tool/make_icons.py
Writes the Android launcher icons (legacy + adaptive) and assets/branding/*.png.
"""
import os

import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..')
SRC = os.path.join(ROOT, 'assets', 'branding', 'logo_source.png')
OUT = os.path.join(ROOT, 'assets', 'branding')
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')

BLACK = (0, 0, 0)


def transparent(img):
    """The logo was drawn on black: turn black into transparency (glow stays soft)."""
    arr = np.asarray(img.convert('RGB')).astype(np.float32) / 255.0
    alpha = arr.max(axis=2)
    # A little curve so the near-black navy inside the shield stays solid.
    alpha = np.clip(alpha * 2.2, 0, 1)
    safe = np.maximum(alpha, 1e-3)[..., None]
    rgb = np.clip(arr / np.maximum(arr.max(axis=2, keepdims=True), 1e-3), 0, 1)
    out = np.dstack([rgb, alpha]) * 255
    return Image.fromarray(out.astype(np.uint8), 'RGBA')


def fit(img, size, scale, background=None):
    """`img` scaled to `scale` of a size x size canvas, centred."""
    canvas = Image.new('RGBA', (size, size), background or (0, 0, 0, 0))
    side = int(size * scale)
    resized = img.resize((side, side), Image.LANCZOS)
    offset = ((size - side) // 2, (size - side) // 2)
    canvas.paste(resized, offset, resized if resized.mode == 'RGBA' else None)
    return canvas


def main():
    source = Image.open(SRC).convert('RGB')
    cutout = transparent(source)

    # In-app logo: transparent background, tightly cropped to the artwork.
    bbox = cutout.getchannel('A').point(lambda v: 255 if v > 24 else 0).getbbox()
    pad = 24
    box = (max(bbox[0] - pad, 0), max(bbox[1] - pad, 0),
           min(bbox[2] + pad, cutout.width), min(bbox[3] + pad, cutout.height))
    art = cutout.crop(box)
    side = max(art.size)
    square = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    square.paste(art, ((side - art.width) // 2, (side - art.height) // 2), art)
    square.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, 'logo.png'))

    # Legacy icon / Play Store: logo on the navy brand colour.
    navy = (11, 16, 32, 255)
    legacy = fit(square, 1024, 0.78, navy).convert('RGB')
    legacy.save(os.path.join(OUT, 'icon_1024.png'))

    # Adaptive icon: the foreground keeps the artwork inside the central 66 %.
    foreground = fit(square, 1024, 0.62)
    foreground.save(os.path.join(OUT, 'icon_foreground.png'))
    Image.new('RGB', (1024, 1024), navy[:3]).save(os.path.join(OUT, 'icon_background.png'))

    densities = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
    adaptive = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432}
    for name, px in densities.items():
        folder = os.path.join(RES, 'mipmap-' + name)
        os.makedirs(folder, exist_ok=True)
        legacy.resize((px, px), Image.LANCZOS).save(os.path.join(folder, 'ic_launcher.png'))
        fg = adaptive[name]
        foreground.resize((fg, fg), Image.LANCZOS).save(os.path.join(folder, 'ic_launcher_foreground.png'))

    # Adaptive icon definition + background colour.
    anydpi = os.path.join(RES, 'mipmap-anydpi-v26')
    os.makedirs(anydpi, exist_ok=True)
    with open(os.path.join(anydpi, 'ic_launcher.xml'), 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n'
                '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
                '    <background android:drawable="@color/ic_launcher_background"/>\n'
                '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
                '</adaptive-icon>\n')
    values = os.path.join(RES, 'values')
    os.makedirs(values, exist_ok=True)
    with open(os.path.join(values, 'ic_launcher_background.xml'), 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
                '    <color name="ic_launcher_background">#0B1020</color>\n</resources>\n')
    print('icons written')


if __name__ == '__main__':
    main()
