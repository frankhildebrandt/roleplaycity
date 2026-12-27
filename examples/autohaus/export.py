"""Join the three Greenware meshes into a standard LOD*/COL_* importer source."""

from array import array
from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw

from formen import Model, PAINT
from objects.output import Batch, Output


def game(points):
    """Convert both vectors and normals into the game's right-handed frame."""
    return points[:, (0, 2, 1)] * (1, 1, -1)


def material(out, image):
    data = BytesIO()
    image.save(data, format="PNG")
    view = out.view(data.getvalue())
    source = out.add("images", {"bufferView": view, "mimeType": "image/png"})
    texture = out.add("textures", {"source": source})
    return out.add("materials", {"pbrMetallicRoughness": {
        "baseColorTexture": {"index": texture}, "metallicFactor": 0}})


def palette():
    """Point all the vertices of each solid finish at one texel in the same texture."""
    image = Image.new("RGB", (128, 128))
    draw = ImageDraw.Draw(image)
    centres = {}
    for i, (name, colour) in enumerate(PAINT.items()):
        x, y = 16*(i % 8), 16*(i//8)
        draw.rectangle((x, y, x + 15, y + 15), fill=colour)
        centres[name] = ((x + 8)/128, (y + 8)/128)
    return image, centres


def collision(out, name, shape):
    points = out.accessor(array("f", game(shape.positions).flat), 3, positions=True)
    indices = out.accessor(array("H", shape.indices.flat), 1)
    part = {"attributes": {"POSITION": points}, "indices": indices}
    mesh = out.add("meshes", {"primitives": [part]})
    node = out.add("nodes", {"name": "COL_" + name, "mesh": mesh})
    out.doc["scenes"][0]["nodes"].append(node)


def assemble(recipe):
    out = Output()
    paints, centres = palette()
    textures = {"palette": material(out, paints)}
    for lod in range(3):
        model = Model(lod)
        recipe(model)
        batches = {}
        for paint, positions, indices, normals, uv in model.parts:
            if paint in centres:
                uv[:] = centres[paint]
                paint = "palette"
            if paint not in textures:
                textures[paint] = material(out, model.images[paint])
            index = textures[paint]
            if index not in batches:
                batches[index] = Batch(out, index, True)
            vertices = list(map(tuple, np.hstack((game(positions), game(normals), uv))))
            batches[index].extend((vertices[a], vertices[b], vertices[c]) for a, b, c in indices)
        out.level(lod, batches)
        out.doc["nodes"][-1]["name"] = f"LOD{lod}_{recipe.__name__}"
        for name, shape in model.colliders.items():
            collision(out, name, shape)
    return out.encode()
