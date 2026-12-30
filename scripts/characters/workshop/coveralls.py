"""Fit the closed Werksiel suits from the original neck and wrist seams to the ankle."""

import numpy as np

import layers_drape
from bottoms.pattern import Pattern
from bottoms.sewing import cuffs, fold_thickness
from complexion import fade
from costumes.block import Block, openings
from costumes.cuts import Cut
from costumes.fabric import ACCENT, BAND, STITCH, Suit
from costumes.pack import fabric_uvs
from dresses.bodice import neckline, sleeve
from dresses.shell import packed
from gltf import normals
from layers_sport import cover, stitch, tailor
from underwear.block import Block as LegBlock
from underwear.panels import Panels, SKIN

from . import uniforms


CUTS = {
    20: (Cut(uniforms.deck, "high", 1.78, 0.099, 0.023, 0.008, 0), (115, 106, 98, 91, 86)),
    21: (Cut(uniforms.mechanic, "shirt", 0.71, 0.115, 0.017, 0.003, 0), (108, 97, 88, 78, 74)),
    22: (Cut(uniforms.service, "round", 0.46, 0.130, 0.010, 0, 0), (96, 83, 73, 67, 55)),
    23: (Cut(uniforms.club, "vee", 0, 0.081, 0.006, 0, 0), (97, 87, 83, 91, 105)),
}


def binding_distance(points, edges):
    """Measure from the smoothed skin seam, including the bridge to the fitted helper."""
    distance = np.ones(len(points))
    for edge in edges:
        for start, end in zip(points[edge], points[np.roll(edge, -1)]):
            axis = end - start
            t = ((points - start) @ axis / (axis @ axis)).clip(0, 1)
            distance = np.minimum(distance, np.linalg.norm(points - start - t[:, None] * axis, axis=1))
    return 1000 * distance


def foundation(block, cut, number):
    """Join the upper skin openings and leave room for the independent ankle meshes."""
    model = block.model
    cuff = sleeve(model, cut)
    hem = model.points[:, 1] - block.hip * cut.hem
    upper = np.maximum(block.minimum, np.minimum(neckline(model, cut.neck), cuff))
    covered = cover(model.faces, block.region, upper)
    exposed = block.region & ~covered & (model.points[model.faces, 1].mean(axis=1) > block.hip)
    fabric = block.helper[(upper[block.helper].mean(axis=1) > 0.008)
                          & (model.points[block.helper, 1].mean(axis=1) > 0.085)]
    edges = openings(model.points, model.faces[covered])[:3]
    borders = openings(model.points, fabric)[:3]
    points = model.points.copy()
    ids = np.unique(fabric)
    points[ids] += block.outward[ids] * block.shape(cut, cuff, hem)[ids, None]
    cloth = np.vstack((fabric, *[list(stitch(points, a, b)) for a, b in zip(borders, edges)]))
    joined = np.vstack((model.faces[exposed], cloth))
    values = tailor(packed(points, model.deltas, model.weights), joined, np.unique(cloth),
                    [(edge, False) for edge in edges])
    smooth = normals(values[:, :3], np.vstack((model.faces[~covered], cloth)))
    shapes = {key: values[:, 3*i:3*i+3] for i, key in enumerate(model.deltas, 1)}
    model.skin(f"costumeTrim{number}", exposed, values[:, :3], smooth, weights=values[:, 15:], **shapes)
    piece = Panels(cloth, np.zeros((*cloth.shape, 2)), {
        "points": values[:, :3], "rig": values[:, 3:], "cuff": cuff * 1000,
    })
    neck, left, right, *_ = openings(piece.points, piece.faces)
    piece.values["neck"] = binding_distance(piece.points, [neck])
    piece.values["arm"] = binding_distance(piece.points, [left, right])
    return piece


