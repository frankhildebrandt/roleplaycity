"""Fit open sleeves and bells on the tights helper independently of the visible limbs."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from gltf import normals
from layers_sport import stitch
from tops.edges import open_rim
from tops.tailor import folds
from underwear.panels import STITCH

from .shell import unit

BELLS = ("kaftan", "gothic", "stars")
GATHERED = ("knit", "tiered", "dirndl", "cabana", "grove")


def snug(cut):
    """Keep ribbed and gathered cuffs and long fitted sleeves close to the arm."""
    return cut.style in GATHERED or (cut.sleeve > 1.55 and cut.style not in BELLS)


def free_arms(cut):
    """List the open sleeves by their index among the neck, left and right edges."""
    if not cut.sleeve:
        return ()
    return (2,) if cut.style == "punk" or cut.neck == "single" else (1, 2)


def room(cut):
    """Measure the gap in metres between a finished straight cuff and the arm."""
    return 0.005 if snug(cut) else 0.013 + 0.7 * cut.ease


def reach(cut):
    """Measure how far the skin continues behind the cuff."""
    return 0.085 if cut.style in BELLS else 0.063


def seams(points, panels, borders, skin, free):
    """Keep fitted skin seams. Drop triangles spanning a loose border before levelling it."""
    if free:
        loose = np.concatenate([borders[i] for i in free])
        panels = panels[~np.isin(panels, loose).all(axis=1)]
    rims, faces = [], [panels]
    for i, (border, edge) in enumerate(zip(borders, skin, strict=True)):
        if i in free:
            rims.append(border[np.isin(border, panels)])
        else:
            faces.append(list(stitch(points, border, edge)))
            rims.append(edge)
    return np.vstack(faces), rims


def plane(model, cut, index):
    """Measure trouser length from the floor and sleeve length along the actual arm."""
    if index >= 3:
        return [0, model.joints["thigh_r"][1] * cut.hem, 0], np.array([0, -1, 0])
    side = "l" if index == 1 else "r"
    joints = [model.joints[f"{joint}_{side}"] for joint in ("upperarm", "lowerarm", "hand")]
    segment = int(cut.sleeve >= 1)
    start, axis = joints[segment], joints[segment + 1] - joints[segment]
    return start + (cut.sleeve - segment) * axis, axis / np.linalg.norm(axis)


def tuck(points, skin, free, model, cut, hang):
    """Draw the covered end of each arm towards its axis so that no armpit pushes it through a short sleeve."""
    ids = np.unique(skin)
    ids = ids[(hang[ids] > 0) & (hang[ids] < 0.2)]
    for i in free:
        side = ids[points[ids, 0] * (1 if i == 2 else -1) > 0]
        origin, axis = plane(model, cut, i)
        radius = points[side] - origin
        radius -= (radius @ axis)[:, None] * axis
        points[side] -= 0.4 * fade(0, 0.055, hang[side])[:, None] * radius


def turn(shell, rims, free, model, cut, rest):
    """Recover the length lost to seam smoothing, then roll the free edges inward."""
    points = shell.rows[0][:, :3]
    for i in free:
        origin, axis = plane(model, cut, i)
        edge = rims[i]
        for layer in (points, rest):
            layer[edge] += ((origin - layer[edge]) @ axis)[:, None] * axis
        if i < 3:
            centre = rest[edge].mean(axis=0)
            width = np.linalg.norm(rest[edge] - centre, axis=1) + room(cut)
            if cut.style in BELLS:
                wave = folds(points[edge], model, cut.sleeve, 0)
                width = np.median(width) - room(cut) + 0.026 + 0.005 * wave
            points[edge] = centre + width[:, None] * unit(points[edge] - centre)
    smooth = normals(points, shell.faces[0])
    piece = SimpleNamespace(points=rest, values={"normal": smooth})
    for i in free:
        open_rim(shell, piece, rims[i], 0.0016, lining=STITCH, movable=i >= 3 or not snug(cut))
