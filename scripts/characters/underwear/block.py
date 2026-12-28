"""Fit the MakeHuman tights helper between the shared neck, wrist and ankle loops."""

import numpy as np

from gltf import normals
from layers_sport import available, cover, cut, openings, sew, tailor
from source import DATA, Mesh
from underwear.atlas import chart
from underwear.panels import Panels


class Block:
    """Make one continuous tailoring block for the adult rig, with no second layer beneath it."""

    def __init__(self, model):
        self.model = model
        self.hip = model.joints["pelvis"][1]
        self.width, self.shoulder, _ = model.joints["upperarm_r"]
        shins = model.points[model.faces, 1].mean(axis=1) >= 0.20
        region = available(model, shins)
        distance = np.minimum(*cut(model, model.points))
        covered = cover(model.faces, region, distance)
        self.covered = covered
        skin = region & ~covered
        helper = Mesh(DATA / "3dobjs/base.obj", "helper-tights").triangles[:, :, 0]
        panels = helper[distance[helper].mean(axis=1) > 0.008]
        points = model.points.copy()
        ids = np.unique(panels)
        points[ids] += 0.003 * normals(points, helper)[ids]
        edges = openings(model.faces[covered])
        cloth = sew(points, panels, edges)
        self.faces = np.vstack((model.faces[skin], cloth))
        seams = [(ring, np.ptp(points[ring, 1]) < 0.08) for ring in edges]
        values = dict(points=points, weights=model.weights, **model.deltas)
        fitted = np.unique(cloth)
        self.values = {name: tailor(data, self.faces, fitted, seams, level_y=False)
                       for name, data in values.items()}
        full = np.vstack((model.faces[~covered], cloth))
        self.values["normal"] = normals(self.values["points"], full)

        original = model.body.uv[model.body.triangles[skin, :, 1]]
        self.original = np.arange(len(self.faces)) < len(original)
        self.uv = np.vstack((original, chart(model, self.values["points"], cloth, covered)))
        centre = self.values["points"][self.faces].mean(axis=1)
        self.legs = (centre[:, 1] < self.hip + 0.150) & (abs(centre[:, 0]) < 0.28)
        self.arms = ~self.legs & (abs(points[self.faces, 0]).min(axis=1) > 0.225)
        self.torso = ~(self.legs | self.arms)

    def piece(self, selected):
        return Panels(self.faces[selected], self.uv[selected], self.values)
