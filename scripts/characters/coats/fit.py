"""Convert the released pattern measurements to ease over the adult fitting block."""

import numpy as np

from complexion import fade
from gltf import normals
from layers_mesh import relax
from underwear.finish import back_ease


def silhouette(cut):
    """Keep boxy denim, padding and ceremonial sleeves distinct from fitted jackets."""
    if cut.style in ("bomber", "trucker"):
        return "oversize"
    if cut.style in ("blazer", "guild", "fox", "tails", "nova", "moth", "wheel", "flame", "storm", "raven"):
        return "fitted"
    if cut.style in ("knit", "kimono", "rain", "skate", "baseball", "glass", "flight", "parka", "zip"):
        return "loose"
    if cut.style in ("watch", "diagonal", "felt", "utility", "garage", "fishing", "signal", "varsity"):
        return "regular"
    if cut.chest >= 43:
        return "loose"
    if cut.chest <= 34 and cut.arm <= 25:
        return "fitted"
    return "regular"


def measures(cut, fit=None):
    """Charge the allowance for the shirt once, irrespective of how many panels the cut has."""
    fit = fit or silhouette(cut)
    chest, arm, pattern = {
        "fitted": (17, 12, 31), "regular": (23, 18, 36),
        "loose": (32, 25, 42), "oversize": (40, 35, 46),
    }[fit]
    return cut._replace(chest=chest + np.clip(0.4 * (cut.chest - pattern), -2, 5),
                        arm=arm + np.clip(0.5 * (cut.arm - arm - 9), -3, 10))


def ease(piece, block, cut):
    """Reserve room at the collar, lapels and lower back while keeping the shoulders compact."""
    v = piece.values
    armhole = np.hypot(abs(v["x"]) - 175, v["y"] - 102)
    clearance = 0.004 + 0.008 * fade(125, 35, armhole)
    if cut.style == "quilted":
        clearance += 0.006 * np.cos((v["y"] - 39.5) * (2 * np.pi / 65))
    v["outer"] += clearance[:, None] * relax(v["clothNormal"], piece.faces, 12)
    x, y, z = piece.points.T
    front = fade(-0.066, -0.116, z) * fade(0.157, 0.080, abs(x))
    if cut.style in ("bib", "overalls"):
        front *= 1 + 2 * fade(0.135, 0.050, y - block.hip)
    # The asymmetric Blade lapel needs extra clearance over the fuller cup.
    allowance = 0.008 if cut.style == "rider_blade" and block.model.gender == "female" else 0.007
    v["outer"][:, 2] -= allowance * front
    v["outer"][:, 2] += 0.58 * back_ease(y, z, block.hip) * fade(0.255, 0.182, abs(x))
    v["outer"] += 0.012 * fade(80, 8, v["neck"])[:, None] * normals(v["outer"], piece.faces)
    v["clothNormal"] = normals(v["outer"], piece.faces)
