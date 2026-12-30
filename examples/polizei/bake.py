"""Pack Greenware draw buffers into the project's LODn_ / COL_ source GLB."""

from array import array

import numpy as np
from PIL import Image

from examples.finish import MATTE, dress, png
from examples.glow import emit, unwrap
from objects.output import Batch, Output

from finishes import PAINT
from forms import Model
from surfaces import SAMPLES, sample


def game_axes(points):
    return points[:, (0, 2, 1)] * (1, 1, -1)


class Bake:
    def __init__(self):
        self.out = Output()
        self.palette = Image.new("RGB", (128, 128))
        self.inks = {}
        self.samples = {}
        self.images = {}
        self.finishes = {}
        self.finish_map = None

    def tile(self, paint, pixels, x, y, size):
        """Use the exact same atlas rectangle for colour and surface response."""
        rect = (x, y, x+size, y+size)
        self.palette.paste(pixels, rect)
        if paint in self.finishes:
            if self.finish_map is None:
                self.finish_map = Image.new("RGB", self.palette.size, MATTE)
            self.finish_map.paste(self.finishes[paint].packed, rect)

    def swatch(self, paint):
        """A single texture and batch for the painted parts of a model."""
        if paint not in self.inks:
            n = len(self.inks)
            assert n < 32
            x, y = n % 8 * 16, n // 8 * 16
            self.tile(paint, PAINT[paint], x, y, 16)
            self.inks[paint] = (x+8)/128, (y+8)/128
        return self.inks[paint]

    def painted_uv(self, finish, uv):
        """Keep fabric, grain and small prints in one batch, with a mipmap gutter."""
        if finish not in SAMPLES:
            return np.broadcast_to(self.swatch(finish), uv.shape)
        if finish not in self.samples:
            assert len(self.samples) < 2
            x = len(self.samples)*64
            self.tile(finish, sample(finish), x, 64, 64)
            self.samples[finish] = (x+4, 68)
        return (self.samples[finish] + uv*56)/128

    def material(self, image, strength):
        """Number each combination of image and glow. The importer merges equal images."""
        return self.images.setdefault((id(image), strength), (len(self.images), image, strength))[0]

    def textures(self):
        for _, image, strength in self.images.values():
            view = self.out.view(png(image))
            source = self.out.add("images", {"bufferView": view, "mimeType": "image/png"})
            index = self.out.add("textures", {"source": source})
            finish = {"pbrMetallicRoughness": {"baseColorTexture": {"index": index}, "metallicFactor": 0}}
            if image is self.palette and self.finish_map is not None:
                dress(self.out, finish, self.finish_map)
            self.out.add("materials", emit(self.out, finish, strength) if strength else finish)

    def level(self, model):
        self.finishes.update(model.finishes)
        batches = {}
        for finish, (points, normals, uv, faces) in model.parts:
            finish, strength = unwrap(finish)
            if isinstance(finish, str):
                uv = self.painted_uv(finish, uv)
                finish = self.palette
            index = self.material(finish, strength)
            if index not in batches:
                batches[index] = Batch(self.out, index, True)
            vertices = list(map(tuple, np.hstack((game_axes(points), game_axes(normals), uv))))
            batches[index].extend((vertices[a], vertices[b], vertices[c]) for a, b, c in faces)
        self.out.level(model.lod, batches)
        self.out.doc["nodes"][-1]["name"] = f"LOD{model.lod}_visual"

    def collider(self, name, mesh):
        points, _, _, faces = mesh
        positions = self.out.accessor(array("f", game_axes(points).flat), 3, True)
        indices = self.out.accessor(array("H", faces.flat), 1)
        part = {"attributes": {"POSITION": positions}, "indices": indices}
        shape = self.out.add("meshes", {"primitives": [part]})
        node = self.out.add("nodes", {"mesh": shape, "name": "COL_" + name})
        self.out.doc["scenes"][0]["nodes"].append(node)

    def assemble(self, recipe):
        for lod in range(3):
            model = Model(lod)
            recipe(model)
            self.level(model)
            for name, mesh in model.solids.items():
                self.collider(name, mesh)
        self.textures()
        return self.out.encode()
