"""Bake the independently wearable clothing layers from the pinned CC0 inputs."""

import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np

from bake import AGES, WORK
from complexion import fade
from features import SKINS
from garments import dense, ease_seat
from garments_fit import trousers
from gltf import normals
from layers_feet import legs
from layers_mesh import Model, Patch, boundary, relax
from layers_shoes import shoes
from layers_sport import available, sport
from source import OUTPUT, PACK, Garment


def band(rings, waist=False):
    """Sweep the fold about the waist or around each leg separately."""
    def profile(points, uv, _):
        centre = np.zeros_like(points)
        if waist:
            centre[:, 2] = -0.03
        else:
            for sign in (-1, 1):
                side = sign * points[:, 0] > 0
                centre[side] = points[side].mean(axis=0)
        centre[:, 1] = points[:, 1]
        for rise, width in rings:
            yield centre + (points - centre) * width + [0, rise, 0], uv + rise

    return profile


def fit_hem(piece, ends, model, height):
    """Keep the hem outside the thigh and move it with the same build and fitness offsets."""
    skin = np.unique(model.faces)
    section = skin[abs(model.points[skin, 1] - height) < 0.023]
    for sign in (-1, 1):
        ids = ends[sign * piece.points[ends[:, 0], 0] > 0, 0]
        thigh = section[sign * model.points[section, 0] > 0]
        direction = piece.points[ids] - piece.points[ids].mean(axis=0)
        direction /= np.linalg.norm(direction, axis=1)[:, None]
        near = thigh[np.argmax(model.points[thigh] @ direction.T, axis=0)]
        distance = np.sum((model.points[near] - piece.points[ids]) * direction, axis=1)
        piece.points[ids] += np.maximum(0, distance + 0.007)[:, None] * direction
        for key, delta in piece.shapes.items():
            delta[ids] = model.deltas[key][near]


def fit_seat(model, hem):
    """Keep the original joint order and both rolled hems when easing the packed shorts weights."""
    library = model.library
    mesh = next(item for item in library.document["meshes"] if item["name"] == "shorts")
    attrs = mesh["primitives"][0]["attributes"]

    def attribute(key):
        return dense(library.document, library.binary, attrs[key])

    points = attribute("POSITION")
    rows = np.flatnonzero(points[:, 1] > np.float32(hem))
    ease_seat(points, model.joints, rows, attribute("JOINTS_0"), attribute("WEIGHTS_0"), short=True)


def shorts(model):
    """Tailor the denim template, keeping its single continuous seat and both leg loops."""
    cloth = Garment("clothes/male_casualsuit05")
    base = cloth.fit(model.adult)
    points = model.convert(base)
    faces, uv = cloth.mesh.triangles.transpose(2, 0, 1)
    denim = cloth.fabric(points, False)[uv[:, 0], 0] > 0
    points = trousers(2, points, model.joints)["POSITION"]
    above = cloth.mesh.positions[faces, 1].mean(axis=1) > -1.5
    deltas = {key: (cloth.fit(model.adult + change) - base) * model.scale for key, change in model.shapes.items()}
    piece = Patch(faces[denim & above], points, cloth.transfer(model.weights), deltas)
    hip = model.joints["thigh_r"][1]
    hem = 0.707 * hip
    edges = boundary(piece.faces)
    high = piece.points[edges[:, 0], 1] > hip
    belt, ends = edges[high], edges[~high]
    assert len(belt) == 26 and len(ends) == 36
    y = piece.points[:, 1]
    y += 0.016 * fade(hem + 0.07, hem, y)
    y[ends] = hem
    y -= 0.032 * fade(hip - 0.025, hip + 0.090, y)
    fit_hem(piece, ends, model, hem)
    piece.uv[:, 0] = y - y[belt].max() - 0.01
    piece.uv[belt, 0] = 0
    piece.uv[:, 1] = y - hem
    top = piece.extend(belt, band([(0.003, 1.01), (0.031, 0.91), (0.034, 0.88), (0.032, 0.71)], waist=True))
    piece.extend(ends, band([(-0.002, 1.015), (-0.012, 1.015), (-0.014, 0.99), (-0.001, 0.96)]))
    piece.close(top)
    assert len(boundary(piece.faces)) == len(ends)
    lift = fade(hip * 0.88, hem, piece.points[:, 1])
    piece.shapes["short"] = lift[:, None] * [0, 0.018, 0]
    piece.export(model, "shorts")
    fit_seat(model, hem)
    return hem


def gloves(model):
    """Offset each finger along its own skin normal and finish the wrists with a turned cuff."""
    points = model.points.copy()
    points[:, 0] = abs(points[:, 0])
    wrist = model.joints["hand_r"]
    arm = wrist - model.joints["lowerarm_r"]
    length = np.linalg.norm(arm)
    arm /= length
    along = (points - wrist) @ arm
    below = along[model.faces].mean(axis=1) > -0.122 * length
    faces = model.faces[below & (points[model.faces, 0].min(axis=1) > 0.31)]
    piece = Patch(faces, model.points, model.weights, model.deltas)
    outward = relax(normals(model.points, model.faces)[piece.ids], piece.faces, 4)
    outward /= np.linalg.norm(outward, axis=1)[:, None]
    piece.points += 0.003 * outward
    across = model.joints["index_01_r"] - model.joints["pinky_01_r"]
    across -= arm * np.dot(across, arm)
    across /= np.linalg.norm(across)
    piece.uv[:, 0] = (points[piece.ids] - wrist) @ across
    piece.uv[:, 1] = along[piece.ids]
    edge = boundary(piece.faces)
    assert len(edge) == 40
    piece.uv[edge, 1] = -0.03

    def cuff(ring, uv, _):
        axis = np.tile(arm, (len(ring), 1))
        axis[:, 0] *= np.sign(ring[:, 0])
        radial = outward[np.unique(edge)]
        for width, offset in ((0.002, -0.002), (0.002, -0.017), (-0.005, -0.017)):
            yield ring + radial * width + axis * offset, uv + [0, offset]

    piece.extend(edge, cuff)
    piece.export(model, "gloves")


def textures(model, shins):
    """Keep only the UV islands used by exposed layer triangles, with the usual mip padding."""
    sample = 1120 + 75*2048 if model.gender == "male" else 738 + 1727*2048
    upper = model.points[model.faces, 1].mean(axis=1) > model.joints["pelvis"][1] + 0.150
    exposed = model.exposed | (available(model, shins) & upper)
    corners = model.body.triangles[exposed, :, 1]
    with TemporaryDirectory() as directory:
        mask = Path(directory) / "exposed.uv"
        model.body.uv[corners].astype("<f4").tofile(mask)
        for i, tone in enumerate(SKINS, 1):
            for j, age in enumerate(AGES, 1):
                source = next((PACK / f"skins/{age}_{tone}_{model.gender}").glob("*.png"))
                dest = OUTPUT / f"layers-{model.gender}{i}{j}.jpg"
                subprocess.run([WORK / "texture", source, dest, "2048", mask, str(sample)], check=True)


def bake(gender, height):
    model = Model(gender, height)
    hem = shorts(model)
    shins = legs(model, hem)
    gloves(model)
    shoes(model)
    sport(model, shins)
    model.library.save(OUTPUT / f"layers-{gender}.glb")
    if "--meshes-only" not in sys.argv:
        textures(model, shins)


if __name__ == "__main__":
    bake("male", 1.81)
    bake("female", 1.70)
