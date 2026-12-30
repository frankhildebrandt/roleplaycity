"""Bake the Klint dress packs from the pinned local CC0 MakeHuman inputs."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.bindings import finish
from dresses.bodice import Bodice
from dresses.contour import contour
from dresses.shell import Shell
from klint_dresses import daywear, occasion, skirts
from klint_dresses.notions import BodicePanel
from klint_dresses.patterns import PATTERNS
from layers_mesh import Model
from source import OUTPUT
from underwear.build import pack

STYLES = (daywear.business, occasion.evening, occasion.club, daywear.street, daywear.everyday,
          daywear.sport, daywear.work, occasion.retro, occasion.summer, occasion.runway)


def bake(group, body, height, output):
    """Export a matching skin and a draped garment for every reserved slot."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    bodice = Bodice(model)
    shoulder = model.joints["upperarm_r"][1]
    first = 59 + 6 * (group - 1)
    for index in range(first, first + 6):
        pattern = PATTERNS[index]
        shell = Shell()
        waist, edges = bodice.sew(shell, pattern, index)
        skirts.sew(shell, model, waist, pattern)
        front = BodicePanel(shell, shoulder)
        back = BodicePanel(shell, shoulder, back=True)
        before = shell.count
        STYLES[group - 1](index, front, back, (shoulder - bodice.waist) * 1000)
        assert shell.count > before, index
        finish(model, shell, edges, pattern)
        shell.export(model, f"dress{index}", draped=True)
    pack(model.library)
    path = output / f"dresses-klint-{group}-{body}.glb"
    model.library.save(path)
    contour.cache_clear()
    print(f"{path}: {first}–{first + 5}, {path.stat().st_size / 2**20:.2f} MiB", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--pack", type=int, choices=range(1, len(STYLES) + 1))
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for group in [options.pack] if options.pack else range(1, len(STYLES) + 1):
        for body, height in (("male", 1.81), ("female", 1.70)):
            bake(group, body, height, options.output)
