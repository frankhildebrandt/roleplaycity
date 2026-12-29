"""Fit the long shaft and all its trim to the same sections of the adult leg."""

import numpy as np

from complexion import fade


def instep_roll(shoe, height, depth, bed, leg):
    """Keep the vamp advancing toward the toe as the high heel shortens the arch."""
    weight = fade(86, shoe.throat, depth) * fade(174, shoe.rise, height) * fade(35, 82, shoe.heel)
    span = shoe.rise - shoe.bed(shoe.throat)
    curve = np.interp(depth - shoe.throat, [0, 16, 33, 51, 68, 92], [0.94, 0.64, 0.50, 0.43, 0.34, 0])
    roll = np.clip(1 - (height - bed) * curve / span, 0, 1)
    return leg + weight * (roll - leg)


def block(y):
    """Return the centre and radius of the common pattern, in shoe millimetres."""
    heights = [95, 155, 210, 265, 320, 390, 450, 490, 540, 585, 640, 700, 780, 830]
    x = np.interp(y, heights, [3, 3, -2, -10, -16, -22, -25, -32, -46, -55, -63, -69, -79, -85])
    z = np.interp(y, heights, [65, 59, 56, 53, 51, 49, 51, 58, 76, 86, 88, 89, 90, 87])
    r = np.interp(y, heights, [42, 40, 45, 53, 62, 70, 69, 68, 69, 72, 76, 85, 96, 100])
    return x, z, r


def radii(fit, y, angle):
    """Slice the right leg and sample each contour around the pattern's centre line."""
    model = fit.model
    points = fit.local(model.points)
    start = int(y.min() // 10) * 10
    end = int(np.ceil(y.max() / 10)) * 10
    faces = model.faces[(model.points[model.faces, 0] > 0).all(axis=1)]
    heights = points[faces, 1]
    faces = faces[(heights.min(axis=1) <= end) & (heights.max(axis=1) > start)]
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    result = np.zeros_like(y)
    for level in range(start, end + 1, 10):
        distance = abs(y - level)
        near = distance < 10
        if not near.any():
            continue
        cross = (points[a, 1] <= level) & (points[b, 1] > level)
        p, q = points[a[cross]], points[b[cross]]
        t = (level - p[:, 1]) / (q[:, 1] - p[:, 1])
        x, _, z = (p + t[:, None] * (q - p)).T
        cx, cz, _ = block(level)
        dx, dz = x - cx, z - cz
        radius = np.interp(angle[near], np.arctan2(dx, dz), np.hypot(dx, dz), period=2 * np.pi)
        result[near] += radius * (1 - distance[near] / 10)
    return result


def fit_leg(fit, points, influence):
    """Shape the shaft over the kneecap and spread the bend along the back seam."""
    high = points[:, 1] > 220 * fit.scale[1]
    local = fit.local(points[high])
    x, y, z = local.T
    cx, cz, radius = block(y)
    angle = np.arctan2(x - cx, z - cz)
    clearance = np.interp(y, [220, 290, 420, 510, 555, 610], [9, 7, 8, 14, 14, 8])
    shift = fade(220, 265, y) * (radii(fit, y, angle) + clearance - radius)
    x += shift * np.sin(angle)
    z += shift * np.cos(angle)
    sign = np.sign(points[high, 0])
    points[high] = fit.world(local, sign)

    joints = list(fit.model.joints)
    knee = fit.model.joints["calf_r"][1] / fit.scale[1]
    front = fade(-0.8, 0.8, np.cos(angle))
    thigh = fade(knee - 150, knee + 165 - 65 * front, y)
    for side, mask in (("l", sign < 0), ("r", sign > 0)):
        influence[high, joints.index("thigh_" + side)] = thigh * mask
        influence[high, joints.index("calf_" + side)] = (1 - thigh) * mask


def inside_trousers(fit, points):
    """Keep the original hinge height as the upper draws in beneath a long trouser leg."""
    local = fit.local(points)
    x, y, z = local.T
    cx, cz, _ = block(y)
    taper = fade(96, 146, y) * np.maximum(fade(180, 135, z), fade(170, 220, y))
    tuck = taper * np.interp(y, [125, 170, 225, 330, 480, 650], [0.42, 0.54, 0.55, 0.48, 0.57, 0.54])
    crease = fade(360, 470, y) * fade(640, 560, y)
    x += (cx - x) * tuck
    z += (cz - z) * (tuck + 0.08 * crease) + 6 * crease
    result = fit.world(local, np.sign(points[:, 0])) - points
    result[taper == 0] = 0
    return result
