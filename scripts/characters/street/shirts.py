"""Bake the street collection and its exposed skin on both adult rigs."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms.insets import split
from complexion import fade
from dresses.applique import Surface
from dresses.shell import loops
from gltf import normals
from layers_mesh import Model
from source import OUTPUT
from street import jacket, lacing, sleeves
from tops.cuts import Cut, openings
from tops.edges import open_rim
from tops.sewing import garment, join_skin, sew, surface
from tops.tailor import cuff, shape, waist
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import skin
from underwear.panels import BAND, SKIN, STITCH


def blank(block, cut):
    """Measure a single weighted panel from the neck down to the shared recessed waist."""
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115
    piece = block.piece(above)
    x, y, z = piece.points.T
    v = piece.values
    v.update(x=x * 175 / block.width, y=1000 * (y - block.shoulder), back=fade(-0.055, 0.008, z))
    shape(piece, block, cut)
    waist(piece, block.hip)
    return piece


def openings_and_hem(piece, model, *, tilt=0):
    """Only fitted edges meet the skin. Return a narrow facing into each loose opening."""
    v = piece.values
    shell = surface(piece, model)
    for rim in loops(shell.faces[0]):
        if np.median(abs(v["free"][rim])) < 0.5:
            open_rim(shell, piece, rim, 0.0015, lining=STITCH, tilt=tilt)
        else:
            join_skin(shell, piece, np.column_stack((rim, np.roll(rim, -1))))
    shell.underlap = v["free"] - 48
    return shell


def finish(block, title, piece, shell):
    """Keep the original skin chart through the neckline, armholes and every cutout."""
    model = block.model
    v = piece.values
    v["clothNormal"] = normals(v["outer"], piece.faces)
    garment(model, "topStreet" + title, shell, piece, grain=lambda p: sleeves.grain(p, model.joints))
    skin(piece, model, "topTrimStreet" + title)


def biker(block):
    """A straight leather bust band and narrow straps above a curved, open waist stay."""
    drop = round(1000 * (block.shoulder - block.hip) - 30)
    cut = Cut("bodice", drop, 78, 105, 113, 128, 0, 7, 3, 5)
    piece = blank(block, cut)
    v = piece.values
    x, y, back = abs(v["x"]), v["y"], v["back"]
    neck, arm = openings(cut, v["x"], y, back)
    v["neck"] = neck
    v["arm"] = np.maximum(arm, np.minimum(-y - 168, 214 - x))
    v["free"] = np.maximum(v["waistHeight"] - 48 + 18 * (1 - back) * fade(125, 0, x), x - 222)
    hip = fade(128, 55, v["waistHeight"]) * fade(221, 175, x)
    v["outer"] += (0.008 * hip)[:, None] * v["normal"]
    for field in ("neck", "arm", "free"):
        piece.cut(v[field], SKIN)
    for height in (171, 183, 193, 201):
        split(piece, np.maximum(v["y"] + height, 110 * (v["back"] - 0.18)))
    x, y = abs(v["x"]), v["y"]
    top = 149 + 31 * (x / 101)**2
    dx, dy = x - 92, np.maximum(top + y, -204 - y) + 9
    curve = np.hypot(np.maximum(dx, 0), np.maximum(dy, 0)) + np.minimum(np.maximum(dx, dy), 0)
    v["window"] = np.maximum(curve - 9, 110 * (v["back"] - 0.18))
    piece.cut(v["window"], SKIN)
    for field in ("neck", "arm", "window", "free"):
        piece.binding(v[field], 3, STITCH)
    piece.seam(np.maximum(abs(v["x"]) - 4, v["y"] + 204 - 128 * v["back"]), 2, STITCH)
    stay = np.interp(-v["y"], [86, 201, 328, drop], [111, 106, 79, 91])
    piece.seam(abs(v["x"]) - stay, 3, STITCH)
    rib = fade(7, 4, abs(v["x"])) * fade(-202, -210, v["y"])
    v["outer"] += (0.0014 * rib)[:, None] * v["normal"]
    finish(block, "Biker", piece, openings_and_hem(piece, block.model))


def lace(block):
    """Cut the plunging V before lacing it with two ribbons and two hanging ends."""
    drop = round(1000 * (block.shoulder - block.hip) - 132)
    cut = Cut("street", drop, 0, 0, 0, 0, 1.80, 7, 4, 7)
    piece = blank(block, cut)
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    v["free"] = np.maximum(cuff(piece.points, block.model.joints, cut.sleeve), 195 - x)
    v["hem"] = np.maximum(v["waistHeight"] - 132, x - 228)
    neck = np.maximum(x - lacing.width(-y / drop), -y - drop + 18)
    rear = np.maximum(x - 93, -y - 38)
    v["neck"] = neck + v["back"] * (rear - neck)
    sleeves.knit(piece, block.model.joints)
    guide = Surface(surface(piece, block.model))
    for field in ("neck", "hem", "free"):
        piece.cut(v[field], SKIN)
    anchors = lacing.eyelets(piece, block, drop, guide)
    for field, width in (("free", 41), ("neck", 5), ("hem", 8)):
        piece.binding(v[field], width, STITCH)
    shell = openings_and_hem(piece, block.model)
    lacing.weave(shell, guide, anchors, block.hip + 0.132)
    finish(block, "Lace", piece, shell)


def race(block):
    """Separate the elastic sleeves from the straight bandeau at the upper arm."""
    cut = Cut("street", 250, 96, 99, 0, 0, 1.88, 5, 3, 7)
    piece = blank(block, cut)
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    v["band"] = np.minimum.reduce((-y - 96, y + cut.drop, 186 - x))
    sleeves.racing(piece, block.model.joints, cut)
    piece.cut(np.maximum(v["band"], v["sleeves"]), SKIN)
    for distance in (4, 15, 26, 37):
        piece.seam(np.maximum(v["sleeves"] - distance, v["band"] + 8), 5, BAND)
    piece.binding(np.maximum(v["band"], v["sleeves"]), 4, STITCH)
    for side in (42, 51):
        piece.seam(np.maximum(1000 * piece.points[:, 2] + side, v["sleeves"] + 8), 3, STITCH)
    sleeves.tension(piece)
    finish(block, "Race", piece, sew(piece, block.model))


def frill(block):
    """Gather a short fluted hem into the snug band below two rounded V necklines."""
    cut = Cut("bodice", 311, 205, 194, 92, 124, 0, 6, 3, 5)
    piece = blank(block, cut)
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    _, arm = openings(cut, v["x"], y, v["back"])
    depth = cut.front + (cut.back - cut.front) * v["back"]
    rounded = (2.91 - 0.38 * v["back"]) * (np.hypot(x, 40) - 40) - depth - y
    v["neck"] = np.maximum(rounded * 0.36, x - cut.inside)
    v["arm"] = np.maximum(arm, np.minimum(-y - 168, 214 - x))
    v["free"] = y + cut.drop
    for field in ("neck", "arm", "free"):
        piece.cut(v[field], SKIN)
    for field in ("neck", "arm", "free"):
        piece.binding(v[field], 3, STITCH)
    for drop in (217, 240):
        piece.seam(v["y"] + drop, 3, STITCH)
    x, _, z = v["untucked"].T
    angle = np.arctan2(x, -z - 0.032)
    fall = fade(235, cut.drop + 12, -v["y"])
    gather = np.cos(13 * angle + 0.45 * fall + 0.63 * np.sin(3 * angle))
    radius = fall * (0.034 - 0.013 * np.sin(angle)**2 + 0.012 * gather)
    v["outer"][:, 0] += radius * np.sin(angle)
    v["outer"][:, 2] -= radius * np.cos(angle)
    v["outer"][:, 1] += fall * (0.0025 * gather + 0.005 * np.sin(angle)**2)
    shell = openings_and_hem(piece, block.model, tilt=np.deg2rad(54))
    shell.fall *= fade(240, cut.drop, -v["y"])[:, None]
    finish(block, "Frill", piece, shell)


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    biker(block)
    lace(block)
    race(block)
    jacket.hoodie(block)
    frill(block)
    pack(model.library)
    path = output / f"street-tops-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(model.library.document['meshes'])} parts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
