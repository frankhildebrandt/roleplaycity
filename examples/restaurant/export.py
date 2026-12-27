"""Write reimportable LOD and COL_ nodes using the project's GLB builder."""

from io import BytesIO

import numpy as np
from PIL import Image, ImageDraw

from objects.output import Batch, Output


def material(out, image):
    data = BytesIO()
    image.save(data, format="PNG", optimize=True)
    view = out.view(data.getvalue())
    source = out.add("images", {"bufferView": view, "mimeType": "image/png"})
    texture = out.add("textures", {"source": source})
    return out.add("materials", {"pbrMetallicRoughness": {
        "baseColorTexture": {"index": texture}, "metallicFactor": 0,
    }})


def palette(out, colours):
    """Reuse the same swatches at all distances, one batch per solid-colour mesh."""
    image = Image.new("RGB", (128, 128))
    draw = ImageDraw.Draw(image)
    points = {}
    for i, colour in enumerate(colours):
        assert i < 64, "Too many swatches in one object"
        x, y = 16 * (i % 8), 16 * (i // 8)
        draw.rectangle((x, y, x + 15, y + 15), fill=colour)
        points[colour] = ((x + 8) / 128, (y + 8) / 128)
    return material(out, image), points


def game_axes(points):
    return points[:, (0, 2, 1)] * (1, 1, -1)


def append(batch, part, uv):
    rows = np.column_stack((game_axes(part.positions), game_axes(part.normals), uv))
    vertices = list(map(tuple, rows.tolist()))
    batch.extend((vertices[a], vertices[b], vertices[c]) for a, b, c in part.indices)


def source(levels):
    out = Output()
    paints = dict.fromkeys(paint for model in levels for paint, _ in model.parts)
    solid, points = palette(out, (key for key in paints if isinstance(key, str)))
    textures = {key: material(out, key()) for key in paints if key not in points}
    for i, model in enumerate(levels):
        groups = {}
        for paint, part in model.parts:
            index = textures.get(paint, solid)
            if index not in groups:
                groups[index] = Batch(out, index, True)
            uv = np.broadcast_to(points[paint], part.uv0.shape) if paint in points else part.uv0
            append(groups[index], part, uv)
        out.level(i, groups)
        out.doc["nodes"][-1]["name"] = f"LOD{i}_visual"
    for name, box in levels[0].boxes.items():
        batch = Batch(out, solid, True)
        append(batch, box, box.uv0)
        mesh = out.add("meshes", {"primitives": batch.finish()})
        node = out.add("nodes", {"mesh": mesh, "name": "COL_" + name})
        out.doc["scenes"][0]["nodes"].append(node)
    return out.encode()
