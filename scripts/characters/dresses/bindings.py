"""Raised edge finishes on the neckline, armholes and cuffs."""

import numpy as np

from gltf import normals

from .shell import unit

CUFF, FLAT = 0.19, 0.03


def shifted(row, offset):
    values = row.copy()
    values[:, :3] += offset
    return values


def binding(shell, edge, normal, width, trim, double=False, loft=CUFF):
    """Sweep a folded strip along the cut, keeping the nearest seam's morphs and weights.
    Loft is the share of the width by which the strip stands off the cloth."""
    points = edge[:, :3]
    tangent = unit(np.roll(points, -1, axis=0) - np.roll(points, 1, axis=0))
    inward = unit(np.cross(normal, tangent))
    high = 0.002 + loft * width
    first = shifted(edge, high * normal - inward * 0.002)
    end = shifted(first, width * inward)
    inside = shifted((first + end) / 2, -(high + 0.005) * normal)
    if double:
        bands = [first, 0.62 * first + 0.38 * end, 0.22 * first + 0.78 * end, end]
        return shell.facing(bands, [trim, 0, trim], inside)
    return shell.facing([first, end], [trim], inside)


def cuff(shell, edge, smooth, width, trim, double=False, loft=CUFF):
    """Keep the braid and its folded lining on the exact trajectory of the underlying rim."""
    rows = binding(shell, shell.rows[0][edge], smooth[edge], width, trim, double, loft)
    if shell.fall is not None:
        shell.bindings.extend((edge, row) for row in rows)


def roll_neck(shell, edge, shoulder):
    """Roll the ribbing over a short stand, clear of the shared neck seam."""
    x, y, z = edge[:, :3].T
    radial = unit(np.column_stack((x, np.zeros_like(y), z + 0.021)))
    stand = edge.copy()
    stand[:, 1] = shoulder + 0.105 + 0.25 * (y - shoulder - 0.075)
    stand[:, :3] += 0.009 * radial
    roll = shifted(stand, 0.006 * radial + [0, -0.006, 0])
    fold = shifted(edge, 0.014 * radial + [0, -0.003, 0])
    base = shifted(edge, 0.008 * radial + [0, -0.011, 0])
    inside = shifted(0.5 * (stand + edge), -0.003 * radial)
    shell.facing([stand, roll, fold, base], [2, 0, 1], inside)


def finish(model, shell, edges, cut):
    values = shell.rows[0]
    smooth = normals(values[:, :3], shell.faces[0])
    neck, left, right = edges
    style = cut.style
    if style in ("knit", "gothic"):
        roll_neck(shell, values[neck], model.joints["upperarm_r"][1])
    else:
        wide = style in ("tennis", "sailor", "kaftan", "ball", "heart", "cabana", "ruche")
        edge = 0.008 if style == "heart" else (0.013 if wide else 0.006)
        binding(shell, values[neck], smooth[neck], edge, 1 if wide else 2, loft=FLAT)
    width = {"polo": 0.027, "sailor": 0.03, "shirt": 0.032, "kaftan": 0.036,
             "tiered": 0.018, "knit": 0.035, "wrap": 0.015, "gothic": 0.025,
             "dirndl": 0.019, "cabana": 0.020, "revers": 0.027}.get(style, 0.009)
    for edge in (left, right):
        color = 1 if cut.sleeve or style in ("tennis", "ball") else 2
        cuff(shell, edge, smooth, width, color, style in ("polo", "sailor", "kaftan", "gothic"),
             CUFF if cut.sleeve else FLAT)
