"""Knit an oversized pullover that slips off one shoulder over a white halter."""

import argparse
from dataclasses import replace
from pathlib import Path
import sys

import numpy as np
from scipy.interpolate import PchipInterpolator

if __name__ == "__main__":
    sys.path[0] = str(Path(__file__).resolve().parents[1])

import layers_drape
from bottoms.insets import split
from complexion import fade
from dresses.contour import contour
from dresses.cuts import Cut
from dresses.lining import hemline
from dresses.pack import compact
from dresses.shell import loops
from dresses.skirt import Skirt
from layers_mesh import Model, boundary, relax
from source import OUTPUT
from street.halter import bandeau, straps
from street.wrinkles import Fold, Tube, displace, refine
from tops.edges import open_rim
from tops.sewing import surface
from tops.tailor import cuff
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import BAND, LEGS, SKIN


# The unrippled skirt still needs a column every centimetre to carry the slanted folds.
PULLOVER = Cut("mandarin", "bias", 1.96, 0.771, 0.205, 20, 0, ease=0.019)
CUFF, COLLAR = 64, 22

# Depth of the neckline below the shoulder joint, from the covered to the bare arm.
ACROSS = [-0.30, -0.118, -0.085, -0.040, 0.010, 0.060, 0.110, 0.160, 0.215, 0.300]
FRONT = PchipInterpolator(ACROSS, [-0.30, -0.075, 0.032, 0.108, 0.144, 0.142, 0.107, 0.075, 0.069, 0.078])
BACK = PchipInterpolator(ACROSS, [-0.30, -0.075, 0.010, 0.064, 0.094, 0.099, 0.090, 0.073, 0.069, 0.078])

BODY = (
    Fold(0.275, -0.70, -0.045, 1.15, 0.034, 0.010),
    Fold(0.365, 0.62, -0.062, 1.35, 0.034, 0.017),
    Fold(0.420, -0.95, 0.050, 1.05, 0.032, 0.015),
    Fold(0.452, 0.75, -0.055, 1.30, 0.032, 0.018),
    Fold(0.505, -0.35, 0.042, 1.30, 0.032, 0.016),
    Fold(0.550, 0.95, -0.040, 1.00, 0.028, 0.015),
    Fold(0.300, 2.70, 0.050, 1.05, 0.036, 0.012),
    Fold(0.385, -2.55, -0.055, 1.15, 0.036, 0.016),
    Fold(0.455, 2.75, 0.050, 1.25, 0.034, 0.017),
    Fold(0.530, -2.75, -0.040, 1.15, 0.030, 0.015),
)

# Measured from the shoulder joint. The folds crowd together above the cuff.
SLEEVE = (
    Fold(0.130, 0.90, 0.030, 1.60, 0.034, 0.012),
    Fold(0.195, -0.95, 0.034, 1.55, 0.032, 0.018),
    Fold(0.240, 1.55, -0.032, 1.55, 0.030, 0.014),
    Fold(0.300, -0.30, 0.030, 1.75, 0.027, 0.021),
    Fold(0.345, 2.25, -0.026, 1.70, 0.025, 0.020),
    Fold(0.385, 0.40, 0.024, 1.90, 0.023, 0.016),
)


def pattern(block):
    """Measure every edge in millimetres. The collar stays above both armpits."""
    model = block.model
    waist = model.joints["spine_02"][1]
    high = block.values["points"][block.faces, 1].mean(axis=1) > waist - 0.055
    piece = block.piece(high | block.arms)
    x, y, z = piece.points.T
    drop = block.shoulder - y
    u = np.clip(x * 0.164 / block.width, ACROSS[0], ACROSS[-1])
    front, back = FRONT(u), BACK(u)
    v = piece.values
    v["neck"] = 1000 * (drop - front - (back - front) * fade(-0.075, 0.045, z))
    v["halter"] = 1000 * np.minimum(drop - 0.081 - 0.024 * fade(-0.057, 0.04, z), 0.158 - abs(u))
    v["wrist"] = np.maximum(cuff(piece.points, model.joints, PULLOVER.sleeve), 249 - 1000 * abs(x))
    v["hem"] = 1000 * np.maximum(y - waist, abs(x) - 0.262)
    return piece


