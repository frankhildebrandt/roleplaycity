"""Metre-based Blender parts. Front is -Y, up is +Z. One swatch material per LOD."""

from math import cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

from palette import PAINT
from prop_mesh import Mesh


# Physical repeat widths and heights of the tileable finishes.
TILES = {"klinker": (2.4, 1.2), "esche": (1.4, 1.4), "terrazzo": (2.4, 2.4),
         "pflaster": (2.4, 2.4), "dielen": (2.4, 1.2), "fliesen": (1.2, 1.2)}
SWATCH = {key: ((i % 8 + .5) / 8, 1 - (i // 8 + .5) / 8) for i, key in enumerate(PAINT)}


def finish(folder, key):
    """Pack every image so the editor source is portable as well."""
    material = bpy.data.materials.get(key)
    if material:
        return material
    material = bpy.data.materials.new(key)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    shader = nodes.get("Principled BSDF")
    shader.inputs["Roughness"].default_value = 1
    image = nodes.new("ShaderNodeTexImage")
    image.location = (-590, 290)
    path = (folder / (key + ".png")).relative_to(Path.cwd())
    image.image = bpy.data.images.load(str(path))
    image.image.pack()
    image.image.filepath_raw = "//" + path.as_posix()
    material.node_tree.links.new(image.outputs["Color"], shader.inputs["Base Color"])
    return material


class Parts(Mesh):
    def __init__(self, lod):
        super().__init__()
        self.lod = lod
        self.boxes = []
        self.prints = {}

    def collision(self, name, centre, size):
        if self.lod == 0:
            self.boxes.append((name, centre, size))

    def rod(self, colour, start, end, radius, sides=8, tip=None):
        self.limb(colour, start, end, radius, tip if tip is not None else radius, sides)

    def disc(self, colour, centre, radius, height, sides=16, axis=2):
        a, b = list(centre), list(centre)
        a[axis] -= height / 2
        b[axis] += height / 2
        self.rod(colour, a, b, radius, sides)

    def beam(self, colour, a, b, width, depth=None):
        """A square or rectangular rail along a segment."""
        direction = Vector(b) - Vector(a)
        start = len(self.vertices)
        self.box(colour, (0, 0, 0), (width, depth or width, direction.length))
        turn = direction.to_track_quat("Z", "Y")
        self.vertices[start:] = [turn @ p + (Vector(a) + Vector(b)) / 2 for p in self.vertices[start:]]

    def rounded(self, colour, centre, size, radius, bevel=0, upright=False, steps=3, pitch=0):
        """Extrude a rounded outline with optional bevel rings, e.g. for cushions."""
        x, y, z = (s / 2 for s in size)
        if upright:
            y, z = z, y
        assert 0 < radius <= min(x, y) and 0 <= bevel < min(z, radius)
        turn = Matrix.Rotation(pitch + (pi / 2 if upright else 0), 3, "X")
        outline = []
        for i, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for j in range(steps + 1):
                angle = (i + j / steps) * pi / 2
                outline.append((sx * (x - radius), sy * (y - radius), cos(angle), sin(angle)))
        rings = [(-z, radius), (z, radius)]
        if bevel:
            rings = [(-z, radius - bevel), (-z + bevel, radius), (z - bevel, radius), (z, radius - bevel)]
        points = [Vector(centre) + turn @ Vector((u + r * c, v + r * s, h))
                  for h, r in rings for u, v, c, s in outline]
        n = len(outline)
        faces = [tuple(reversed(range(n))), tuple(range(len(points) - n, len(points)))]
        for k in range(0, len(points) - n, n):
            for i in range(n):
                a, b = k + i, k + (i + 1) % n
                faces.append((a, b, b + n, a + n))
        self.part(colour, points, faces)

    def print(self, artwork, centre, width, height, yaw=0, pitch=0):
        """Map the entire print to one quad. Positive yaw faces east."""
        turn = Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(pitch, 3, "X")
        corners = [(0, 0), (1, 0), (1, 1), (0, 1)]
        self.prints[len(self.faces)] = corners
        self.part(artwork, [Vector(centre) + turn @ Vector(((u - .5) * width, 0, (v - .5) * height))
                            for u, v in corners], [(0, 1, 2, 3)])

    def dial(self, artwork, centre, radius, sides=32):
        x, y, z = centre
        edge = [(cos(i * tau / sides), sin(i * tau / sides)) for i in range(sides)]
        self.prints[len(self.faces)] = [(.5 + u / 2, .5 + v / 2) for u, v in edge]
        self.part(artwork, [(x + u * radius, y, z + v * radius) for u, v in edge], [range(sides)])

    def emit(self, name, folder):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.vertices, [], self.faces)
        mesh.update()
        uv = mesh.uv_layers.new(name="UVMap")
        keys = list(self.slots)
        slots = {}
        for face, index in zip(mesh.polygons, self.indices):
            key = keys[index]
            mat = "lack" if key in SWATCH else key
            if mat not in slots:
                slots[mat] = len(mesh.materials)
                mesh.materials.append(finish(folder, mat))
            face.material_index = slots[mat]
            for i, loop in enumerate(face.loop_indices):
                if key in SWATCH:
                    point = SWATCH[key]
                elif key in TILES:
                    x, y, z = mesh.vertices[mesh.loops[loop].vertex_index].co
                    nx, ny, nz = map(abs, face.normal)
                    u, v = (x, y) if nz > max(nx, ny) else (x if ny > nx else y, z)
                    w, h = TILES[key]
                    point = u / w, v / h
                else:
                    point = self.prints[face.index][i]
                uv.data[loop].uv = point
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        return obj
