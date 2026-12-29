"""Transfer the shared ankle, toe flexion and calf shape to each pair of shoes."""

import numpy as np

from complexion import fade

from .shoe import calf_axis


def influences(bones, x, ball, calf):
    """Split each side between the shin, rigid arch and flexible forefoot."""
    values = np.zeros((len(x), len(bones)))
    for sign, side in ((-1, "l"), (1, "r")):
        ids = x * sign > 0
        values[ids, bones.index("ball_" + side)] = ball[ids]
        values[ids, bones.index("foot_" + side)] = 1 - ball[ids] - calf[ids]
        values[ids, bones.index("calf_" + side)] = calf[ids]
    return values


def weights(fit, points, heel=0, skin=None):
    """Keep the sole rigid through the arch and roll the toe around the ball joint."""
    _, y, z = fit.local(points).T
    above = np.maximum(0, y - 15)
    ball = fade(154 + 0.5 * above, 221 + 0.7 * above, z)
    ankle = fade(68 + 0.30 * heel, 148 + 0.24 * heel, y)
    instep = fade(104 + 0.22 * heel, 170 + 0.27 * heel, z) * fade(170, 125 - 0.30 * heel, y)
    calf = ankle * (1 - instep) * (1 - ball)
    values = influences(list(fit.model.joints), points[:, 0], ball, calf)
    if skin is not None:
        blend = fade(132, 170, y)[:, None]
        values = values * (1 - blend) + skin * blend
    return values


def tucked(fit, points, exposed=False):
    """Shorten the shaft behind long trousers and draw its cuff into the hem."""
    local = fit.local(points)
    x, y, z = local.T
    if y.max() < 130:
        return np.zeros_like(points)
    cx, cz = calf_axis(y)
    scale = 0.65 if exposed else np.interp(y, [130, 170, 215, 270, 330, 390, 430],
                                          [0.57, 0.49, 0.47, 0.42, 0.36, 0.33, 0.32])
    taper = fade(96, 146, y) * fade(180, 135, z)
    x += ((x - cx) * scale + 2 - x) * taper
    z += ((z - cz) * scale + 58 - z) * taper
    if y.max() > 190:
        y -= np.maximum(0, y - 131) * (y.max() - 190) / (y.max() - 131)
    result = fit.world(local, np.sign(points[:, 0])) - points
    result[taper == 0] = 0
    return result


def calf_shapes(fit, points, limit=0.480):
    """Interpolate leg morphs up to the shaft's sampling limit, including its trim."""
    model = fit.model
    high = points[:, 1] > 0.130
    deltas = {}
    if high.any():
        ids = np.unique(model.faces)
        ids = ids[(model.points[ids, 0] > 0) & (model.points[ids, 1] > 0.105) & (model.points[ids, 1] < limit)]
        sample = points[high].copy()
        sample[:, 0] = abs(sample[:, 0])
        distance = np.sum((sample[:, None] - model.points[ids]) ** 2, axis=2)
        influence = (0.018**2 + distance) ** -2
        influence /= influence.sum(axis=1, keepdims=True)
        influence *= fade(0.13, 0.20, sample[:, 1])[:, None]
        for key, delta in model.deltas.items():
            shift = np.zeros_like(points)
            shift[high] = influence @ delta[ids]
            shift[:, 0] *= np.sign(points[:, 0])
            if np.any(abs(shift) > 1e-7):
                deltas[key] = shift
    return deltas