def ease(block, piece):
    """Hang the body from the bust and fill the sleeves, keeping the ribbed edges close."""
    v = piece.values
    x, y, _ = piece.points.T
    drop = block.shoulder - y
    arm = fade(0.88, 1.32, abs(x) / block.width)
    body = 0.012 + 0.014 * fade(0.10, 0.24, drop) + 0.020 * fade(0.20, 0.32, drop)
    blouse = fade(CUFF, CUFF + 24, v["wrist"])
    sleeve = 0.0135 + 0.017 * blouse * fade(0.42, 0.20, 0.001 * v["wrist"])
    room = body + (sleeve - body) * arm
    collar = fade(-2, COLLAR + 38, v["neck"])
    room = 0.007 + collar * (room - 0.007) + 0.003 * fade(COLLAR + 3, COLLAR - 2, v["neck"])
    pit = np.hypot(abs(x) - block.width, drop - 0.10)
    room *= 1 - 0.45 * fade(0.075, 0.025, pit)
    smooth = relax(v["normal"], piece.faces, 6)
    v["outer"] = piece.points + room[:, None] * smooth
    v["outer"][:, 1] = y + arm * (v["outer"][:, 1] - y)
    cloth = piece.faces[piece.material >= 0]
    inner = np.setdiff1d(np.flatnonzero(pit < 0.10), boundary(cloth))
    v["outer"] = relax(v["outer"], cloth, 14, np.intersect1d(inner, cloth))
    limbs = np.intersect1d(np.flatnonzero((v["neck"] > COLLAR + 20) & (v["wrist"] > CUFF)), cloth)
    for name in block.model.deltas:
        v[name] = relax(v[name], cloth, 8, limbs)


def bodice(block):
    """Cut the knit, subdivide it for the folds and turn both cuffs and the collar inside."""
    piece = pattern(block)
    v, model = piece.values, block.model
    piece.cut(v["neck"], SKIN)
    piece.cut(v["wrist"], SKIN)
    piece.cut(v["hem"], LEGS)
    refine(piece, 0.012)
    for distance in (CUFF + 4, CUFF + 8, CUFF + 13, CUFF + 20, CUFF + 28):
        split(piece, v["wrist"] - distance)
    v["neck"][abs(v["neck"] - COLLAR) < 0.9] = COLLAR
    piece.binding(v["neck"], COLLAR, BAND)
    piece.binding(v["wrist"], CUFF, BAND)
    ease(block, piece)
    shell = surface(piece, model)
    belt = None
    for ring in loops(shell.faces[0]):
        if abs(v["hem"][ring]).max() < 1:
            belt = ring
        elif abs(v["wrist"][ring]).max() < 3:
            open_rim(shell, piece, ring, 0.003, BAND, lining=BAND, movable=False)
            axis = layers_drape.inward_axis(shell.rows[0][ring, :3])
            layers_drape.release(shell, piece, ring, axis, lining=0.004)
        else:
            open_rim(shell, piece, ring, 0.004, BAND, lining=BAND, movable=False)
    assert belt is not None
    shell.rows[0][belt, 1] = model.joints["spine_02"][1]
    return shell, belt


