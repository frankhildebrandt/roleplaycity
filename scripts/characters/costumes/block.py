"""Cut a single opaque garment from neckline to trouser cuffs, including the crotch."""

import numpy as np

from complexion import fade
from dresses import cuffs
from dresses.bodice import neckline, sleeve
from dresses.shell import loops, packed
from gltf import normals
from layers_sport import available, cover, straps, tailor
from source import DATA, Mesh
from tops.tailor import folds
from underwear.panels import Panels

from .fabric import ACCENT, BAND, PRINT, Suit


def openings(points, faces):
    """Match neck, arms and legs by height and side, even on a sleeveless cut."""
    edges = list(loops(faces))
    edges.sort(key=lambda r: points[r, 1].mean())
    leg_l, leg_r = sorted(edges[:2], key=lambda r: points[r, 0].mean())
    left, neck, right = sorted(edges[2:], key=lambda r: points[r, 0].mean())
    return neck, left, right, leg_l, leg_r


def panels(cloth, values, cut, waist, model, free):
    """Interpolate colour changes through triangles so belts and sleeves have clean edges."""
    data = {"points": values[:, :3], "rig": values[:, 3:]}
    if free:
        data["rest"] = model.points
    piece = Panels(cloth, np.zeros((*cloth.shape, 2)), data)
    x, y, z = piece.points.T
    if cut.style == "jester":
        piece.cut(1000 * x, ACCENT)
        piece.cut(1000 * (piece.points[:, 1] - waist), BAND)
        piece.cut(1000 * (piece.points[:, 1] - waist), PRINT, ACCENT)
        piece.material[piece.material == BAND] = ACCENT
    elif cut.style in ("sailor", "pirate", "clock", "fjord", "stars", "owl"):
        piece.cut(1000 * np.maximum(y - waist, abs(x) - 0.28), ACCENT)
    elif cut.style == "pumpkin":
        scallop = 0.012 * np.cos(9 * np.arctan2(x, -z - 0.02))
        piece.cut(1000 * np.minimum(y - waist + 0.172 + scallop, 0.226 - abs(x)), ACCENT)
    elif cut.style in ("forest", "bloom", "moth"):
        piece.cut(1000 * (abs(y - waist) - 0.029), ACCENT)
    elif cut.style in ("raven", "aurora", "dragon"):
        span = 0.041 if cut.style == "raven" else 0.095
        width = 0.045 + span * fade(waist, waist + 0.32, y)
        piece.cut(1000 * (abs(x) - width + 2 * np.maximum(waist - y, 0)), ACCENT)
    elif cut.style == "reef":
        piece.cut(1000 * (y - waist + 0.04 - 0.50 * x), ACCENT)
    shell = Suit()
    shell.add(np.column_stack((piece.points, piece.values["rig"])))
    shell.panel(piece.faces, piece.material[:, None])
    edges = openings(piece.points, shell.faces[0])
    if free:
        cuffs.turn(shell, edges, free, model, cut, piece.values["rest"])
    return shell, edges


class Block:
    def __init__(self, model):
        self.model = model
        self.helper = Mesh(DATA / "3dobjs/base.obj", "helper-tights").triangles[:, :, 0]
        self.outward = normals(model.points, self.helper)
        self.region = available(model, model.points[model.faces, 1].mean(axis=1) >= 0.20)
        self.hip = model.joints["thigh_r"][1]
        self.waist = model.joints["spine_02"][1] - 0.043
        width, self.shoulder, _ = model.joints["upperarm_r"]
        x, y, z = model.points.T
        self.minimum = np.maximum(straps(abs(x), y - self.shoulder, z, width),
                                  np.minimum(0.27 - abs(x), self.hip + 0.15 - y))

    def shape(self, cut, cuff, hem):
        """Gather volume above a cuff or open bell sleeves and flared trousers at the bottom."""
        x, y, _ = self.model.points.T
        armpit = np.hypot(abs(x) - self.model.joints["upperarm_r"][0], y - self.shoulder + 0.09)
        ease = 0.006 + (cut.ease - 0.006) * fade(0.043, 0.12, armpit)
        rise = 0 if cut.style == "stars" else 0.077
        ease += cut.puff * np.exp(-((cuff - rise) / 0.071)**2)
        rise = 0 if cut.style in ("sailor", "reef", "aurora") else 0.092
        legs = 0.006 + cut.flare * np.exp(-((hem - rise) / 0.128)**2)
        ease += (legs - ease) * fade(self.waist, self.hip - 0.098, y)
        ease *= 0.23 + 0.77 * fade(0.007, 0.068, abs(x) + np.maximum(0, y - self.hip))
        return ease

    def lantern(self, values):
        """Sculpt the lobes after seam smoothing so the pumpkin keeps its grooves."""
        x, y, z = values[:, :3].T
        angle = np.arctan2(x, -z - 0.025)
        t = (self.waist + 0.267 - y) / 0.452
        volume = np.sin(np.pi * np.clip(t, 0, 1))**0.72
        fold = 0.017 * volume * np.cos(10 * angle)
        radius = 0.165 + 0.047 * volume + fold
        depth = 0.111 + 0.125 * volume + fold
        blend = fade(0, 0.13, t) * fade(1, 0.84, t) * fade(0.285, 0.193, abs(x))
        x += blend * (radius * np.sin(angle) - x)
        z += blend * (-0.025 - depth * np.cos(angle) - z)

    def sew(self, cut, number):
        """Keep fitted seams welded and extend the skin into the flared sleeves or trousers."""
        model = self.model
        cuff = sleeve(model, cut)
        hem = model.points[:, 1] - self.hip * cut.hem
        upper = np.maximum(self.minimum, np.minimum(neckline(model, cut.neck), cuff))
        distance = np.minimum(upper, hem)
        free, under = (), distance
        if cut.style == "stars":
            free, under = (1, 2), np.minimum(distance, cuff - 0.085)
        if cut.style in ("sailor", "reef", "aurora"):
            free, under = (3, 4), np.minimum(distance, hem - 0.085)
        covered = cover(model.faces, self.region, under)
        exposed = self.region & ~covered
        fabric = self.helper[distance[self.helper].mean(axis=1) > 0.008]
        edges = openings(model.points, model.faces[covered])
        borders = openings(model.points, fabric)
        points = model.points.copy()
        ids = np.unique(fabric)
        ease = self.shape(cut, cuff, hem)
        if cut.style == "stars":
            wave = folds(model.points, model, cut.sleeve, cuff * 1000)
            ease += (0.009 * wave - 0.006) * fade(0.138, 0, cuff)
        points[ids] += self.outward[ids] * ease[ids, None]
        cloth, edges = cuffs.seams(points, fabric, borders, edges, free)
        joined = np.vstack((model.faces[exposed], cloth))
        rings = [(edge, i >= 3) for i, edge in enumerate(edges)]
        values = tailor(packed(points, model.deltas, model.weights), joined, np.unique(cloth), rings)
        if cut.style == "pumpkin":
            self.lantern(values)
        smooth = normals(values[:, :3], np.vstack((model.faces[~covered], cloth)))
        legs = model.points[model.faces, 1].mean(axis=1) < self.hip
        shapes = {key: values[:, 3*i:3*i+3] for i, key in enumerate(model.deltas, 1)}
        for part, region in (("Trim", ~legs), ("Legs", legs)):
            model.skin(f"costume{part}{number}", exposed & region, values[:, :3], smooth,
                       weights=values[:, 15:], **shapes)
        return panels(cloth, values, cut, self.waist, model, free)
