"""Fit the strapless jersey mini to the shared dress shorts, leg skin and stride."""

import argparse
from pathlib import Path
import sys

import numpy as np

if __name__ == "__main__":
    sys.path[0] = str(Path(__file__).resolve().parents[1])

from complexion import fade
from dresses.cuts import Cut
from dresses.lining import hemline
from dresses.movement import settle
from dresses.pack import compact
from dresses.shell import loops
from dresses.skirt import Skirt
from layers_mesh import Model, relax
from source import OUTPUT
from tops.sewing import surface
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS, SKIN, STITCH


MINI = Cut("bandeau", "straight", 0, 0.758, 0.205, 18, 0.0008, ease=0.0035)


def bodice(model):
    """Keep the front straight, turning the narrow binding down under both arms."""
    block = Block(model)
    waist = model.joints["spine_02"][1]
    high = block.values["points"][block.faces, 1].mean(axis=1) > waist - 0.050
    piece = block.piece(high | block.arms)
    x, y, z = piece.points.T
    side = fade(0.65, 0.98, abs(x) / block.width)
    drop = 0.076 + 0.034 * np.maximum(side, fade(-0.070, 0.014, z))
    v = piece.values
    v["neck"] = 1000 * np.minimum(block.shoulder - drop - y, block.width * 1.07 - abs(x))
    piece.cut(v["neck"], SKIN)
    piece.cut(1000 * (piece.points[:, 1] - waist), LEGS)
    piece.binding(v["neck"], 8, STITCH)
    skin(piece, model, "dressTrimBandeau")

    x, _, z = piece.points.T
    bridge = fade(0.075, 0.022, abs(x)) * fade(-0.060, -0.115, z)
    gap = fade(0, 0.025, 0.001 * v["neck"])
    normal = relax(v["normal"], piece.faces, 4)
    v["outer"] = piece.points + (0.002 + 0.003 * gap[:, None]) * normal * [1, 0, 1]
    v["outer"][:, 2] -= 0.010 * bridge * gap * fade(145, 85, v["neck"])
    shell = surface(piece, model)
    belt, rim = sorted(loops(shell.faces[0]), key=lambda edge: piece.points[edge, 1].mean())
    shell.rows[0][belt, 1] = waist
    facing = shell.rows[0][rim]
    facing[:, :3] = piece.points[rim]
    shell.band(shell.add(facing), rim, STITCH)
    return shell, belt


def blend_waist(shell, waist):
    """Fit one smooth radius through the dense bodice and the wider skirt panels around the waist."""
    points = np.vstack(shell.rows)[:, :3]
    cloth = np.unique(np.vstack(shell.faces))
    centre = np.mean([points[cloth, 2].min(), points[cloth, 2].max()])
    x, y, z = points.T
    angle, radius = np.arctan2(x, centre - z), np.hypot(x, z - centre)
    near = cloth[abs(y[cloth] - waist) < 0.120]
    support = cloth[abs(y[cloth] - waist) < 0.220]
    for i in near:
        turn = (angle[support] - angle[i] + np.pi) % (2 * np.pi) - np.pi
        rise = y[support] - y[i]
        weight = np.exp(-(turn / 0.13)**2 - (rise / 0.048)**2)
        terms = np.column_stack((np.ones_like(turn), turn, rise, turn**2, rise**2))
        even = np.linalg.lstsq(terms * weight[:, None], radius[support] * weight, rcond=None)[0][0]
        change = (even - radius[i]) * fade(0.120, 0.045, abs(y[i] - waist))
        points[i] += change * np.array([np.sin(angle[i]), 0, -np.cos(angle[i])])
    start = 0
    for row in shell.rows:
        row[:, :3] = points[start:start + len(row)]
        start += len(row)


def even_light(library, waist):
    """Share the shading across the waist seam, where thin triangles meet the long skirt panels."""
    attributes = library.document["meshes"][-1]["primitives"][0]["attributes"]

    def values(name):
        accessor = library.document["accessors"][attributes[name]]
        start = library.document["bufferViews"][accessor["bufferView"]]["byteOffset"]
        return np.frombuffer(library.binary, "<f4", 3 * accessor["count"], start).reshape(-1, 3)

    points, normal = values("POSITION"), values("NORMAL")
    distance = abs(points[:, 1] - waist)
    near = distance < 0.100
    gap = np.linalg.norm(points[near, None] - points[None], axis=2)
    facing = np.maximum(0, normal[near] @ normal.T)
    even = (facing * np.exp(-(gap / 0.026)**2)) @ normal
    share = fade(0.100, 0.045, distance[near])[:, None]
    even = normal[near] * (1 - share) + share * even / np.linalg.norm(even, axis=1, keepdims=True)
    normal[near] = even / np.linalg.norm(even, axis=1, keepdims=True)


def bake(gender, height, output):
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    shell, belt = bodice(model)
    skirt = Skirt(model, MINI, shell.rows[0][belt])
    rows = skirt.sew(shell, belt, settle)
    blend_waist(shell, skirt.waist)
    hemline(shell, rows[-1])
    shell.export(model, "dressBandeau", draped=True)
    even_light(model.library, skirt.waist)
    compact(model.library)
    path = output / f"street-bandeau-{gender}.glb"
    model.library.save(path)
    print(f"{path}: {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
