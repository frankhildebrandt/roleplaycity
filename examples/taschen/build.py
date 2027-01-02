"""Rebuild the bags a figure can wear, carry and put down."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.motel.model import Model
from examples.taschen import cases, holster, pack, paper, parcel
from examples.taschen.materials import FINISHES
from objects.import_asset import convert, import_asset

RECIPES = {
    "tasche_rucksack": pack.rucksack,
    "tasche_rucksack_riemen": pack.riemen,
    "tasche_aktentasche": cases.aktentasche,
    "tasche_sporttasche": cases.sporttasche,
    "tasche_einkauf": paper.einkaufstuete,
    "tasche_imbiss": paper.imbisstuete,
    "tasche_paket": parcel.paket,
    "tasche_holster": holster.holster,
    "tasche_holster_guertel": holster.guertel,
}


def model(name):
    """Only the finishes a bag really uses end up in its material maps."""
    m = Model()
    RECIPES[name](m)
    used = {finish for finish, *_ in m.parts}
    m.finishes = {finish: surface for finish, surface in FINISHES.items() if finish in used}
    return m.encode()


def build(name, work, output, check):
    source = model(name)
    if check:
        asset, folder = convert(source), output / name
        assert asset.model == (folder / "model.glb").read_bytes(), f"{name}: model.glb differs"
        assert asset.manifest() == (folder / "manifest.lua").read_text(), f"{name}: manifest.lua differs"
    else:
        work.mkdir(parents=True, exist_ok=True)
        path = work / (name + ".glb")
        path.write_bytes(source)
        asset = import_asset(path, name, output)
    triangles = [level["triangles"] for level in asset.levels]
    assert len(triangles) == 3 and triangles[0] > triangles[1] > triangles[2] > 0, (name, triangles)
    assert all(level["batches"] == 1 for level in asset.levels) and not asset.colliders
    print(f"{name:26} {len(asset.model)/1024:6.1f} KiB  {triangles}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", choices=[[], *RECIPES])
    parser.add_argument("--work", type=Path, default=ROOT / "build/taschen/source")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--check", action="store_true", help="Compare the imported files without writing")
    args = parser.parse_args()
    for name in args.models or RECIPES:
        build(name, args.work, args.output, args.check)


if __name__ == "__main__":
    main()
