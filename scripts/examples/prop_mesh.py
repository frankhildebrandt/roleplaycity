"""Editable, disconnected parts in a single identity-transform mesh per LOD."""

from math import cos, sin, tau

import bpy
from mathutils import Matrix, Vector


class Mesh:
    def __init__(self):
        self.vertices = []
        self.faces = []
        self.slots = {}
        self.indices = []

    def part(self, material, vertices, faces):
        start = len(self.vertices)
        self.vertices.extend(vertices)
        for face in faces:
            self.face(material, start, face)

    def face(self, material, start, face):
        self.faces.append(tuple(start + i for i in face))
        self.indices.append(self.slots.setdefault(material, len(self.slots)))

    def solid(self, material, bottom, top):
        """Join two counterclockwise rings, including their end caps."""
        n = len(bottom)
        sides = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
        self.part(material, bottom + top, [reversed(range(n)), range(n, 2 * n), *sides])

    def box(self, material, centre, size, pitch=0):
        x, y, z = (s / 2 for s in size)
        rotation = Matrix.Rotation(pitch, 3, "X")

        def ring(h):
            return [Vector(centre) + rotation @ Vector((u, v, h))
                    for u, v in ((-x, -y), (x, -y), (x, y), (-x, y))]

        self.solid(material, ring(-z), ring(z))

    def limb(self, material, start, end, radius, tip, sides):
        a, b = Vector(start), Vector(end)
        rotation = (b - a).to_track_quat("Z", "Y")
        ring = [rotation @ Vector((cos(i * tau / sides), sin(i * tau / sides), 0)) for i in range(sides)]
        self.solid(material, [a + p * radius for p in ring], [b + p * tip for p in ring])

    def emit(self, name):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.vertices, [], self.faces)
        for material in self.slots:
            mesh.materials.append(material)
        mesh.polygons.foreach_set("material_index", self.indices)
        mesh.update()
        box_uv(mesh)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        return obj


def box_uv(mesh):
    """Project along the dominant normal. The long grain follows X on all boards."""
    layer = mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        nx, ny, nz = map(abs, face.normal)
        horizontal = nz > max(nx, ny)
        for loop in face.loop_indices:
            x, y, z = mesh.vertices[mesh.loops[loop].vertex_index].co
            u, v = (x, 0.5 + y) if horizontal else (x if ny > nx else y, z)
            layer.data[loop].uv = (0.5 + u / 2.5, v)
