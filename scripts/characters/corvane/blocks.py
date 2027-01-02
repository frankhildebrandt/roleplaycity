"""Export only the shared upper block, waistband samples and detachable notions for the native tailor."""

from pathlib import Path
import struct
import sys

import numpy as np

sys.path[0] = str(Path(__file__).resolve().parents[1])
from coats.notions import Panel
from corvane.build import HEIGHTS
from corvane.crops import CROPS
from corvane.workroom import Workroom
from gltf import normals
from hansekontor.base import fitted
from hansekontor.pattern import fall
from layers_mesh import Model, relax
from source import OUTPUT
from tops.halters import nape
from tops.sewing import sew
from tops.tailor import hip_weights
from underwear.mannequin import BUST_TARGETS, fit_torso
from underwear.panels import BAND, STITCH


def rows(file, data, dtype="<f8"):
    file.write(struct.pack("<I", len(data)))
    file.write(np.asarray(data, dtype).tobytes())


def attributes(values, model, bones, bust=()):
    return np.column_stack((values["points"], *(values[key] for key in (*model.deltas, *bust)),
                            values["weights"][:, bones]))


def block_file(room, body):
    block, model = room.block, room.model
    fit_torso(block)
    piece = block.piece(block.values["points"][block.faces, 1].mean(axis=1) > block.hip - 0.115)
    v = piece.values
    v["x"] = piece.points[:, 0] * 175 / block.width
    hip_weights(piece, block)
    bones = np.flatnonzero(v["weights"].any(axis=0))
    arms = [i for i, name in enumerate(model.joints) if name.startswith(("upperarm", "lowerarm", "hand"))]
    outward = relax(v["normal"], piece.faces, 5)
    assert list(model.deltas) == ["build-decr", "fitness-decr", "build-incr", "fitness-incr"]
    bust = BUST_TARGETS if body == "female" else ()
    with (OUTPUT / f"block-{body}.bin").open("wb") as file:
        file.write(b"RPC2" if body == "female" else b"RPC1")
        rows(file, bones, "u1")
        rows(file, [model.joints[key] for key in ("pelvis", "upperarm_r", "lowerarm_r", "hand_r")])
        rows(file, np.column_stack((attributes(v, model, bones, bust), v["normal"], outward, v["weights"][:, arms].sum(1))))
        rows(file, piece.faces, "<u2")
        rows(file, piece.uv)
        pattern = room.waists
        rows(file, np.column_stack((pattern.upper["points"], *(pattern.upper[k] for k in model.deltas),
                                    pattern.upper["backEase"])))
        for ring in pattern.belts.values():
            rows(file, attributes(ring, model, bones))
    return bones


def notions(room, body, bones, shirt):
    """Use the original surface as a placement jig. Discard all its triangles and all turned edges."""
    cut = shirt.cut
    piece = fitted(room.block, cut, free_hem=True)
    fall(piece, shirt, room.block.hip)
    for edge, width, role in (("neck", cut.binding, BAND), ("arm", shirt.cuff, BAND), ("hem", cut.hem, STITCH)):
        if width:
            piece.binding(piece.values[edge], width, role)
    shirt.shape(piece)
    shell = sew(piece, room.model, cut)
    start, first = shell.count, len(shell.faces)
    shirt.detail(Panel(shell, room.shoulder), Panel(shell, room.shoulder, back=True))
    if cut.style.startswith("halter_"):
        nape(shell, piece, room.shoulder)
    if start == shell.count:
        return
    faces = np.vstack(shell.faces[first:]) - start
    assert faces.min() >= 0
    data = np.vstack(shell.rows)[start:]
    smooth = normals(np.vstack(shell.rows)[:, :3], np.vstack(shell.faces + 3 * shell.outside))[start:]
    roles = np.vstack(shell.trim[first:])[:, 0]
    start_weights = 3 * (1 + len(room.model.deltas) + (len(BUST_TARGETS) if body == "female" else 0))
    with (OUTPUT / f"notions-{cut.style}-{body}.bin").open("wb") as file:
        file.write(b"RPC2" if body == "female" else b"RPC1")
        samples = np.column_stack((data[:, :start_weights], data[:, start_weights + bones], smooth))
        rows(file, samples, "<f8" if body == "female" else "<f4")
        rows(file, np.column_stack((faces, roles)), "<u2")


if __name__ == "__main__":
    for body, height in HEIGHTS.items():
        room = Workroom(Model(body, height))
        bones = block_file(room, body)
        print(body, len(bones), flush=True)
        for shirt in CROPS.values():
            notions(room, body, bones, shirt)
