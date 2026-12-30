"""Short evening blazer whose collar, lapels and pocket flaps are cut from a second, black cloth."""

import argparse
from functools import partial
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.cuts import Cut
from coats.open_front import layer
from klint_outer.cloth import outline
from klint_outer.patterns import Pattern
from layers_mesh import Model
from needlework import SEQUIN
from nordsteg.build import pack
from nordsteg.pattern import tailor
from nordsteg.trim import buttons, lapel
from source import OUTPUT
from underwear.block import Block
from underwear.panels import BAND

INDEX = 236
# The sequin role is free on this cut. Surface style 48 dyes it black.
CONTRAST = SEQUIN
DESIGN = Pattern(Cut("contrast", "lapel", 1.86, 31, 21, 12, -26, 2, 8), (84, 72, 57, 43, 60), "quarters", "", (296,))
LAPEL = [(-61, 106), (-22, 131), (4, 117), (17, 146), (62, 134), (128, 108), (196, 79), (262, 58)]


def panels(piece, cut):
    """Shape the quarters and carry the black cloth round the edge of the opening down to the button."""
    outline(piece, cut, design=DESIGN)
    v = piece.values
    width = np.interp(v["y"], [120, LAPEL[-1][0]], [17, 2])
    piece.cut(np.maximum(np.maximum(v["y"] - LAPEL[-1][0], v["gap"] - width), abs(v["x"]) - 120), CONTRAST, BAND)


def flap(front, x):
    """Lay a plain mitred flap over the pocket slit."""
    top = np.linspace([x - 34, 300], [x + 34, 300], 7)
    lower = np.linspace([x - 32, 322], [x + 32, 322], 7)
    front.patch(top, lower, CONTRAST, 4, 3)


def trim(front, back):
    for side in (-1, 1):
        lapel(front, side, DESIGN.gap, LAPEL, CONTRAST)
        flap(front, side * 109)
    buttons(front, DESIGN.gap, DESIGN.buttons, 7, offset=13)


def bake(body, height, output):
    model = Model(body, height)
    block = Block(model)
    library = model.library
    library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    layer(block, INDEX, DESIGN.cut, DESIGN.gap, thickness=1.3, collar_role=CONTRAST,
          paneling=partial(tailor, panels=panels, block=block), finish=trim)
    pack(library)
    library.document["materials"][0]["name"] = "Blazer"
    path = output / f"coats-contrast-{body}.glb"
    library.save(path)
    print(f"{path}: {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
