"""Shapes that only the gothic series needs: boned panels, tapered leaves, crescents and a spider."""

import numpy as np

from footwear.geometry import strips
from harness.fittings import circle
from harness.kit import MAIN, METAL
from harness.path import lengths


def curve(*knots):
    """Interpolate heights between (angle, y) knots, the same on both sides of the body, with soft corners."""
    angles, heights = np.array(knots, float).T
    offsets = np.linspace(-9, 9, 7)

    def height(angle):
        turned = abs((angle + offsets + 180) % 360 - 180)
        return np.interp(turned, angles, heights).mean()

    return height


def throat(h, angle, rise=0):
    """Find a spot on a slanted line around the neck, a thumb's width below the jaw in front and higher behind."""
    surface = h.surface
    up, down = surface.points[:, 1], surface.values["normal"][:, 1] < -0.5
    jaw = up[down & (abs(surface.turn) < 6) & (up > surface.neck - 0.02)].min()
    slant = 17 - 17 * np.cos(np.radians(angle))
    spot = h.side(angle, 1000 * (jaw - surface.shoulder) - 15 + slant + rise)
    return spot if angle % 180 else surface.settle(spot[None] * [0, 1, 1])[0][0]


def band(h, width):
    """Close a strap around the neck."""
    return h.strap(*(throat(h, angle) for angle in range(180, -180, -30)), width=width, closed=True)


def rivets(h, belt, pitch, **options):
    """Stud a closed belt without a gap at its seam."""
    count = round(1000 * belt.length / pitch)
    for i in range(count):
        h.stud(belt, i / count, **options)


def edge(h, height, start, stop):
    """Bind the rim of a panel."""
    closed = stop - start >= 360
    angles = np.linspace(start, stop, round((stop - start) / 12) + 1)
    return h.strap(*(h.side(a, height(a)) for a in (angles[:-1] if closed else angles)), closed=closed, width=9,
                   stitch=False, thick=1.4)


def boned(h, top, low, start, stop, bones):
    """Fit a panel with bones and bound rims."""
    h.wrap(top, low, start, stop)
    for angle in bones:
        h.bone(angle, top(angle) - 3, low(angle) + 3)
    for height in (top, low):
        edge(h, height, start, stop)


def facing(h, angle, top, low, width=14):
    """Bind an upright edge that carries eyelets or hooks."""
    return h.strap(*(h.side(angle, y) for y in np.linspace(top(angle), low(angle), 4)), width=width)


def leaves(h, paths, width, thick=1.8):
    """Lay a row of pointed leaves whose neighbours overlap in turn."""
    for i, path in enumerate(paths):
        leaf(h, path, width, thick, lift=0.0016 * (i % 2))
    for path in paths:
        h.surface.cover(path.points, 0.0005 * width, 0.001 * thick + 0.0016)


def leaf(h, path, width, thick, lift):
    """Lay a pointed leaf along a path, with a raised middle rib."""
    share = np.linspace(0, 1, len(path.points))
    half = 0.0005 * width * np.clip(1.15 * (1 - share**2.6), 0.03, 1)
    columns = np.array([-1, -1, -0.6, 0, 0.6, 1, 1])
    rise = 0.001 * np.array([-0.3, 0.7, 1, 1.7, 1, 0.7, -0.3]) * thick
    sideways = np.cross(path.normals, path.tangents)
    flat = path.points[:, None] + (half[:, None] * columns)[:, :, None] * sideways[:, None]
    ground, normal = h.surface.settle(flat.reshape(-1, 3))
    below = h.climb(path, half.max())
    points = ground + (below[:, None] + lift + rise).ravel()[:, None] * normal
    faces = h.outward(points, strips(len(share), len(columns), False), normal)
    uv = np.column_stack(((half[:, None] * columns).ravel(), np.repeat(lengths(path.points), len(columns))))
    h.patch(MAIN, points, faces, h.surface.carry(ground), uv)


