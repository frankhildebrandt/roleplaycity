"""Private double-faced sliders, full-height vanity, seat and clothes hooks."""

from math import cos, pi, sin

import greenware as gw
import numpy as np
from PIL import Image

from examples.friseur.polster import pad
from finishes import BRASS, BRONZE, CLADDING, FUND, HAVN, INK, LIGHT, OAK, RUST, SEIDE, SLATE, WALNUT, WIND, timber


def slider(m, design):
    """A 120 cm door with a recessed pull on either face. Travel is along local +X."""
    face = OAK if design == WIND else design.body
    m.box(design.dark if m.near else face, (0, 0, 1.22), (1.2, 0.091, 2.44))
    m.solid("leaf", (0, 0, 1.22), (1.2, 0.11, 2.44))
    if not m.near:
        return
    for sign in (-1, 1):
        y = sign * 0.053
        m.box(face, (0, y, 1.25), (1.101, 0.024, 2.28))
        m.box(design.trim, (0, y, 0.075), (1.142, 0.031, 0.107))
        m.box(design.dark, (-0.441, sign * 0.07, 1.117), (0.122, 0.019, 0.386), 0.008)
        m.box(design.accent, (-0.457, sign * 0.084, 1.117), (0.034, 0.031, 0.309), 0.007)
        if not m.fine:
            continue
        if design in (WIND, HAVN):
            m.panel(CLADDING[design], (0, sign * 0.067, 1.258), 1.083, 2.213,
                    (0, 0, 180 if sign > 0 else 0), (0.598, 1))
            m.box(design.accent, (0.349, sign * 0.072, 1.256), (0.022, 0.017, 2.221))
        elif design == SEIDE:
            for h, z in ((1.221, 1.568), (0.518, 0.595)):
                for side in (-1, 1):
                    m.box(BRASS, (side * 0.317, sign * 0.07, z), (0.025, 0.018, h))
                    m.box(BRASS, (0, sign * 0.071, z + h / 2 * side), (0.659, 0.02, 0.024))
        else:
            for i in range(5):
                m.box(FUND.dark, (0, sign * 0.068, 1.894 + 0.054 * i), (0.654, 0.019, 0.026))
            m.box(FUND.trim, (0, sign * 0.069, 0.205), (1.099, 0.016, 0.09))


def silvering():
    """Baked softbox streaks stand in for a live mirror in the opaque base-colour pass."""
    y, x = np.indices((384, 192)) / 192
    streak = (x + 1.31 * y) % 1.624
    brightness = 0.89 + 0.087 * np.cos(pi * y - 0.84) + 0.068 * np.sin(pi * x)
    brightness += 0.103 * ((streak < 0.157) | ((streak > 0.208) & (streak < 0.236)))
    colours = np.clip(brightness[..., None] * (181, 207, 212), 0, 255)
    return Image.fromarray(colours.astype("uint8"))


def mirror(m):
    steps = (36, 12, 6)[m.lod]

    def arch(r):
        return [(-r, 0.625 - r), (r, 0.625 - r)] + [
            (r * cos(pi * i / steps), 1.612 + r * sin(pi * i / steps)) for i in range(steps + 1)]

    m.put(WALNUT, gw.loft([arch(0.625)], 0.046, axis="-y"))
    if m.near:
        m.put(BRASS, gw.loft([arch(0.606)], 0.012, axis="-y", at=(0, -.04, 0)))
    outline = arch(0.566)
    m.put(silvering, gw.mesh([(x, -0.058, z) for x, z in outline],
                            [(0, i, i + 1) for i in range(1, len(outline) - 1)],
                            uv0=[(0.5 + x / 1.145, 1 - z / 2.25) for x, z in outline]))
    if m.fine:
        for side in (-1, 1):
            m.box(LIGHT, (side * 0.595, -0.057, 0.863), (0.029, 0.016, 1.374), .006)
            m.disc(BRONZE, (side * 0.597, -0.052, 0.085), 0.016, 0.02, "+y", 16)


def bench(m):
    """Upholstered 47 cm seat and a slatted shoe shelf."""
    m.solid("seat", (0, 0, 0.235), (1.14, 0.469, 0.47))
    pad(m, "#51726b", (0, 0, 0.35), (1.148, 0.484, 0.12), 0.081)
    m.box(WALNUT, (0, 0, 0.333), (1.151, 0.48, 0.061), 0.014)
    if not m.near:
        m.box(OAK, (0, 0, 0.157), (1.02, 0.403, 0.314))
        return
    for side in (-1, 1):
        for end in (-1, 1):
            m.box(OAK, (side * 0.484, end * 0.183, 0.165), (0.067, 0.058, 0.33), 0.008)
            if m.fine:
                m.box(BRASS, (side * 0.484, end * 0.183, 0.031), (0.073, 0.063, 0.059))
        m.box(RUST, (side * 0.484, 0, 0.112), (0.058, 0.39, 0.052))
    for i in range(-2, 3):
        m.box(OAK, (0, i * 0.066, 0.151), (1.036, 0.051, 0.03), 0.004)
    if m.fine:
        m.box(BRASS, (0, 0, 0.36), (1.154, 0.487, 0.011), 0.004)


def plank():
    return timber((201, 145, 90)).crop((0, 2, 256, 31))


def hooks(m):
    m.box(OAK, (0, -0.033, 0.123), (1.25, 0.066, 0.246), 0.014)
    if m.fine:
        m.panel(plank, (0, -.067, .123), 1.222, .218)
    for x in (-0.443, 0, 0.443):
        if not m.near:
            m.box(INK, (x, -0.102, 0.157), (0.042, 0.091, 0.14))
            continue
        m.disc(BRONZE, (x, -0.071, 0.123), 0.061, 0.032, "+y", 20 if m.fine else 12)
        m.rail(INK, [(x, -0.069, 0.123), (x, -0.177, 0.116), (x, -0.195, 0.205)], 0.017, 0.036)
        m.disc(BRASS, (x, -0.195, 0.207), 0.028, 0.037, sides=16 if m.fine else 10)
    if m.fine:
        for x in (-0.566, 0.566):
            m.disc(BRONZE, (x, -0.062, 0.123), 0.018, 0.022, "+y", 8)
    if m.near:
        m.rail(BRONZE, [(0, -0.15, 0.048), (-0.032, -0.15, 0.105), (0, -0.15, 0.151),
                        (0.041, -0.15, 0.14), (0.046, -0.15, 0.112)], 0.006, sides=6)
        m.rail(RUST, [(-0.234, -0.15, -0.044), (0, -0.15, 0.048), (0.234, -0.15, -0.044)],
               0.017, 0.031, sides=6)
        m.disc(RUST, (0, -0.15, -0.045), 0.009, 0.475, "+x", 6)


def weave():
    """Concentric hemp braid with two dark borders."""
    y, x = np.indices((256, 256)) - 127.5
    r = np.hypot(x, y)
    thread = np.cos(r * 2.8 + 0.69 * np.sin(77 * np.arctan2(y, x)))
    colour = np.array((206, 177, 139))
    pixels = (colour + thread[..., None] * 9).astype("uint8")
    pixels[((r > 104) & (r < 108)) | ((r > 112) & (r < 121))] = (69, 76, 72)
    return Image.fromarray(pixels)


def mat(m):
    """The centre of the round mat doubles as the local outfit selection point."""
    m.disc(SLATE, (0, 0, 0.004), 0.867, 0.008, sides=56 if m.fine else 32)
    if m.near:
        m.panel(weave, (0, 0, 0.01), 1.71, 1.71, (-90, 0, 0), circle=True)
