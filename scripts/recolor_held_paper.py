#!/usr/bin/env python3
"""Recolor the paper held in the empty-home illustration, keeping its texture.

The ivory paper vanished on the ivory home background. Only light pixels in the
right half of the image are the paper; the hand and its stripes stay as drawn.
"""
import argparse
from pathlib import Path

from PIL import Image

PAPER_MEAN = (247, 234, 213)


def recolor(path: Path, target: tuple[int, int, int], keep: float) -> None:
    image = Image.open(path).convert('RGBA')
    width, height = image.size
    pixels = image.load()
    for y in range(height):
        for x in range(width // 2, width):
            r, g, b, a = pixels[x, y]
            if a < 10 or r < 195 or g < 180 or b < 150:
                continue
            pixels[x, y] = tuple(
                min(255, max(0, int(t + (c - m) * keep)))
                for t, c, m in zip(target, (r, g, b), PAPER_MEAN)
            ) + (a,)
    if path.suffix == '.webp':
        image.save(path, 'WEBP', quality=92, method=6)
    else:
        image.save(path)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('files', nargs='+', type=Path)
    parser.add_argument('--color', default='F3A46B', help='Target paper color, hex')
    parser.add_argument('--keep', type=float, default=0.6, help='Share of the paper texture kept')
    args = parser.parse_args()
    color = tuple(int(args.color[i:i + 2], 16) for i in (0, 2, 4))
    for file in args.files:
        recolor(file, color, args.keep)
        print(file)
