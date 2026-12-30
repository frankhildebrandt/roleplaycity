"""Re-cut the shipped CC0 garments without changing their rig, moving seams or losing morphs."""

from types import SimpleNamespace

import numpy as np

import garments_drape
import layers_drape
from bake import OUTFITS
from duty_cut import inset_lining, panels, refit
from duty_scope import Stethoscope
from garments import Library
from garments_fit import separate, trousers, upper
from gltf import Wardrobe
from salon.skull import displacement
from source import OUTPUT


def ease_sleeves(points, faces, weights, shoulder):
    """Blend the patrol shirt's abruptly changing joint weights where the sleeves meet the chest."""
    x, y = shoulder[:2]
    distance = np.hypot(abs(points[:, 0]) - x, points[:, 1] - y + .09)
    blend = np.clip(1.7 - distance / .075, 0, 1)[:, None]
    src = faces.ravel()
    dst = np.roll(faces, 1, axis=1).ravel()
    counts = np.bincount(src)[:, None]
    for _ in range(5):
        neighbours = np.zeros_like(weights)
        np.add.at(neighbours, src, weights[dst])
        weights += blend * (neighbours / counts - weights)


class Tailor:
    def __init__(self, body):
        self.body = body
        self.source = Library(OUTPUT / f"{body}.glb")
        doc = self.source.document
        skin, = doc["skins"]
        self.joints, self.pivots, parents = {}, {}, {}
        anchors = -self.source.read(skin["inverseBindMatrices"])[:, 12:15]
        for index, anchor in zip(skin["joints"], anchors):
            node = doc["nodes"][index]
            name = node["name"]
            self.pivots[name] = anchor
            self.joints[name] = (parents.get(index), anchor)
            parents.update({child: name for child in node.get("children", [])})
        self.pack = Wardrobe(self.joints)
        self.pack.document["asset"]["copyright"] = "RoleplayCity, rig and cuts CC0 MakeHuman"

    def cut(self, number, texture, reference=None):
        """Keep exactly the same skin coverage and waist adjustments as the split wardrobe."""
        model = self.source
        src = next(m for m in model.document["meshes"] if m["name"] == OUTFITS[number-1])
        part, = src["primitives"]
        attr = part["attributes"]
        points = model.read(attr["POSITION"])
        indices = model.read(part["indices"]).reshape(-1, 3)
        top, legs = separate(number, points, indices, model.read(attr["TEXCOORD_1"]), self.body)
        if number == 5:
            name, faces = "dutyTrousers", legs
            fit = trousers(number, points, self.pivots)
        else:
            name, faces = f"duty{number}", top
            fit = upper(number, points, top, legs, self.pivots["pelvis"][1], self.body)
        points = fit.get("POSITION", points)
        if self.body == "female" and number == 2:
            inset_lining(points, model.read(attr["TEXCOORD_0"]))
        if reference is None:
            uv = panels(number, points, model.read(attr["TEXCOORD_0"]), faces)
            reference = (faces, uv)
        assert np.array_equal(faces, reference[0])
        uv = reference[1]
        if self.body == "female" and number != 5:
            uv = refit(uv, points[faces])
        assert np.all((uv >= 0) & (uv <= 1)), (name, uv.min(axis=(0, 1)), uv.max(axis=(0, 1)))
        coords, mapped = np.unique(uv.reshape(-1, 2), axis=0, return_inverse=True)
        vertices, ids, welded = np.unique(points[faces].reshape(-1, 3), axis=0,
                                          return_index=True, return_inverse=True)
        selected = faces.ravel()[ids]
        mesh = SimpleNamespace(uv=coords, triangles=np.column_stack((welded, mapped)).reshape(-1, 3, 2))
        joint = model.document["accessors"][attr["JOINTS_0"]]
        view = model.document["bufferViews"][joint["bufferView"]]
        bones = np.frombuffer(model.source, "u1", view["byteLength"], view["byteOffset"]).reshape(-1, 4)
        weights = np.zeros((len(selected), len(self.joints)))
        np.add.at(weights, (np.arange(len(selected))[:, None], bones[selected]), model.read(attr["WEIGHTS_0"])[selected])
        if number == 1:
            ease_sleeves(vertices, welded.reshape(-1, 3), weights, self.pivots["upperarm_r"])
        targets = {key: displacement(model, target["POSITION"])[selected]
                   for key, target in zip(src["extras"]["targetNames"], part["targets"])}
        fall = (garments_drape.legs(vertices) if number == 5 else
                garments_drape.upper(number, vertices, self.pivots, self.body))
        self.pack.part(name, mesh, vertices, weights, texture, targets=targets, visible=False,
                       drape=layers_drape.encode(fall))
        if number == 2:
            Stethoscope(self.body).export(self.pack, vertices, weights, targets)
        return reference


def bake():
    reference = {}
    for body in ("male", "female"):
        tailor = Tailor(body)
        for number, texture in ((1, "1"), (2, "4"), (4, "6"), (5, "patrol")):
            reference[number] = tailor.cut(number, f"duty-{texture}.jpg", reference.get(number))
        tailor.pack.save(OUTPUT / f"duty-{body}.glb")
