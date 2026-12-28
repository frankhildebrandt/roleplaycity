"""Measure the shipped trouser and skin surfaces around each adult pelvis."""

import json
import struct

import numpy as np
from scipy.ndimage import gaussian_filter1d, maximum_filter1d

from garments import dense
from salon.skull import Skull, displacement
from source import OUTPUT

MORPHS = ("build-decr", "build-incr", "fitness-decr", "fitness-incr")
LENGTH = 880
ANGLES = np.linspace(-np.pi, np.pi, 192, endpoint=False)
RAYS = np.c_[np.sin(ANGLES), -np.cos(ANGLES)]
LEVELS = np.array([-60, -35, -15, -5, 0, 5, 9, 11, 14, 23, 35, 42, 48, 54, 60, 70, 80])
SUPPORT = LEVELS.searchsorted(23)


class Clothing:
    """Read a completed library, including the split indices added by garments.py."""

    def __init__(self, name):
        data = (OUTPUT / (name + ".glb")).read_bytes()
        length, = struct.unpack_from("<I", data, 12)
        self.document = json.loads(data[20:20 + length])
        self.source = memoryview(data)[28 + length:]
        self.meshes = {mesh["name"]: mesh for mesh in self.document["meshes"]}
        self.joints = Skull.skeleton(self)

    def read(self, index):
        return dense(self.document, self.source, index)

    def cloth(self, name):
        """Keep all vertices in the same four body targets and joint order as the base rig."""
        mesh = self.meshes[name]
        part, = mesh["primitives"]
        attributes = part["attributes"]
        faces = self.read(part["indices"]).reshape(-1, 3)
        points = self.read(attributes["POSITION"]).astype(float)
        targets = dict(zip(mesh["extras"]["targetNames"], part["targets"], strict=True))
        if "backEase" in targets:
            points += displacement(self, targets["backEase"]["POSITION"])
        offsets = [displacement(self, targets[key]["POSITION"]) for key in MORPHS]
        weights = np.zeros((len(points), len(self.joints)))
        np.add.at(weights, (np.arange(len(points))[:, None], self.read(attributes["JOINTS_0"])),
                  self.read(attributes["WEIGHTS_0"]))
        return np.column_stack((points, *offsets, weights))[faces]


def section(triangles, y):
    """Intersect the actual outermost triangles and carry their barycentric weights."""
    above = triangles[:, :, 1] > y
    crossing = above != np.roll(above, 1, axis=1)
    a, b = triangles[crossing], np.roll(triangles, 1, axis=1)[crossing]
    ends = a + ((y - a[:, 1]) / (b[:, 1] - a[:, 1]))[:, None] * (b - a)
    left, right = ends[::2], ends[1::2]
    tangent = RAYS[:, ::-1] * [-1, 1]
    u, v = tangent @ left[:, [0, 2]].T, tangent @ right[:, [0, 2]].T
    t = u / np.where(u != v, u - v, 1)
    radius = (1 - t) * (RAYS @ left[:, [0, 2]].T) + t * (RAYS @ right[:, [0, 2]].T)
    radius[u * v > 0] = -np.inf
    assert (radius.max(axis=1) > 0).all(), "Open waist section"
    chosen = radius.argmax(axis=1)
    ratio = t[np.arange(len(RAYS)), chosen, None]
    return left[chosen] + ratio * (right[chosen] - left[chosen])


