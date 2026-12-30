"""Round illuminated poster columns. The centre of the first campaign faces +Z in game."""

import argparse
import sys
from math import cos, sin, tau
from pathlib import Path

import greenware as gw
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.glow import screen
from examples.klint_ads.arrivals import motel, transit
from examples.klint_ads.posters import langford, morrow, signal, vega
from examples.klint_ads.press import weather
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

IRON, BRASS = "#233136", "#bc9255"
CAMPAIGNS = {"city": (langford, morrow, vega), "travel": (transit, motel, signal)}


def roll(prints):
    """Keep the ink and weathering continuous across each curved sheet."""
    paper = Image.new("RGB", (1536, 768), "#191d1f")
    for i, draw in enumerate(prints):
        poster = draw().resize((504, 768), Image.Resampling.LANCZOS)
        paper.paste(poster, (i*512+4, 0))
    return weather(paper, seed=714)


def wrap(m, print_roll):
    """Duplicate the seam for UVs while keeping identical radial normals on both sides."""
    vertices, normals, uv, faces = [], [], [], []
    count = m.sides(96 if m.fine else 72)
    for i in range(count+1):
        angle = tau*(i/count - 1/6)
        x, y = sin(angle), -cos(angle)
        for z, v in ((.41, 1), (2.55, 0)):
            vertices.append((.70*x, .70*y, z))
            normals.append((x, y, 0))
            uv.append((i/count, v))
        j = i*2
        if i:
            faces.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
    m.put(print_roll, gw.mesh(vertices, faces, normals=normals, uv0=uv))


def column(m, artwork):
    wrap(m, artwork)
    base = [(.858, 0), (.869, .022), (.869, .065), (.856, .079), (.79, .225),
            (.767, .245), (.755, .362), (.773, .383), (.77, .401), (.752, .416)]
    hood = [(.798, 2.612), (.834, 2.624), (.838, 2.641), (.826, 2.768),
            (.805, 2.803), (.768, 2.824), (.562, 2.915), (.36, 2.95)]
    if not m.fine:
        base = [base[i] for i in (0, 2, 4, 6, 9)]
        hood = [hood[i] for i in (0, 2, 4, 7)]
    sides = 96 if m.fine else 72
    m.lathe(IRON, (0, 0, 0), base, sides)
    m.lathe(IRON, (0, 0, 0), hood, sides)
    m.disc(screen("#ffdda1"), (0, 0, 2.58), .796, .071, sides=sides)
    if m.near:
        for z, r in ((.247, .784), (2.775, .827)):
            m.disc(BRASS, (0, 0, z), r, .032, sides=sides)
        for z in (.423, 2.533):
            m.disc(IRON, (0, 0, z), .714, .023, sides=sides)
    if m.fine:
        for i in range(3):
            angle = tau*(i/3 - 1/6)
            m.box(BRASS, (.701*sin(angle), -.701*cos(angle), 1.48), (.022, .014, 2.077),
                  .003, turn=(0, 0, angle*360/tau))
        for i in range(6):
            m.boxes[f"drum{i}"] = gw.draw(gw.box(1.65, .444, 2.95, at=(0, 0, 1.475),
                                                 turn=(0, 0, 30*i)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, default=ROOT / "build/klint_columns")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    for edition, prints in CAMPAIGNS.items():
        name = "klint_column_" + edition
        paper = roll(prints)
        paper.save(args.work / f"{name}.png")
        levels = [Model(lod) for lod in range(3)]
        for model in levels:
            column(model, paper.copy)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(levels, {IRON: Finish(.36, .7), BRASS: Finish(.31, .82)}))
        asset = import_asset(path, name, args.output or args.work / "objects")
        print(name, len(asset.model), asset.bounds)


if __name__ == "__main__":
    main()
