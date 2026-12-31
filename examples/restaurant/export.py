"""Write reimportable LOD and COL_ nodes using the project's GLB builder."""

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import MATTE, ThinGlass, dress, normals, packed, png
from examples.glow import emit, unwrap
from objects.materials import THIN_GLASS
from objects.output import Batch, Output


def material(out, image, strength=0, maps=()):
    """Join a print, its glow and the optional finish and normal maps."""
    view = out.view(png(image))
    source = out.add("images", {"bufferView": view, "mimeType": "image/png"})
    texture = out.add("textures", {"source": source})
    finish = {"pbrMetallicRoughness": {"baseColorTexture": {"index": texture}, "metallicFactor": 0}}
    if maps:
        dress(out, finish, *maps)
    return out.add("materials", emit(out, finish, strength) if strength else finish)


def swatches(fills):
    assert len(fills) <= 64, "Too many swatches in one object"
    image = Image.new("RGB", (128, 128))
    draw = ImageDraw.Draw(image)
    for i, fill in enumerate(fills):
        x, y = 16 * (i % 8), 16 * (i // 8)
        draw.rectangle((x, y, x + 15, y + 15), fill=fill)
    return image


def palette(colours):
    """Reuse the same swatches at all distances, one batch per solid-colour mesh and glow."""
    points = {colour: ((16 * (i % 8) + 8) / 128, (16 * (i // 8) + 8) / 128) for i, colour in enumerate(colours)}
    return swatches(list(colours)), points


def game_axes(points):
    return points[:, (0, 2, 1)] * (1, 1, -1)


def append(batch, part, uv):
    rows = np.column_stack((game_axes(part.positions), game_axes(part.normals), uv))
    vertices = list(map(tuple, rows.tolist()))
    batch.extend((vertices[a], vertices[b], vertices[c]) for a, b, c in part.indices)


def swatch_maps(colours, finishes):
    """A second palette gives every swatch its own roughness and metal without another batch."""
    if finishes.keys().isdisjoint(colours):
        return ()
    return swatches([finishes[c].packed if c in finishes else MATTE for c in colours]),


def print_maps(image, finish):
    if isinstance(finish, (Image.Image, tuple)):
        maps = finish if isinstance(finish, tuple) else (finish,)
        assert all(m.size == image.size for m in maps), "Finish atlases must match the colour atlas"
        return maps
    return (packed(image, finish), normals(image, finish)) if finish else ()


def source(levels, finishes=None):
    """Map swatches and prints to Finish values, or supply packed and optional normal atlases."""
    out, finishes = Output(), finishes or {}
    paints = dict.fromkeys(paint for model in levels for paint, _ in model.parts)
    colours = dict.fromkeys(key for key, _ in map(unwrap, paints) if isinstance(key, str))
    paper, points = palette(colours)
    solid = {0: material(out, paper, maps=swatch_maps(colours, finishes))}
    textures = {}
    for paint in paints:
        key, strength = unwrap(paint)
        if isinstance(key, ThinGlass):
            pbr = {"baseColorFactor": key.rgba, "roughnessFactor": key.roughness, "metallicFactor": 0}
            textures[paint] = out.add("materials", {"name": THIN_GLASS, "alphaMode": "BLEND",
                                                    "pbrMetallicRoughness": pbr})
        elif key not in points:
            textures[paint] = material(out, key(), strength, print_maps(key(), finishes.get(key)))
        elif strength not in solid:
            solid[strength] = material(out, paper, strength)
    for i, model in enumerate(levels):
        groups = {}
        for paint, part in model.parts:
            key, strength = unwrap(paint)
            index = solid[strength] if key in points else textures[paint]
            if index not in groups:
                groups[index] = Batch(out, index, not isinstance(key, ThinGlass))
            uv = np.broadcast_to(points[key], part.uv0.shape) if key in points else part.uv0
            append(groups[index], part, uv)
        out.level(i, groups)
        out.doc["nodes"][-1]["name"] = f"LOD{i}_visual"
    for name, box in levels[0].boxes.items():
        batch = Batch(out, solid[0], True)
        append(batch, box, box.uv0)
        mesh = out.add("meshes", {"primitives": batch.finish()})
        node = out.add("nodes", {"mesh": mesh, "name": "COL_" + name})
        out.doc["scenes"][0]["nodes"].append(node)
    return out.encode()
