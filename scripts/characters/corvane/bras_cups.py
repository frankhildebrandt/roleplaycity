"""Mould cups, folds and seam furrows by raising the outer cloth from the fitted torso."""

from typing import NamedTuple

import numpy as np

from complexion import fade
from corvane.bras_outline import beyond, copies, near, place, smooth
from gltf import normals
from underwear.panels import BUTTON, CLOTH, SKIN

# The male chest keeps the seams and folds but only a trace of the cup.
FLAT = 0.22


class Cup(NamedTuple):
    """A cup around its centre. Radii are measured sideways, downwards and upwards, the height is its volume."""
    height: float = 11
    x: float = 78
    y: float = -110
    wide: float = 70
    low: float = 66
    high: float = 84
    form: str = "dome"
    relief: str = ""


def polar(cup, x, y):
    """Return the radius, one at the wire, and the angle around the cup centre."""
    across = (abs(x) - cup.x) / cup.wide
    up = (y - cup.y) / np.where(y < cup.y, cup.low, cup.high)
    return np.hypot(across, up), np.arctan2(up, across)


def wire(cup, start=-172, end=12, count=11):
    """Trace the wire below one cup from the breastbone to the arm, in degrees."""
    angle = np.radians(np.linspace(start, end, count))
    across, up = np.cos(angle), np.sin(angle)
    return tuple(zip(cup.x + cup.wide * across, cup.y + np.where(up < 0, cup.low, cup.high) * up))


def volume(cup, radius, y):
    """Return the height of the plain cup."""
    inner = np.clip(radius, 0, 1)
    if cup.form == "cone":
        return cup.height * (1.12 - np.sqrt(inner**2 + 0.02))
    if cup.form == "shelf":
        return cup.height * (1 - inner**4) * fade(cup.y - 1.25 * cup.low, cup.y + 20, y)
    if cup.form == "wide":
        return 0.72 * cup.height * (1 - inner**4)
    return cup.height * (1 - inner**2)


def relief(cup, x, y, radius, angle):
    """Return folds, tucks and quilting on the cup in millimetres."""
    across, inner = abs(x) - cup.x, fade(1.02, 0.80, radius)
    if cup.relief == "gathers":
        dx, dy = abs(x) - 6, y + 146
        return 1.6 * inner * np.cos(17 * np.arctan2(dy, dx)) * fade(20, 50, np.hypot(dx, dy))
    if cup.relief == "rays":
        return 1.7 * inner * np.cos(14 * angle) * fade(0.12, 0.45, radius)
    if cup.relief == "rings":
        return 1.5 * inner * np.cos(2 * np.pi * radius * 4)
    if cup.relief == "quilt":
        size = 21
        return 3.4 * inner * abs(np.sin(np.pi * (across + y) / size) * np.sin(np.pi * (across - y) / size))**0.6
    if cup.relief == "pleats":
        return 1.8 * inner * np.cos(2 * np.pi * across / 17)
    return np.zeros_like(x)


def furrow(piece, seams):
    """Sink every seam so that the panels between them puff up slightly."""
    v = piece.values
    depth = np.zeros_like(v["x"])
    for line in seams:
        distance, _ = near(smooth(line.points), *place(piece))
        distance = distance + beyond(piece, line.side)
        depth = np.maximum(depth, np.exp(-(distance / 5)**2))
    return depth


def mould(piece, cut, male):
    """Raise the cups, their folds, padded straps and metal parts, then turn the shading with the cloth."""
    v, cup = piece.values, cut.cup
    front = 1 - v["back"]
    radius, angle = polar(cup, v["x"], v["y"])
    clear = fade(0, 24, v["edge"])
    plain = volume(cup, radius, v["y"]) * (FLAT if male else 1)
    rise = clear * (plain + relief(cup, v["x"], v["y"], radius, angle) + 1.8)
    rise = rise * front - 1.5 * clear * front * furrow(piece, copies(cut.seams))
    rise = np.maximum(0, rise)
    if cut.pad:
        rise += cut.pad * fade(0.5, 6, v["edge"]) * fade(4, -10, v["body"])
    metal = np.zeros(len(rise))
    metal[piece.faces[piece.material == BUTTON]] = 1.4
    raise_cloth(piece, rise + metal * (v["edge"] > 0.5))


def raise_cloth(piece, rise):
    """Move the outer cloth along its normal by millimetres and update the normals away from the cut edges."""
    v, cloth = piece.values, piece.material >= CLOTH
    faces = piece.faces[cloth]
    before = normals(v["outer"], faces)
    v["outer"] = v["outer"] + 0.001 * rise[:, None] * v["normal"]
    turned = v["normal"] + normals(v["outer"], faces) - before
    inner = np.setdiff1d(faces, piece.faces[piece.material == SKIN])
    v["normal"] = v["normal"].copy()
    v["normal"][inner] = turned[inner] / np.linalg.norm(turned[inner], axis=1)[:, None]
