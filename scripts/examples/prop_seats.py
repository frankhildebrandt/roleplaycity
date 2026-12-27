"""Outdoor furniture in metres. The sitter looks along Blender -Y."""

from math import atan, atan2, hypot, tau

import numpy as np

from house_palette import material
from prop_mesh import Mesh

SEAT = 0.485
SLOPE = 0.18


def oak(u, v):
    """Make long, wavy fibres with a few small knots in one packed RGB image."""
    phase = tau * v + 0.044 * np.sin(tau * (u + v)) + 0.019 * np.cos(tau * (2 * u - 3 * v))
    knots = 0
    for x, y in ((0.18, 0.26), (0.72, 0.38), (0.44, 0.81), (0.91, 0.64)):
        r = np.hypot((u - x) * 13, (v - y) * 40)
        phase += 0.11 * np.exp(-r)
        knots += np.exp(-2 * r) * (0.62 + 0.25 * np.cos(22 * r))
    grain = 0.93 + 0.046 * np.sin(28 * phase) + 0.031 * np.cos(87 * phase + 2 * np.sin(phase))
    grain += 0.055 * np.cos(9 * phase) + np.random.default_rng(42).normal(0, 0.012, u.shape)
    return (grain - knots)[..., None] * [215, 144, 84]


def strut(mesh, iron, x, a, b, gauge):
    """A square-section rail between two points in the YZ side view."""
    dy, dz = b[0] - a[0], b[1] - a[1]
    centre = (x, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    mesh.box(iron, centre, (gauge, gauge, hypot(dy, dz)), atan2(-dy, dz))


def frame(mesh, iron, x, front, rear, level):
    mesh.box(iron, (x, (front + rear) / 2 + 0.032, 0.414), (0.055, rear - front + 0.016, 0.062))
    for foot, joint in ((front + 0.055, front + 0.135), (rear + 0.06, rear - 0.012)):
        if level == 2:
            mesh.box(iron, (x, (foot + joint) / 2, 0.2), (0.05, 0.05, 0.4))
        else:
            strut(mesh, iron, x, (foot, 0.015), (joint, 0.42), 0.049)
            mesh.box(iron, (x, foot, 0.013), (0.078, 0.085, 0.026))
    strut(mesh, iron, x, (rear + 0.032, 0.405), (rear + 0.124, 0.91), 0.042)


def planks(mesh, wood, width, front, rear, level):
    count = (5, 3, 1)[level]
    step = (rear - front + 0.011) / count
    for i in range(count):
        y = front + i * step + (step - 0.011) / 2
        mesh.box(wood, (0, y, SEAT - 0.021), (width, step - 0.011, 0.042))
    count = (4, 3, 1)[level]
    step = 0.428 / count
    for i in range(count):
        z = 0.523 + (i + 0.5) * step
        y = rear + 0.008 + SLOPE * (z - SEAT)
        mesh.box(wood, (0, y, z), (width, 0.038, step - 0.013), -atan(SLOPE))


def soften_wood(obj, wood):
    """Leave a non-destructive bevel on the editable boards."""
    group = obj.vertex_groups.new(name="Holz")
    boards = [p for p in obj.data.polygons if obj.data.materials[p.material_index] == wood]
    group.add(list({v for p in boards for v in p.vertices}), 1, "REPLACE")
    bevel = obj.modifiers.new("Kanten der Latten", "BEVEL")
    bevel.limit_method = "VGROUP"
    bevel.vertex_group = group.name
    bevel.width = 0.006
    bevel.segments = 2


def build(bench):
    name = "Bank" if bench else "Stuhl"
    width, depth, support = (2.45, 0.66, 1.05) if bench else (0.60, 0.58, 0.237)
    front, rear = -depth / 2, depth / 2 - 0.145
    iron = material("Petrol", "204e50")
    wood = material("Eiche", "c4864d", oak)
    brass = material("Messing", "eab760")
    for level in range(3):
        mesh = Mesh()
        planks(mesh, wood, width, front, rear, level)
        for x in (-support, support):
            frame(mesh, iron, x, front, rear, level)
            if bench:
                strut(mesh, iron, x, (front + 0.127, 0.39), (front + 0.096, 0.69), 0.039)
                mesh.box(iron, (x, 0.011, 0.68), (0.05, 0.528, 0.043))
                mesh.box(wood, (x, -0.02, 0.714), (0.078, 0.484, 0.03))
            if level == 0:
                for i in range(4):
                    z = 0.523 + (i + 0.5) * 0.107
                    y = rear + 0.008 + SLOPE * (z - SEAT)
                    mesh.limb(brass, (x, y - 0.016, z), (x, y - 0.024, z), 0.011, 0.009, 8)
        if level < 2:
            for y in (front + 0.115, rear - 0.076):
                mesh.box(iron, (0, y, 0.407), (2 * support, 0.044, 0.061))
        obj = mesh.emit(f"LOD{level}_{name}")
        if level == 0:
            soften_wood(obj, wood)
    body = Mesh()
    body.box(iron, (0, 0, 0.475), (width, depth, 0.95))
    body.emit("COL_body")
