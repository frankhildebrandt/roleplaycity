"""Model in Greenware metres, +Z up and front -Y. Export glTF with +Y up, front +Z."""

from dataclasses import replace
from io import BytesIO

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path
from PIL import Image, ImageDraw

from examples.finish import MATTE, dress, normals, packed
from examples.glow import emit, unwrap
from objects.output import Batch, Output


def padded(image):
    """Keep colour and surface data aligned across the eight-pixel bleed."""
    data = np.pad(np.asarray(image), ((8, 8), (8, 8), (0, 0)), mode="edge")
    return Image.fromarray(data)


class Atlas:
    """Pack every finish of one model into one opaque, padded image shared by all LODs."""

    def __init__(self):
        self.colors = {}
        self.images = {}
        self.strengths = {0: 0}

    def add(self, finish):
        """Register a finish. All finishes that glow equally share one material."""
        finish, strength = unwrap(finish)
        self.strengths.setdefault(strength, len(self.strengths))
        if isinstance(finish, str):
            self.colors.setdefault(finish, len(self.colors))
        elif finish not in self.images:
            self.images[finish] = finish()

    def maps(self, size, rects, finishes):
        """Use the same UVs for brass, glaze and paper. Only textured relief needs full resolution."""
        orm = Image.new("RGB", size, MATTE)
        relief = any(f.depth for f in finishes.values())
        normal = Image.new("RGB", size, (128, 128, 255)) if relief else None
        for key, finish in finishes.items():
            (x, y), (w, h) = rects[key]
            box = (x-8, y+h-8, x+w+8, y+8)
            if finish.depth:
                image = self.images[key]
                orm.paste(padded(packed(image, finish)), box)
                normal.paste(padded(normals(image, finish)), box)
            else:
                orm.paste(finish.packed, box)
        if not relief:
            orm = orm.resize((size[0]//4, size[1]//4), Image.Resampling.NEAREST)
        return orm, normal

    def bake(self, out, finishes):
        width = max([128] + [image.width + 16 for image in self.images.values()])
        top = 16 * ((len(self.colors) + 7) // 8)
        height = top + sum(image.height + 16 for image in self.images.values())
        canvas = Image.new("RGB", (width, height))
        draw = ImageDraw.Draw(canvas)
        rects = {}
        for color, i in self.colors.items():
            x, y = 16 * (i % 8), 16 * (i // 8)
            draw.rectangle((x, y, x + 15, y + 15), fill=color)
            rects[color] = ((x + 8, y + 8), (0, 0))
        for key, image in self.images.items():
            canvas.paste(padded(image), (0, top))
            rects[key] = ((8, top + 8 + image.height), (image.width, -image.height))
            top += image.height + 16
        data = BytesIO()
        canvas.save(data, format="PNG")
        image = out.add("images", {"bufferView": out.view(data.getvalue()), "mimeType": "image/png"})
        texture = out.add("textures", {"source": image})
        for strength in self.strengths:
            finish = {"pbrMetallicRoughness": {"baseColorTexture": {"index": texture}, "metallicFactor": 0}}
            if finishes and not strength:
                dress(out, finish, *self.maps(canvas.size, rects, finishes))
            out.add("materials", emit(out, finish, strength) if strength else finish)
        return {key: np.array(rect) / canvas.size for key, rect in rects.items()}


def triangles(shape, level, rect=None, top=None):
    """Rotate positions and normals together. Greenware UVs start at the lower left."""
    if level:
        counts = {"sides": 6, "segments": 6, "rings": 3}
        reduced = {key: max(limit, shape.params[key] // (2**level))
                   for key, limit in counts.items() if key in shape.params and shape.kind != "bevel"}
        if reduced:
            shape = replace(shape, params={**shape.params, **reduced})
    part = gw.draw(shape, level=level)
    p, n = part.positions, part.normals
    data = [p[:, 0], p[:, 2], -p[:, 1], n[:, 0], n[:, 2], -n[:, 1]]
    if rect is not None:
        origin, size = rect
        uv = origin + size * part.uv0
        if top is not None:
            cap = part.indices[(p[part.indices, 2] == p[:, 2].max()).all(axis=1)]
            uv[cap] = top[0] + top[1] * part.uv0[cap]
        data.extend(uv.T)
    vertices = list(map(tuple, np.column_stack(data).tolist()))
    return ([vertices[a], vertices[b], vertices[c]] for a, b, c in part.indices)


class Model:
    def __init__(self):
        self.atlas = Atlas()
        self.finishes = {}
        self.uv_rects = {}  # Optional material coordinates for animated surfaces.
        self.parts = []
        self.boxes = {}

    def put(self, finish, shape, last=2, first=0, top=None):
        self.atlas.add(finish)
        if top is not None:
            self.atlas.add(top)
        self.parts.append((finish, shape, first, last, top))

    def solid(self, name, at, size):
        assert name not in self.boxes
        self.boxes[name] = gw.box(*size, at=at)

    def box(self, color, at, size, edge=0, last=2, turn=None, first=0, *, top=None):
        """Use the cap's own UVs for printed textiles, retaining solid sides and bevels."""
        shape = gw.box(*size, at=at, turn=turn)
        if edge:
            shape = gw.bevel(shape, width=edge, segments=1)
        self.put(color, shape, last, first, top)

    def disk(self, color, at, radius, length, axis="z", sides=20, last=2):
        foot = list(at)
        foot["xyz".index(axis)] -= length / 2
        self.put(color, gw.cylinder(radius, length, axis="+" + axis, at=foot, sides=sides), last)

    def lathe(self, color, at, profile, sides=20, last=2, axis="+z"):
        self.put(color, gw.revolve(profile, sides=sides, axis=axis, at=at), last)

    def oval(self, color, at, radii, last=2, turn=None, sides=12):
        self.put(color, gw.ellipsoid(*radii, at=at, turn=turn, rings=6, segments=sides), last)

    def tube(self, color, path, radius, last=2, bend=0, sides=8):
        if bend:
            path = rounded_path(path, radius=bend, steps=3)
        self.put(color, gw.sweep(profile_circle(radius, sides=sides), path, crease_deg=65), last)

    def print(self, artwork, at, width, height, turn=None, last=2):
        self.put(artwork, gw.panel((width, height), axis="-y", at=at, turn=turn), last)

    def encode(self):
        out = Output()
        rects = self.atlas.bake(out, self.finishes)
        rects.update(self.uv_rects)
        for level in range(3):
            batches = {}
            for finish, shape, first, last, top in self.parts:
                if not first <= level <= last:
                    continue
                paint, strength = unwrap(finish)
                index = self.atlas.strengths[strength]
                if index not in batches:
                    batches[index] = Batch(out, index, True)
                batches[index].extend(triangles(shape, level, rects[paint], rects.get(top)))
            out.level(level, batches)
            out.doc["nodes"][-1]["name"] = f"LOD{level}_visual"
        for name, shape in self.boxes.items():
            batch = Batch(out, 0, False)
            batch.extend(triangles(shape, 0))
            mesh = out.add("meshes", {"primitives": batch.finish()})
            node = out.add("nodes", {"name": "COL_" + name, "mesh": mesh})
            out.doc["scenes"][0]["nodes"].append(node)
        return out.encode()
