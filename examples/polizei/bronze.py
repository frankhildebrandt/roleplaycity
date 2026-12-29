"""Static castings from the game's CC0 MakeHuman wardrobe and shaped sections."""
import json
import struct
from functools import cache
from pathlib import Path

import numpy as np
from PIL import Image

from characters.gltf import normals


@cache
def wardrobe():
    data = (Path(__file__).resolve().parents[2] / "assets/characters/male.glb").read_bytes()
    length, = struct.unpack_from("<I", data, 12)
    return json.loads(data[20:20+length]), memoryview(data)[28+length:]


def piece(name):
    """Read the indexed subset only. The head and gloves share the entire skin buffer."""
    doc, data = wardrobe()

    def read(index, width):
        item = doc["accessors"][index]
        view = doc["bufferViews"][item["bufferView"]]
        dtype = {5123: "<u2", 5125: "<u4", 5126: "<f4"}[item["componentType"]]
        offset = view.get("byteOffset", 0) + item.get("byteOffset", 0)
        return np.frombuffer(data, dtype, item["count"]*width, offset).reshape(-1, width)

    part, = next(m for m in doc["meshes"] if m["name"] == name)["primitives"]
    ids, faces = np.unique(read(part["indices"], 1), return_inverse=True)
    return read(part["attributes"]["POSITION"], 3)[ids].astype(float), faces.reshape(-1, 3)


def cast(m, alloy, points, faces, spacing=None):
    """Weld UV seams and simplify in object space before computing the cast surface."""
    if spacing:
        grid = np.rint(points / spacing[m.lod]).astype(int)
        _, group, count = np.unique(grid, axis=0, return_inverse=True, return_counts=True)
        points = np.column_stack([np.bincount(group, axis)/count for axis in points.T])
        faces = group[faces]
        ordered = np.sort(faces, axis=1)
        keep = np.all(np.diff(ordered, axis=1) > 0, axis=1)
        _, unique = np.unique(ordered[keep], axis=0, return_index=True)
        faces = faces[keep][unique]
        used, indices = np.unique(faces, return_inverse=True)
        points = points[used]
        faces = indices.reshape(-1, 3)
    m.parts.append((alloy, (points, normals(points, faces), None, faces)))


def unit(direction):
    return direction / np.linalg.norm(direction)


def frame(fingers, knuckles):
    forward = unit(np.array(fingers))
    palm = unit(np.cross(forward, knuckles))
    return np.array([forward, np.cross(palm, forward), palm])


def portrait(m):
    for name, alloy, spacing in [
            ("skinHead", "skin", (.006, .016, .032)),
            ("eyes", "rim", (.0045, .012, .018)),
            ("heavy", "dark", (.003, .008, .016))]:
        p, faces = piece(name)
        if name == "skinHead":
            faces = faces[p[faces, 1].min(axis=1) < 1.77]
        vertices = (p[:, (0, 2, 1)] + (0, .05, -1.699)) * (-1.75, 1.75, 1.75)
        cast(m, alloy, vertices + (0, 0, 2.49), faces, spacing)
    if not m.lod:
        for side in (-1, 1):
            m.oval("dark", (side*.054, -.175, 2.491), (.01, .003, .01))
            m.oval("rim", (side*.054-.003, -.178, 2.494), (.002, .001, .002), sides=6)


def glove(m, wrist, fingers, knuckles, salute=False):
    """Align the bind hand by the wrist, middle finger and row of knuckles."""
    p, faces = piece("skinHands")
    sign = 1 if salute else -1
    faces = faces[p[faces[:, 0], 0]*sign > 0]
    bind = frame((.05, -.062, -.1), (.027, -.033, .056))
    local = (p * (sign, 1, 1) - (.4984, 1.1295, -.2112)) @ bind.T
    if salute:
        local[:, 1] *= .83
        local[:, 2] *= 1 - .70*np.clip((local[:, 0]-.08)/.10, 0, 1)
    local[:, 2] *= sign
    points = wrist + 1.56 * local @ frame(fingers, knuckles)
    cast(m, "skin", points, faces, (.006, .018, .035))


def legs(m):
    for name, alloy in [("trousers2", "cloth"), ("shoes03", "dark")]:
        p, faces = piece(name)
        x, y, z = p.T
        stance = np.sign(x)*np.clip((.97-y)/.78, 0, 1)
        points = np.column_stack((-x*1.52+.103*stance, z*1.54-.075*stance, .142+y*1.47))
        if name == "shoes03":
            # The bind pose lifts the toes. Seat the heel and ball on the circular base.
            points[:, 2] += .17*z - .011
        else:
            hip = np.clip((y-.7)/.13, 0, 1)
            points[:, 0] *= 1-.09*hip
            points[:, 1] += .035*hip
            folds = np.exp(-((y-.49)/.065)**2) + np.exp(-((y-.148)/.05)**2)
            points[:, 1] += .015*folds*np.sin(104*y + x*35)
            faces = faces[y[faces].min(axis=1) < .91]
        cast(m, alloy, points, faces, (.008, .034, .068))


@cache
def patina():
    """One gradient from oxidised recesses to burnished high points."""
    stops = [(27, 35, 36), (49, 66, 60), (71, 86, 74), (127, 100, 72),
             (167, 135, 85), (222, 189, 122)]
    gradient = np.array([np.interp(np.linspace(0, 5, 256), np.arange(6), band)
                         for band in zip(*stops)]).T
    noise = np.random.default_rng(42).normal(0, 3, (128, 256, 1))
    return Image.fromarray((gradient+noise).astype("uint8"))


def finish(m):
    """Give the relief warm edges, soft verdigris in hollows and a fine casting grain."""
    value = {"dark": .21, "cloth": .405, "skin": .535, "rim": .62, "gold": .8}
    for i, (alloy, (points, normal, _, faces)) in enumerate(m.parts):
        x, y, z = points.T
        mottling = np.sin(x*31 + z*18) * np.sin(y*42-z*24)
        wear = value[alloy] + .095*normal[:, 2] + .05*mottling
        if not m.lod:
            edges = faces.ravel()
            delta = points[edges] - points[np.roll(faces, 1, axis=1).ravel()]
            curvature = (normal[edges]*delta).sum(axis=1) / np.maximum(np.linalg.norm(delta, axis=1), 1e-8)
            relief = np.bincount(edges, curvature, len(points))/np.maximum(np.bincount(edges, minlength=len(points)), 1)
            wear += np.clip(.45*relief, -.235, .135)
        uv = np.column_stack((np.clip(wear, .025, .975), .5+.475*np.sin(x*9+y*21+z*13)))
        m.parts[i] = patina(), (points, normal, uv, faces)
