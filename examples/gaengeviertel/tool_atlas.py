"""One colour and one roughness/metal atlas for all the tools on the workbench."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish
from surfaces import BEAM, BRASS, COPPER, IRON, OAK, PETROL, SOAP, STEEL, TAR, ZINC, grain
from worktop import used_oak

SIZE = 384, 400
PAINT = {
    IRON: Finish(.61, .47), STEEL: Finish(.47, .66), ZINC: Finish(.37, .73),
    COPPER: Finish(.43, .76), BRASS: Finish(.31, .82), TAR: Finish(.93),
    PETROL: Finish(.46, .06), SOAP: Finish(.64), BEAM: Finish(.71), OAK: Finish(.65),
}


def zinc(rng):
    """Turn a narrow lip, darken the bore and leave vertical runs in the zinc bloom."""
    v, u = np.indices((208, SIZE[0]))
    clouds = grain(rng, u.shape, 8)
    bloom = grain(rng, u.shape, 4)
    turn = np.choose(v % 4, [-9, 3, 10, 4])
    values = np.interp(v, [0, 14, 33, 39, 43, 52, 59, 65, 73, 182, 199, 207],
                       [31, 41, 81, 106, 154, 159, 185, 147, 128, 117, 94, 77])
    streaks = np.sin(u*.72+clouds*.38) + np.cos(u*.18 + v*.01)
    matt = 6*clouds + 7*bloom + 3*streaks - 10*(bloom < -.84)
    tone = values + np.where(v < 64, turn+3*clouds, matt)
    rgb = tone[..., None] + [-7, 6, 8]
    outside = Image.fromarray(rgb.clip(0, 255).astype("uint8")).quantize(
        32, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    sheet = outside.convert("RGB")
    inside = values[:40]+np.rint(.86*clouds[:40])
    sheet.paste(Image.fromarray((inside[..., None]+[-7, 6, 8]).astype("uint8")))
    return sheet


def hickory(rng):
    """Run handle fibres lengthwise, darker at the heel and against the steel eye."""
    v, u = np.indices((72, SIZE[0]))
    wave = v + 1.4*np.sin(.022*u+.17*v)+.55*np.cos(.05*u-.23*v)
    tone = 13*np.sin(1.5*wave) - 17*np.cos(.84*wave)**6 + 4*grain(rng, u.shape, 4)
    tone -= 35*np.exp(-((u-331)/29)**2) + 22*np.exp(-((u-9)/22)**2)
    tone += 12*np.exp(-((u-96)/43)**2)
    rgb = [174, 108, 57]+tone[..., None]*[1, .84, .64]
    return Image.fromarray(rgb.astype("uint8")).quantize(32, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


@lru_cache
def sheets():
    """Give scoring, the polished rim and the recessed jaw teeth their own response."""
    rng = np.random.default_rng(907)
    image = Image.new("RGB", SIZE, STEEL)
    orm = Image.new("RGB", SIZE, PAINT[STEEL].packed)
    paint, coat = ImageDraw.Draw(image), ImageDraw.Draw(orm)
    image.paste(zinc(rng))
    image.paste(hickory(rng), (0, 208))
    for a, b, finish in ((0, 39, Finish(.71, .48)), (40, 63, Finish(.36, .76)),
                         (64, 207, Finish(.57, .61)), (208, 279, Finish(.54))):
        coat.rectangle((0, a, 383, b), finish.packed)
    coat.rectangle((46, 208, 145, 279), Finish(.39).packed)
    scale = 9*grain(rng, (60, 384), 4) + 4*grain(rng, (60, 384), 2)
    forged = [92, 106, 111] + scale[..., None]
    image.paste(Image.fromarray(forged.astype("uint8")).quantize(16, method=Image.Quantize.MEDIANCUT), (0, 280))
    for lo, hi, count in ((43, 66, 81), (71, 201, 75), (284, 335, 92)):
        for _ in range(count):
            u, v = rng.integers(0, 372), rng.integers(lo, hi)
            line = (u, v, u+rng.integers(2, 20), v+rng.integers(-4, 5))
            bright = rng.random() < .58
            paint.line(line, "#919f9d" if bright else STEEL)
            coat.line(line, Finish(.32, .78).packed if bright else Finish(.68, .47).packed)
    for x in range(-39, 384, 8):
        for line in ((x, 340, x+35, 375), (x, 375, x+35, 340)):
            paint.line(line, "#9faea9", 2)
            coat.line(line, PAINT[ZINC].packed, 2)
    for i, (colour, finish) in enumerate(PAINT.items()):
        cell = (24*i, 376, 24*i+23, 399)
        paint.rectangle(cell, colour)
        coat.rectangle(cell, finish.packed)
    patina = grain(rng, (24, 144), 4)
    copper = [183, 97, 54]+patina[..., None]*[12, 8, 5]
    copper[patina < -1.61] = (87, 119, 105)
    image.paste(Image.fromarray(copper.astype("uint8")).quantize(24, method=Image.Quantize.MEDIANCUT), (240, 376))
    coat.rectangle((240, 376, 383, 399), PAINT[COPPER].packed)
    return image, orm


def hardware():
    return sheets()[0]


def finishes():
    return {used_oak: Finish(.58, depth=.23), hardware: sheets()[1]}


def strip(part, start, end):
    """Inset printed areas so filtering cannot fetch the neighbouring row."""
    part.uv0[:] = (part.uv0*[376, end-start]+[4, start])/SIZE


def swatches(m):
    """Fold solid castings and fittings into the same batch as the mapped metal."""
    centres = {key: ((24*i+12)/SIZE[0], 388/SIZE[1]) for i, key in enumerate(PAINT)}
    for i, (key, part) in enumerate(m.parts):
        if isinstance(key, str):
            part.uv0[:] = centres[key]
            m.parts[i] = hardware, part
