"""UV artwork on the actual faces of a solid. Thin decals interfere far from the map origin."""

from functools import partial

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, profile_rounded_rect
from PIL import ImageOps

from examples.glow import sign


def faces(m, shape, edge, artwork, axis=1, sign=-1, back=None, first=0, last=2, *, at=None, turn=None):
    """Split the unrotated faces before placing the printed solid, preserving UVs and hard edges."""
    mesh = gw.draw(shape)
    uv = mesh.uv0.copy()
    normal = mesh.normals[:, axis] * sign
    front = (normal[mesh.indices] > .999).all(axis=1)
    surfaces = [(front, artwork)]
    if back:
        reverse = normal < -.999
        if shape.kind == "loft":
            uv[reverse, 0] = 1 - uv[reverse, 0]
        rear = reverse[mesh.indices].all(axis=1)
        surfaces.append((rear, back))
        front = front | rear
    surfaces.append((~front, edge))
    for mask, finish in surfaces:
        vertices, remap = np.unique(mesh.indices[mask].ravel(), return_inverse=True)
        surface = gw.mesh(mesh.positions[vertices], remap.reshape(-1, 3), normals=mesh.normals[vertices],
                          uv0=uv[vertices], at=at, turn=turn)
        m.put(finish, surface, first=first, last=last)


def bordered(artwork, borders):
    image = artwork()
    for width, color in borders:
        image = ImageOps.expand(image, width, color)
    return image


def panel(m, artwork, edge, at, size, radius, borders=(), both=False, glow=False):
    x, y, z = at
    w, d, h = size
    texture = partial(bordered, artwork, borders)
    if glow:
        texture = sign(texture)
    for level, steps in enumerate((3, 1, 0)):
        if steps:
            outline = profile_rounded_rect(w, h, radius, corner_steps=steps)
            solid = gw.loft([outline], d, axis="-y", at=(x, y+d/2, z))
        else:
            solid = gw.box(w, d, h, at=at)
        faces(m, solid, edge, texture, back=texture if both else None, first=level, last=level)


def roundel(m, artwork, edge, z, radius, depth, both=False):
    for level, count in enumerate((36, 24, 12)):
        cap = gw.loft([profile_circle(radius, sides=count)], depth, axis="-y", at=(0, depth/2, z))
        faces(m, cap, edge, artwork, back=artwork if both else None, first=level, last=level)
