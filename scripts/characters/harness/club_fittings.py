"""Hard fittings of the club series: metal frames, plug buckles and zips."""

import numpy as np

from harness.kit import DARK, METAL, STEEL
from harness.surface import unit

ROUND = (180, 120, 60, 0, -60, -120)


def belt(h, level, width):
    """Close a level strap around the body, starting at the back. It rests evenly on the parts that end below it."""
    path = h.path(*(h.side(angle, level) for angle in ROUND), closed=True)
    reach = 0.0005 * width + 0.001
    h.surface.cover(path.points, reach, h.surface.lifted(path.points, reach).max())
    return h.strap(path, width=width)


def collar(h, width):
    """Close a strap around the neck. It drops towards the throat to stay clear of the chin."""
    level = 500 * (h.surface.neck - h.surface.shoulder) + 69
    return h.strap(*(h.side(angle, level - 13 * np.cos(np.radians(angle))) for angle in range(180, -180, -45)),
                   width=width, closed=True)


def rim(h, ring, right, up):
    """Return the spot on a ring that lies in one direction, so that a chain can hang from the metal."""
    return h.surface.settle((ring.spot + 0.001 * ring.radius * unit(np.array([right, up, 0.0])))[None])[0][0]


def meet(path, x):
    """Return the spot of a path at a distance from the middle."""
    return path.points[abs(path.points[:, 0] - x).argmin()]


def frame(h, spot, radius, corners=3, turn=180, thick=4):
    """Lay a rounded metal polygon onto the body. Return one anchor per edge.

    The turn leads from the top to the first corner. The others follow towards positive x, in front and behind.
    """
    height = 1000 * h.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0]
    centre, axes = h.frame(spot, lift=height + 0.5 * thick)
    axes[1] *= np.sign(axes[1][0])
    angles = np.radians(turn + np.arange(corners) * 360 / corners)
    tips = 0.001 * radius * np.column_stack((np.cos(angles), np.sin(angles)))
    before, after = np.roll(tips, 1, axis=0), np.roll(tips, -1, axis=0)
    line = np.stack((0.86 * tips + 0.14 * before, 0.955 * tips + 0.0225 * (before + after),
                     0.86 * tips + 0.14 * after), axis=1).reshape(-1, 2)
    h.wire(centre + line @ axes[:2], thick, spot)
    return h.surface.settle(centre + 0.46 * (tips + after) @ axes[:2])[0]


def block(h, path, share, start, stop, width, base, height, role):
    """Place a bevelled block onto a strap. Start and stop run along it in millimetres."""
    spot, axes = path.at(share)
    half, low, high = 0.0005 * width, path.top(share) + 0.001 * base, path.top(share) + 0.001 * (base + height)
    bevel = min(0.0012, 0.3 * (high - low))
    profile = np.array([(-half, low), (-half, high - bevel), (-half + bevel, high), (half - bevel, high),
                        (half, high - bevel), (half, low)])
    h.solid(role, [spot + 0.001 * along * axes[0] + profile @ axes[1:] for along in (start, stop)], spot)


def plug(h, path, share, role=METAL):
    """Close a strap with a side release buckle: a housing, the plug with two catches and a ladder lock."""
    width = path.width + 7
    with h.rigid():
        block(h, path, share, -15, 5, width, -0.4, 5.2, role)
        block(h, path, share, -10, 0, 0.5 * width, 4.6, 0.7, DARK)
        block(h, path, share, 5, 9, width - 7, -0.4, 3.6, DARK)
        block(h, path, share, 9, 19, width, -0.4, 4.4, role)
        block(h, path, share, 12.5, 14.5, width - 6, 3.8, 0.7, DARK)


def zipper(h, path, *, pitch=4.2, slider=0.08):
    """Close a tape with interlocking teeth, a slider and a ring to pull it."""
    count = int(1000 * path.length * 0.94 / pitch)
    for i, share in enumerate(np.linspace(0.03, 0.97, count)):
        spot, axes = path.at(share)
        side = 0.0011 * (-1 if i % 2 else 1)
        outline = np.array([(-0.0032, 0), (0, 0.0016), (0.0032, 0)]) + [side, path.top(share)]
        h.solid(METAL, [spot + along * axes[0] + outline @ axes[1:] for along in (-0.0013, 0.0013)], spot)
    with h.rigid():
        block(h, path, slider, -6, 6, 12, 0, 4.4, STEEL)
        spot, axes = path.at(slider)
        angle = np.linspace(0, 2 * np.pi, 16, endpoint=False)
        ring = np.column_stack((0.015 + 0.011 * np.cos(angle), 0.011 * np.sin(angle)))
        h.wire(spot + (path.top(slider) + 0.0036) * axes[2] + ring @ axes[:2], 2.4, spot)
