"""Printed channel strips and raised controls use the same local coordinates."""

from functools import lru_cache, partial
from math import cos, radians, sin

import greenware as gw
from PIL import Image, ImageDraw

from examples.restaurant.model import Model, take_face

from .finishes import BLACK, CORAL, CYAN, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL, label, meter, mount, vu
from .screens import TRACKS

PITCH, MASTER, DEPTH = 64, 352, 512
ROWS = ((113, CORAL), (173, CYAN), (233, GOLD))


def fader(i):
    return 345 + (i*37 + i*i*7) % 106


def strip(d, i, x):
    colour = TRACKS[(i//4) % len(TRACKS)]
    d.rectangle((x-30, 6, x+30, 506), "#465463" if i % 8 < 4 else SLATE)
    d.rounded_rectangle((x-24, 14, x+24, 82), 4, RUBBER)
    meter(d, x-18, 75, 14, 11, 6+i%6, 5)
    meter(d, x+4, 75, 14, 11, 5+(i+3)%6, 5)
    for y, tint in ROWS:
        d.arc((x-24, y-24, x+24, y+24), 135, 405, SILVER, 2)
        d.ellipse((x-15, y-15, x+15, y+15), RUBBER, tint, 6)
        a = radians((i*71+y) % 186 - 93)
        d.line((x, y, x+sin(a)*21, y-cos(a)*21), IVORY, 3)
    for j, tint in enumerate((GOLD, CORAL)):
        u = x-23+j*26
        d.rectangle((u, 270, u+19, 289), tint if (i+j)%3 == 0 else STEEL)
    d.rounded_rectangle((x-6, 307, x+6, 473), 5, RUBBER)
    for k in range(13):
        y = 316+k*12
        d.line((x-24, y, x-(10 if k%3 == 0 else 16), y), SILVER, 2)
        d.line((x+12, y, x+21, y), SILVER, 2)
    y = fader(i)
    d.rectangle((x-20, y-10, x+20, y+10), IVORY)
    d.line((x-19, y, x+19, y), BLACK, 3)
    d.rectangle((x-28, 479, x+28, 504), colour)
    label(d, x, 491, f"{i+1:02d}", 17, RUBBER)


@lru_cache
def surface(count):
    x = PITCH*count
    image = Image.new("RGB", (x+MASTER, DEPTH), BLACK)
    d = ImageDraw.Draw(image)
    for i in range(count):
        strip(d, i, i*PITCH+32)
    for j in range(2):
        vu(d, x+94+162*j, 61, 154, 11+j*14)
    d.rounded_rectangle((x+20, 124, x+327, 177), 6, RUBBER)
    label(d, x+175, 151, "STEREO     /    48.0   kHz", 22, MINT)
    for j in range(16):
        u, y = x+22+40*(j%4), 206+40*(j//4)
        d.rounded_rectangle((u, y, u+31, y+31), 5, TRACKS[(j//4+j%4)%8])
    d.ellipse((x+191, 212, x+321, 342), RUBBER, CYAN, 4)
    d.ellipse((x+207, 228, x+305, 326), STEEL)
    for j, key in enumerate(("CUE", "STOP", "PLAY", "REC")):
        u = x+51+82*j
        d.rounded_rectangle((u-34, 400, u+34, 439), 6, (GOLD, SILVER, MINT, CORAL)[j])
        label(d, u, 420, key, 16, BLACK)
    label(d, x+174, 477, f"K A I     /     {count}     B U S", 21)
    return image


def printed_cap(panel, part, art, centre, span):
    """Reuse the strip's index marks on the raised caps, without hidden bases or floating lines."""
    take_face(part, 2, -1)
    panel.top(part, art)
    cap = panel.parts[-1][1]
    cap.uv0[:] = (centre + (cap.uv0-.5)*span) / art().size


def console(m, width, depth, y, count):
    """Tilt the finished desk panel, including the jog wheel, faders and bank of knobs."""
    panel = Model(m.lod)
    body = panel.box(SLATE, (0, 0, -.048), (width, depth, .096), .009)
    art = partial(surface, count)
    panel.top(body, art)
    if m.near:
        inset = .018 if m.fine else 0
        sx = (width-inset) / (count*PITCH+MASTER)
        sy = (depth-inset) / DEPTH

        def point(u, v, h):
            return sx*(u-(count*PITCH+MASTER)/2), sy*(DEPTH/2-v), h

        for i in range(count):
            u, v = i*PITCH+32, fader(i)
            handle = panel.put(IVORY, gw.loft([(.044, .025), (.039, .021)], .018, at=point(u, v, 0)))
            printed_cap(panel, handle, art, (u, v), (36, 18))
            if m.fine:
                for row, tint in ROWS:
                    knob = panel.disc(tint, point(u, row, .010), .014, .02, sides=8)
                    printed_cap(panel, knob, art, (u, row), (28, 28))
        jog = count*PITCH+256
        take_face(panel.disc(SILVER, point(jog, 277, .011), .056, .022, sides=28), 2, -1)
        take_face(panel.disc(SLATE, point(jog, 277, .024), .044, .004, sides=24), 2, -1)
        if m.fine:
            take_face(panel.disc(BLACK, point(jog+18, 259, .027), .011, .002, sides=12), 2, -1)
            for i in range(16):
                u, v = count*PITCH+38+40*(i%4), 222+40*(i//4)
                key = gw.loft([(.032, .032), (.029, .029)], .01, at=point(u, v, 0))
                take_face(panel.put(TRACKS[(i//4+i%4)%8], key), 2, -1)
    mount(m, panel, (0, y, .853), tilt=8)
