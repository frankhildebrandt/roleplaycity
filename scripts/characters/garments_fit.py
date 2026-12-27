"""Fit the waist, leg cuts and pocket panels of the pinned MakeHuman outfits, in metres."""

import numpy as np


# Height of the last complete row below the bib and half-width of the loose hem.
WAIST = {"male": (1.049, 0.173), "female": (0.966, 0.189)}


def separate(index, points, faces, fabric, body):
    """The fabric flag follows UV seams. Keep the work bib and its straps on the shirt."""
    flags = fabric[faces, 0]
    assert (flags == flags[:, :1]).all()
    lower = flags[:, 0] > 0.5
    if index == 7:
        lower &= points[faces, 1].max(axis=1) < WAIST[body][0]
    assert lower.any() and not lower.all()
    return faces[~lower], faces[lower]


def upper(index, points, top, legs, hip, body):
    """Fit the waist without moving the cuffs or collars."""
    if index in (2, 4) and body == "female":
        # Take in the coat and T-shirt at the lower back to clear the swinging hair tips.
        depth, spread = (0.021, 0.113) if index == 2 else (0.014, 0.076)
        fitted = points.copy()
        _, y, z = fitted.T
        z -= depth * np.clip((z - 0.025) / 0.070, 0, 1) * np.exp(-((y - hip - 0.10) / spread)**2)
        return {"POSITION": fitted}
    if index not in (1, 7):
        return {}
    x, y, z = points.T.copy()
    drop = 0.089 if index == 1 else 0.061
    hem = np.clip((hip + drop + 0.110 - y) / 0.110, 0, 1)
    hem[abs(x) > 0.24] = 0
    radius = np.hypot(x / WAIST[body][1], (z + 0.025) / 0.136)
    scale = 1 + (1 / np.maximum(radius, 0.5) - 1) * hem**2
    y -= hem * drop
    if index == 7:
        # Level the cut along the bib, including vertices duplicated across UV seams.
        _, vertex = np.unique(points, axis=0, return_inverse=True)
        edge = np.isin(vertex, np.intersect1d(vertex[top], vertex[legs]))
        y[edge] = hip - 0.018 + 0.010 * (x[edge] / 0.17)**2
    return {"POSITION": np.column_stack((x * scale, y, (z + 0.025) * scale - 0.025))}


# Four sets use the same jeans. Shape the cuff, calf and knee independently on each leg.
# Values are width multipliers, followed by the hem lift in metres.
CUTS = {
    2: (1.29, 1.16, 1.04, -0.008),
    4: (0.76, 1.12, 1.20, 0.063),
    5: (0.91, 0.86, 0.95, 0.025),
    6: (1.12, 1.15, 1.14, 0.004),
}


def trousers(index, points, joints):
    """Keep the waistband inside loose tops and the leg profile centred on the animated bones."""
    x, y, z = points.T.copy()
    waist = np.clip((y - joints["pelvis"][1] + 0.14) / 0.19, 0, 1)
    x *= 1 - 0.36 * waist**2
    z -= (z + 0.03) * 0.36 * waist**2
    y += 0.048 * waist**3
    if index in CUTS:
        cuff, calf, knee, lift = CUTS[index]
        ankle, shin, hip = (joints[bone + "_r"] for bone in ("foot", "calf", "thigh"))
        height = (y - ankle[1]) / (hip[1] - ankle[1])
        width = np.interp(height, [0, 0.23, 0.50, 0.76], [cuff, calf, knee, 1])
        for axis, coords in ((0, x), (2, z)):
            centre = np.interp(y, [ankle[1], shin[1], hip[1]], [ankle[axis], shin[axis], hip[axis]])
            if axis == 0:
                centre *= np.sign(x)
            coords += (coords - centre) * (width - 1)
        y += lift * np.clip(1 - height / 0.42, 0, 1)
    return {"POSITION": np.column_stack((x, y, z))}


def work_jacket(points, uv, joints):
    """Shorten the utility coat and pick out its sleeves, lapels and pocket flaps in contrast canvas."""
    x, y, z = points.T.copy()
    lift = np.clip((joints["spine_02"][1] - y) / 0.20, 0, 1)
    lift[abs(x) > 0.25] = 0
    y += 0.054 * lift
    x *= 1 - 0.06 * lift
    u, v = uv.T
    sleeves = (u > 0.30) & (u < 0.83) & (v > 0.295) & (v < 0.55)
    lapels = ((u > 0.30) & (u < 0.40) | (u > 0.70) & (u < 0.80)) & (v < 0.295)
    flaps = ((u > 0.84) & (v < 0.24)) | ((u > 0.25) & (u < 0.29) & (v < 0.55))
    panels = np.column_stack((sleeves | lapels | flaps, np.zeros(len(u))))
    return {"POSITION": np.column_stack((x, y, z)), "TEXCOORD_1": panels}
