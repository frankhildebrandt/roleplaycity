"""Paint the shared strand atlas: cropped hair, combed sheets, loose wisps and solid braids."""

import struct
import zlib

import numpy as np

from .geometry import PI, ramp

SIZE = 1024
# Horizontal bands of the atlas. The crop repeats in both directions above its fading lower half.
CROP = (.009, .246)
SHEET = (.264, .470)
CURL = (.488, .566)
LOCK = (.582, .752)
WISP = (.768, .838)
SOLID = (.852, .996)
# Strands of a sheet, lock or wisp end at different heights below this line.
TIPS = .74
# The crop band is empty below this line.
BALD = .94
# The solid band ends here. Below it lie a patch of loose coils, whose roots are at the lower edge, a twist and a plait.
ROPE = .70
PATCH = (.735, .996)
COILS = (.852, .896)
TWIST = (.907, .943)
PLAIT = (.954, .996)
# Height of the part of the twist and the plait that repeats without a seam.
REPEAT = (.750, .980)


def smooth(rng, count, width):
    """Interpolate random values so that neighbouring strands share a tone."""
    x = np.arange(count) / width
    values = rng.normal(size=int(count / width) + 2)
    i = x.astype(int)
    f = ramp(0, 1, x - i)
    return values[i] * (1 - f) + values[i + 1] * f


def paint(rng, width, count, spread=0., soft=0.):
    """Draw single hairs over each other. Each one sways with its bundle and ends at its own height.

    Soft bands are sparse at their sides, so that a lock blends into the hair below it."""
    v = np.linspace(0, 1, SIZE)
    tone, alpha = np.full((SIZE, width), 40.), np.zeros((SIZE, width))
    shade = 12 * smooth(rng, width, 5.) + 9 * smooth(rng, width, 16.)
    phase = .8 * smooth(rng, width, 9.)
    late = smooth(rng, width, 12.)
    place = rng.triangular(0, .5, 1, count) if soft else rng.random(count)
    for root in place * width:
        i = min(width - 1, int(root))
        sway = 1.5 * np.sin(v * 7 + phase[i]) + rng.normal(0, 2.2) * v + rng.uniform(.2, .9) * np.sin(v * rng.uniform(5, 16) + 6 * rng.random())
        end = 1 - spread * min(1, .03 + abs(.40 + .20 * rng.normal() + .20 * late[i])) if spread else 1.1
        half = rng.uniform(.55, 1.15) * ramp(end + .004, end - .10, v)
        light = 88 + shade[i] + 21 * rng.normal() + 11 * np.sin(v * rng.uniform(4, 9) + 6 * rng.random())
        path = root + sway
        column = np.floor(path).astype(int)[:, None] + np.arange(-2, 4)
        cover = np.clip(half[:, None] + .5 - abs(column + .5 - path[:, None]), 0, 1) * (half > .02)[:, None]
        rows, places = np.nonzero((cover > 0) & (column >= 0) & (column < width))
        c, column = cover[rows, places], column[rows, places]
        tone[rows, column] += c * (light[rows] - tone[rows, column])
        alpha[rows, column] = np.maximum(alpha[rows, column], c)
    if not soft:
        alpha[v < 1 - spread] = 1
    return np.clip(tone, 14, 200), alpha


def bundled(rng, width, clumps=7, count=46):
    """Draw a few thin bundles side by side. They drift apart, so that a curl shows gaps instead of a flat ribbon."""
    v = np.linspace(0, 1, SIZE)
    tone, alpha = np.full((SIZE, width), 40.), np.zeros((SIZE, width))
    for k in rng.permutation(clumps):
        middle = width * (.5 + .86 * ((k + .5) / clumps - .5)) + 3.4 * np.sin(v * rng.uniform(9, 19) + 6 * rng.random()) + 2. * np.sin(v * rng.uniform(24, 40))
        size, bright = rng.uniform(2.2, 4.4), rng.normal(0, 13)
        for place in np.sort(abs(rng.normal(0, .5, count)))[::-1] * rng.choice((-1, 1), count):
            path = middle + place * size + .7 * np.sin(v * rng.uniform(10, 40) + 6 * rng.random())
            end = 1 - (1 - TIPS) * min(1, .04 + abs(.42 + .22 * rng.normal()))
            half = rng.uniform(.6, 1.) * ramp(end + .004, end - .06, v)
            light = 112 - 62 * min(1, abs(place)) + bright + 12 * rng.normal()
            column = np.floor(path).astype(int)[:, None] + np.arange(-1, 3)
            cover = np.clip(half[:, None] + .5 - abs(column + .5 - path[:, None]), 0, 1) * (half > .02)[:, None]
            rows, places = np.nonzero((cover > 0) & (column >= 0) & (column < width))
            c, column = cover[rows, places], column[rows, places]
            tone[rows, column] += c * (light - tone[rows, column])
            alpha[rows, column] = np.maximum(alpha[rows, column], c)
    return np.clip(tone, 14, 200), alpha


def haze(v):
    """Let the opacity that the shader derives fall evenly from the middle to the bald end."""
    opacity = np.clip((BALD - v) / (BALD - .5), 0, 1)
    return .02 + .71 * (.5 - np.sin(np.arcsin(1 - 2 * opacity) / 3))


