"""Rebuild the clinic fitting with Greenware and Pillow from examples/shop/requirements.txt."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.cladding import open_box
from examples.krankenhaus.palette import PAINT
from examples.krankenhaus.signs import SEA, plaque
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset


def paint(name):
    return "#" + PAINT[name]


def partition(m):
    """Meet the plaster behind the rails. Stop collision at the rails and 1 mm below the roof."""
    for name, x, y, w, d, base, reveal in (
        ("left", -.77, 0, .26, .12, 0, "+x"),
        ("right", .8075, 0, .335, .12, 0, "-x"),
        ("lintel", 0, 0, 1.28, .12, 2.42, "-z"),
        ("return", -.85, 1.3775, .10, 2.635, 0, None),
    ):
        height = 3.628 - base
        z = base + height / 2
        m.solid(name, (x, y, z - .0005), (w, d, height - .001))
        if name == "right":
            x, w = x + .0145, w + .029
        if name == "return":
            y, d = y + .0145, d + .029
        if m.near and reveal:
            m.put(paint("wall"), open_box((w, d, height), reveal, at=(x, y, z)))
        else:
            m.box(paint("wall"), (x, y, z), (w, d, height))
    if not m.near:
        return
    m.box(paint("wall"), (-.77, 2.68, 1.814), (.06, .09, 3.628))
    for side in (-1, 1):
        m.box(SEA, (side * .68, 0, 1.37), (.08, .19, 2.10))
        m.box(paint("steel"), (side * .68, 0, .16), (.08, .19, .32))
    m.box(SEA, (0, 0, 2.47), (1.44, .19, .10))
    if m.fine:
        for side in (-1, 1):
            m.box(paint("birch"), (side * .74, 0, 1.26), (.04, .16, 2.52))
        for colour, bottom, top, depth in (("petrol", 0, .159, .12), ("haze", .159, .881, .11),
                                           ("birch", .881, .968, .13), ("foam", .976, 1.011, .12)):
            m.box(paint(colour), (-.85, 1.332, (top + bottom) / 2), (depth, 2.764, top - bottom))


def label():
    return plaque("05", "Umkleide", SEA)


def sign(m):
    """Match the numbered door plaques in the east wing."""
    if m.near:
        m.framed(paint("marine"), (0, -.041, 0), (1.658, .082, .384), label, (1.608, .316), .012)
    else:
        m.box(paint("marine"), (0, -.041, 0), (1.658, .082, .384))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, default=ROOT / "build/krankenhaus/umkleide")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    args.work.mkdir(exist_ok=True, parents=True)
    for name, recipe in (("klinik_umkleidewand", partition), ("klinik_umkleideschild", sign)):
        levels = [Model(lod) for lod in range(3)]
        for model in levels:
            recipe(model)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(levels))
        import_asset(path, name, args.output)


if __name__ == "__main__":
    main()
