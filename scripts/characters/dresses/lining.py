"""Fit the opaque lining to the two leg openings without changing the existing ankle seams."""

import numpy as np

from complexion import fade
from gltf import normals

from .shell import loops, packed
from .stride import leg_weights
from .sweep import hem_at


def underlap(model, cut, rim, exposed, legs):
    """Lift and tuck the hidden leg edges under short hems, then smooth the cut through the skin quads."""
    points = model.points.copy()
    if cut.hem > 0.54:
        ids = np.unique(model.faces[exposed])
        x, y, z = points[ids].T
        lip = hem_at(rim, x)
        if 0.60 <= cut.hem < 0.66:
            y += 0.022 * fade(lip - 0.112, lip - 0.040, y)
            points[ids, 1] = y
            points[ids, 0] -= 0.014 * np.sign(x) * fade(0.135, 0.184, abs(x)) * fade(lip - 0.096, lip - 0.026, y)
        overlap = fade(lip - 0.024, lip + 0.026, y)
        inset = 0.041 if cut.hem > 0.60 else 0.022
        points[ids, 2] += inset * overlap * fade(-0.005, -0.112, z)
    for ring in legs:
        row = points[ring]
        adjacent = (np.roll(row, 1, axis=0) + np.roll(row, -1, axis=0)) / 2
        points[ring] += 0.325 * (adjacent - row)
        points[ring, 1] = row[:, 1] + 0.65 * (row[:, 1].max() - row[:, 1])
    return points


def lining(model, shell, hem, cut, number):
    """Join the turned hem to both legs, leaving only the shared ankle rings open below."""
    hip = model.joints["thigh_r"][1]
    allowance = 0.086 if cut.style == "gothic" else 0.025
    top = max(0.265, min(0.77 * hip, cut.hem * hip + allowance))
    heights = model.points[model.faces, 1]
    exposed = (heights.mean(axis=1) >= 0.20) & (heights.max(axis=1) <= top)
    inner = np.vstack(shell.rows)[hem]
    legs = [ring for ring in loops(model.faces[exposed]) if model.points[ring, 1].mean() > 0.22]
    points = underlap(model, cut, inner, exposed, legs)
    weights = leg_weights(model, cut, points)
    smooth = normals(points, model.faces)
    # On a floor-length skirt the lining can reach the row directly above the shoe seam.
    ankle = points[:, 1] < 0.220
    smooth[ankle] = normals(model.points, model.faces)[ankle]
    model.skin(f"dressLegs{number}", exposed, points, smooth, weights=weights)
    right, left = sorted(legs, key=lambda ids: -model.points[ids, 0].mean())
    inner[:, [0, 2]] *= 0.964
    inner[:, 1] += 0.008
    rim = shell.add(inner)
    shell.band(hem, rim)
    half = len(rim) // 2
    centre = np.linspace(inner[half], inner[0], 9)[1:-1]
    rise = 0.063 if 0.20 < cut.hem < 0.30 else 0.018
    if 0.48 <= cut.hem < 0.60:
        rise = 0
    centre[:, 1] += rise * np.sin(np.linspace(0, np.pi, 9)[1:-1])
    bridge = shell.add(centre)
    for edge, ring in ((np.r_[rim[:half+1], bridge], right), (np.r_[rim[half:], rim[0], bridge[::-1]], left)):
        leg = shell.add(packed(points, model.deltas, weights)[ring])
        shell.sew(edge[::-1], leg[::-1])
