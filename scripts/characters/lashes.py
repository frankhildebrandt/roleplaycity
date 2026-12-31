"""Draw the false lashes on the four strips of the original lash mesh.

Run with build/characters/venv/bin/python -B scripts/characters/lashes.py. Both rigs share the strips.
"""

from pathlib import Path
import struct
import zlib

import numpy as np

OUTPUT = Path(__file__).resolve().parents[2] / "assets/characters"
SIZE, SCALE = 512, 3

# Root and tip of each strip from the inner to the outer corner, in thousandths of the atlas.
UPPER = ([(74, 204), (145, 207), (191, 189), (271, 164), (353, 162), (420, 185), (481, 217), (521, 267), (557, 310), (586, 307)],
         [(66, 146), (120, 117), (184, 88), (252, 57), (339, 38), (414, 37), (480, 48), (538, 65), (590, 88), (637, 114),
          (688, 148), (727, 187)])
LOWER = ([(384, 590), (420, 586), (480, 619), (547, 643), (610, 649), (684, 645), (757, 617), (796, 588), (823, 555), (848, 522)],
         [(355, 667), (420, 706), (478, 734), (537, 754), (607, 764), (682, 764), (747, 754), (799, 736), (854, 714),
          (894, 684), (937, 645)])
STRIPS = [(UPPER, (0, 0)), (UPPER, (-5, 270)), (LOWER, (0, 0)), (LOWER, (37, 208))]


def along(line, t):
    """Walk a polyline by its length."""
    points = np.array(line, float)
    steps = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
    at = np.clip(t, 0, 1) * steps[-1]
    return np.array([np.interp(at, steps, points[:, i]) for i in (0, 1)])


def strand(canvas, strip, offset, t, length, lean, width):
    """Draw a hair that bends away from the lid and ends in a point."""
    (root, tip), n = strip, canvas.shape[0]
    start = along(root, t)
    end = start + (along(tip, t + lean) - start) * length
    middle = (start + end) / 2 + 0.16 * np.array([-(end - start)[1], (end - start)[0]]) * np.sign(0.35 - t)
    for s in np.linspace(0, 1, 90):
        x, y = ((1 - s) ** 2 * start + 2 * s * (1 - s) * middle + s * s * end + offset) * n / 1000
        r = max(0.35, width * (1 - s ** 1.6) * n / 1000 + 0.2)
        x0, x1 = int(max(0, x - r - 2)), int(min(n, x + r + 3))
        y0, y1 = int(max(0, y - r - 2)), int(min(n, y + r + 3))
        yy, xx = np.mgrid[y0:y1, x0:x1]
        cover = np.clip(r + 0.5 - np.hypot(xx - x, yy - y), 0, 1)
        canvas[y0:y1, x0:x1] = np.maximum(canvas[y0:y1, x0:x1], cover)


def spikes(random, count, spread, hairs, length, width, first=0.0):
    """Gather several hairs of a tuft in a common point."""
    for i in range(count):
        t = first + (1 - first) * (i + 0.5) / count
        size = length(t) * random.uniform(0.92, 1.0)
        for j in range(hairs):
            side = (j / max(1, hairs - 1) - 0.5) * 2
            yield t + side * spread, size * (1 - 0.10 * abs(side)), 0.03 - side * spread * 0.9, width


def loose(random, count, length, width, lean=0.03, first=0.0):
    for i in range(count):
        t = first + (1 - first) * (i + random.uniform(0.2, 0.8)) / count
        yield t, length(t) * random.uniform(0.72, 1.0), lean + random.uniform(-0.025, 0.025), width * random.uniform(0.7, 1.1)


def doll(random, upper):
    crown = lambda t: 0.62 + 0.38 * np.exp(-((t - 0.5) / 0.24) ** 2)
    yield from spikes(random, 11 if upper else 9, 0.020 if upper else 0.010, 5, crown, 3.0 if upper else 2.0)
    if upper:
        yield from loose(random, 40, lambda t: 0.6 * crown(t), 2.0)


def cat(random, upper):
    rise = lambda t: 0.30 + 0.70 * t ** 1.5
    yield from loose(random, 74 if upper else 26, rise, 2.7, 0.07, 0 if upper else 0.45)
    if upper:
        yield from spikes(random, 7, 0.018, 5, rise, 3.0, 0.42)


def wispy(random, upper):
    for i in range(13 if upper else 9):
        t = (i + 0.5) / (13 if upper else 9)
        yield from [(t + d, (1.0 if i % 2 else 0.72) * (1 - 9 * abs(d)), 0.03 - d, 2.4) for d in (-0.018, -0.009, 0, 0.009, 0.018)]
    yield from loose(random, 46 if upper else 20, lambda t: 0.55, 1.6)


def manga(random, upper):
    yield from spikes(random, 7 if upper else 6, 0.030 if upper else 0.014, 9, lambda t: 1.0 if upper else 0.85, 3.4 if upper else 2.4)


def volume(random, upper):
    yield from loose(random, 150 if upper else 60, lambda t: 0.80 + 0.20 * t if upper else 0.7, 2.6)


def drama(random, upper):
    yield from loose(random, 120 if upper else 74, lambda t: 0.78 + 0.22 * t, 2.8, 0.05)
    yield from spikes(random, 12 if upper else 10, 0.018, 6, lambda t: 1.0, 3.2)


def under(random, upper):
    yield from drama(random, False) if not upper else loose(random, 46, lambda t: 0.6 + 0.2 * t, 1.9)


def write(name, alpha):
    """Store black hair with its cover, like the original lash texture."""
    rows = np.zeros((SIZE, 1 + 2 * SIZE), np.uint8)
    rows[:, 2::2] = np.round(255 * alpha)

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 4, 0, 0, 0)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(rows.tobytes(), 9)) + chunk(b"IEND", b"")
    (OUTPUT / f"lashes-{name}.png").write_bytes(data)


for form in (doll, cat, wispy, manga, volume, drama, under):
    canvas = np.zeros((SIZE * SCALE, SIZE * SCALE))
    for index, (strip, offset) in enumerate(STRIPS):
        for hair in form(np.random.default_rng(7 + index // 2), index < 2):
            strand(canvas, strip, np.array(offset), *hair)
    write(form.__name__, canvas.reshape(SIZE, SCALE, SIZE, SCALE).mean((1, 3)))
