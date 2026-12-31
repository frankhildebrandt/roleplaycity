"""A polar groove strip, paper centre and the machined edge of the platter."""

from math import tau

import numpy as np
from PIL import ImageDraw

from examples.studio_props import pixels
from finishes import RUST, SUN

# Leave half a 32-pixel mip footprint between vinyl and neighbouring colours.
TRACKS = 400, 16, 496, 368


def grooves(sheet):
    """Sample across the tracks at 3.26 px/mm. The ends meet on the positive X axis."""
    left, top, right, bottom = TRACKS
    y, x = np.indices((384, 128))
    r = (y-top+.5)/(bottom-top)
    a = (384+x-left+.5)*tau/(right-left)
    lead = (r < .087) | (r > .966)
    gaps = lead | (abs(r-.267) < .009) | (abs(r-.508) < .007) | (abs(r-.713) < .006)
    line = np.sin(tau*(75*r+.33*np.sin(r*21)))
    band = 2*np.cos(44*r) + 1.8*np.sin(180*r)
    groove = np.where(gaps, .25*line, line)
    rub = np.maximum(0, np.cos(3*a+9*r)-.92)*26
    tone = np.rint(3.2*groove+band+rub-6*gaps)
    sheet.rgb.paste(pixels([22, 27, 35]+tone[..., None]), (384, 0))
    rough = 71+10*groove+band-19*gaps+2*rub
    sheet.orm.paste(pixels(np.stack([np.full_like(x, 255), rough, 0*x], -1)), (384, 0))
    sheet.height.paste(pixels(128+11*groove), (384, 0))


def centre(sheet):
    """Preserve the two-colour Möwenhof label and press a flush spindle into the paper."""
    ink, finish, relief = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    area = (384, 384, 511, 511)
    ink.rectangle(area, "#161b23")
    ink.ellipse((389, 389, 506, 506), SUN)
    ink.pieslice((389, 389, 506, 506), 180, 360, RUST)
    finish.ellipse((389, 389, 506, 506), (255, 169, 0))
    for r, colour in ((56, "#763d31"), (53, "#efc574"), (23, "#bd6c3e"), (21, "#eeb55a")):
        ring = 448-r, 448-r, 447+r, 447+r
        ink.ellipse(ring, outline=colour)
        relief.ellipse(ring, outline=99)
    for r, colour, height in ((9, "#ad693c", 116), (6, "#342f28", 81), (4, "#bcbab2", 175)):
        ring = 448-r, 448-r, 447+r, 447+r
        ink.ellipse(ring, colour)
        relief.ellipse(ring, height)
    finish.ellipse(ring, (255, 69, 228))


def grip(sheet):
    """A rubber mat above a turned lip and three staggered courses of raised grip dots."""
    y, x = np.indices((84, 384))
    y += 404
    row = (y-431)//11
    u = ((x-8+.5)/11.5+row*.5) % 1-.5
    v = (y-431+.5) % 11-5.5
    dot = np.clip(3.4-np.hypot(u*8.6, v*1.1), 0, 1)*((row >= 0) & (row <= 2))
    metal = ((y >= 421) & (y < 429)) | ((y >= 466) & (y < 472))
    edge = (y == 422) | (y == 428) | (y == 467)
    tone = 30 + 43*dot + 104*metal + 48*edge - 10*(y < 417)
    sheet.rgb.paste(pixels(tone[..., None]+[0, 4, 6]), (0, 404))
    packed = np.stack([214+41*metal+35*dot, 188-102*metal-36*dot, 223*metal], -1)
    sheet.orm.paste(pixels(packed), (0, 404))
    sheet.height.paste(pixels(115+70*dot+23*metal+30*edge), (0, 404))
