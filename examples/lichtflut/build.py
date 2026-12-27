"""Generate Lichtflut source GLBs and import the three levels of each model for Linden."""

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from fittings import counter, mirror, sofa
from identity import directory, fascia, signs
from shell import shell
from studio import absorber, case, cloud, cyclorama, door, lamp, rug

RECIPES = {
    "lichtflut_haus": shell,
    "lichtflut_tuer": door,
    "lichtflut_schriftzug": fascia,
    "lichtflut_schilder": signs,
    "lichtflut_wegweiser": directory,
    "lichtflut_empfang": counter,
    "lichtflut_sofa": sofa,
    "lichtflut_maske": mirror,
    "lichtflut_lichtband": lamp,
    "lichtflut_segel": cloud,
    "lichtflut_absorber": absorber,
    "lichtflut_hohlkehle": cyclorama,
    "lichtflut_flightcase": case,
    "lichtflut_teppich": rug,
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to the entire studio.")
    parser.add_argument("--work", type=Path, default=HERE / ".work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models))
        asset = import_asset(path, name, args.output)
        triangles = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:26} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {triangles}")


if __name__ == "__main__":
    main()