class Waist:
    """Map a flat pattern in millimetres onto an arc-length scale around the fly."""

    def __init__(self, hip, *panels):
        self.origin = np.array([0, hip, -0.026])
        cloth = np.vstack(panels)
        cloth[:, :, :3] -= self.origin
        height = cloth[:, :, 1]
        near = cloth[(height.min(1) < 0.081) & (height.max(1) > -0.061)]
        table = np.array([section(near, y / 1000) for y in LEVELS])
        self.seam = table[SUPPORT, 0, 15:].copy()
        self.rows = gaussian_filter1d(table, 1.1, axis=1, mode="wrap")
        ring = self.rows[SUPPORT, :, :3]
        perimeter = np.linalg.norm(np.roll(ring, -1, axis=0) - ring, axis=1)
        arc = np.r_[0, perimeter.cumsum()]
        center = arc[len(ring) // 2]
        self.arc = LENGTH / 2 * (arc - center) / np.where(arc < center, center, arc[-1] - center)

    def sample(self, s, level):
        """Interpolate the rig and all four morphs with the same pair of neighbouring sections."""
        s = (s - self.arc[0]) % LENGTH + self.arc[0]
        along = np.interp(s, self.arc, np.arange(len(self.arc)))
        h = np.interp(level, LEVELS, np.arange(len(LEVELS)))
        a = along.astype(int) % len(RAYS)
        b = (a + 1) % len(RAYS)
        low = np.minimum(h.astype(int), len(LEVELS) - 2)
        t = (along % 1)[:, None]

        def row(i):
            return self.rows[i, a] * (1 - t) + self.rows[i, b] * t

        base = row(low)
        data = base + (h - low)[:, None] * (row(low + 1) - base)
        data[:, 1] = level / 1000
        data[:, :3] += self.origin
        return data

    def ease_fasteners(self, block):
        """Bridge the fly button and front loops without casting their sharp edges into a hanging chain."""
        extra = ((self.rows[:, :, [0, 2]] - block.rows[:, :, [0, 2]]) * RAYS).sum(axis=-1)
        allowance = maximum_filter1d(extra, 3, axis=0)
        allowance = gaussian_filter1d(allowance, 2.4, axis=1, mode="wrap")
        self.rows = block.rows.copy()
        self.rows[:, :, [0, 2]] += allowance[:, :, None] * RAYS

    def radial(self, x):
        """Return the outward direction of each point on the unwrapped pattern."""
        along = (x - self.arc[0]) % LENGTH + self.arc[0]
        angle = np.interp(along, self.arc, np.r_[ANGLES, np.pi])
        return np.c_[np.sin(angle), np.zeros_like(angle), -np.cos(angle)]

    def under_top(self, local, *, classic=False):
        """Tuck the clasp below a fitted top. Release pendants and pouches below the hem."""
        x, y, depth = local.T
        front = np.clip((205 - abs((x + LENGTH / 2) % LENGTH - LENGTH / 2)) / 65, 0, 1)
        if classic:
            pressure = np.maximum(0, depth - 9) * 0.50 + max(0, depth.max() - 23) * 0.75
        else:
            pressure = np.maximum(0, depth - 5) * 0.40 + (depth.max() - 5) * 0.60
        shift = pressure * front * np.clip((y + 46) / 21, 0, 1)
        return self.radial(x) * (-shift[:, None] / 1000)

    def fit(self, local, rise, edges):
        """Stretch the belt between its two edges, spanning the hollow at the trouser seam."""
        x, y, lift = local.T
        arc, bottom, top = edges
        height = rise - 5 * np.exp(-(arc / 76)**2)
        lower = self.sample(arc, height + bottom)
        upper = self.sample(arc, height + top)
        column = (x / LENGTH + 0.5) * len(arc)
        left = np.floor(column).astype(int) % len(arc)
        right = (left + 1) % len(arc)

        def between(row):
            return row[left] + (column % 1)[:, None] * (row[right] - row[left])

        low, high = between(np.c_[bottom, lower]), between(np.c_[top, upper])
        ratio = (y - low[:, 0]) / (high[:, 0] - low[:, 0])
        data = low[:, 1:] + ratio[:, None] * (high[:, 1:] - low[:, 1:])
        along = (x - self.arc[0]) % LENGTH + self.arc[0]
        outside = np.maximum(0, np.maximum(low[:, 0] - y, y - high[:, 0]))
        if outside.any():
            end = self.sample(along, rise + y - 5 * np.exp(-(along / 76)**2))
            data += (end - data) * np.minimum(1, outside[:, None] / 18)
        data[:, :3] += self.radial(x) * (lift[:, None] / 1000)
        center = len(arc) // 2
        clasp = (lower[center, 15:] + upper[center, 15:]) / 2
        data[:, 15:] += (clasp - data[:, 15:]) * np.exp(-(along[:, None] / 40)**4)
        return data


def share_morphs(classic):
    """Share four body targets while allowing each block room for its own seam at the extremes."""
    waists = classic.values()
    offsets = np.stack([waist.rows[:, :, 3:15] for waist in waists])
    common = offsets.mean(axis=0)
    for waist, delta in zip(waists, offsets - common):
        axes = delta.reshape(len(LEVELS), len(ANGLES), 2, 2, 3)
        reach = (axes[..., [0, 2]] * RAYS[:, None, None]).sum(axis=-1)
        ease = reach.max(axis=-1).clip(min=0).sum(axis=-1)
        waist.rows[:, :, [0, 2]] += (ease - 0.001).clip(min=0)[:, :, None] * RAYS
        waist.rows[:, :, 3:15] = common
    # Keep both edges on one weight ring so a seated thigh cannot fold the strap at the back seam.
    denim = classic["waistDenim"]
    denim.rows[:, :, 15:] = denim.rows[SUPPORT, :, 15:]
    denim.rows[:, 0, 15:] = classic["waistSuit"].seam
