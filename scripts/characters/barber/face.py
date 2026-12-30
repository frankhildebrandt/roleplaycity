"""A chart of the lower face. The same place on it means the same skin on both bodies."""

from functools import cache

import numpy as np
from scipy.ndimage import map_coordinates
from scipy.spatial import cKDTree

from garments import Library
from groom import unit
from salon.geometry import X
from salon.skull import ORIGIN, Skull, displacement
from source import OUTPUT
from visage import FEATURES

# The chart looks outwards from inside the jaw. Its pole points down into the neck, where no beard grows.
CENTER = np.array([0., -85., -45.])
POLE = unit(np.array([0., -.75, .65]))
FRONT = np.cross(X, POLE)
# Turn and rise in degrees, about a millimetre each. They reach to the ears, the throat and the nose.
TURN, RISE = np.arange(-160., 161.), np.arange(-66., 81.)
# The inner mouth lies below this line of the texture. Shoulders and hands are farther away than any beard grows.
MOUTH, REACH = .86, 130.
# Smaller changes of a head shape stay invisible, in millimetres.
STILL = .2


def locate(queries, corners, height, near=24):
    """Find the triangle under each point of a flat chart and prefer the highest where several overlap."""
    _, picks = cKDTree(corners.mean(axis=1)).query(queries, k=near)
    a, b, c = np.moveaxis(corners[picks], 2, 0)
    ab, ac, ap = b - a, c - a, queries[:, None] - a
    area = ab[..., 0] * ac[..., 1] - ab[..., 1] * ac[..., 0]
    area = np.where(abs(area) < 1e-12, 1e-12, area)
    v = (ap[..., 0] * ac[..., 1] - ap[..., 1] * ac[..., 0]) / area
    w = (ab[..., 0] * ap[..., 1] - ab[..., 1] * ap[..., 0]) / area
    share = np.stack((1 - v - w, v, w), axis=-1)
    outside = np.minimum(share.min(axis=-1), -1e-4)
    row, best = np.arange(len(queries)), (outside * 1e6 + (share * height[picks]).sum(axis=-1)).argmax(axis=1)
    share = np.clip(share[row, best], 0, 1)
    return picks[row, best], share / share.sum(axis=1, keepdims=True)


class Skin:
    """The skin of one body in millimetres around the centre of its skull."""

    def __init__(self, body):
        model = Library(OUTPUT / (body + ".glb"))
        self.joints = Skull.skeleton(model)
        self.origin = self.joints["head"][1] + ORIGIN[body]
        mesh = next(m for m in model.document["meshes"] if m["name"] == "skin")
        part = mesh["primitives"][0]

        def read(key):
            return model.read(part["attributes"][key])

        self.points, self.normals = (read("POSITION") - self.origin) * 1000, read("NORMAL")
        self.uv = read("TEXCOORD_0")
        faces = model.read(part["indices"]).reshape(-1, 3)
        self.faces = faces[(self.uv[faces, 1] < MOUTH).all(axis=1)]
        self.links = np.zeros((len(self.points), len(self.joints)))
        np.put_along_axis(self.links, read("JOINTS_0").astype(int), read("WEIGHTS_0"), axis=1)
        # The game carries beards along with the finer features, see native/graphics/head_field.hpp.
        self.shapes = {key: displacement(model, target["POSITION"]) * 1000
                       for key, target in zip(mesh["extras"]["targetNames"], part["targets"])
                       if key.rsplit("-", 1)[0] not in FEATURES and ":" not in key}


@cache
def grid():
    """Tell for every whole degree of the chart where it lies in the texture that both bodies share."""
    skin = Skin("male")
    d = skin.points - CENTER
    size = np.linalg.norm(d, axis=1)
    flat = np.stack((np.degrees(np.arctan2(d[:, 0], d @ FRONT)), -np.degrees(np.arcsin(d @ POLE / size))), axis=-1)
    faces = skin.faces[(size[skin.faces].max(axis=1) < REACH) & (np.ptp(flat[skin.faces, 0], axis=1) < 60)]
    places = np.stack(np.meshgrid(TURN, RISE, indexing="ij"), axis=-1).reshape(-1, 2)
    picks, share = locate(places, flat[faces], size[faces])
    return (share[..., None] * skin.uv[faces[picks]]).sum(axis=1)


class Face:
    """The place where a beard grows. It offers the same as the skull does for a haircut."""

    def __init__(self, body):
        skin = Skin(body)
        self.body, self.joints, self.origin = body, skin.joints, skin.origin
        picks, share = locate(grid(), skin.uv[skin.faces], np.zeros((len(skin.faces), 3)))

        def spread(values):
            table = (share[..., None] * values[skin.faces[picks]]).sum(axis=1)
            return table.reshape(len(TURN), len(RISE), -1)

        self.table = spread(np.concatenate((skin.points, skin.normals), axis=1))
        self.links = spread(skin.links)
        self.shapes = {key: spread(delta) for key, delta in skin.shapes.items()}

    def sample(self, table, places):
        where = np.moveaxis(places[..., :2] - [TURN[0], RISE[0]], -1, 0)
        return np.stack([map_coordinates(table[..., c], where, order=1, mode="nearest")
                         for c in range(table.shape[-1])], axis=-1)

    def at(self, places):
        """Return the points and the normals of the skin at places of the chart."""
        data = self.sample(self.table, places)
        return data[..., :3], unit(data[..., 3:])

    def offsets(self, points, places):
        """Move hair with the skin it grows from, in every head shape and facial expression."""
        out = {}
        for key, table in self.shapes.items():
            delta = self.sample(table, places)
            delta[np.linalg.norm(delta, axis=-1) < STILL] = 0
            if delta.any():
                out[key] = delta * .001
        return out

    def weights(self, points, places, chest):
        """Follow the bones of the skin below. A long beard rests on the chest."""
        links = self.sample(self.links, places)
        rest = .85 * chest * np.clip((-150 - points[:, 1]) / 120, 0, 1)
        links *= (1 - rest / links.sum(axis=1))[:, None]
        links[:, list(self.joints).index("spine_03")] += rest
        return links