def crescent(h, spot, radius, *, turn=0, thick=2.4, bite=0.35):
    """Cut a domed crescent from metal. Its horns point up and a turn of 90 degrees tips them sideways."""
    centre, axes = h.frame(spot, lift=1000 * h.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0])
    horn = 0.66 * np.pi
    angle = np.linspace(-horn, horn, 21)
    outer = np.column_stack((-np.cos(angle), np.sin(angle)))
    span = np.linspace(-0.5 * np.pi, 0.5 * np.pi, 21)
    tip, reach = -np.cos(horn), np.sin(horn)
    inner = np.column_stack((tip - (tip + bite) * np.cos(span), reach * np.sin(span)))
    spin = np.radians(turn)
    turned = np.array([[np.cos(spin), np.sin(spin)], [-np.sin(spin), np.cos(spin)]])
    rows = []
    for line, height in ((outer, 0), (outer, 0.6), (0.5 * (outer + inner), 1), (inner, 0.6), (inner, 0)):
        rows.append(centre + 0.001 * radius * line @ turned @ axes[:2] + 0.001 * thick * height * axes[2])
    points = np.array(rows).transpose(1, 0, 2)
    faces = strips(21, 5, False)
    h.fit(METAL, points.reshape(-1, 3), h.outward(points.reshape(-1, 3), faces, np.tile(axes[2], (105, 1))), spot)


def disc(h, spot, radius, *, height=2.6):
    """Set a domed round plate onto everything below it."""
    centre, axes = h.frame(spot, lift=1000 * h.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0])
    rim = circle(16, 0.001 * radius)
    rows = [centre + s * rim @ axes[:2] + 0.001 * z * axes[2]
            for s, z in ((1, 0), (1, 0.4 * height), (0.7, 0.85 * height), (0.05, height))]
    points = np.vstack(rows)
    faces = strips(4, 17, False)
    ring = np.arange(64).reshape(4, 16)[:, np.arange(17) % 16].ravel()
    h.fit(METAL, points, h.outward(points, ring[faces], np.tile(axes[2], (64, 1))), spot)


def rosette(h, spot, radius):
    """Set a round window with six spokes. Straps end at its rim."""
    with h.rigid():
        ring = h.ring(spot, radius)
        centre, axes = h.frame(spot, lift=1000 * h.surface.lifted(np.asarray(spot)[None], 0.001 * radius)[0] + 1.7)
        h.wire(centre + circle(12, 0.00036 * radius) @ axes[:2], 2, spot)
        for way in circle(6) @ axes[:2]:
            h.wire(centre + 0.001 * radius * np.array([0.36, 0.95])[:, None] * way, 1.8, spot, closed=False)
    return ring


def spider(h, spot, *, size=1.0):
    """Seat a metal spider with eight bent legs."""
    lift = 1000 * h.surface.lifted(np.asarray(spot)[None], 0.012)[0]
    centre, axes = h.frame(spot, lift=lift + 1)
    with h.rigid():
        for shift, length, width in ((-5, 7.5, 5.5), (4, 4, 3.5)):
            rim = circle(10)
            rows = [centre + size * 0.001 * ((shift + s * length * rim[:, :1]) * axes[0] + s * width * rim[:, 1:] * axes[1]
                                             + z * axes[2]) for s, z in ((1, 0), (0.9, 2.4), (0.55, 4.4), (0.05, 5))]
            points = np.vstack(rows)
            ring = np.arange(40).reshape(4, 10)[:, np.arange(11) % 10].ravel()
            h.fit(METAL, points, h.outward(points, ring[strips(4, 11, False)], np.tile(axes[2], (40, 1))), spot)
        for side in (-1, 1):
            for root, knee, foot in ((5, 11, 21), (3, 5, 9), (1, -2, -7), (-1, -8, -20)):
                leg = np.array([(root, side * 2, 2), (knee, side * 10, 5), (foot, side * 17, 0.4)])
                h.wire(centre + size * 0.001 * leg @ axes, 1.3 * size, spot, closed=False, sides=4)
