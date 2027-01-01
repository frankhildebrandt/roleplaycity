"""Build the interchangeable, wall-mounted Klint ad panels."""

import argparse
import sys
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.klint_ads.boards import cutler, mercer, tansy, thornvane
from examples.klint_ads.labels import LABELS, poster
from examples.klint_ads.posters import langford, morrow, signal, vega
from examples.klint_ads.press import weather
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

PRINTS = {draw.__name__: draw for draw in (signal, morrow, langford, vega, mercer, cutler, thornvane, tansy)}
PRINTS |= {key: partial(poster, key) for key in LABELS}
FRAME, BOLT, BACK = "#444a4b", "#949897", "#25292d"


def panel(m, artwork, wide):
    """Folded steel rail with four fasteners. The print stays at the same depth on all LODs."""
    w, h, depth, rim = (6, 2.7, .17, .08) if wide else (1.15, 1.72, .07, .034)
    m.framed(BACK, (0, rim*.25, h/2), (w, depth-rim*.5, h), artwork, (w-2*rim, h-2*rim))
    if m.near:
        front = -depth/2
        y = front + .001 + rim*.25
        for sign in (-1, 1):
            x = sign*(w-rim)/2
            m.box(FRAME, (x, y, h/2), (rim, rim*.5-.002, h), .002)
            z = h/2 + sign*(h-rim)/2
            m.box(FRAME, (0, y, z), (w-2*rim, rim*.5-.002, rim), .002)
            if m.fine:
                for side in (-1, 1):
                    m.disc(BOLT, (side*x, front+.0015, z), rim*.22, .001, "+y", 12)
                    m.box(BACK, (side*x, front+.0005, z), (rim*.29, .001, rim*.06), turn=(0, 32, 0))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("keys", nargs="*", help="Prints to build. Defaults to all of them.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/klint_ads")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    if unknown := set(args.keys) - PRINTS.keys():
        parser.error(f"Unknown prints: {sorted(unknown)}")
    for key in args.keys or PRINTS:
        name = "klint_ad_" + key
        art = weather(PRINTS[key](), seed=sum(map(ord, name)))
        art.save(args.work / f"{name}.png")

        levels = [Model(lod) for lod in range(3)]
        for model in levels:
            panel(model, art.copy, art.width > art.height)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(levels, {FRAME: Finish(.47, .68), BOLT: Finish(.32, .81)}))
        asset = import_asset(path, name, args.output or args.work / "objects")
        print(f"{name:20} {len(asset.model)/1024:7.1f} KiB {asset.bounds}")


if __name__ == "__main__":
    main()
