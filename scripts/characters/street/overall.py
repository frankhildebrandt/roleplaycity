"""Sew a blush zip-front jumpsuit with an open shirt collar, a drawn waist and tapered legs."""

import argparse
from pathlib import Path
import sys

import numpy as np

if __name__ == "__main__":
    sys.path[0] = str(Path(__file__).resolve().parents[1])

from bottoms.pattern import Pattern
from complexion import fade
from costumes.block import Block, openings
from costumes.cuts import Cut
from costumes.fabric import ACCENT, PRINT, STITCH
from costumes.pack import fabric_uvs
from dresses.shell import unit
from layers_mesh import Model
from source import OUTPUT
from tops.collars import collar
from underwear.block import Block as LegBlock
from underwear.build import pack
from underwear.panels import SKIN
from workshop.coveralls import assemble, foundation, leg_shape
from workshop.trim import panel


NUMBER = 36
RADII = (106, 97, 86, 76, 66)


def slider(front, top):
    """Rest the pull below the open teeth."""
    front.tape(np.linspace([0, top + 0.004], [0, top - 0.014], 4), 0.011, ACCENT, 0.0045)
    front.tape(np.linspace([0, top - 0.012], [0, top - 0.036], 5), 0.007, ACCENT, 0.0060)


def closure(front, top, block):
    """Run one zip from the open neck to the fly between two rows of topstitching."""
    end = block.hip - 0.058
    path = np.linspace([0, top], [0, end], 60)
    front.tape(path, 0.0085, STITCH, 0.0020)
    front.tape(path, 0.0045, ACCENT, 0.0032)
    for side in (-1, 1):
        front.tape(path + [side * 0.013, 0], 0.0016, STITCH, 0.0008)
    slider(front, top)


def pockets(front, block):
    """Curve both hip pockets from the waist seam to the side."""
    t = np.linspace(0, 1, 18)
    for side in (-1, 1):
        mouth = np.column_stack((side * (0.082 + 0.060 * t**1.5), block.waist - 0.028 - 0.118 * t))
        inward = unit(np.gradient(mouth, axis=0))[:, ::-1] * [-1, 1]
        front.tape(mouth, 0.0024, STITCH, 0.0016)
        front.tape(mouth + side * 0.008 * inward, 0.0014, STITCH, 0.0008)


def zipped(shell, pattern, block):
    """Fold the collar over the open zip and start the closed half at the lowest point of the neck."""
    points = shell.rows[0][:, :3]
    top = points[openings(points, shell.faces[0])[0], 1].min() - 0.006
    collar(shell, block.shoulder, "shirt", (PRINT, PRINT, STITCH), rest=0.006)
    with panel(shell, pattern) as front:
        closure(front, top, block)
        pockets(front, block)


# Both rigs finish the wrist seam at 1.87 from this sleeve.
CUT = Cut(zipped, "zip", 1.81, 0.105, 0.011, 0.010, 0)


def open_neck(block):
    """Let the zip open below the undershirt line that protects the other coveralls."""
    x, y, z = block.model.points.T
    throat = np.maximum(abs(x) - 0.075, block.shoulder - 0.22 - y)
    block.minimum = np.where((throat < 0) & (z < -0.02), -1, block.minimum)


def shape(piece, block):
    """Draw the waist into small gathers and let the bodice blouse gently above the seam."""
    v = piece.values
    x, y, z = piece.points.T
    height = y - block.waist
    angle = np.arctan2(x, -z - 0.024)
    gathers = 1 + 0.30 * np.cos(angle * 18) * (1 - np.exp(-(angle / 0.35)**2))
    ease = 0.006 * np.exp(-((height - 0.050) / 0.040)**2) * gathers
    ease -= 0.009 * np.exp(-(height / 0.022)**2)
    ease *= fade(0.224, 0.158, abs(x)) * fade(0.149, 0.104, abs(height))
    x += ease * np.sin(angle)
    z -= ease * np.cos(angle)
    v.update(waist=1000 * height, hem=1000 * (y - block.hip * CUT.hem))


def seams(piece):
    """Continue the open teeth around the neck and keep every other seam as thin as real topstitching."""
    v = piece.values
    piece.cut(v["hem"], SKIN)
    piece.binding(v["neck"], 4, ACCENT)
    piece.seam(v["arm"] - 42, 2, STITCH)
    piece.seam(v["waist"], 3, STITCH)
    piece.seam(v["hem"] - 24, 2, STITCH)


def bake(model):
    """Share the neck and wrist seams of the other long coveralls."""
    block, pattern = Block(model), Pattern(LegBlock(model))
    open_neck(block)
    piece = foundation(block, CUT, NUMBER)
    leg_shape(piece, pattern, RADII, CUT.style)
    shape(piece, block)
    seams(piece)
    assemble(piece, pattern, block, CUT, NUMBER)
    fabric_uvs(model.library)


def main(output):
    for body, height in (("male", 1.81), ("female", 1.70)):
        model = Model(body, height)
        model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
        bake(model)
        pack(model.library)
        path = output / f"coveralls-street-{body}.glb"
        model.library.save(path)
        print(f"{path}: {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    main(options.output)