def leg_shape(piece, pattern, radii, style):
    """Keep the original calf profile at the new length to measure the spare cloth at the ankle."""
    x, y, z = piece.points.T
    y -= 0.066 * fade(0.25, 0.12, y)
    piece.values["untucked"] = piece.points.copy()
    depth = (pattern.hip - y) / pattern.scale
    cx, cz = pattern.axis(depth)
    angle = np.arctan2(abs(x) - cx, cz - z)
    radius = np.interp(depth, (145, 280, 440, 630, 855), radii)
    if style == "club":
        radius += 7 * np.exp(-(np.sin(angle) / 0.21)**2)
    else:
        radius += 5 * np.sin(angle * 5 + depth * 0.013) * np.exp(-((depth - 505) / 196)**2)
    dx = radius * np.sin(angle)
    dx = np.maximum(dx, 6 - cx * 1000)
    blend = fade(97, 255, depth)
    x += blend * (np.sign(x) * (cx + dx * 0.001) - x)
    z += blend * (cz - radius * np.cos(angle) * 0.001 - z)
    piece.values.update(depth=depth, arc=abs(angle))


def inlays(piece, block, cut):
    """Cut the yokes, facings and reflectors into the cloth with no raised seam geometry."""
    v = piece.values
    v["hem"] = 1000 * (piece.points[:, 1] - block.hip * cut.hem)
    piece.cut(v["hem"], SKIN)
    piece.binding(v["hem"], 12, STITCH)
    piece.binding(v["neck"], 10, ACCENT if cut.style == "club" else STITCH)
    piece.binding(v["arm"], 20 if cut.sleeve else 7, BAND)
    x, y, _ = piece.points.T
    v["waist"] = 1000 * (y - block.waist)
    v["yoke"] = 1000 * (block.shoulder - y - 0.074 - 0.073 * abs(x))
    if cut.style == "deck":
        piece.seam(v["yoke"], 47, ACCENT)
        piece.seam(v["cuff"] - 128, 45, ACCENT)
        for depth in (636, 722):
            piece.seam(v["depth"] - depth, 45, ACCENT)
        piece.seam(v["waist"] - 18, 40, STITCH)
    elif cut.style == "mechanic":
        piece.cut(v["yoke"], ACCENT)
        piece.seam(v["yoke"] - 11, 6, BAND)
        piece.seam(v["waist"], 48, STITCH)
        knee = np.maximum(abs(v["depth"] - 450) - 87, (v["arc"] - 1.23) * 74)
        piece.cut(knee, ACCENT)
    elif cut.style == "service":
        piece.cut(1000 * (0.117 - abs(x) + np.maximum(0, block.hip - y) * 0.58), ACCENT)
        piece.seam(v["waist"] - 7, 25, BAND)
    elif cut.style == "club":
        piece.seam(v["waist"] - 38, 63, ACCENT)
        piece.seam(v["waist"] - 8, 6, BAND)


def assemble(piece, pattern, block, cut, number):
    """Turn a narrow facing up each leg, leaving the full opening clear for footwear."""
    shell = Suit()
    shell.add(np.column_stack((piece.points, piece.values["rig"])))
    keep = piece.material >= 0
    shell.panel(piece.faces[keep], piece.material[keep, None])
    edges = openings(piece.points, shell.faces[0])[3:]
    cuffs(shell, edges, piece.values["hem"], "utility", folded=True, lining=0)
    layers_drape.release(shell, piece, np.concatenate(edges), stiffness=fold_thickness("utility") / 0.0015)
    cut.decorate(shell, pattern, block)
    shell.save(block.model, number)


def bake(model):
    """Export a one-piece suit with ordinary footwear, an upper skin trim and one accent dye."""
    block, pattern = Block(model), Pattern(LegBlock(model))
    for number, (cut, radii) in CUTS.items():
        piece = foundation(block, cut, number)
        leg_shape(piece, pattern, radii, cut.style)
        inlays(piece, block, cut)
        assemble(piece, pattern, block, cut, number)
    fabric_uvs(model.library)
