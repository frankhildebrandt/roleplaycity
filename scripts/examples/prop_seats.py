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


def oiled_oak(u, v):
    """Vary the sawn boards and darken the end grain and compressed fibres under each bolt."""
    stripe = np.floor((v - 0.165) / 0.1052)
    tone = 0.91 + 0.071 * np.cos(3.71 * stripe)
    ends = np.clip((np.abs(u - 0.5) - 0.476) * 50, 0, 1)
    contact = np.exp(-((np.abs(u - 0.5) - 0.42) * 95) ** 2)
    return oak(u, v) * (tone - 0.13 * ends - 0.08 * contact)[..., None]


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


def slats(front, rear, level):
    count = (5, 3, 1)[level]
    step = (rear - front + 0.011) / count
    for i in range(count):
        y = front + i * step + (step - 0.011) / 2
        yield y, step - 0.011


def planks(mesh, wood, width, front, rear, level):
    for y, depth in slats(front, rear, level):
        mesh.box(wood, (0, y, SEAT - 0.021), (width, depth, 0.042))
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


def bench_frame(mesh, iron, brass, wood, x, front, rear, level):
    """Tie the slats to cast end frames with flared legs and oak arm caps."""
    if level < 2:
        strut(mesh, iron, x, (0.221, 0.408), (0.304, 0.919), 0.046)
    if x == 0:
        mesh.box(iron, (0, -0.033, 0.419), (0.05, 0.558, 0.05))
        return
    mesh.box(iron, (x, 0, 0.677), (0.054, 0.546, 0.034))
    mesh.box(wood, (x, -0.056, 0.71), (0.088, 0.472, 0.034))
    if level == 2:
        frame(mesh, iron, x, front, rear, level)
        strut(mesh, iron, x, (-0.178, 0.414), (-0.229, 0.681), 0.039)
        return
    mesh.box(iron, (x, -0.024, 0.415), (0.058, 0.56, 0.06))
    for foot, joint in ((-0.276, -0.17), (0.238, 0.138)):
        mesh.limb(iron, (x, foot, 0.022), (x, joint, 0.416), 0.027, 0.039, 8)
        mesh.box(iron, (x, foot, 0.014), (0.1, 0.104, 0.028))
        if level == 0:
            mesh.limb(iron, (x, foot, 0.023), (x, foot, 0.065), 0.044, 0.036, 10)
            mesh.limb(brass, (x, foot, 0.063), (x, foot, 0.072), 0.036, 0.035, 10)
            strut(mesh, iron, x, (foot * 0.88, 0.17), (joint * 0.25, 0.403), 0.026)
    mesh.limb(iron, (x, -0.178, 0.414), (x, -0.229, 0.681), 0.024, 0.019, 8)
    if level == 0:
        mesh.limb(brass, (x, -0.227, 0.646), (x, -0.229, 0.664), 0.027, 0.027, 10)
        for y, _ in slats(front, rear, level):
            mesh.limb(brass, (x, y, SEAT - 0.002), (x, y, SEAT + 0.002), 0.009, 0.007, 8)
        for y in (-0.231, 0.129):
            mesh.limb(brass, (x, y, 0.724), (x, y, 0.729), 0.009, 0.007, 8)


def build(bench):
    name = "Bank" if bench else "Stuhl"
    width, depth, support = (2.45, 0.66, 1.05) if bench else (0.60, 0.58, 0.237)
    front, rear = -depth / 2, depth / 2 - 0.145
    iron = material("Petrol", "204e50")
    wood = material("Eiche", "c4864d", oiled_oak if bench else oak)
    brass = material("Messing", "eab760")
    if bench:
        for finish, roughness, metallic in ((iron, 0.44, 0.36), (brass, 0.32, 0.82), (wood, 0.61, 0)):
            inputs = finish.node_tree.nodes["Principled BSDF"].inputs
            inputs["Roughness"].default_value = roughness
            inputs["Metallic"].default_value = metallic
    for level in range(3):
        mesh = Mesh()
        planks(mesh, wood, width, front, rear, level)
        supports = (-support, 0, support) if bench and level < 2 else (-support, support)
        for x in supports:
            if bench:
                bench_frame(mesh, iron, brass, wood, x, front, rear, level)
            else:
                frame(mesh, iron, x, front, rear, level)
            if level == 0:
                for i in range(4):
                    z = 0.523 + (i + 0.5) * 0.107
                    y = rear + 0.008 + SLOPE * (z - SEAT)
                    mesh.limb(brass, (x, y - 0.016, z), (x, y - 0.024, z), 0.011, 0.009, 8)
        if level < 2:
            for y in (front + 0.115, rear - 0.076):
                mesh.box(iron, (0, y, 0.375 if bench else 0.407), (2 * support, 0.044, 0.061))
        obj = mesh.emit(f"LOD{level}_{name}")
        if level == 0:
            soften_wood(obj, wood)
    body = Mesh()
    body.box(iron, (0, 0, 0.475), (width, depth, 0.95))
    body.emit("COL_body")
