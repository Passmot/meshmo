"""Pull the textured apricot paper of overlay copies toward the palette apricot.

The interface pack draws a darker, more saturated band near the torn edge than the flat
center, which reads as an orange frame once the card is stretched. Each apricot pixel is
moved most of the way to #F3A46B, keeping a fraction of its deviation as paper texture.
The torn ivory rim is left alone.
Usage: recolor_apricot.py [--keep 0.35] <png or webp>...
--keep 0 makes the paper perfectly flat (used for the wide "in range" card).
"""
import sys
from pathlib import Path
from PIL import Image

TARGET = (243, 164, 107)
KEEP = 0.35  # default share of the original deviation kept as texture


def is_apricot(p):
    r, g, b, a = p
    return a > 0 and r > 190 and 90 < g < 195 and b < 160 and r - b > 80


def recolor(path, keep=KEEP):
    im = Image.open(path).convert('RGBA')
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if is_apricot(p):
                px[x, y] = tuple(round(TARGET[i] + (p[i] - TARGET[i]) * keep) for i in range(3)) + (p[3],)
    if path.suffix == '.webp':
        im.save(path, 'WEBP', lossless=True, quality=100, method=6)
    else:
        im.save(path, 'PNG', optimize=True)


args = sys.argv[1:]
keep = KEEP
if args[:1] == ['--keep']:
    keep = float(args[1])
    args = args[2:]
for arg in args:
    recolor(Path(arg), keep)
