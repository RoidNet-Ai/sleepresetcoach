#!/usr/bin/env python3
"""Launcher icons for Bedtime Window, drawn from the app's own palette.

A crescent on the plum night, no text and no lettering: the same mark the window
dial puts inside its arc. Writes every Android density, every iOS slot the
Contents.json asks for, and the store icon.
"""
from __future__ import annotations

import json
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

NIGHT = (0x0F, 0x09, 0x17)
MOON = (0xF5, 0xF2, 0xF9)
LAMP = (0xEF, 0xA9, 0x6A)


def icon(size: int) -> Image.Image:
    """The mark at any size: plum ground, soft lamp glow, one crescent."""
    scale = 4
    w = size * scale
    img = Image.new("RGBA", (w, w), NIGHT + (255,))

    glow = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    cx, cy = w * 0.50, w * 0.48
    for i in range(30, 0, -1):
        r = w * 0.46 * i / 30
        gd.ellipse([cx - r, cy - r, cx + r, cy + r],
                   fill=LAMP + (int(3 + (30 - i) * 0.55),))
    img = Image.alpha_composite(img, glow)

    r = w * 0.245
    moon = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    md = ImageDraw.Draw(moon)
    md.ellipse([cx - r, cy - r, cx + r, cy + r], fill=MOON + (255,))

    bite = Image.new("L", (w, w), 0)
    bd = ImageDraw.Draw(bite)
    br = r * 0.88
    bx, by = cx + r * 0.46, cy - r * 0.34
    bd.ellipse([bx - br, by - br, bx + br, by + br], fill=255)

    keep = Image.eval(bite, lambda v: 255 - v)
    moon.putalpha(Image.composite(moon.split()[3], Image.new("L", (w, w), 0), keep))
    img = Image.alpha_composite(img, moon)

    return img.resize((size, size), Image.LANCZOS)


def save(img: Image.Image, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", compress_level=6)
    print(os.path.relpath(path, ROOT), img.width)


def main() -> None:
    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144,
                 "xxxhdpi": 192}
    for name, px in densities.items():
        save(icon(px),
             f"{ROOT}/android/app/src/main/res/mipmap-{name}/ic_launcher.png")

    appicon = f"{ROOT}/ios/Runner/Assets.xcassets/AppIcon.appiconset"
    with open(f"{appicon}/Contents.json", encoding="utf-8") as fh:
        spec = json.load(fh)
    for entry in spec["images"]:
        if "filename" not in entry:
            continue
        base = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        save(icon(int(round(base * scale))), f"{appicon}/{entry['filename']}")

    save(icon(512), f"{ROOT}/fastlane/metadata/android/en-US/images/icon.png")
    save(icon(1024), f"{ROOT}/store/icon-1024.png")


if __name__ == "__main__":
    main()
