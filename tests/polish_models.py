"""Write the wall panels of tests/polish.lua with the real importer: python3 tests/polish_models.py"""

import struct
import sys
import zlib
from array import array
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from objects.import_asset import convert
from objects.output import Output

FOLDER = Path(__file__).with_name("polish")


def png(*colour):
    """A single pixel is enough, the panels need no pattern."""
    chunks = [(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 2, 0, 0, 0)), (b"IDAT", zlib.compress(bytes((0, *colour)))),
              (b"IEND", b"")]
    return b"\x89PNG\r\n\x1a\n" + b"".join(
        struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data)) for kind, data in chunks)


def panel(metal=0, roughness=1, slope=None, packed=None):
    """A square metre facing +Z. The first row of its texture is at the top."""
    out = Output()

    def texture(*colour):
        image = out.add("images", {"bufferView": out.view(png(*colour)), "mimeType": "image/png"})
        return {"index": out.add("textures", {"source": image})}
    corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    attributes = {
        "POSITION": out.accessor(array("f", (n for x, y in corners for n in (x, y, 0))), 3, positions=True),
        "NORMAL": out.accessor(array("f", (0, 0, 1) * 4), 3),
        "TEXCOORD_0": out.accessor(array("f", (n for x, y in corners for n in ((x + 1) / 2, (1 - y) / 2))), 2),
    }
    pbr = {"baseColorTexture": texture(180, 120, 60), "metallicFactor": metal, "roughnessFactor": roughness}
    material = {"pbrMetallicRoughness": pbr}
    if slope:
        material["normalTexture"] = texture(*slope)
    if packed:
        pbr["metallicRoughnessTexture"] = material["occlusionTexture"] = texture(*packed)
    out.add("materials", material)
    part = {"attributes": attributes, "indices": out.accessor(array("H", (0, 1, 2, 0, 2, 3)), 1), "material": 0}
    out.add("meshes", {"primitives": [part]})
    out.add("nodes", {"name": "LOD0", "mesh": 0})
    out.doc["scenes"][0]["nodes"] = [0]
    return convert(out.encode()).model


PANELS = {
    "matte": panel(),
    "right": panel(slope=(200, 128, 233)),
    "up": panel(slope=(128, 200, 233)),
    "gloss": panel(roughness=0.4),
    "packed": panel(metal=1, packed=(255, 102, 0)),
    "metal": panel(metal=1, roughness=0.4),
    "hollow": panel(metal=1, packed=(64, 255, 0)),
}

if __name__ == "__main__":
    for name, model in PANELS.items():
        (FOLDER / f"{name}.glb").write_bytes(model)
