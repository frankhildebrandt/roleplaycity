"""Bake the ribbed strap top and the wide heart jeans of the Glutherz look on both adult rigs."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms.cuts import Cut as Leg
from bottoms.sewing import sew as assemble, under_shirt
from complexion import fade
from dresses.shell import loops, unit
import layers_drape
from gltf import normals
from layers_mesh import Model
from source import OUTPUT
from street import denim, shirts
from street.jeans import Denim, fit
from tops.cuts import Cut, openings
from tops.edges import open_rim
from tops.sewing import join_skin, surface
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import export
from underwear.panels import BAND, SKIN, STITCH


WIDE = Leg("wide", 886, 80, 37, 3, 10, (9, 15, 25, 43, 72), 3)
HEM = 112


def ribbed(block):
    """A round neck runs into narrow straps. The snug hem leaves the waist bare."""
    drop = round(1000 * (block.shoulder - block.hip) - HEM)
    cut = Cut("strap", drop, 50, 58, 98, 108, 0, 5, 3, 7)
    piece = shirts.blank(block, cut)
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    v["neck"], arm = openings(cut, v["x"], y, v["back"])
    v["arm"] = np.maximum(arm, np.minimum(-y - 168, 214 - x))
    v["free"] = np.maximum(v["waistHeight"] - HEM, x - 228)
    for field in ("neck", "arm", "free"):
        piece.cut(v[field], SKIN)
    for field, width in (("neck", 4), ("arm", 4), ("free", 7)):
        piece.binding(v[field], width, STITCH)
    snug = fade(38, 0, v["neck"])
    offset = v["outer"] - piece.points
    v["outer"] -= (snug * np.maximum(0, 1 - 0.0025 / np.linalg.norm(offset, axis=1).clip(1e-6)))[:, None] * offset
    shirts.finish(block, "Rib", piece, bridge(block, piece))


def bridge(block, piece):
    """Leave the neckline free, because the cloth spans the breastbone. The skin goes on behind the edge."""
    v = piece.values
    shell = surface(piece, block.model)
    for rim in loops(shell.faces[0]):
        if np.median(abs(v["neck"][rim])) < 0.5:
            open_rim(shell, piece, rim, 0.0012, lining=STITCH, movable=False)
        else:
            join_skin(shell, piece, np.column_stack((rim, np.roll(rim, -1))))
    shell.underlap = v["neck"] - 75
    return shell


def grain(points, pattern):
    """Measure the arc from the side seam and the depth below the hip, so prints follow either leg."""
    depth = (pattern.hip - points[:, 1]) / pattern.scale
    cx, cz = pattern.axis(depth)
    arc = 0.095 * np.arctan2(points[:, 2] - cz, abs(points[:, 0]) - cx)
    return np.column_stack((arc, 0.001 * depth))


def unwrap(faces, uv):
    """Give the triangles across the inner seam their own vertices, so no print runs backwards around the leg."""
    corner = uv[faces, 0]
    torn = (np.ptp(corner, axis=1) > 0.3)[:, None] & (corner < 0)
    seam = np.unique(faces[torn])
    copy = np.zeros(len(uv), int)
    copy[seam] = len(uv) + np.arange(len(seam))
    turn = np.zeros(uv.shape)
    turn[:, 0] = 0.095 * 2 * np.pi
    return np.where(torn, copy[faces], faces), np.r_[np.arange(len(uv)), seam], np.vstack((uv, uv[seam] + turn[seam]))


def pressed(smooth, points, band, size):
    """Belt loops lie flat on the waistband. Lit like the denim below, their folded sides no longer shine like metal."""
    loops = np.unique(band[band >= size])
    away = np.linalg.norm(points[loops, None] - points[:size], axis=2)
    below = smooth[away.argmin(axis=1)]
    smooth[loops] = unit(0.8 * smooth[loops] + below)
    return smooth


def wide(block):
    """Hang a full-length leg from the hip and carry the leg measurements on the fabric UVs."""
    pattern = Denim(block)
    model = pattern.model
    piece = pattern.cut(WIDE)
    fit(pattern, piece, WIDE)
    shell = assemble(piece, model, WIDE, folded=True)
    denim.details(shell, pattern, WIDE, rivets=False)
    rows, faces = np.vstack(shell.rows), np.vstack(shell.faces)
    points, keys = rows[:, :3], (*model.deltas, "backEase")
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(keys, 1)}
    deltas["underShirt"] = under_shirt(points, shell.faces[0], pattern.hip)
    smooth = normals(points, faces)
    size = len(shell.rows[0])
    smooth[:size] = normals(points[:size], shell.faces[0])
    smooth = pressed(smooth, points, faces[np.vstack(shell.trim)[:, 0] == BAND], size)
    drape = layers_drape.motion(shell, points)
    faces, own, uv = unwrap(faces, grain(points, pattern))
    export(model, "streetHearts", faces, np.vstack(shell.trim)[:, 0], points[own], rows[own, 3 * (1 + len(keys)):],
           {key: delta[own] for key, delta in deltas.items()}, smooth[own], np.zeros(len(own)), fabric_uv=uv,
           drape=drape[own])


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    ribbed(block)
    wide(block)
    pack(model.library)
    path = output / f"street-hearts-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
