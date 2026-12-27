"""Author standard importer sources in the same game-space basis as scripts/objects."""

from array import array

from atlas import Atlas
from form import Model
from objects.output import Batch, Output


def triangles(faces, atlas):
    for paint, points, normals, uv in faces:
        vertices = [(*p, *n, *atlas.uv(paint, t)) for p, n, t in zip(points, normals, uv)]
        for i in range(2, len(vertices)):
            yield vertices[0], vertices[i - 1], vertices[i]


def collider(out, name, faces):
    vertices = array("f", (v for _, points, *_ in faces for p in points for v in p))
    indices = array("H", (4 * i + j for i in range(6) for j in (0, 1, 2, 0, 2, 3)))
    part = {"attributes": {"POSITION": out.accessor(vertices, 3, positions=True)},
            "indices": out.accessor(indices, 1)}
    mesh = out.add("meshes", {"primitives": [part]})
    node = out.add("nodes", {"name": "COL_" + name, "mesh": mesh})
    out.doc["scenes"][0]["nodes"].append(node)


def assemble(recipe):
    models = [Model(lod) for lod in range(3)]
    for model in models:
        recipe(model)
    atlas, out = Atlas(models), Output()
    material = atlas.material(out)
    for model in models:
        batch = Batch(out, material, True)
        batch.extend(triangles(model.faces, atlas))
        out.level(model.lod, {material: batch})
        out.doc["nodes"][-1]["name"] = f"LOD{model.lod}_markt"
    for name, faces in models[0].colliders.items():
        collider(out, name, faces)
    return out.encode()
