"""Metre-based Blender parts. Front is -Y, up is +Z. One swatch material per LOD."""

from math import cos, pi, sin, tau
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

from palette import PAINT
from prop_mesh import Mesh


# Physical repeat widths and heights of the tileable finishes.
TILES = {"klinker": (2.4, 1.2), "esche": (1.4, 1.4), "ablage": (3.298, .75), "terrazzo": (2.4, 2.4),
         "pflaster": (2.4, 2.4), "dielen": (2.4, 1.2), "fliesen": (1.2, 1.2),
         "polster": (.24, .24), "bezug": (.32, .32), "decke": (.48, .48),
         "vorhang": (.42, .42), "edelstahl": (.35, .28), "emaille": (.29, .29)}
SWATCH = {key: ((i % 8 + .5) / 8, 1 - (i // 8 + .5) / 8) for i, key in enumerate(PAINT)}


def texture(nodes, folder, key, location):
    """Pack the image so the editor source is portable as well."""
    image = nodes.new("ShaderNodeTexImage")
    image.location = location
    path = (folder / (key + ".png")).relative_to(Path.cwd())
    image.image = bpy.data.images.load(str(path))
    image.image.pack()
    image.image.filepath_raw = "//" + path.as_posix()
    return image


def finish(folder, key, coating):
    """Keep paint matte unless the recipe supplies a packed glTF finish."""
    material = bpy.data.materials.get(key)
    if material:
        return material
    material = bpy.data.materials.new(key)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    shader = nodes.get("Principled BSDF")
    image = texture(nodes, folder, key, (-590, 290))
    links.new(image.outputs["Color"], shader.inputs["Base Color"])
    shader.inputs["Roughness"].default_value = 1
    if coating:
        packed = texture(nodes, folder, coating, (-840, -90))
        packed.image.colorspace_settings.name = "Non-Color"
        channels = nodes.new("ShaderNodeSeparateColor")
        channels.location = (-480, -90)
        links.new(packed.outputs["Color"], channels.inputs["Color"])
        links.new(channels.outputs["Green"], shader.inputs["Roughness"])
        links.new(channels.outputs["Blue"], shader.inputs["Metallic"])
    return material


class Parts(Mesh):
    def __init__(self, lod):
        super().__init__()
        self.lod = lod
        self.boxes = []
        self.prints = {}
        self.finishes = {}
        self.smooth_rounds = False
        self.smooth_faces = set()
        self.polish = None

    def collision(self, name, centre, size):
        if self.lod == 0:
            self.boxes.append((name, centre, size))

    def rod(self, colour, start, end, radius, sides=8, tip=None):
        if self.smooth_rounds:
            first_side = len(self.faces) + 2
            self.smooth_faces.update(range(first_side, first_side + sides))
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

    def turned(self, colour, profile, sides, centre=(0, 0, 0), axis=2):
        """Revolve (height, radius) pairs with smooth sides and flat ends."""
        turn = Matrix.Rotation((pi / 2, -pi / 2, 0)[axis], 3, ("Y", "X", "Z")[axis])
        circle = [(cos(i * tau / sides), sin(i * tau / sides)) for i in range(sides)]
        points = [Vector(centre) + turn @ Vector((r * x, r * y, h))
                  for h, r in profile for x, y in circle]
        self.extrusion(colour, points, sides, True)

    def tube(self, colour, path, radius, sides=8, normal=(0, 0, 1)):
        """Bend one continuous tube along a planar path with a fixed plane normal."""
        line = list(map(Vector, path))
        up = Vector(normal)
        points = []
        for i, centre in enumerate(line):
            tangent = line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]
            across = tangent.cross(up).normalized()
            for j in range(sides):
                angle = j * tau / sides
                points.append(centre + radius * (up * cos(angle) + across * sin(angle)))
        self.extrusion(colour, points, sides, True)

    def rounded(self, colour, centre, size, radius, bevel=0, upright=False, steps=3, pitch=0,
                rim=None, artwork=None):
        """Extrude a rounded outline, optionally recessing the cap and printing directly on it."""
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
        if rim:
            width, depth = rim
            assert bevel < width < radius and 0 < depth < 2 * z
            rings.extend([(z, radius - width), (z - depth, radius - width)])
        points = [Vector(centre) + turn @ Vector((u + r * c, v + r * s, h))
                  for h, r in rings for u, v, c, s in outline]
        cap = len(self.faces) + 1
        self.extrusion(colour, points, len(outline), self.smooth_rounds and not rim)
        if artwork:
            r = rings[-1][1]
            self.indices[cap] = self.slots.setdefault(artwork, len(self.slots))
            self.prints[cap] = [(.5 + (u + r * c) / (2 * x), .5 + (v + r * s) / (2 * y))
                                for u, v, c, s in outline]

    def extrusion(self, colour, points, n, smooth):
        faces = [tuple(reversed(range(n))), tuple(range(len(points) - n, len(points)))]
        for k in range(0, len(points) - n, n):
            for i in range(n):
                a, b = k + i, k + (i + 1) % n
                faces.append((a, b, b + n, a + n))
        if smooth:
            self.smooth_faces.update(range(len(self.faces) + 2, len(self.faces) + len(faces)))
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
                mesh.materials.append(finish(folder, mat, self.finishes.get(mat)))
            face.material_index = slots[mat]
            face.use_smooth = face.index in self.smooth_faces
            for i, loop in enumerate(face.loop_indices):
                if key in SWATCH:
                    point = SWATCH[key]
                elif face.index in self.prints:
                    point = self.prints[face.index][i]
                else:
                    x, y, z = mesh.vertices[mesh.loops[loop].vertex_index].co
                    nx, ny, nz = map(abs, face.normal)
                    u, v = (x, y) if nz > max(nx, ny) else (x if ny > nx else y, z)
                    w, h = TILES[key]
                    point = u / w, v / h
                uv.data[loop].uv = point
        if self.polish:
            self.polish(mesh)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        return obj
