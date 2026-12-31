"""Build the Klint lounge from the original recipes, retaining all geometry and UVs."""

import argparse
from dataclasses import replace
from io import BytesIO
from pathlib import Path
import subprocess
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish, dress, normals, png
from objects.glb import Source
from objects.import_asset import convert, import_asset
from objects.output import Output
from palette import recolour

SETS = {
    "motel": ("sessel", "beistelltisch", "tischlampe"),
    "friseur": ("couchtisch",),
    "eigenheim": ("leinensofa", "korbleuchte"),
}


def variant(name, source):
    glb = Source(source.read_bytes())
    out = Output()
    out.doc, out.data = glb.doc, bytearray(glb.binary)
    updated = {}
    for material in out.doc["materials"]:
        pbr = material["pbrMetallicRoughness"]
        texture = pbr["baseColorTexture"]["index"]
        if texture not in updated:
            image = out.doc["images"][out.doc["textures"][texture]["source"]]
            original = Image.open(BytesIO(glb.view(image["bufferView"])))
            if not original.getbbox():
                continue
            colour, finish = recolour(name, original)
            image["bufferView"] = out.view(png(colour))
            updated[texture] = colour, finish
        colour, finish = updated[texture]
        if finish is None:
            continue
        if "normalTexture" in material:
            dress(out, material, finish, normals(colour, Finish(.42, depth=.12)))
        else:
            dress(out, material, finish)
    return out.encode()


def geometry(data):
    """Use the actual imported vertex, normal, UV and index buffers as the reference."""
    source = Source(data)
    return [source.view(a["bufferView"]) for a in source.doc["accessors"]]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full Klint IDs. Defaults to all lounge furniture.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/klint-furniture")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    known = {f"klint_wohn_{name}" for names in SETS.values() for name in names}
    if unknown := set(args.ids) - known:
        parser.error(f"Unknown objects: {sorted(unknown)}")
    stock = args.work / "source"
    for package, names in SETS.items():
        names = [name for name in names if not args.ids or f"klint_wohn_{name}" in args.ids]
        if not names:
            continue
        ids = [f"{package}_{name}" for name in names]
        subprocess.run([sys.executable, ROOT / "examples" / package / "build.py", *ids,
                        "--work", stock, "--output", args.work / "stock"], check=True)
        for name, old in zip(names, ids):
            path = args.work / f"klint_wohn_{name}.glb"
            source = stock / f"{old}.glb"
            original = convert(source.read_bytes())
            path.write_bytes(variant(name, source))
            asset = convert(path.read_bytes())
            reference = ROOT / "assets/objects" / old
            assert original.manifest() == (reference / "manifest.lua").read_text(), name
            assert replace(asset, textures=original.textures).manifest() == original.manifest(), name
            assert geometry(asset.model) == geometry((reference / "model.glb").read_bytes()), name
            import_asset(path, path.stem, args.output)
            print(f"{path.stem:28} {len(asset.model)/1024:6.1f} KiB", flush=True)


if __name__ == "__main__":
    main()
