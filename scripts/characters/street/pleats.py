"""Press a short laced knife-pleat skirt and a wide leather skater on the shared skirt rig."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from complexion import fade
from dresses.couture import eyelet
from dresses.lining import hemline
from dresses.pack import compact
from dresses.sweep import press_sides
from layers_mesh import Model
from skirts.cuts import Cut
from skirts.fall import Fall
from skirts.waist import Waist
from source import OUTPUT
from underwear.panels import BAND, CLOTH, STITCH
from workshop.trim import panel


def press(skirt, drop, leather):
    """Model the two ridges per pleat, including the narrow return and the flat outer leaf."""
    row = skirt.ring(drop)
    angle = skirt.angle
    if leather:
        profile = [-1, -0.91, -0.46, 0.39, 0.88, 1, 0.99, 0.94, 0.68, 0.08]
        depth = 0.022 * fade(0.028, 0.175, drop)
    else:
        profile = [-1, -0.85, -0.13, 0.36, 0.52, 0.65, 0.77, 0.90, 1, 0.89]
        depth = 0.018 * fade(0.074, 0.162, drop)
    shift = depth * np.resize(profile, len(row))
    row[:, 0] += shift * np.sin(angle)
    release = fade(0.076, skirt.length, drop)
    front = np.maximum(0, np.cos(angle))
    row[:, 1] += shift * 0.14 - release * (0.008 * front**3 + 0.0025 * np.sin(angle * 3))
    row[:, 2] -= shift * np.cos(angle)
    press_sides(row[:, :3], skirt.hip, skirt.model.gender, skirt.cut.hem)
    return row


def pleats(waist, cut, leather):
    """Keep the original waist, underlayer clearance and knee pivots through the final turn."""
    shell = waist.shell("pleats")
    shell.trim[-1] = np.full_like(shell.trim[-1], BAND)
    block = waist.rows[waist.lower].copy()
    block[:, 1] = waist.hip + 0.030
    skirt = Fall(waist.model, cut, block)
    previous = None
    for drop in np.r_[0.056, np.linspace(0.074, skirt.length - 0.006, 11), skirt.length]:
        row = press(skirt, drop, leather)
        ids = shell.add(row)
        if previous is None:
            shell.sew(waist.lower, ids[::-1])
            shell.trim[-1] = np.full_like(shell.trim[-1], BAND)
        else:
            shell.band(previous, ids, BAND if not leather and drop <= 0.074 else CLOTH)
        previous = ids
    hemline(shell, previous, support_lap=True)
    return shell


def corset(shell, waist):
    """Thread two cords alternately over and under each other through eight brass rings."""
    shell.rows = [np.vstack(shell.rows)]
    shell.faces = [np.vstack(shell.faces)]
    shell.trim = [np.vstack(shell.trim)]
    heights = waist.hip + np.array([0.094, 0.060, 0.026, -0.008])
    holes = np.column_stack(([0.045, 0.039, 0.038, 0.041], heights))
    t = np.linspace(0, 1, 15)
    with panel(shell, waist.pattern) as front:
        for sign in (-1, 1):
            anchors = holes * [sign, 1]
            front.tape(anchors, 0.019, BAND, 0.0012, 4)
            for x, y in anchors:
                eyelet(front, x, y, 0.009)
            for i, (start, end) in enumerate(zip(anchors, anchors[1:])):
                path = np.linspace(start, end * [-1, 1], len(t))
                lift = 0.002 + (0.0028 + 0.0014 * sign * (-1)**i) * np.sin(np.pi * t)
                front.tape(path, 0.0065, STITCH, lift)
        front.tape(np.linspace(holes[0] * [-1, 1], holes[0], 12), 0.006, STITCH, 0.0023)


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    for index, cut in ((49, Cut("pleats", 0.798, 0.227, 36, 0, 0.008)),
                       (50, Cut("pleats", 0.774, 0.249, 24, 0, 0.009))):
        waist = Waist(model, rise=0.120 if index == 49 else None)
        _, y, z = waist.rows[:, :3].T
        waist.rows[:, 2] -= 0.005 * fade(-0.02, -0.10, z) * fade(0, 0.034, y - waist.hip)
        shell = pleats(waist, cut, index == 50)
        if index == 49:
            corset(shell, waist)
        waist.export(shell, f"skirt{index}")
    compact(model.library)
    path = output / f"skirts-street-{body}.glb"
    model.library.save(path)
    print(f"{path}  2 skirts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
