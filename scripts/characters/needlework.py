"""Fine applied details shared by the shirts and jackets of Tidenbruch."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

SEQUIN = 5
FACING = 6


def applique(panel, left, right, role, lift, columns):
    """Keep both faces of a thin patch parallel across the spine, including the end caps."""
    surface, shell = panel.surface, panel.shell
    grid = np.linspace(panel.xy(left), panel.xy(right), columns)
    along = grid[0, -1] - grid[0, 0]
    across = grid[-1, 0] - grid[0, 0]
    if (along[0] * across[1] - along[1] * across[0]) * surface.outward < 0:
        grid = grid[::-1]
    rows = [surface.pin(line, lift * 0.001) for line in grid]
    outer = np.array([shell.add(row) for row in rows])
    lining = np.array([shell.add(surface.raise_by(row, -0.001)) for row in rows])
    for i in range(columns - 1):
        shell.band(outer[i], outer[i + 1], role, False)
        shell.band(lining[i + 1], lining[i], role, False)
    shell.band(lining[0], outer[0], role, False)
    shell.band(outer[-1], lining[-1], role, False)
    shell.band(outer[:, 0], lining[:, 0], role, False)
    shell.band(lining[:, -1], outer[:, -1], role, False)


def piping(panel, path, width=2, role=STITCH, lift=1.6):
    """Sample short stitches closely enough to lie flush on a curved chest."""
    points = []
    for a, b in zip(path, path[1:]):
        count = int(np.ceil(np.linalg.norm(np.subtract(b, a)) / 9))
        points.extend(np.linspace(a, b, count, endpoint=False))
    line = np.array([*points, path[-1]])
    normal = np.gradient(line, axis=0)[:, ::-1] * [-1, 1]
    edge = 0.5 * width * normal / np.linalg.norm(normal, axis=1, keepdims=True)
    applique(panel, line - edge, line + edge, role, lift, 2)


def pocket(panel, x, y, width, depth, slope=0):
    """Topstitch a mitred patch pocket with a slim folded opening."""
    t = np.linspace(0, 1, 8)
    half = width / 2 - 9 * np.maximum(0, 7 * t - 6)
    left = np.column_stack((x - half, y + depth * t - slope * 0.5))
    right = np.column_stack((x + half, y + depth * t + slope * 0.5))
    applique(panel, left, right, CLOTH, 2.4, 8)
    piping(panel, [*left, *right[::-1]], 1.8, STITCH, 4)
    piping(panel, [left[0], right[0]], 7, BAND, 4)


def darn(panel, x, y, width, height, slant, cloth=BAND):
    """Secure a skew scrap with broken rows of running stitch and one frayed edge."""
    t = np.linspace(0, 1, 11)
    drift = np.sin(t * 19) * 1.7 + 4 * t
    left = np.column_stack((x + drift, y + height * t))
    right = np.column_stack((x + width - drift, y + height * t + slant))
    applique(panel, left, right, cloth, 2.1, max(5, int(width // 10)))
    thread = CLOTH if cloth == STITCH else STITCH
    for side in (left, right):
        for i in range(0, len(t) - 1, 2):
            start = side[i] + [4 if side is left else -4, 2]
            panel.tape([start, start + [1, height / 10]], 1.8, thread, 4.2)
    for row in (0.12, 0.84):
        for u in np.arange(0.10, 0.83, 0.18):
            start = [x + width * u, y + height * row + slant * u]
            panel.tape([start, np.add(start, [width * 0.1, slant * 0.1 + 1])], 2, thread, 4.3)
    for offset in (0.19, 0.34, 0.59, 0.67):
        tip = [x + width * offset, y + height + slant * offset]
        panel.tape([np.subtract(tip, [1, 3]), np.add(tip, [2, 4 + offset * 8])], 1.7, thread, 3.2)


def embroidery(badge, rows, role, lift):
    """Interpolate the embroidered outline closely enough to lie flat over each shoulder blade."""
    y, left, right = np.array(rows).T
    levels = np.unique(np.concatenate((y, np.linspace(y[0], y[-1], int(badge.scale * np.ptp(y) / 9) + 1))))
    a = badge.place(np.column_stack((np.interp(levels, y, left), levels)))
    b = badge.place(np.column_stack((np.interp(levels, y, right), levels)))
    applique(badge.panel, a, b, role, lift, max(3, int(8 * badge.scale)))


def crow(badge):
    """Embroider two swept wings around a forked tail and an off-centre beak."""
    for side in (-1, 1):
        wing = [(-67, 110, 115), (-51, 74, 105), (-31, 39, 93), (-13, 14, 70), (5, 6, 51), (22, 8, 28)]
        embroidery(badge, [(y, a * side, b * side) for y, a, b in wing], BAND, 1.8)
        for i in range(2):
            path = [(side * (87 - 15 * i), -29 + 15 * i), (side * (38 - 9 * i), -4 + 14 * i)]
            piping(badge.panel, badge.place(path), 5 * badge.scale, CLOTH, 3.2)
        embroidery(badge, [(16, 5 * side, 14 * side), (51, 4 * side, 34 * side),
                           (68, 23 * side, 40 * side)], BAND, 2.0)
    embroidery(badge, [(-39, -7, 11), (-30, -15, 23), (-23, -18, 38), (-17, -19, 15),
                       (5, -17, 18), (30, -9, 10), (59, -3, 5)], STITCH, 3.1)
    badge.stripe([(4, -26), (12, -28)], 4, BUTTON, 4.5)
