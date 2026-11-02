#!/usr/bin/env python3
"""Make the brick paper note behind the swipe "Delete" action.

The asset pack has no red paper, so the apricot note 2 is shifted to brick (#B9452F),
keeping part of its texture and its torn rim. Writes the iOS imageset and every
Android density next to the apricot originals.
"""
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
APRICOT = (243, 164, 107)
BRICK = (0xB9, 0x45, 0x2F)
KEEP = 0.6


def recolor(source: Path, target: Path) -> None:
    image = Image.open(source).convert('RGBA')
    pixels = image.load()
    width, height = image.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            pixels[x, y] = tuple(
                min(255, max(0, int(t + (c - m) * KEEP))) for t, c, m in zip(BRICK, (r, g, b), APRICOT)
            ) + (a,)
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.suffix == '.webp':
        image.save(target, 'WEBP', lossless=True, quality=100, method=6)
    else:
        image.save(target, 'PNG', optimize=True)
    print(target.relative_to(ROOT))


if __name__ == '__main__':
    ios_source = ROOT / 'overlay/ios/Assets.xcassets/passmot_billet_abricot_2.imageset'
    ios_target = ROOT / 'overlay/ios/Assets.xcassets/passmot_billet_brique_2.imageset'
    images = []
    for scale in ('2x', '3x'):
        name = f'passmot_billet_brique_2@{scale}.png'
        recolor(ios_source / f'passmot_billet_abricot_2@{scale}.png', ios_target / name)
        images.append({'idiom': 'universal', 'filename': name, 'scale': scale})
    (ios_target / 'Contents.json').write_text(
        json.dumps({'images': images, 'info': {'author': 'xcode', 'version': 1}}, indent=2) + '\n'
    )
    for density in sorted((ROOT / 'overlay/android/res').glob('drawable-*dpi')):
        source = density / 'passmot_billet_abricot_2.webp'
        if source.is_file():
            recolor(source, density / 'passmot_billet_brique_2.webp')
