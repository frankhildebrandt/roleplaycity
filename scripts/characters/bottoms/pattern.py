"""Cut the cloth and its overlapping leg skin from the same weighted block."""

import numpy as np

from complexion import fade
from underwear.finish import fit_back
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH, Panels
from underwear.weights import stride

from . import insets
from .cuts import JEANS


class Pattern:
    """Measure each shin and thigh in the bind pose, including the independent ankle piece."""

    def __init__(self, block):
        self.model, self.hip = block.model, block.hip
        self.scale = (self.hip - self.model.joints["calf_r"][1]) / 440
        faces = self.model.faces
        height = self.model.points[faces, 1].mean(axis=1)
        ankle = (height < 0.20) & (height > 0.067)
        self.shins = block.legs.sum()
        self.faces = np.vstack((block.faces[block.legs], faces[ankle]))
        corners = self.model.body.triangles[ankle, :, 1]
        self.uv = np.vstack((block.uv[block.legs], self.model.body.uv[corners]))
        self.values = block.values
        self.levels = np.arange(120, 901, 20)
        self.centres = np.array([self.centre(d) for d in self.levels])

    def centre(self, depth):
        """Intersect the right leg with a horizontal plane before adding the wearing ease."""
        points = self.values["points"]
        y = self.hip - self.scale * depth
        a, b = self.faces, np.roll(self.faces, -1, axis=1)
        cross = (points[a, 1] < y) & (points[b, 1] >= y)
        left, right = points[a[cross]], points[b[cross]]
        t = (y - left[:, 1]) / (right[:, 1] - left[:, 1])
        ring = left + t[:, None] * (right - left)
        xz = ring[ring[:, 0] > 0][:, [0, 2]]
        return (xz.min(axis=0) + xz.max(axis=0)) / 2

    def axis(self, depth):
        return tuple(np.interp(depth, self.levels, values) for values in self.centres.T)

    def blank(self, cut):
        """Measure the bare legs and the cloth from the same curved hem line."""
        end = self.shins if cut.cropped else None
        piece = Panels(self.faces[:end], self.uv[:end], self.values)
        stride(piece, self)
        px, py, pz = piece.points.T
        d = (self.hip - py) / self.scale
        cx, cz = self.axis(d)
        x = abs(px) * 1000
        dx, dz = abs(px) - cx, pz - cz
        side = 75 * np.arctan2(dz, np.maximum(dx, 0.006))
        rear = fade(-0.063, 0.025, dz)
        rise = d + cut.rise - 7 * (1 - rear) * np.exp(-(x / 81)**2)
        hem = cut.length - d - opening(cut.style, side, rear)
        piece.values.update(x=x, d=d, side=side, along=dx, rear=rear, hem=hem, rise=rise)
        if cut.style in ("visibility", "carpenter", "patchwork"):
            piece.values["arc"] = np.arctan2(abs(dx), -dz)
        return piece

    def legs(self, cut):
        """Continue the shin or thigh inside the cuff, stopping below the pelvic region."""
        piece = self.blank(cut)
        v = piece.values
        clearance = self.hip - piece.points[:, 1] - 0.145
        piece.cut(np.maximum(v["hem"] - 65, -1000 * clearance), LEGS)
        x, _, z = piece.points.T
        cx, cz = self.axis(v["d"])
        tuck = 0.16 * fade(0, 55, v["hem"])
        x += tuck * (np.sign(x) * cx - x)
        z += tuck * (cz - z)
        return piece

    def cut(self, cut):
        """Split the waist and hems before attaching bindings and panel details."""
        piece = self.blank(cut)
        if cut.cropped:
            piece.legs = self.legs(cut)
        fit_back(piece, self)
        v = piece.values
        piece.cut(v["rise"], SKIN)
        piece.cut(v["hem"], LEGS)
        if cut.style == "puddle":
            for level in range(644, 831, 17):
                insets.split(piece, piece.values["d"] - level)
        borders(piece, cut)
        return piece


