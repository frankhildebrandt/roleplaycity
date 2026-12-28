"""Connect independent mascot pieces to an ordinary neckline in the shared bind pose."""

import numpy as np

from complexion import fade
from dresses.shell import loops, packed, unit
from garments import dense
from gltf import normals

from .fabric import BAND, STITCH, Suit
from .plush import Plush, cap


class Neck(Plush):
    def skin(self, points):
        """Keep the collar on the shoulders and carry the top of a long neck with the head."""
        values = super().skin(points)
        height = points[:, 1] - self.origin[1]
        lower, upper = fade(0, -0.10, height), fade(0.026, 0.162, height)
        values[:, 15:] *= 1 - (lower + upper)[:, None]
        for joint, factor in (("spine_03", lower), ("head", upper)):
            values[:, 15 + list(self.model.joints).index(joint)] = factor
        return values


def lining(block):
    """Join everyday necklines to the inside of a hood across the original 42-point seam."""
    model = block.model
    rims = loops(model.faces[block.region])
    seam = max(rims, key=lambda rim: model.points[rim, 1].mean())[::-1]
    shell = Suit()
    neck = Neck(shell, model, "neck_01")
    row = shell.add(packed(model.points, model.deltas, model.weights)[seam])
    radial = model.points[seam] - neck.origin
    radial[:, 1] = 0
    radial[:, 2] += 0.020
    direction = unit(radial)
    for radius, y, z, trim in ((0.073, 0.026, -0.014, BAND), (0.075, 0.038, -0.011, STITCH),
                               (0.052, 0.110, -0.008, 0)):
        ring = neck.origin + direction * radius + [0, y, z]
        top = shell.add(neck.skin(ring))
        shell.band(row, top, trim)
        row = top
    cap(shell, row, neck.skin(ring.mean(axis=0, keepdims=True))[0], 0)
    shell.save(model, "Neck", ("",))


def solo(model, name, adjust):
    """Keep the original mesh intact and store only the changed rim and its normals."""
    library = model.library
    mesh = next(mesh for mesh in library.document["meshes"] if mesh["name"] == name)
    part, = mesh["primitives"]
    points = dense(library.document, library.binary, part["attributes"]["POSITION"]).astype(float)
    faces = dense(library.document, library.binary, part["indices"]).reshape(-1, 3).copy()
    used = np.unique(faces)
    delta = np.zeros_like(points)
    delta[used] = adjust(points[used] - model.joints["neck_01"])
    smooth = dense(library.document, library.binary, part["attributes"]["NORMAL"]).astype(float)
    bend = normals(points + delta, faces) - normals(points, faces)
    change = unit(smooth + bend) - smooth
    target = {"POSITION": library.accessor(delta, bounds=True, sparse=True),
              "NORMAL": library.accessor(change, sparse=True)}
    mesh["extras"] = {"targetNames": [*mesh["extras"]["targetNames"], "mascotSolo"]}
    part["targets"] = [*part["targets"], target]
