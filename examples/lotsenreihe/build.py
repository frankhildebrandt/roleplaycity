"""Generate the Lotsenreihe and Zwillingshaus GLBs, including three LODs and collision boxes."""

import argparse
import sys
from functools import partial
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from houses import HOUSES, shell
from fixtures import bath, pendant
from garden import fence, paving, roses
from terrace import chair, shade, washing
from bicycle import bicycle
from joinery import boxes, entrance, portal, slider
from kitchen import island, run
from cabinetry import bookcase, console, tv, wardrobe
from textiles import print_frame, rug, sofa

RECIPES = {
    **{f"lotsen_{name}": partial(shell, name=name) for name in HOUSES},
    "lotsen_haustuer": entrance,
    "lotsen_portal": portal,
    "lotsen_kombuese": partial(run, fitted=False),
    "lotsen_einbaukueche": partial(run, fitted=True),
    "lotsen_insel": island,
    "lotsen_schrank": wardrobe,
    "lotsen_buecher": bookcase,
    "lotsen_lowboard": console,
    "lotsen_fernseher": tv,
    "lotsen_dreier": sofa,
    "lotsen_webteppich": rug,
    "lotsen_regatta": print_frame,
    "lotsen_wanne": bath,
    "lotsen_pendel": pendant,
    "lotsen_klinker": partial(paving, brick=True),
    "lotsen_deck": partial(paving, brick=False),
    "lotsen_zaun": partial(fence, tall=False),
    "lotsen_sichtschutz": partial(fence, tall=True),
    "lotsen_rosen": roses,
    "lotsen_deckstuhl": chair,
    "lotsen_segeldach": shade,
    "lotsen_inselrad": bicycle,
    "lotsen_waesche": washing,
    "lotsen_schiebetuer": slider,
    "lotsen_reihenpost": partial(boxes, modern=False),
    "lotsen_villenpost": partial(boxes, modern=True),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Defaults to both ensembles.")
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
        tris = [level["triangles"] for level in asset.levels]
        assert tris[0] > tris[1] > tris[2] > 0, (name, tris)
        print(f"{name:25} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {tris}")


if __name__ == "__main__":
    main()