def opening(style, side, rear):
    """Curve hems around the leg, allowing for side vents and clearance over the shoe."""
    if style == "sprint":
        return 63 * np.exp(-(side / 51)**2) + 10 * (1 - rear)
    if style == "court":
        return np.maximum(0, 44 - abs(side) * 1.5)
    if style == "trail":
        return 19 * np.exp(-(side / 59)**2) - 17 * rear
    if style == "galley":
        return 12 * np.exp(-(side / 29)**2) - 10 * rear
    if style == "deck":
        return 16 * np.exp(-(side / 70)**2) + 6 * (1 - rear)
    if style == "ring":
        return 36 * np.exp(-(side / 28)**2) + 6 * (1 - rear)
    if style == "fan":
        return 51 * np.cos(side / 75) + 18 * rear
    if style == "cutoffs":
        return 27 * np.exp(-(side / 53)**2) - 24 * rear
    if style in ("linen", "pedal"):
        return np.maximum(0, 37 - abs(side) * 1.9)
    if style in ("bootcut", "flare"):
        return 22 * (1 - rear)
    return 0


def borders(piece, cut):
    """Reserve solid bindings and stitched seams independently of the chosen fabric print."""
    v, style = piece.values, cut.style
    welt = BAND if style in ("sprint", "capri", "cycle", "court", "track", "fan", "harem",
                             "utility", "riding", "city", "pleated", "sailor", "paperbag", "deck") else STITCH
    band = cut.band
    if style in ("baggy", "skate", "scarf", "cargo"):
        band += (cut.rise - cut.band) * (1 - v["rear"]) * fade(151, 92, v["x"])
    piece.binding(v["rise"], band, BAND)
    piece.binding(v["hem"], cut.hem, welt)
    if style in ("double", "layer"):
        depth = 264 if style == "double" else 402
        v["split"] = depth - v["d"] - 30 * np.exp(-(v["side"] / 48)**2)
        piece.seam(v["split"] - 9, 18, BAND)
        piece.seam(v["split"] + 2, 4)
    if style in ("sprint", "court", "cycle", "skate", "paint", "bell", "fan",
                 "mom", "flare", "cutoffs", "city", "sailor", "culotte"):
        piece.seam(v["hem"] - cut.hem - 10, 5, STITCH if welt == BAND else BAND)
    inseam = -4
    outer = v["along"][piece.faces].mean(axis=1) > 0
    piece.material[~outer & (piece.material == CLOTH)] = inseam
    if style in ("runner", "capri", "cycle"):
        v["curve"] = np.interp(v["d"], [0, 191, 320, 420, 540, 675, 846], [27, 60, 38, 29, 46, 58, 31])
        piece.seam(v["side"] + v["curve"], 9, BAND)
        piece.cut(abs(v["side"]) - v["curve"] + 8, STITCH)
    elif style in ("sprint", "court", "snap", "track", "double"):
        width = {"sprint": 12, "court": 25, "snap": 18, "track": 7, "double": 21}[style]
        piece.seam(v["side"], 2 * width, BAND)
        if style in ("court", "track"):
            piece.seam(v["side"] + width + 10, 5, BAND)
    elif style in ("sweat", "chute", "baggy", "skate", "paint", "guild", "scarf"):
        piece.seam(v["side"] + 9, 5, STITCH)
    elif style in JEANS:
        sweep = 54 * np.sin(np.pi * v["d"] / cut.length) if style == "barrel" else 0
        piece.seam(v["side"] + sweep, 6, STITCH)
    elif style in ("marlene", "palazzo", "utility", "laced"):
        piece.seam(v["side"], 18 if style == "laced" else 8, BAND)
    piece.material[piece.material == inseam] = CLOTH
    if style in ("runner", "capri", "chute", "fitter"):
        slope = 0.41 if style == "runner" else -0.33
        piece.seam(v["d"] - 528 + slope * (v["x"] - 140), 22 if style == "capri" else 8, BAND)
    if style in JEANS or style in ("baggy", "skate", "scarf", "guild", "paint", "fitter", "cargo"):
        piece.seam(v["d"] + 0.27 * v["x"] - 78 + 192 * (1 - v["rear"]), 6)
    if style == "zipoff":
        piece.seam(v["d"] - 378, 18, BAND)
        piece.seam(v["d"] - 395, 5, STITCH)
    if style == "visibility":
        for level in (627, 728):
            piece.seam(v["d"] - level, 44, BAND)
    if style in ("visibility", "carpenter"):
        insets.knees(piece, style)
    if style == "patchwork":
        insets.patchwork(piece)
    if style == "riding":
        piece.cut(v["along"] * 1000 + np.interp(v["d"], [104, 330, 480, 710], [161, 52, 18, 87]), BAND)
