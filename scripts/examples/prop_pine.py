"""A wind-shaped Scots pine with a high, open crown and copper upper bark."""

from math import cos, sin, tau
from random import Random

from mathutils import Vector

from house_palette import material
from prop_mesh import Mesh

# Centreline and radius, from the root collar to the leader.
TRUNK = (
    (0, 0, 0, 0.25), (0, 0, 0.54, 0.207), (-0.036, 0.01, 2.45, 0.166),
    (0.062, -0.035, 3.91, 0.147), (-0.075, 0.036, 5.3, 0.123),
    (0.14, 0.086, 6.62, 0.094), (0.11, 0.14, 7.59, 0.064), (0.28, 0.08, 8.45, 0.024),
)


def trunk_at(z):
    for a, b in zip(TRUNK, TRUNK[1:]):
        if z <= b[2]:
            return Vector(a[:3]).lerp(Vector(b[:3]), (z - a[2]) / (b[2] - a[2]))
    raise ValueError("Branch above the leader")


def tuft(mesh, needles, centre, radius, height, sides, seed):
    """Two offset rings give a ragged silhouette and a darker underside."""
    rng = Random(seed)
    dark, middle, light = needles
    phase = rng.random() * tau
    vertices = [centre + Vector((0, 0, -height * 0.62)), centre + Vector((0.07, 0, height))]
    rings = ((1.0, -0.05),) if sides == 5 else ((1.0, -0.18), (0.71, 0.49))
    for scale, rise in rings:
        for i in range(sides):
            angle = phase + (i + rng.uniform(-0.2, 0.2)) * tau / sides
            r = radius * scale * rng.uniform(0.76, 1.21)
            dz = height * (rise + rng.uniform(-0.23, 0.23))
            vertices.append(centre + Vector((r * cos(angle), r * sin(angle), dz)))

    start = len(mesh.vertices)
    mesh.vertices.extend(vertices)
    for i in range(sides):
        a, b = 2 + i, 2 + (i + 1) % sides
        mesh.face(dark, start, (0, b, a))
        if len(rings) == 2:
            mesh.face(middle, start, (a, b, b + sides))
            mesh.face(middle, start, (a, b + sides, a + sides))
            a, b = a + sides, b + sides
        mesh.face(light if seed % 3 else middle, start, (1, a, b))


def bough(mesh, bark, needles, i, level):
    """Keep the same seed per branch so switching LOD never changes its direction."""
    rng = Random(521 + i)
    t = i / 15
    angle = 2.4 * i + rng.uniform(-0.29, 0.29)
    along = Vector((cos(angle), sin(angle), 0))
    across = Vector((-sin(angle), cos(angle), 0))
    up = Vector((0, 0, 1))
    root = trunk_at(3.4 + 4.34 * t**0.87 + rng.uniform(-0.08, 0.08))
    length = (1.13 + 1.09 * sin(t * tau / 2)) * rng.uniform(0.79, 1.14)
    elbow = root + along * (0.54 * length) + up * rng.uniform(-0.41, 0.06)
    tip = root + along * length + up * rng.uniform(0.15, 0.55)
    if level == 2:
        centre = root.lerp(tip, 0.58)
        tuft(mesh, needles, centre, length * 0.58 + 0.48, 0.87, 5, i)
        return
    sides = 6 if level == 0 else 4
    mesh.limb(bark, root, elbow, 0.088 - t * 0.04, 0.044, sides)
    mesh.limb(bark, elbow, tip, 0.048, 0.016, sides)
    if level == 1:
        tuft(mesh, needles, elbow.lerp(tip, 0.69), 1.11 - t * 0.22, 0.72, 6, i)
        return
    tuft(mesh, needles, tip, 0.83 - 0.19 * t, 0.52, 8, i)
    for side in (-1, 1):
        fork = elbow + across * (side * length * rng.uniform(0.24, 0.41))
        fork += along * rng.uniform(0.08, 0.34) + up * rng.uniform(0.18, 0.57)
        mesh.limb(bark, elbow, fork, 0.034, 0.012, 5)
        tuft(mesh, needles, fork, rng.uniform(0.52, 0.78), 0.42, 7, 37 + 2 * i + side)


def build():
    bark = material("Borke", "66493a")
    copper = material("Spiegelrinde", "ae6844")
    needles = (material("Nadelschatten", "214b40"), material("Nadeln", "39705a"),
               material("Austrieb", "61895e"))
    for level in range(3):
        mesh = Mesh()
        for a, b in zip(TRUNK, TRUNK[1:]):
            mesh.limb(bark if a[2] < 3 else copper, a[:3], b[:3], a[3], b[3], (9, 6, 4)[level])
        if level == 0:
            for i in range(6):
                angle = i * tau / 6
                mesh.limb(bark, (0, 0, 0.39), (0.34 * cos(angle), 0.34 * sin(angle), 0.04),
                          0.143, 0.05, 5)
            for i, z in enumerate((2.47, 2.95, 3.28, 4.45)):
                a = trunk_at(z)
                direction = Vector((cos(2.4 * i), sin(2.4 * i), 0.35))
                mesh.limb(bark, a, a + direction * (0.36 + 0.09 * i), 0.064, 0.027, 5)
        for i in range(16):
            bough(mesh, copper, needles, i, level)
        tuft(mesh, needles, Vector(TRUNK[-1][:3]), 0.93, 0.55, (10, 7, 5)[level], 103)
        mesh.emit(f"LOD{level}_Kiefer")
    trunk = Mesh()
    trunk.box(bark, (0, 0, 2.35), (0.48, 0.48, 4.7))
    trunk.emit("COL_stamm")
