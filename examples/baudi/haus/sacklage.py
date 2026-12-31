"""Sewn sacks under load. Flat where they carry each other, full in between."""

import numpy as np

CORNER = 3
LEVELS = (0, .3, .7, 1)
INSET = (.021, .002, 0, .019)


def outline(size, radius, inset, swell):
    """Twelve corner points and one per long side, counter-clockwise from the lower left corner."""
    w, d = (n/2 - inset for n in size)
    r = radius
    points = []
    for x, y, start in ((-w+r, -d+r, 180), (w-r, -d+r, 270), (w-r, d-r, 0), (-w+r, d-r, 90)):
        for angle in np.radians(start + np.linspace(0, 90, CORNER)):
            points.append((x + r*np.cos(angle), y + r*np.sin(angle)))
    return np.array(points[:3] + [(0, -d-swell[0])] + points[3:9] + [(0, d+swell[1])] + points[9:])


def surface(size, z, turn, at, rng):
    """Rings of one sack from its lower to its upper contact plane."""
    w, d = size
    swell = rng.uniform(-.004, .003, 2)
    angle = np.radians(turn)
    rotate = np.array(((np.cos(angle), np.sin(angle)), (-np.sin(angle), np.cos(angle))))
    rings = []
    for level, inset in zip(LEVELS, INSET):
        slack = inset*rng.uniform(.8, 1.25)
        ring = outline((w, d), .034, slack, swell*(1-level*.4)) @ rotate + at
        rings.append(np.column_stack((ring, np.full(len(ring), z[0] + level*(z[1]-z[0])))))
    return np.array(rings)


def pressure(rings):
    """Average normals over the skin, tilted up or down at the contact edges."""
    along = np.roll(rings, -1, 1) - np.roll(rings, 1, 1)
    across = np.gradient(rings, axis=0)
    normal = np.cross(along, across)
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    normal[0, :, 2] -= .8
    normal[-1, :, 2] += .8
    return normal/np.linalg.norm(normal, axis=2, keepdims=True)


# The four faces share their corner midpoints. Each entry lists ring indices from left to right.
FACES = ((1, 2, 3, 4, 5), (5, 6, 7, 8), (8, 9, 10, 11, 12), (12, 13, 0, 1))


def sack(patches, rings, skins, top, floor):
    """Skins hold the region of the faces -Y, +X, +Y and -X. Top and floor add the broad sides."""
    normals = pressure(rings)
    for indices, region in zip(FACES, skins):
        index = list(indices)
        run = rings[1:3, index].mean(0)
        reach = np.concatenate(((0,), np.cumsum(np.linalg.norm(np.diff(run, axis=0), axis=1))))
        patches.grid(rings[:, index], normals[:, index], reach/reach[-1], 1 - np.array(LEVELS)[:, None], region)
    low, high = rings[..., :2].min((0, 1)), rings[..., :2].max((0, 1))
    for ring, sign, region in ((rings[0, ::-1], -1, floor), (rings[-1], 1, top)):
        u, v = ((ring[:, :2] - low)/(high-low)).T
        patches.fan(ring, (0, 0, sign), u, 1-v, region)
