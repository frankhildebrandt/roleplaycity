"""Pack Greenware levels into a single textured mesh per LOD for the game importer."""

from array import array
from io import BytesIO

from PIL import Image

from examples.glow import emit
from objects.geometry import triangles
from objects.glb import GLOW, require
from objects.output import Batch, Output
from objects.transform import instances


def srgb(value):
    linear = 12.92 * value if value < .0031308 else 1.055 * value ** (1 / 2.4) - .055
    return round(linear * 255)


def texture(source, index):
    image = source.element("images", source.element("textures", index)["source"])
    return Image.open(BytesIO(source.view(image["bufferView"]))).convert("RGB")


class Atlas:
    """Map uniform finishes to texel centres and give printed faces a gutter for mipmaps."""

    def __init__(self, sources):
        swatches, prints = {}, {}
        self.two_sided = False
        for source in sources:
            for material in source.doc["materials"]:
                self.two_sided |= material.get("doubleSided", False)
                name = material["name"]
                pbr = material["pbrMetallicRoughness"]
                if "baseColorTexture" in pbr:
                    if name not in prints:
                        prints[name] = texture(source, pbr["baseColorTexture"]["index"])
                else:
                    swatches[name] = tuple(map(srgb, pbr["baseColorFactor"][:3]))

        width = max([128] + [image.width + 16 for image in prints.values()])
        columns = width // 16
        y = ((len(swatches) + columns - 1) // columns) * 16
        height = y + sum(image.height + 16 for image in prints.values())
        self.image = Image.new("RGB", (width, height))
        self.areas = {}
        for i, (name, colour) in enumerate(swatches.items()):
            x, top = i % columns * 16, i // columns * 16
            self.image.paste(colour, (x, top, x + 16, top + 16))
            self.areas[name] = (x + 8, top + 8, 0, 0)
        for name, image in prints.items():
            w, h = image.size
            self.image.paste(image.getpixel((0, 0)), (0, y, w + 16, y + h + 16))
            self.image.paste(image, (8, y + 8))
            self.areas[name] = (8.5, y + 8.5, w - 1, h - 1)
            y += h + 16

    def write(self, out):
        data = BytesIO()
        self.image.save(data, format="PNG", optimize=True)
        index = out.add("images", {"bufferView": out.view(data.getvalue()), "mimeType": "image/png"})
        index = out.add("textures", {"source": index})
        return index

    def material(self, out, texture, strength):
        finish = {"doubleSided": self.two_sided, "pbrMetallicRoughness": {
            "baseColorTexture": {"index": texture}, "metallicFactor": 0,
        }}
        return out.add("materials", emit(out, finish, strength) if strength else finish)

    def geometry(self, source, primitive, transform):
        name = source.element("materials", primitive["material"])["name"]
        x, y, du, dv = self.areas[name]
        width, height = self.image.size
        for tri in triangles(source, primitive, transform, True):
            yield [v[:6] + ((x + v[6] * du) / width, (y + v[7] * dv) / height) for v in tri]


def brightness(source, primitive):
    material = source.element("materials", primitive["material"])
    return material.get("extensions", {}).get(GLOW, {}).get("emissiveStrength", 0)


def collisions(out, boxes):
    """Reuse a single COL_ unit cube, transformed from Greenware Z-up to glTF Y-up."""
    vertices = array("f", (v for i in range(8) for v in (
        (i & 1) - .5, ((i >> 1) & 1) - .5, (i >> 2) - .5)))
    indices = array("H", [
        0, 2, 3, 0, 3, 1, 4, 5, 7, 4, 7, 6, 0, 1, 5, 0, 5, 4,
        2, 6, 7, 2, 7, 3, 0, 4, 6, 0, 6, 2, 1, 3, 7, 1, 7, 5,
    ])
    part = {"attributes": {"POSITION": out.accessor(vertices, 3, True)}, "indices": out.accessor(indices, 1)}
    cube = out.add("meshes", {"primitives": [part]})
    for box in boxes:
        require(box["shape"] == "box" and box["axes"] == [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
                "Shop recipes need axis-aligned collision boxes")
        x, y, z = box["center"]
        w, d, h = box["size"]
        node = out.add("nodes", {"mesh": cube, "name": "COL_" + box["name"],
                                 "translation": [x, z, -y], "scale": [w, h, d]})
        out.doc["scenes"][0]["nodes"].append(node)


def assemble(sources, boxes):
    out = Output()
    atlas = Atlas(sources)
    texture = atlas.write(out)
    materials = {}
    for index, src in enumerate(sources):
        batches = {}
        for _, mesh, transform in instances(src):
            for primitive in mesh["primitives"]:
                strength = brightness(src, primitive)
                if strength not in materials:
                    materials[strength] = atlas.material(out, texture, strength)
                if strength not in batches:
                    batches[strength] = Batch(out, materials[strength], True)
                batches[strength].extend(atlas.geometry(src, primitive, transform))
        out.level(index, batches)
        out.doc["nodes"][-1]["name"] = f"LOD{index}_shop"
    if boxes:
        collisions(out, boxes)
    return out.encode()
