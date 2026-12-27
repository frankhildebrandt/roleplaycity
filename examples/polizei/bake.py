"""Pack Greenware draw buffers into the project's LODn_ / COL_ source GLB."""

from array import array
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw

from objects.output import Batch, Output

from finishes import PAINT
from forms import Model


def game_axes(points):
    return points[:, (0, 2, 1)] * (1, 1, -1)


class Bake:
    def __init__(self):
        self.out = Output()
        self.palette = Image.new("RGB", (128, 128))
        self.inks = {}
        self.images = {}

    def swatch(self, paint):
        """A single texture and batch for the painted parts of a model."""
        if paint not in self.inks:
            n = len(self.inks)
            assert n < 64
            x, y = n % 8 * 16, n // 8 * 16
            ImageDraw.Draw(self.palette).rectangle((x, y, x+15, y+15), fill=PAINT[paint])
            self.inks[paint] = (x+8)/128, (y+8)/128
        return self.inks[paint]

    def material(self, image):
        index = self.images.setdefault(id(image), (len(self.images), image))[0]
        return index

    def textures(self):
        for index, image in self.images.values():
            data = BytesIO()
            image.save(data, format="PNG", optimize=True)
            view = self.out.view(data.getvalue())
            self.out.add("images", {"bufferView": view, "mimeType": "image/png"})
            self.out.add("textures", {"source": index})
            self.out.add("materials", {"pbrMetallicRoughness": {
                "baseColorTexture": {"index": index}, "metallicFactor": 0}})

    def level(self, model):
        batches = {}
        for finish, (points, normals, uv, faces) in model.parts:
            if isinstance(finish, str):
                uv = np.broadcast_to(self.swatch(finish), uv.shape)
                finish = self.palette
            index = self.material(finish)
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
