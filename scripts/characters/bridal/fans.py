"""Pleated and sculpted collars. Each shares the weights of its sewn-in spine anchor."""

import numpy as np

from .trims import flower, stiffen


def section(anchor, x, y, z):
    """Keep the back piece rigid relative to its mount through every body morph and pose."""
    offsets = np.column_stack(np.broadcast_arrays(x, y, z))
    row = np.tile(anchor, (len(offsets), 1))
    row[:, :3] += offsets
    return row


def peacock(back, shoulder, waist):
    """Fold a high fan along fourteen radii. Each scallop carries one inset eye."""
    anchor = back.pin([[0, shoulder - 0.172]], 0.002)
    sweep = np.linspace(0, 14, 113)
    a = 0.112 + (np.pi - 0.224) * sweep / 14
    u = np.sin(np.pi * sweep)**2
    radius = 0.407 + 0.047 * np.sin(a) + 0.036 * u

    def fold(t, lift):
        r = radius * t
        return section(anchor, r * np.cos(a), r * np.sin(a), t * (0.109 - 0.045 * u) + lift)

    rows = [fold(t, 0) for t in (0.035, 0.73, 0.75, 0.94, 0.972, 1)]
    back.shell.facing(rows, [0, 1, 0, 3, 2], fold(0.47, 0.005), closed=False)
    for i in range(4, len(a), 8):
        t = np.linspace(0, 2 * np.pi, 16, endpoint=False)
        centre = rows[2][i] * 0.48 + rows[3][i] * 0.52

        def eye(r, lift):
            x, y = 0.035 * np.cos(t) * r, 0.021 * np.sin(t) * r
            return section(centre, x * np.cos(a[i]) - y * np.sin(a[i]),
                           x * np.sin(a[i]) + y * np.cos(a[i]), 0.14 * x - lift)

        rings = [eye(0.065, 0.013), eye(0.45, 0.019), eye(0.80, 0.009), eye(1, 0.006)]
        back.shell.facing(rings, [4, 1, 2], eye(0.42, -0.009))


def eclipse(back, shoulder, waist):
    """A dark annulus, edged in metal, framed by alternating short and long rays."""
    anchor = back.pin([[0, shoulder - 0.11]], 0.002)
    a = np.linspace(0, 2 * np.pi, 112, endpoint=False)
    tips = (0.075 + 0.040 * np.sin(14 * a)) * np.sin(14 * a)**2

    def orbit(r, depth):
        y = 0.221 + r * np.sin(a)
        return section(anchor, r * np.cos(a), y, depth + 0.21 * y)

    rows = [orbit(r, z) for r, z in ((0.178, 0.024), (0.191, 0.012), (0.250, 0),
                                    (0.262, 0.007), (0.279, 0.012), (0.287 + tips, 0.036))]
    back.shell.facing(rows, [4, 1, 4, 0, 2], orbit(0.225, 0.042))


def scroll(back, shoulder, waist):
    """Curl a single bias-cut ribbon up and away from the covered shoulder."""
    first = back.shell.count
    anchor = back.pin([[0.075, shoulder - 0.115]], 0.003)
    t = np.linspace(0, 1, 91)
    a = 3.78 - t * 11.6
    r = 0.279 - 0.26 * t
    width = 0.009 + 0.057 * np.sin(t**0.54 * np.pi)
    z = 0.045 + 0.083 * np.sin(2.4 * t) + 0.033 * np.sin(2 * a) * t

    def curl(s, depth):
        radius = r - s * width
        return section(anchor, 0.224 + radius * np.cos(a), 0.166 + radius * np.sin(a), z + depth)

    rows = [curl(s, z) for s, z in ((-1, 0), (-0.85, -0.013), (-0.45, -0.028),
                                   (0.45, -0.008), (0.82, -0.025), (1, -0.018))]
    back.shell.facing(rows, [1, 2, 0, 0, 1], curl(0, 0.009), closed=False)
    stiffen(back, 0.075, shoulder - 0.115, first)
    flower(back, 0.075, shoulder - 0.115, 0.056)


def crystals(back, shoulder, waist):
    """Form an uneven crown of pointed, faceted prisms rising out of a strapless back."""
    for side, angles in ((1, [7, 18, 30, 42, 55, 66, 79]), (-1, [23, 39, 51, 65])):
        mount = back.pin([[side * 0.060, shoulder - 0.168]], 0.004)
        for i, angle in enumerate(angles):
            a = np.radians(90 - side * angle)
            length = (0.38 + 0.148 * (i % 2) - 0.017 * i) * (1 if side == 1 else 0.78)
            width = 0.041 + 0.013 * (i % 2)
            along = length * np.array([0.024, 0.50, 1.0, 0.68, 0.52, 0.56])
            across = width * np.array([0.0, -0.91, 0.01, 1.0, 0.08, -0.06])
            depth = (0.188 + 0.022 * i) * along + np.array([-0.011, 0, -0.01, 0, -0.046, 0.041])
            x = along * np.cos(a) - across * np.sin(a)
            y = along * np.sin(a) + across * np.cos(a)
            ids = back.shell.add(section(mount, x, y, depth))
            faces = np.array([[0, 4, 1], [1, 4, 2], [2, 4, 3], [3, 4, 0],
                              [0, 1, 5], [1, 2, 5], [2, 3, 5], [3, 0, 5]])
            back.shell.panel(ids[faces], np.array([1, 2, 0, 0, 0, 2, 1, 0])[:, None])
        back.button(side * 0.060, shoulder - 0.168, 0.023, 0.016)


def lily(back, shoulder, waist):
    """Sweep a cascade of pointed, cupped petals out from the low back."""
    anchor = back.pin([[0, waist + 0.036]], 0.004)
    for i in range(-4, 5):
        a = np.pi / 2 + i * 0.285
        t = np.linspace(0, 1, 16)
        reach = 0.701 - 0.037 * abs(i) - (0.075 if i % 2 == 0 else 0)
        along = (0.018 + t) * reach
        width = 0.003 + 0.124 * np.sin(t**1.40 * np.pi)
        curl = np.sin(t**0.75 * np.pi) * (0.126 + 0.054 * (i % 2)) + 0.040 * t

        def petal(s, lift):
            across = s * width + 0.135 * t**3 * np.sign(i)
            depth = curl + width * s**2 * 0.49 + lift
            return section(anchor, along * np.cos(a) - across * np.sin(a),
                           along * np.sin(a) + across * np.cos(a) + 0.121 * t**3, depth)

        rows = [petal(s, 0) for s in (1, 0.90, 0.42, 0.08, -0.08, -0.42, -0.90, -1)]
        back.shell.facing(rows, [2, 0, 0, 1, 0, 0, 2], petal(0, 0.017), closed=False)
    flower(back, 0, waist + 0.036, 0.043)


COLLARS = {"plume": peacock, "shards": crystals, "storm": scroll, "lily": lily, "eclipse": eclipse}