def gathered_hem(model, shell, belt):
    """Let the body sag over a taut ribbed band at the top of the thighs."""
    skirt = Skirt(model, PULLOVER, shell.rows[0][belt])
    band = 0.052
    # Height above the hem, extra radius and how far the cloth hangs below its own seam.
    blouse = [(0.116, 0.019, 0.006), (0.102, 0.022, 0.012), (0.088, 0.024, 0.019), (0.076, 0.023, 0.024),
              (0.067, 0.018, 0.026), (0.060, 0.010, 0.020), (0.055, 0.003, 0.008), (band, 0, 0)]
    upper = np.linspace(0.010, skirt.length - 0.130, 26)
    profile = [(drop, 0.019 * fade(0.005, 0.10, drop), 0.006 * fade(0.16, 0.24, drop), 0) for drop in upper]
    profile += [(skirt.length - above, out, sag, 0) for above, out, sag in blouse]
    profile += [(skirt.length - above, 0, 0, BAND) for above in (0.049, 0.035, 0.020, 0.006, 0)]
    a, previous = skirt.angle, None
    for drop, out, sag, role in profile:
        row = skirt.ring(drop)
        uneven = 1 + 0.28 * np.sin(2 * a + 0.6) + 0.20 * np.sin(5 * a - 0.4)
        row[:, 0] += np.sin(a) * out * uneven
        row[:, 2] -= np.cos(a) * out * uneven
        row[:, 1] -= sag * uneven
        contour(model).clear(row[:, :3])
        ids = shell.add(row)
        if previous is None:
            shell.sew(belt, ids[::-1])
        else:
            shell.band(previous, ids, role)
        previous = ids
    hemline(shell, previous, support_lap=True)


def blend(model, shell):
    """Even out the seam at the waist between the tailored bodice and the hanging skirt."""
    rows = np.vstack(shell.rows)
    x, y, _ = rows[:, :3].T
    seam = (abs(y - model.joints["spine_02"][1]) < 0.045) & (abs(x) < 0.22)
    faces = np.vstack(shell.faces)
    ids = np.intersect1d(np.flatnonzero(seam), faces)
    rows[:, :3] = relax(rows[:, :3], faces, 24, ids)
    shell.rows = [rows]


def wrinkle(block, shell):
    """Run the same folds across every seam. The collar, cuffs and lower band stay taut."""
    model = block.model
    joints = list(model.joints)
    bones = [joints.index(f"{bone}_{side}") for bone in ("upperarm", "lowerarm") for side in "lr"]
    hem = model.joints["thigh_r"][1] * PULLOVER.hem
    body = Tube([(0, block.shoulder, -0.02), (0, hem, -0.02)], 1)
    rows, = shell.rows
    points = rows[:, :3].copy()
    x, y, _ = points.T
    arm = fade(0.35, 0.95, rows[:, 15:][:, bones].sum(axis=1)) * fade(0.14, 0.20, abs(x))
    torso = (1 - arm) * fade(hem + 0.070, hem + 0.125, y) * fade(0.20, 0.28, block.shoulder - y)
    above = cuff(points, model.joints, PULLOVER.sleeve) - CUFF
    loose = arm * fade(0, 34, above)
    sink = 0.017 * arm * fade(1, 12, above) * fade(46, 13, above)
    rows[:, :3] = displace(points, body, BODY, torso)
    for side, sign in (("r", 1), ("l", -1)):
        line = [model.joints[f"{bone}_{side}"] for bone in ("upperarm", "lowerarm", "hand")]
        folds = SLEEVE if sign > 0 else [replace(f, along=f.along + 0.012, around=f.around + 0.7) for f in SLEEVE]
        chosen = (loose + sink > 0) & (x * sign > 0)
        rows[chosen, :3] = displace(rows[chosen, :3], Tube(line, sign), folds, loose[chosen],
                                    sink[chosen])
    faces = np.vstack(shell.faces)
    rows[:, :3] = relax(rows[:, :3], faces, 2, np.intersect1d(np.flatnonzero(loose > 0.3), faces))


def body_skin(block):
    """Keep the painted skin a short way under the collar and cuffs, but not behind the halter."""
    piece = pattern(block)
    v = piece.values
    chest = np.maximum(v["neck"] - 34, v["halter"] - 6)
    piece.cut(np.minimum(chest, v["wrist"] - 52), SKIN)
    skin(piece, block.model, "dressTrimMandarin")


def bake(gender, height, output):
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    block = Block(model)
    shell, belt = bodice(block)
    gathered_hem(model, shell, belt)
    blend(model, shell)
    wrinkle(block, shell)
    body_skin(block)
    bandeau(shell, pattern(block), model)
    straps(shell, block)
    shell.export(model, "dressMandarin", draped=True)
    compact(model.library)
    path = output / f"street-mandarin-{gender}.glb"
    model.library.save(path)
    print(f"{path}: {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
