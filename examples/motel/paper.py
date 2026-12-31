"""Creased sheets and curved page blocks with continuous print across the gutter."""

from pathlib import Path
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from palette import SAND, SHELL, WHITE


def mark(index, size):
    """Take a shop mark straight from the island's four-column enamel sheet."""
    sheet = Path(__file__).resolve().parents[2] / "assets/brands/emblems.png"
    row, col = divmod(index-1, 4)
    x, y = col*256, row*256
    with Image.open(sheet) as image:
        return image.crop((x, y, x+256, y+256)).resize((size, size), Image.Resampling.LANCZOS)


def rubbed(image, seed):
    """Break the ink along exposed edges, with a few pinholes in the print."""
    random = Random(seed)
    draw = ImageDraw.Draw(image, "RGBA")
    w, h = image.size
    for _ in range((w+h)//2):
        x, y = random.randrange(w), random.randrange(h)
        edge = random.randrange(6)
        if edge < 2:
            x = abs(edge*(w-1) - int(11*random.random()**3))
        elif edge < 4:
            y = abs((edge-2)*(h-1) - int(11*random.random()**3))
        draw.line((x, y, x+random.randrange(5), y+random.randrange(3)),
                  fill=(255, 237, 191, random.randrange(32, 191)), width=random.choice((1, 1, 2)))
    return image


def glass_ring(draw, x, y, r):
    """A broken tide mark left by a wet glass, printed into the paper itself."""
    for width, opacity, offset in ((8, 24, 0), (3, 43, 2), (1, 53, -1)):
        radius = r + offset
        for start, end in ((-42, 33), (40, 95), (99, 210), (241, 279)):
            draw.arc((x-radius, y-radius, x+radius, y+radius), start, end,
                     fill=(141, 78, 39, opacity), width=width)


def edges():
    image = Image.new("RGB", (96, 64), SHELL)
    draw = ImageDraw.Draw(image)
    for y in range(1, 64, 3):
        draw.line((0, y, 95, y), fill=SAND if y % 2 else "#DFCBA5")
        draw.line((0, y+1, 95, y+1), fill=WHITE)
    return image


def spread(m, artwork, columns, rows, level, *, base=None, thickness=.0015, edge=edges):
    """Build one closed grid. A fixed base fills a book, a following base folds with a map."""
    width = len(columns)
    points = [(x, y, h+rise) for y, rise in rows for x, h in columns]
    uv = [((x-columns[0][0])/(columns[-1][0]-columns[0][0]),
           (y-rows[0][0])/(rows[-1][0]-rows[0][0])) for x, y, _ in points]
    faces = []
    for row in range(len(rows)-1):
        for i in range(row*width, row*width+width-1):
            faces.extend(((i, i+1, i+width+1), (i, i+width+1, i+width)))
    m.put(artwork, gw.mesh(points, faces, uv0=uv, crease_deg=9), first=level, last=level)
    bottom = [(x, y, z-thickness if base is None else base) for x, y, z in points]
    underside = [(c, b, a) for a, b, c in faces]
    m.put(SHELL, gw.mesh(bottom, underside, crease_deg=9), first=level, last=level)
    n = len(points)
    loop = [*range(width-1), *range(width-1, n-1, width), *range(n-1, n-width, -1),
            *range(n-width, 0, -width)]
    rim = [p for i in loop for p in (bottom[i], points[i])]
    tex = [(i % 2, h) for i in range(len(loop)) for h in (0, 1)]
    sides = []
    for i in range(0, len(rim), 2):
        j = (i+2) % len(rim)
        sides.extend(((i, j, j+1), (i, j+1, i+1)))
    m.put(edge, gw.mesh(rim, sides, uv0=tex, crease_deg=9), first=level, last=level)
