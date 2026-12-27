"""Batch flat-shaded parts by material with baked metre coordinates and box UVs."""

import math
from collections import defaultdict

import bpy


def mesh_object(collection, name, vertices, faces, material):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(material)
    mesh.update()
    uv = mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        nx, ny, nz = map(abs, face.normal)
        floor = nz > max(nx, ny)
        for loop in face.loop_indices:
            x, y, z = mesh.vertices[mesh.loops[loop].vertex_index].co
            u, v = (x, y) if floor else (x if ny > nx else y, z)
            uv.data[loop].uv = (u / 4, v / 2)
    obj = bpy.data.objects.new(name, mesh)
    collection.objects.link(obj)
    return obj


class Model:
    def __init__(self):
        self.batches = defaultdict(lambda: ([], []))

    def prism(self, material, y, depth, outline):
        """Extrude a counterclockwise X/Z outline from the facade toward the back."""
        vertices, faces = self.batches[material]
        start, n = len(vertices), len(outline)
        for side in (-1, 1):
            vertices.extend((x, y + side * depth / 2, z) for x, z in outline)
        front = tuple(range(start, start + n))
        faces.append(front)
        faces.append(tuple(reversed(range(start + n, start + 2 * n))))
        for i, a in enumerate(front):
            b = front[(i + 1) % n]
            faces.append((a, a + n, b + n, b))

    def box(self, material, x, y, z, width, depth, height):
        u, v = width / 2, height / 2
        self.prism(material, y, depth, [
            (x - u, z - v), (x + u, z - v), (x + u, z + v), (x - u, z + v),
        ])

    def beam(self, material, y, begin, end, depth, height):
        x, z = begin
        tx, tz = end
        scale = height / (2 * math.hypot(tx - x, tz - z))
        u, v = (z - tz) * scale, (tx - x) * scale
        self.prism(material, y, depth, [
            (x - u, z - v), (tx - u, tz - v), (tx + u, tz + v), (x + u, z + v),
        ])

    def disc(self, material, x, y, z, radius, depth, sides=12):
        points = [(x + radius * math.cos(i * math.tau / sides),
                   z + radius * math.sin(i * math.tau / sides)) for i in range(sides)]
        self.prism(material, y, depth, points)

    def emit(self, collection, materials):
        for key, (vertices, faces) in self.batches.items():
            mesh_object(collection, f"{collection.name}_{key}", vertices, faces, materials[key])
