"""Generate Klint's photographic prints and the two Crown Walk fire surrounds."""

import argparse
from io import BytesIO
from pathlib import Path
import sys

from PIL import Image, ImageEnhance

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts"), str(ROOT / "examples/eigenheim")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from materials import GRAIN, finish
from objects.glb import Source
from objects.import_asset import import_asset
from objects.output import Output
from parlour import fireplace, haven
import studies
import waterfront

VERTICAL = ("nacht", "pylon", "werft", "fassade", "regen", "kupfer", "beton", "kaskade")
WIDE = ("horizont", "viadukt", "reede", "gezeiten")
NAMES = ["klint_kamin_flint", "klint_kamin_crown"] + ["klint_bild_"+name for name in VERTICAL+WIDE]


def framed(m, wide, print_image):
    """Match the wall offsets of the two shop panoramas and the café prints."""
    w, h = (3.43, .963) if wide else (1.228, 1.648)
    back, depth, front = (-.024, .048, -.059) if wide else (0, .083, -.068)
    m.box("#292422", (0, back, h/2), (w, depth, h), .008)
    if m.near:
        m.box("#90755A", (0, front+.019, h/2), (w-.032, .022, h-.032), .004)
    inset = .106 if wide else .225
    m.framed("#E1DCCD", (0, front+.013, h/2), (w-.049, .026, h-.049), print_image,
             (w-inset, h-inset), .003)


def surround(levels, print_image):
    """Retain the hearth's original shader coordinates and all three meshes."""
    for m in levels:
        fireplace(m)
        m.parts = [(print_image if key is haven else key, shape) for key, shape in m.parts]
    wood = GRAIN["kaminwand"]
    slot = next(i for i, (paint, _) in enumerate(levels[0].parts) if paint in wood)
    finish("eigenheim_kaminwand", levels)
    atlas = levels[0].parts[slot][0]()
    top = atlas.height-64*len(wood)
    grain = atlas.crop((0, top, atlas.width, atlas.height))
    atlas.paste(ImageEnhance.Brightness(grain).enhance(.58), (0, top))


def photographic_glb(levels, image):
    """Store the photo as JPEG. Leave swatches and shader inputs lossless."""
    raw = Source(source(levels))
    out = Output()
    stream = BytesIO()
    image.save(stream, format="JPEG", optimize=True, quality=87)
    for texture in raw.doc["images"]:
        index = texture["bufferView"]
        if Image.open(BytesIO(raw.view(index))).size == image.size:
            texture["mimeType"] = "image/jpeg"
            break
    else:
        raise ValueError("Missing print")
    for i, view in enumerate(raw.doc["bufferViews"]):
        out.view(stream.getvalue() if i == index else raw.view(i), view.get("target"))
    out.doc.update({k: v for k, v in raw.doc.items() if k != "bufferViews"})
    return out.encode()


def build(name, work, output):
    motif = name.split("_")[-1]
    wall = name.startswith("klint_kamin_")
    size = (768, 432) if wall else (1080, 278) if motif in WIDE else (424, 600)
    series = waterfront if motif in waterfront.VIEWS else studies
    image = series.expose(motif, size)
    levels = [Model(i) for i in range(3)]

    def print_image():
        return image

    if wall:
        surround(levels, print_image)
    else:
        for model in levels:
            framed(model, motif in WIDE, print_image)
    path = work / (name+".glb")
    path.write_bytes(photographic_glb(levels, image))
    asset = import_asset(path, name, output)
    image.save(work/(motif+".png"))
    print(name, len(asset.model), [level["triangles"] for level in asset.levels], flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--work", type=Path, default=ROOT / "build/klint-art")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or NAMES:
        if name not in NAMES:
            parser.error(f"Unknown ID {name}")
        build(name, args.work, args.output)
