"""Saddlery that several leather designs share: level belts, round plates and pouches."""

import numpy as np

from harness.fittings import circle, rounded
from harness.kit import MAIN, METAL, SHADE, Ring

# Millimetres by which strap ends reach inside a ring.
INSET = 9


def belt(h, y, width, **options):
    """Run a level belt around the body. It starts and ends in the middle of the front."""
    return h.strap(*(h.side(angle, y) for angle in range(0, 360, 30)), width=width, closed=True, **options)


def joint(spot, radius):
    """Reserve room for a ring that close() lays over its straps. They reach inside it to close gaps on wide bodies."""
    return Ring(spot, radius - INSET)


def close(h, *joints):
    """Lay the reserved rings on top of the finished strap ends."""
    for end in joints:
        h.ring(end.spot, end.radius + INSET, thick=4)


def carve(h, spot, base, role, outline, profile):
    """Stack scaled copies of an outline above the body. The profile lists scale and height in millimetres."""
    centre, axes = base
    rows = [centre + 0.001 * np.column_stack((scale * outline, np.full(len(outline), z))) @ axes for scale, z in profile]
    h.solid(role, rows, spot)


def plate(h, spot, radius):
    """Lay a stiff, slightly domed leather disc with a sewn rim, a ring of rivets and a boss."""
    base = h.frame(spot, lift=1000 * h.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0])
    rim = circle(28, radius)
    with h.rigid():
        carve(h, spot, base, MAIN, rim, [(1, -1), (1, 2.4), (0.97, 3.4), (0.88, 3.8), (0.62, 5), (0.01, 6)])
        carve(h, spot, base, SHADE, rim, [(0.91, 3.2), (0.905, 4.1), (0.88, 4.3), (0.875, 3.4)])
        for middle in circle(10, 0.7 * radius):
            rivet(h, spot, base, 2.6, middle, 4)
        rivet(h, spot, base, 9, (0, 0), 5)


def rivet(h, spot, base, radius, middle, z):
    """Set a domed rivet into a stiff part."""
    centre, axes = base
    raised = centre + 0.001 * np.array([*middle, z]) @ axes, axes
    carve(h, spot, raised, METAL, circle(8, radius),
          [(1, -0.6), (0.94, 0.25 * radius), (0.6, 0.42 * radius), (0.02, 0.5 * radius)])


def pouch(h, spot, width=70, length=92):
    """Hang a stiff pouch with a sewn flap and a press stud."""
    base = h.frame(spot, lift=1000 * h.surface.lifted(np.asarray(spot)[None], 0.02)[0])
    drop = [0.24 * length, 0]
    with h.rigid():
        carve(h, spot, base, MAIN, rounded(length, width, 0.14), [(1, -8), (1, 11), (0.95, 14), (0.02, 14.5)])
        flap = rounded(0.54 * length, width + 5, 0.14) + drop
        carve(h, spot, base, SHADE, flap, [(1, 6), (1, 14.8)])
        carve(h, spot, base, MAIN, flap, [(0.985, 14), (0.985, 16), (0.95, 17), (0.02, 17.4)])
        rivet(h, spot, base, 5, (0.05 * length, 0), 16.5)
