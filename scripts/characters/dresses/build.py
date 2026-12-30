"""Bake the adult dress libraries from the pinned CC0 inputs already used by layers.py."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from source import OUTPUT

from dresses.bindings import finish
from dresses.bodice import Bodice
from dresses.cuts import CUTS
from dresses.details import decorate
from dresses.lining import hemline, underlayer
from dresses.movement import settle
from dresses.pack import compact
from dresses.shell import Shell
from dresses.skirt import Skirt


def bake(gender, height, output):
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    bodice = Bodice(model)
    underlayer(model)
    for number, cut in CUTS.items():
        shell = Shell()
        waist, openings = bodice.sew(shell, cut, number)
        skirt = Skirt(model, cut, shell.rows[0][waist])
        rows = skirt.sew(shell, waist, settle)
        ornament = decorate(shell, model, cut)
        finish(model, shell, openings, cut)
        hemline(shell, rows[-1])
        shell.export(model, f"dress{number}", draped=True)
        if ornament:
            ornament.export(model, f"dressOrnament{number}", draped=True)
    path = output / f"dresses-{gender}.glb"
    compact(model.library)
    model.library.save(path)
    print(f"{path}: {len(CUTS)} dresses, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
