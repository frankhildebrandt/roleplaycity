"""Small rigid fasteners and individual chain links, each pinned to a fitted triangle."""

import numpy as np

from dresses.applique import Surface
from dresses.shell import Shell, packed, unit
from underwear.panels import BUTTON


def backing(shell, piece, model, back=False):
    """Keep pendants and the bow tie over exposed skin attached to the same body targets."""
    support = Shell()
    v = piece.values
    support.add(packed(piece.points, {key: v[key] for key in model.deltas}, v["weights"]))
    support.panel(piece.faces)
    surface = Surface(support, back)
    surface.shell = shell
    return surface


def link(shell, centre, along, across, wire, sides=8):
    """Sweep a closed triangular wire section around an ellipse."""
    angles = np.arange(sides)[:, None] * (2 * np.pi / sides)
    radial = np.cos(angles) * along + np.sin(angles) * across
    axial = unit(np.cross(along, across))
    rings = []
    for angle in np.linspace(0, 2 * np.pi, 3, endpoint=False):
        points = np.repeat(centre[None], sides, axis=0)
        points[:, :3] += radial + wire * (np.cos(angle) * unit(radial) + np.sin(angle) * axial)
        rings.append(shell.add(points))
    for a, b in zip(rings, rings[1:] + rings[:1]):
        shell.band(a, b, BUTTON)


def chains(front, back, shoulder, width):
    """Alternate the lay of the links at each joint and repeat the drop at the V-neck."""
    for level in (0.154, 0.190):
        point = front.pin([[0, shoulder - level]], 0.011)[0]
        link(front.shell, point, [0.010, 0, 0], [0, 0.020, 0], 0.003, 14)
    front.button(0, shoulder - 0.138, 0.007, 0.012)
    front.button(0, shoulder - 0.214, 0.012, 0.012)
    for top, drop, count in ((0.031, 0.103, 17), (0.079, 0.155, 21)):
        t = np.linspace(-1, 1, count)
        path = np.column_stack((0.63 * width * t, shoulder - top - drop * (1 - t**2)))
        centres = back.pin(path, 0.010)
        along = np.gradient(centres[:, :3], axis=0)
        across = unit(np.cross([0, 0, 1], along))
        for i, centre in enumerate(centres):
            lay = 0.0065 * across[i] if i % 2 else 0.003 * across[i] + [0, 0, 0.0055]
            link(back.shell, centre, 0.67 * along[i], lay, 0.0021)
        for point in path[[0, -1]]:
            back.button(*point, 0.008, 0.013)
    back.button(0, shoulder - 0.245, 0.013, 0.012)


def stud(front, x, y, radius=0.008, lift=0.009):
    """Bevel a square rivet to one point, sharing a single skinning anchor."""
    pin = np.repeat(front.pin([[x, y]], lift), 5, axis=0)
    pin[:, :3] += radius * np.array([[-1, -1, 0], [-1, 1, 0], [1, 1, 0], [1, -1, 0], [0, 0, -1.3]])
    faces = np.array([[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [0, 2, 1], [2, 0, 3]])
    front.shell.panel(front.shell.add(pin)[faces], BUTTON)


def buckle(front, x, y, slope):
    """Stand the frame and tongue proud of the belt, at its own angle."""
    corners = np.array([[-32, -22], [32, -22], [32, 22], [-32, 22], [-32, -22]]) * 0.001
    corners[:, 1] += corners[:, 0] * slope
    for a, b in zip(corners, corners[1:]):
        front.tape(np.linspace(a, b, 5) + [x, y], 0.008, BUTTON, 0.014)
    front.tape(np.linspace([x - 0.034, y - 0.034 * slope], [x + 0.010, y], 5), 0.006, BUTTON, 0.016)
