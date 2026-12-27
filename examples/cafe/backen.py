"""Adapt Greenware/Marmor meshes to the same LOD and COL_ contract as Blender exports."""

from array import array
from io import BytesIO

from objects.geometry import triangles
from objects.glb import Source, require
from objects.materials import Materials
from objects.output import Batch, Output
from objects.transform import instances
from PIL import Image, ImageDraw


def srgb(c):
    return round(255 * (12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055))


def palette(out, colours):
    """One draw for all untextured finishes, including the small brass details."""
    image = Image.new("RGB", (128, 128))
    draw = ImageDraw.Draw(image)
    require(len(colours) <= 64, "More than 64 flat colours")
    for colour, (u, v) in colours.items():
        x, y = round(u * 128), round(v * 128)
        draw.rectangle((x - 8, y - 8, x + 7, y + 7), fill=tuple(map(srgb, colour)))
    data = BytesIO()
    image.save(data, format="PNG")
    view = out.view(data.getvalue())
    index = out.add("images", {"bufferView": view, "mimeType": "image/png"})
    texture = out.add("textures", {"source": index})
    return out.add(
        "materials", {"pbrMetallicRoughness": {"baseColorTexture": {"index": texture}, "metallicFactor": 0}}
    )


def level(out, src, mesh, transform, index):
    materials = Materials(src, out)
    colours, batches = {}, {}
    for primitive in mesh["primitives"]:
        pbr = src.element("materials", primitive["material"])["pbrMetallicRoughness"]
        if "baseColorTexture" in pbr:
            # The game samples the baked albedo. Keep full PBR maps in the source build.
            material = src.doc["materials"][primitive["material"]]
            material.clear()
            material["pbrMetallicRoughness"] = {
                "baseColorTexture": pbr["baseColorTexture"],
                "metallicFactor": 0,
                "baseColorFactor": pbr.get("baseColorFactor", [1, 1, 1, 1]),
            }
            i, _ = materials.resolve(primitive)
            if i not in batches:
                batches[i] = Batch(out, i, True)
            batches[i].extend(triangles(src, primitive, transform, True))
        else:
            rgb = tuple(pbr["baseColorFactor"][:3])
            n = len(colours)
            uv = colours.setdefault(rgb, ((n % 8 + 0.5) / 8, (n // 8 + 0.5) / 8))
            if None not in batches:
                batches[None] = Batch(out, None, True)
            faces = triangles(src, primitive, transform, False)
            batches[None].extend([v + uv for v in tri] for tri in faces)
    if colours:
        batches[None].material = palette(out, colours)
    out.level(index, batches)
    out.doc["nodes"][-1]["name"] = f"LOD{index}_visual"


def collision(out, box):
    require(
        box["shape"] == "box" and box["axes"] == [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
        "Expected an unrotated Greenware box",
    )
    x, y, z = box["center"]
    w, d, h = box["size"]
    vertices = array(
        "f",
        (
            c
            for i in range(8)
            for c in (
                x + (w / 2 if i & 1 else -w / 2),
                z + (h / 2 if i & 2 else -h / 2),
                -y + (d / 2 if i & 4 else -d / 2),
            )
        ),
    )
    indices = array(
        "H",
        [
            0,
            2,
            3,
            0,
            3,
            1,
            4,
            5,
            7,
            4,
            7,
            6,
            0,
            1,
            5,
            0,
            5,
            4,
            2,
            6,
            7,
            2,
            7,
            3,
            0,
            4,
            6,
            0,
            6,
            2,
            1,
            3,
            7,
            1,
            7,
            5,
        ],
    )
    primitive = {
        "attributes": {"POSITION": out.accessor(vertices, 3, True)},
        "indices": out.accessor(indices, 1),
    }
    mesh = out.add("meshes", {"primitives": [primitive]})
    node = out.add("nodes", {"mesh": mesh, "name": "COL_" + box["name"]})
    out.doc["scenes"][0]["nodes"].append(node)


def assemble(files, boxes):
    out = Output()
    index = 0
    for path in files:
        src = Source(path.read_bytes())
        for name, mesh, transform in instances(src):
            require(name == "cafe" or name.endswith(f"_LOD{index}"), f"Unexpected LOD: {name}")
            level(out, src, mesh, transform, index)
            index += 1
    for box in boxes:
        collision(out, box)
    return out.encode()
