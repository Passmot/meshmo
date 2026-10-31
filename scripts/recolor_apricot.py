"""Shift the textured apricot paper of overlay copies to the palette apricot, keeping texture."""
import sys, statistics
from pathlib import Path
from PIL import Image

TARGET = (243, 164, 107)

def is_apricot(p):
    r, g, b, a = p
    return a > 0 and r > 200 and 110 < g < 190 and b < 150 and r - b > 90

def recolor(path):
    im = Image.open(path).convert('RGBA')
    px = im.load()
    w, h = im.size
    sample = [px[x, y] for x in range(0, w, 2) for y in range(0, h, 2)
              if is_apricot(px[x, y]) and px[x, y][:3] != TARGET]
    if not sample:
        return None
    mean = tuple(statistics.mean(p[i] for p in sample) for i in range(3))
    delta = tuple(TARGET[i] - mean[i] for i in range(3))
    span = sum(abs(d) for d in delta) or 1
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if is_apricot(p) and p[:3] != TARGET:
                # Full shift for typical paper pixels, none for pixels already at the target,
                # so the blend into the flat center keeps no visible seam.
                weight = min(1.0, sum(abs(TARGET[i] - p[i]) for i in range(3)) / span)
                px[x, y] = tuple(max(0, min(255, round(p[i] + delta[i] * weight))) for i in range(3)) + (p[3],)
    if path.suffix == '.webp':
        im.save(path, 'WEBP', lossless=True, quality=100, method=6)
    else:
        im.save(path, 'PNG', optimize=True)
    return [round(m) for m in mean]

for arg in sys.argv[1:]:
    print(arg.split('/overlay/')[1], recolor(Path(arg)))
