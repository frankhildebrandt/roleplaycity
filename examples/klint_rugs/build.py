"""Generate Klint's wool rugs, preserving the original floor anchors and extents."""

import argparse
import sys
from io import BytesIO
from pathlib import Path

import greenware as gw
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import append
from examples.restaurant.model import take_face
from objects.import_asset import import_asset
from objects.output import Batch, Output
from patterns import crown, flint, hafen, hotel, rund, weave

RUGS = {
    "klint_teppich_flint": (flint, 3.287872314, 2.4, .008, 1024, 187),
    "klint_teppich_crown": (crown, 3.287872314, 2.4, .008, 1024, 309),
    "klint_teppich_hotel": (hotel, 1.987967491, 1.41, .013, 640, 422),
    "klint_teppich_rund": (rund, 2.914, 2.914, .008, 768, 564),
    "klint_teppich_hafen": (hafen, 2.6439991, 1.64, .009, 768, 692),
}


def wool(out, image):
    data = BytesIO()
    image.save(data, format="JPEG", quality=81, optimize=True)
    source = out.add("images", {"bufferView": out.view(data.getvalue()), "mimeType": "image/jpeg"})
    index = out.add("textures", {"source": source})
    pbr = {"baseColorTexture": {"index": index}, "metallicFactor": 0}
    return out.add("materials", {"pbrMetallicRoughness": pbr})


def pile(design, width, depth, height, lod):
    """Wrap the print over the bound edge. Omit the coincident underside at floor level."""
    if design is rund:
        radius = width/2
        if lod:
            shape = gw.cylinder(radius, height, sides=48 if lod == 1 else 24)
        else:
            profile = [(radius, 0), (radius, .005), (radius-.004, height)]
            shape = gw.revolve(profile, sides=80)
    elif lod == 2:
        shape = gw.box(width, depth, height, at=(0, 0, height/2))
    else:
        body = gw.box(width, depth, height)
        shape = gw.bevel(body, height*.42, segments=2-lod, at=(0, 0, height/2))
    part = gw.draw(shape)
    take_face(part, 2, -1)
    uv = .5 + part.positions[:, :2]/(width, -depth)
    return part, uv


def source(design, width, depth, height, pixels, seed):
    out = Output()
    material = wool(out, weave(design, width, depth, pixels, seed))
    for lod in range(3):
        batch = Batch(out, material, True)
        append(batch, *pile(design, width, depth, height, lod))
        out.level(lod, {material: batch})
        out.doc["nodes"][-1]["name"] = f"LOD{lod}_wool"
    return out.encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full IDs. Defaults to all five designs.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/klint_rugs/source")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    unknown = set(args.ids) - RUGS.keys()
    if unknown:
        parser.error(f"Unknown rugs: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RUGS:
        path = args.work / f"{name}.glb"
        path.write_bytes(source(*RUGS[name]))
        asset = import_asset(path, name, args.output)
        counts = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:25} {len(asset.model)/1024:7.1f} KiB {counts}")


if __name__ == "__main__":
    main()
