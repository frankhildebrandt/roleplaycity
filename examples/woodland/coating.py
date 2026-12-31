"""Bake surface response beside the woodlands' shared colour atlas."""

import numpy as np
from PIL import Image

from examples.finish import Finish, dress, normals, packed
from examples.mode.salon.atlas import atlas, key, layout
from examples.woodland.materials import CEDAR, GOLD, IRON, OAK, OXIDE, STEEL, TEAL, ZINC
from objects.glb import Source
from objects.output import Output

BRASS = "#D9963B"
TIMBER = Finish(.76, depth=.55)
HARDWARE = {
    IRON: Finish(.57, .72), STEEL: Finish(.42, .86), ZINC: Finish(.36, .88),
    GOLD: Finish(.39, .68), BRASS: Finish(.36, .8), TEAL: Finish(.54), OXIDE: Finish(.61),
    CEDAR: Finish(.78), OAK: Finish(.71),
}


def coat(image, roughness, metal=0, depth=0):
    """Keep the physical finish with the swatch through packing, including cached variants."""
    image.info["finish"] = Finish(roughness, metal, depth)
    return image


def planar(part, at, axes):
    """Project each face in metres, unfolding the bevels before the exporter welds shared vertices."""
    triangles = part.positions[part.indices]
    points = (triangles-at)[:, :, axes]
    a, b, c = points.swapaxes(0, 1)
    face = abs(np.cross(b-a, c-a)).argmax(axis=1).repeat(3)
    x, y, z = points.reshape(-1, 3).T
    part.positions = triangles.reshape(-1, 3)
    part.normals = part.normals[part.indices].reshape(-1, 3)
    part.indices = np.arange(len(x), dtype=part.indices.dtype).reshape(-1, 3)
    return np.column_stack((np.where(face == 0, z, x), np.where(face == 1, z, y)))


def padded(image):
    """Extend every map to the same six-pixel gutter as the salon colour swatches."""
    return Image.fromarray(np.pad(np.asarray(image), ((6, 6), (6, 6), (0, 0)), mode="edge"))


def maps(paint):
    if isinstance(paint, str):
        finish = HARDWARE.get(paint, Finish(1))
        return Image.new("RGB", (16, 16), finish.packed), Image.new("RGB", (16, 16), (128, 128, 255))
    finish = paint.info.get("finish", TIMBER)
    return padded(packed(paint, finish)), padded(normals(paint, finish))


def coated_atlas(levels):
    """Reuse the original UVs and packing for all maps. Leave uncoated recipes byte-identical."""
    paints = {key(p): p for level in levels for p, _ in level.parts}
    data = atlas(levels)
    if not any("finish" in p.info for p in paints.values() if not isinstance(p, str)):
        return data

    colour, _ = levels[0].parts[0]
    sheet = colour()
    patches = {name: maps(p) for name, p in paints.items()}
    ordered = sorted(((name, pair[0]) for name, pair in patches.items()), key=lambda pair: -pair[1].height)
    _, width, height, positions = layout(ordered, sheet.width)
    assert (width, height) == sheet.size
    orm = Image.new("RGB", sheet.size, (255, 255, 0))
    relief = Image.new("RGB", sheet.size, (128, 128, 255))
    for name, (surface, slopes) in patches.items():
        orm.paste(surface, positions[name])
        relief.paste(slopes, positions[name])

    source, out = Source(data), Output()
    out.doc, out.data = source.doc, bytearray(source.binary)
    index = out.doc["meshes"][0]["primitives"][0]["material"]
    dress(out, out.doc["materials"][index], orm, relief)
    return out.encode()