def crop(rng, width):
    """Scatter short cut hairs. Below the middle they get shorter and rarer like a clipper fade."""
    v = np.linspace(0, 1, SIZE)
    tone = np.full((SIZE, width), 60.)
    alpha = np.broadcast_to(np.where(v < .5, 1, haze(v))[:, None], tone.shape).copy()
    alpha[v > BALD] = 0
    count = 34000
    rows = np.sort(rng.integers(-24, int((BALD - .02) * SIZE), count))
    share = np.clip((BALD - rows / SIZE) / (BALD - .5), 0, 1)
    keep = np.flatnonzero(rng.random(count) < .10 + .90 * share ** 1.6)
    for i in rng.permutation(keep):
        size = int(rng.integers(12, 27) * (.42 + .58 * share[i] ** 3))
        t = np.arange(size)
        y = rows[i] + t
        x = (rng.random() * width + t * rng.normal(0, .16)).astype(int) % width
        inside = (y >= 0) & (y < BALD * SIZE)
        y, x = y[inside], x[inside]
        shade = 84 + 30 * rng.normal() + 16 * np.sin(t[inside] / size * 3.14)
        for k, cover in ((0, 1.), (1, .62)):
            column = (x + k) % width
            tone[y, column] += cover * (shade - tone[y, column])
            alpha[y, column] = np.maximum(alpha[y, column], cover * (.55 + .42 * share[i]))
    return tone, alpha


def coils(rng, width, height, count=26):
    """Scatter tiny spirals that get rarer from the root at the bottom to the tips at the top."""
    tone, alpha = np.full((height, width), 60.), np.zeros((height, width))
    for _ in range(count):
        t = np.linspace(0, 1, 420)
        size = rng.uniform(5, 10) * (1 - .35 * t)
        spin = rng.choice((-1, 1)) * t * rng.uniform(16, 30) + 6.28 * rng.random()
        top = height * rng.triangular(.02, .55, .9)
        x = rng.uniform(.18, .82) * width + size * np.cos(spin) + rng.normal(0, 8) * t
        y = height + 8 + (top - height) * t + size * .8 * np.sin(spin)
        light = 92 + 24 * rng.normal() + 26 * np.sin(spin)
        for dx in (0, 1):
            for dy in (0, 1):
                column, row = (x + dx).astype(int), (y + dy).astype(int)
                inside = (column > 1) & (column < width - 2) & (row > 1) & (row < height)
                tone[row[inside], column[inside]] = light[inside]
                alpha[row[inside], column[inside]] = 1
    return np.clip(tone, 14, 200), alpha


def woven(rng, width, height, period, count):
    """Draw two strands around each other or three over and under each other. The pattern repeats after each period."""
    y, x = np.mgrid[0:height, 0:width]
    x = (x + .5) / width * 2 - 1
    tone, depth = np.full((height, width), 16.), np.full((height, width), -9.)
    for k in range(count):
        a = 2 * PI * (y / period + k / count)
        across = (x - .52 * np.sin(a)) / .48
        dome = np.sqrt(np.maximum(1 - across ** 2, 0))
        over = np.cos(a) if count == 2 else np.sin(2 * a)
        level = np.where(abs(across) < 1, .55 * over + .5 * dome, -9.)
        fibre = 9 * np.sin(across * 23 + 2 * k) + 6 * np.sin(across * 41 + k)
        light = 18 + 92 * dome ** 1.4 * (.72 + .28 * over) + fibre * dome
        tone, depth = np.where(level > depth, light, tone), np.maximum(level, depth)
    return tone + 4 * rng.normal(size=tone.shape), np.ones_like(tone)


def level(tone, alpha):
    """Give every band the same mean tone, because the shader measures brightness against it."""
    return np.clip(tone * 85 / tone[alpha > .9].mean(), 14, 200)


def chunk(key, data):
    return struct.pack(">I", len(data)) + key + data + struct.pack(">I", zlib.crc32(key + data))


def png(path, pixels):
    height, width, _ = pixels.shape
    rows = b"".join(b"\0" + row.tobytes() for row in pixels)
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
                     + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))


def atlas(path):
    rng = np.random.default_rng(4307)
    tone, alpha = np.full((SIZE, SIZE), 85.), np.zeros((SIZE, SIZE))

    def band(limits, margin=5):
        a, b = (int(round(k * SIZE)) for k in limits)
        return slice(max(0, a - margin), min(SIZE, b + margin))

    def place(limits, picture, rows=slice(None)):
        area = band(limits) if limits is not CROP else band(limits, margin=9)
        height = len(range(*rows.indices(SIZE)))
        values, cover = picture(area.stop - area.start, height)
        tone[rows, area], alpha[rows, area] = level(values, cover), cover

    place(CROP, lambda width, _: crop(rng, width))
    for limits, count, soft in ((SHEET, 1500, 0), (LOCK, 540, 1), (WISP, 190, 1), (SOLID, 700, 0)):
        place(limits, lambda width, _: paint(rng, width, count, 0 if limits is SOLID else 1 - TIPS, soft))
    place(CURL, lambda width, _: bundled(rng, width))
    alpha[int(ROPE * SIZE) + 6:, band(SOLID)] = 0
    patch = slice(int(PATCH[0] * SIZE), int(PATCH[1] * SIZE))
    place(COILS, lambda width, height: coils(rng, width, height), patch)
    for limits, count in ((TWIST, 2), (PLAIT, 3)):
        place(limits, lambda width, height: woven(rng, width, height, (REPEAT[1] - REPEAT[0]) * SIZE / count, count), patch)
    data = np.stack((tone, tone, tone, 255 * alpha), axis=-1).clip(0, 255).astype("u1")
    png(path, data)
