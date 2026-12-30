"""Draw the upper half of a negligee as one exact pattern on the fitted block, in millimetres below the shoulder."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.shell import loops
from layers_mesh import relax
from tops.tailor import cuff
from underwear import ties
from underwear.bras import scoop as rounded
from underwear.panels import BAND, LACE, SKIN, STITCH

# Cloth below the seam to the skirt. No part is made of it.
CUTOFF = -7


def scoop(inner, depth, radius=50):
    """Round a neckline between two straps."""
    return lambda v: rounded(v["ax"], v["y"], inner, -depth, radius)


def vee(inner, depth, bow=0):
    """Lead two edges from the straps to a point. A bow in mm lets them swing outwards."""
    slope = (depth + 18) / inner

    def field(v):
        x = v["ax"]
        line = slope * x - depth + bow * np.sin(np.pi * np.clip(x / inner, 0, 1)) - v["y"]
        return np.maximum(x - inner, line / np.hypot(1, slope))
    return field


def heart(inner, depth, arch=30, dip=24):
    """Raise two soft arches over the cups."""
    def field(v):
        x = v["ax"]
        edge = -depth + arch * np.exp(-((x - 78) / 44)**2) - dip * np.exp(-(x / 26)**2)
        return rounded(x, v["y"], inner, edge, 24) if inner else edge - v["y"]
    return field


def straight(depth, tilt=0, rise=0):
    """Run one edge across the body, tilted by mm per mm or rising towards the sides."""
    return lambda v: -depth + tilt * v["x"] + rise * fade(20, 165, v["ax"]) - v["y"]


def high(gap):
    """Stay the given distance below the edge of the neck."""
    return lambda v: v["throat"] - gap


def strap(inner, width, under=180):
    """End the cloth at the outside of a strap and curve down to the side seam."""
    outer = inner + width
    return lambda v: outer + (under - outer) * np.clip((16 - v["y"]) / 159, 0, 1)**2 - v["ax"]


def bare(under=179):
    """Leave both shoulders free above the side seam."""
    return lambda v: np.minimum(under - v["ax"], (-118 - v["y"] + 2 * (170 - v["ax"])) * 0.45)


def halter(inner, width, back=300):
    """Taper both straps towards the bow in the nape and leave the back open above the given depth."""
    def field(v):
        front = strap(inner, width)(v)
        tie = ties.strap(v["ax"], v["y"], inner, inner + width)[1]
        return front + v["back"] * (np.maximum(np.minimum(-back - v["y"], 179 - v["ax"]), tie) - front)
    return field


def nape(inner, width):
    """Follow the upper edge of the two straps of a halter behind the neck."""
    return lambda v: ties.strap(v["ax"], v["y"], inner, inner + width)[0]


def fitted(length):
    """Cover the arm to a share of its length, 1 at the elbow and 2 at the wrist."""
    return lambda v: np.maximum(v["cuff"](length), 190 - v["ax"])


def single(side, inner, width, slope=0.75):
    """Hold the gown on one shoulder. The other edge runs diagonally below the opposite arm."""
    def neck(v):
        return np.maximum(side * v["x"] - inner, slope * side * v["x"] - 0.48 * inner - v["y"]) * 0.8

    def arm(v):
        return np.where(side * v["x"] > 0, strap(inner, width)(v), bare()(v))
    return neck, arm


def throat(piece):
    """Measure the distance to the edge that the torso shares with the head."""
    neck, = (ring for ring in loops(piece.faces) if piece.values["y"][ring].min() > 0)
    return 1000 * cKDTree(piece.points[neck]).query(piece.points)[0]


def openings(gown, v):
    """Blend front and back over the shoulders, stay clear of the neck and close the cloth below the arms."""
    neck = np.minimum(gown.front(v) + v["back"] * (gown.rear(v) - gown.front(v)), v["throat"] - 5)
    side = np.minimum(-v["y"] - 168, 214 - v["ax"])
    return neck, np.maximum(gown.arm(v), side)


def draft(block, gown):
    """Cut the openings and the seam to the skirt and give the cloth its ease."""
    height = block.values["points"][block.faces, 1].mean(axis=1)
    level = block.shoulder - 0.001 * gown.seam
    piece = block.piece((height > max(level - 0.045, block.hip)) | block.arms)
    v, (x, y, z) = piece.values, piece.points.T
    v.update(x=x * 175 / block.width, y=1000 * (y - block.shoulder), back=fade(-0.055, 0.005, z))
    v["ax"], v["throat"] = abs(v["x"]), throat(piece)
    points = piece.points
    fields = v | {"cuff": lambda length: cuff(points, block.model.joints, length)}
    v["neck"], v["arm"] = openings(gown, fields)
    loosen(piece, gown)
    piece.cut(np.maximum(piece.values["y"] + gown.seam, piece.values["ax"] - 235), CUTOFF)
    keep = piece.material != CUTOFF
    piece.faces, piece.uv, piece.material = piece.faces[keep], piece.uv[keep], piece.material[keep]
    for edge in ("arm", "neck"):
        piece.cut(piece.values[edge], SKIN)
    return piece


def loosen(piece, gown):
    """Lie flat along every edge and stand off the body in between."""
    v = piece.values
    inside = fade(6, 70, np.minimum(v["neck"], v["arm"])) * fade(-90, -160, v["y"]) * fade(230, 170, v["ax"])
    ease = 0.0015 + 0.001 * gown.ease * inside
    outward = relax(v["normal"], piece.faces, 4)
    outward /= np.linalg.norm(outward, axis=1)[:, None]
    v["outer"] = piece.points + ease[:, None] * outward


def bound(width, role=BAND, edges=("neck",), raised=0):
    """Face the named edges with a band, raised by some mm where it forms a collar."""
    def sew(piece):
        for edge in edges:
            piece.binding(piece.values[edge], width, role)
            v = piece.values
            height = 0.001 * raised * fade(0, 4, v[edge]) * (v[edge] < width - 0.4)
            v["outer"] = v["outer"] + height[:, None] * v["normal"]
    return sew


def snapped(field, *levels, reach=0.9):
    """Move values next to a level onto it. A seam then runs through close vertices and leaves no slivers."""
    for level in levels:
        field = np.where(abs(field - level) < reach, level, field)
    return field


def line(field, width=3, role=STITCH):
    """Lay a seam wherever the field is zero."""
    return lambda piece: piece.seam(snapped(field(piece.values), width / 2, -width / 2), width, role)


def inset(field, role=LACE):
    """Set a panel into the cloth where the field is negative."""
    return lambda piece: piece.cut(field(piece.values), role)


def window(field, width=5):
    """Open a hole down to the skin where the field is negative and bind its edge."""
    def sew(piece):
        piece.values["window"] = field(piece.values)
        piece.cut(piece.values["window"], SKIN)
        piece.binding(piece.values["window"], width, BAND)
    return sew


def cups(low=205, middle=78):
    """Curve a seam below each cup."""
    def field(v):
        above = 4 * np.maximum(0, v["y"] + low - 92)
        return np.hypot(v["ax"] - middle, np.minimum(0, v["y"] + low - 84)) - 74 + above + 160 * v["back"]
    return line(field, 4)


def princess(top=80, waist=62, role=STITCH, width=3):
    """Shape both front panels with a seam that swings over the bust."""
    def field(v):
        t = np.clip(-(v["y"] + 40) / 270, 0, 1)
        return v["ax"] - top - (waist - top) * t - 13 * np.sin(np.pi * t)
    return line(field, width, role)


def middle(width=3, role=STITCH, back=False):
    """Mark the centre of the front or the back."""
    return line(lambda v: v["x"] + 400 * (1 - v["back"] if back else v["back"]), width, role)
