"""Dress shop figures in real Corvane cuts: python -m corvane.mannequins [name...] from scripts/characters."""

import sys
from array import array as packed
from collections import namedtuple
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tests"), str(ROOT / "scripts"), str(ROOT / "scripts/characters")]

from gltf import normals
from objects.import_asset import _row
from objects.output import Output
from wardrobe_assets import Library

Figure = namedtuple("Figure", "body packs cuts cloth trim")
FORM, METAL = 0xE8DCCB, 0xC3A36A
LEG, FOOT = 0.60, 0.03
BLANK = ("torso2", "bra2", "waist5", "briefs5", "legs5")
CELLS = (0.006, 0.012, 0.030)

FIGURES = {
    "alltag": Figure("female", ("soft-2", "slips-1"), ("bra175", "briefs136"), 0x486F73, 0xE9D9C0),
    "herren": Figure("male", ("soft-3", "shorts-1"), ("bra190", "briefs183"), 0xEDE8DC, 0x29333D),
    "body": Figure("female", ("bodies-1",), ("bra288", "briefs288"), 0xB4574A, 0xF0C6B4),
    "nacht": Figure("female", ("nightgowns-1",), ("dress121",), 0xB9A9CE, 0xF2ECE2),
    "spitze": Figure("female", ("lace-1",), ("bra239", "briefs259"), 0xE3B9B4, 0xF7EFE4),
    "kavalier": Figure("male", ("lace-5",), ("bra260", "briefs280"), 0x24303F, 0xC3AD87),
    "halter": Figure("female", ("garters-1",), ("bra264", "briefs284"), 0x3E6158, 0xF0E3CE),
    "korsage": Figure("female", ("corsages-1",), ("bra338", "briefs338"), 0x6B1F33, 0xD9B77A),
    "robe": Figure("female", ("negligees-2",), ("dress183",), 0xE9DCCB, 0xFBF6EC),
}


def linear(color):
    values = np.array([color >> shift & 255 for shift in (16, 8, 0)]) / 255
    return [*np.where(values <= 0.04045, values / 12.92, ((values + 0.055) / 1.055) ** 2.4).tolist(), 1]


def weld(points, faces):
    """Join vertices that share one position and drop the triangles this collapses."""
    keys, index = np.unique(np.round(points, 5), axis=0, return_inverse=True)
    faces = index.reshape(-1)[faces]
    a, b, c = faces.T
    return keys, faces[(a != b) & (b != c) & (c != a)]


def rims(faces):
    """Return the open edges as closed loops in the winding of the surface."""
    edges = np.concatenate((faces[:, :2], faces[:, 1:], faces[:, ::2][:, ::-1]))
    present = set(map(tuple, edges.tolist()))
    following = {a: b for a, b in present if (b, a) not in present}
    while following:
        start, point = following.popitem()
        loop = [start]
        while point != start:
            loop.append(point)
            point = following.pop(point)
        yield loop


def sawn(points, faces, height):
    """Cut everything at one height."""
    low = points[faces][:, :, 1] < height
    kept = faces[~low.any(axis=1)]
    crossing, added, extra = faces[low.any(axis=1) & ~low.all(axis=1)], [], []
    for face in crossing:
        ring = []
        for a, b in zip(face, np.roll(face, -1), strict=True):
            if points[a, 1] >= height:
                ring.append(a)
            if (points[a, 1] < height) != (points[b, 1] < height):
                p, q = sorted((a, b), key=lambda i: points[i, 1])
                share = (height - points[p, 1]) / (points[q, 1] - points[p, 1])
                ring.append(len(points) + len(extra))
                extra.append(points[p] + share * (points[q] - points[p]))
        added.extend((ring[0], ring[i], ring[i + 1]) for i in range(1, len(ring) - 1))
    extra, added = np.reshape(extra, (-1, 3)), np.reshape(added, (-1, 3))
    return weld(np.vstack((points, extra)), np.vstack((kept, added)).astype(int))


def form(body, low=LEG):
    """Close the plain underwear skin at the neck, the shoulders and its lower end, just inside every garment."""
    library = Library("underwear-" + body)
    points, faces, count = [], [], 0
    for name in BLANK:
        shape, indices, _ = library.garment(name)
        points.append(shape)
        faces.append(indices.astype(int) + count)
        count += len(shape)
    points, faces = weld(np.vstack(points), np.vstack(faces))
    points = points - 0.004 * normals(points, faces)
    points, faces = sawn(points, faces, low)
    caps, centres = [], []
    for loop in rims(faces):
        centre = len(points) + len(centres)
        centres.append(points[loop].mean(axis=0))
        caps.extend((b, a, centre) for a, b in zip(loop, loop[1:] + loop[:1], strict=True))
    return np.vstack((points, centres)), np.vstack((faces, caps))


