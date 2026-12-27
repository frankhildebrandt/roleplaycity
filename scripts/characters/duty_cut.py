"""Project uniform panels in millimetres on the common reference cut before fitting either body."""

import numpy as np


def inner_shirt(u, v):
    return ((u > .58) & (u < .70) & (v < .30)) | ((u > .84) & (v > .24) & (v < .55))


def inset_lining(points, uv):
    """Recess the hidden shirt at the slim coat's lapels, leaving the collar and centre unchanged."""
    x, y, z = points.T
    depth = np.clip((abs(x) - .022) / .026, 0, 1) * np.clip(1 - abs(y-1.28) / .16, 0, 1)
    z += .005 * depth * inner_shirt(*uv.T)


def wrap(angle):
    """Keep each triangle on one side of the seam on the inside of a limb."""
    unrolled = np.unwrap(angle, axis=1)
    turns = np.round(unrolled.mean(axis=1, keepdims=True) / (2 * np.pi))
    return unrolled - 2 * np.pi * turns


def sleeve(xyz):
    """Unroll both sleeves along the bent bind pose, keeping the outer arm at the centre."""
    p = xyz.copy()
    p[..., 0] = abs(p[..., 0])
    shoulder, elbow, hand = np.array([[192, 1454, -22], [363, 1259, -20], [498, 1129, -211]])
    upper, fore = elbow - shoulder, hand - elbow
    length = np.linalg.norm(upper)
    upper = upper / length
    fore = fore / np.linalg.norm(fore)
    blend = np.clip(0.5 + (p - elbow) @ (upper + fore) / 210, 0, 1)
    axis = upper + blend[..., None] * (fore - upper)
    axis /= np.linalg.norm(axis, axis=2, keepdims=True)
    along = np.sum((p - elbow) * axis, axis=2)
    outside = np.array([0.75, 0.66, 0])
    depth = np.cross(axis, outside)
    depth /= np.linalg.norm(depth, axis=2, keepdims=True)
    outward = np.cross(depth, axis)
    angle = np.arctan2(np.sum((p-elbow) * depth, axis=2), np.sum((p-elbow) * outward, axis=2))
    bearing = (angle + .55 + np.pi) % (2 * np.pi) - np.pi
    return np.stack((1280 - np.sign(xyz[..., 0]) * 60 * wrap(bearing), 256 + .87 * (length + along)), axis=2)


def trousers(xyz):
    """Centre the side pocket over the thigh and follow the crease down to the shoe."""
    x, y, z = xyz.transpose(2, 0, 1)
    heights = [99, 543, 978]
    dx = abs(x) - np.interp(y, heights, [200, 156, 112])
    dz = z - np.interp(y, heights, [-19, -31, 4])
    angle = wrap(np.arctan2(dz, dx))
    return np.stack((256 + 48 * angle, 1140 - y), axis=2) / [512, 1088]


def refit(uv, points):
    """Level the badge, breast pockets and belt on the shorter figure, keeping shoulder seams fixed."""
    layout = uv * [1536, 768]
    u, v = layout.transpose(2, 0, 1)
    x, y, _ = points.transpose(2, 0, 1) * 1000
    front = u < 512
    fit = np.interp(v, [105, 185, 607, 670], [0, 1, 1, 0]) * (u < 1024)
    width = np.interp(v, [200, 377, 553], [1.08, 1.08, 1.0])
    u += fit * (np.where(front, 256 - width*x, 768 + width*x) - u)
    v += fit * (1536 - y - v)
    return layout / [1536, 768]


def panels(cut, points, uv, faces):
    """Isolate sleeves, lapels and the coat's inner shirt using the pinned CC0 texture islands."""
    xyz = points[faces] * 1000
    if cut == 5:
        return trousers(xyz)
    x, y, z = xyz.transpose(2, 0, 1)
    u, v = uv[faces].mean(axis=1).T
    if cut == 1:
        arms = (u > .70) & ((v < .50) | (v > .71))
        collar = (u > .70) & ~arms
        back = z.mean(axis=1) > -10
    elif cut == 2:
        arms = (u > .30) & (u < .83) & (v > .295) & (v < .55)
        collar = ((u > .30) & (u < .40) | (u > .70) & (u < .80)) & (v < .295)
        back = (u < .24) & (v > .23)
    else:
        arms = u > .69
        collar = np.zeros(len(u), bool)
        back = (u > .38) & (u < .69)

    layout = np.stack((np.where(back[:, None], 768 + x, 256 - x), 1620 - y), axis=2)
    shoulder = (y.min(axis=1) > 1450) & (abs(z.mean(axis=1)) < 65) & (abs(x.mean(axis=1)) > 75)
    layout[shoulder] = np.stack((1050 + abs(x), 94 - z), axis=2)[shoulder]
    if cut == 2:
        inner = inner_shirt(u, v)
        inner |= (u > .60) & (u < .80) & (v > .55) & (v < .63) | (u < .21) & (v < .22) & (v > .18)
        layout[inner] = np.stack((1470 - .29*x, 16 + (1600-y)*.22), axis=2)[inner]
    layout[collar] = np.stack((1340 + .40*abs(x), 20 + .46*(1610-y)), axis=2)[collar]
    layout[arms] = sleeve(xyz[arms])
    return layout / [1536, 768]
