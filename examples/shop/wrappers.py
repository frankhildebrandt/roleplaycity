"""Artwork for package sides and the continuous UV strip of a turned container."""

from itertools import accumulate, pairwise
from math import dist

from PIL import Image, ImageDraw

from finishes import tint
from labels import LABELS, back, label
from lettering import waves
from model import CREAM


def side_panel(key):
    paper, ink, accent = LABELS[key][:3]
    image = Image.new("RGB", (96, 224), paper)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 7, 95, 14), accent)
    d.rectangle((0, 195, 95, 205), accent)
    for y in (41, 49, 57, 145, 153, 161):
        waves(d, 0, y, 95, accent, 4, 2)
    d.ellipse((17, 69, 79, 131), accent)
    d.ellipse((21, 73, 75, 127), ink)
    d.ellipse((24, 76, 72, 124), CREAM)
    image.paste(label(key).crop((43, 74, 181, 194)).resize((34, 30)), (31, 85))
    return image


def wrap(key, profile, colour, low, high, cap):
    """Match the paper edges and closure to Greenware's cumulative profile distances."""
    lengths = list(accumulate((dist(a, b) for a, b in pairwise(profile)), initial=0))

    def distance(height):
        for i, ((_, bottom), (_, top)) in enumerate(pairwise(profile)):
            if bottom < height <= top:
                t = (height - bottom) / (top - bottom)
                return lengths[i] + t * (lengths[i + 1] - lengths[i])
        raise ValueError(f"{height} lies outside the {key} profile")

    front = label(key)
    if high - low < .1:
        front = front.resize((168, 228)).quantize(64, method=Image.Quantize.MEDIANCUT).convert("RGB")
    scale = front.height / (distance(high) - distance(low))

    def row(height):
        return round(distance(height) * scale)

    image = Image.new("RGB", (672, round(lengths[-1] * scale) + 1), colour)
    d = ImageDraw.Draw(image)
    for x, w, amount in ((39, 28, -19), (75, 7, 35), (238, 35, 18), (361, 24, -23),
                         (397, 12, 49), (413, 5, 37), (607, 15, 23), (630, 21, -20)):
        d.rectangle((x, row(.004), x + w, row(profile[-2][1])), tint(colour, amount))
    paper, _, accent = LABELS[key][:3]
    start, stop = row(low), row(high)
    d.rectangle((0, start - 4, 671, stop + 4), accent)
    d.rectangle((0, start, 671, stop), paper)
    for y in (start + 13, stop - 13):
        waves(d, 0, y, 671, accent, 7, 3)
    for x, art in ((168, back(key)), (504, front)):
        origin = x - art.width // 2, (start + stop - art.height) // 2
        image.paste(art.transpose(Image.Transpose.FLIP_TOP_BOTTOM), origin)
    if cap:
        seal, rim, top = row(.224), row(.233), row(.256)
        d.rectangle((0, seal, 671, rim - 3), CREAM)
        d.rectangle((0, rim, 671, image.height - 1), cap)
        for x in range(0, 672, 14):
            d.rectangle((x, rim + 3, x + 3, top), tint(cap, -27))
            d.line((x + 4, rim + 3, x + 4, top), tint(cap, 38), 2)
        d.line((0, top, 671, top), tint(cap, 35), 2)
    return image