def stand(height, sides=20):
    """Turn a brass foot plate and one pole below the form."""
    profile = ((0, 0), (0.17, 0), (0.17, 0.012), (0.03, FOOT), (0.013, FOOT + 0.02), (0.013, height), (0, height))
    angle = np.arange(sides) * 2 * np.pi / sides
    points = np.array([(r * np.sin(t), y, r * np.cos(t)) for r, y in profile for t in angle])
    rows = np.arange(len(profile) * sides).reshape(-1, sides)
    a, b = rows[:-1], np.roll(rows[:-1], -1, axis=1)
    c, d = rows[1:], np.roll(rows[1:], -1, axis=1)
    faces = np.concatenate((np.stack((a, b, d), axis=2), np.stack((a, d, c), axis=2))).reshape(-1, 3)
    return weld(points, faces)


def garments(figure):
    """Collect the sewn triangles by main cloth and contrasting trims."""
    libraries = [Library(f"corvane-{pack}-{figure.body}") for pack in figure.packs]
    names = (*figure.cuts, *(cut.replace("bra", "braTrim").replace("briefs", "briefsTrim")
                             for cut in figure.cuts if not cut.startswith("dress")))
    for library, name in ((library, name) for library in libraries for name in names if name in library.meshes):
        points, faces, _ = library.garment(name)
        part, = library.meshes[name]["primitives"]
        roles = library.read(part["attributes"]["TEXCOORD_1"]).reshape(-1, 2)[faces[:, 0], 0]
        for trim in (False, True):
            chosen = faces[(roles > 0) == trim]
            if len(chosen):
                yield figure.trim if trim else figure.cloth, *weld(points, chosen.astype(int))


def coarse(points, faces, cell):
    """Merge every vertex inside one grid cell so that every level stays light."""
    _, index = np.unique(np.floor(points / cell).astype(int), axis=0, return_inverse=True)
    index = index.reshape(-1)
    total = np.zeros((index.max() + 1, 3))
    np.add.at(total, index, points)
    return weld(total / np.bincount(index)[:, None], index[faces])


def paint(output, color, metal=0):
    return output.add("materials", {"doubleSided": True, "pbrMetallicRoughness": {
        "baseColorFactor": linear(color), "metallicFactor": metal, "roughnessFactor": 0.42 if metal else 0.8}})


def level(output, index, batches):
    primitives = []
    for material, meshes, detail in batches:
        shape, sides, turned, count = [], [], [], 0
        for points, faces in meshes:
            points, faces = coarse(points, faces, CELLS[index] * detail)
            shape.append(points)
            turned.append(normals(points, faces))
            sides.append(faces + count)
            count += len(points)
        attributes = {
            "POSITION": output.accessor(array(np.vstack(shape), "f"), 3, positions=True),
            "NORMAL": output.accessor(array(np.vstack(turned), "f"), 3)}
        indices = output.accessor(array(np.vstack(sides), "H"), 1)
        primitives.append({"attributes": attributes, "indices": indices, "material": material, "mode": 4})
    name = f"LOD{index}"
    mesh = output.add("meshes", {"name": name, "primitives": primitives})
    output.doc["scenes"][0]["nodes"].append(output.add("nodes", {"name": name, "mesh": mesh}))
    triangles = sum(output.doc["accessors"][part["indices"]]["count"] for part in primitives) // 3
    return {"triangles": triangles, "batches": len(primitives)}


def array(values, kind):
    return packed(kind, values.ravel().tolist())


def build(name, figure):
    batches = [((FORM, 0), [form(figure.body)], 1)]
    for color, points, faces in garments(figure):
        batches.append(((color, 0), [(points, faces)], 1))
    dress(f"corvane_figur_{name}", batches)


def dress(name, layers, low=LEG):
    """Write a figure on its stand. Each layer names (colour, metal), its meshes and the size of its grid."""
    batches = {}
    for paints, meshes, detail in layers[0], ((METAL, 1), [stand(low + 0.01)], 1), *layers[1:]:
        batches.setdefault((paints, detail), []).extend(meshes)
    output = Output()
    batches = [(paint(output, *paints), meshes, detail) for (paints, detail), meshes in batches.items()]
    levels = [level(output, index, batches) for index in range(3)]
    folder = ROOT / "assets/objects" / name
    folder.mkdir(exist_ok=True)
    (folder / "model.glb").write_bytes(output.encode())
    top = output.high[1]
    lines = ["return {", f"    bounds = {_row(output.bounds)},", "    levels = {",
             *(f"        {_row(item)}," for item in levels), "    },", "    colliders = {",
             f"        {_row(dict(x=0, y=top / 2, z=0, w=0.46, h=top, d=0.36, yaw=0))},", "    },",
             "    textures = 0,", "}", ""]
    (folder / "manifest.lua").write_text("\n".join(lines), encoding="ascii")
    print(f"{folder.name}: {len(output.data) / 1024:.0f} KiB, {[item['triangles'] for item in levels]}")


if __name__ == "__main__":
    for title in sys.argv[1:] or FIGURES:
        build(title, FIGURES[title])
