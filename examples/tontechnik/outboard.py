"""Portable combo amplifier and a shock-mounted rack with a patch bay."""

from math import sin

import numpy as np
from PIL import Image, ImageDraw

from .finishes import (
    BLACK, BLUE, BRASS, CORAL, CYAN, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL,
    front, label, meter, vu,
)


def cloth():
    """Woven linen over two drivers. Darker threads describe the cones behind the grille."""
    y, x = np.indices((384, 640))
    r = np.hypot(abs(x-320)-153, y-203)
    yarn = (x%5 < 2)*23 + (y%6 < 3)*19 + ((x+y)%11 < 3)*10
    value = yarn + np.where(r < 131, 46, 83) - np.where(abs(r-130) < 9, 18, 0)
    image = Image.fromarray((value[..., None]*[1.20, .96, .67]).astype("uint8"))
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((234, 17, 406, 78), 9, RUBBER, IVORY, 3)
    label(d, 320, 48, "B R I S E", 30, IVORY)
    return image


def amplifier(m):
    m.solid("amp", (0, 0, .305), (.72, .32, .61))
    for x in (-.277, .277):
        for y in (-.10, .10):
            m.disc(RUBBER, (x, y, .018), .027, .036, sides=12)
    m.box(BLACK, (0, .009, .311), (.72, .296, .55), .025)
    m.framed(BRASS, (0, -.14, .273), (.668, .014, .414), cloth, (.653, .399), .004)
    m.box(BRASS, (0, -.14, .527), (.664, .012, .073), .004)
    m.rail(RUBBER, [(-.123, 0, .58), (-.087, 0, .625), (.087, 0, .625), (.123, 0, .58)],
           .016, .025)
    if m.near:
        for i in range(7):
            x = -.206+i*.064
            m.disc(RUBBER, (x, -.156, .528), .021, .023, "+y", 14)
            if m.fine:
                m.box(IVORY, (x, -.168, .538), (.004, .003, .014), turn=(0, (i-3)*13, 0))
        m.box(CORAL, (.275, -.152, .526), (.033, .02, .041), .005)
        m.disc(RUBBER, (-.286, -.149, .528), .015, .012, "+y", 12)
        m.disc(MINT, (.221, -.15, .529), .01, .01, "+y", 12)
        m.box(RUBBER, (0, .156, .387), (.635, .012, .264), .005)
        for x in (-.127, .127):
            m.box(STEEL, (x, 0, .589), (.059, .054, .012), .005)
    if m.fine:
        for i in range(8):
            m.box(SLATE, (0, .164, .289+i*.026), (.577, .009, .009))
        for x in (-.337, .337):
            for z in (.059, .563):
                m.box(STEEL, (x, -.117, z), (.052, .057, .055), .013)


def panel():
    """Eight 19-inch modules sharing one image and one batch across all distances."""
    image = Image.new("RGB", (512, 1024), RUBBER)
    d = ImageDraw.Draw(image)
    for i, colour in enumerate((BLUE, SLATE, BLACK, "#A65339", BLACK, BLUE, SLATE, BLACK)):
        y = 64+128*i
        d.rectangle((1, y-61, 510, y+61), colour)
        for x in (11, 500):
            for v in (y-47, y+47):
                d.ellipse((x-5, v-5, x+5, v+5), STEEL, RUBBER)
        if i in (0, 3):
            vu(d, 115, y, 153, 20-i*13)
            vu(d, 288, y, 153, 29-i*11)
            label(d, 429, y-42, "LIMIT" if i else "GAIN", 14)
        elif i in (1, 5):
            for j in range(8):
                x = 46+j*60
                d.arc((x-25, y-25, x+25, y+25), 135, 405, IVORY, 3)
                label(d, x, y+40, str(j+1), 16)
                d.ellipse((x-6, y-47, x+6, y-35), MINT if j%3 else GOLD)
        elif i == 2:
            for j in range(39):
                meter(d, 27+12*j, y+45, 8, 15, round(8+4*sin(j*.47)+2*sin(j*1.72)))
        elif i in (4, 6):
            for j in range(16):
                x = 31+30*j
                for v in (y-22, y+23):
                    d.ellipse((x-10, v-10, x+10, v+10), RUBBER, SILVER, width=3)
                d.rectangle((x-11, y-48, x+11, y-40), (CYAN, MINT, GOLD, CORAL)[j//4])
        else:
            for j in range(7):
                d.rectangle((32, y-41+13*j, 376, y-35+13*j), SLATE)
            label(d, 443, y-38, "POWER", 14)
    return image


def rack(m):
    m.solid("rack", (0, 0, .63), (.63, .74, 1.26))
    m.box(BLACK, (0, .015, .685), (.615, .687, 1.15), .014)
    front(m, m.box(RUBBER, (0, -.331, .685), (.512, .009, 1.024)), panel)
    for s in (-1, 1):
        m.box(STEEL, (s*.294, -.331, .684), (.033, .052, 1.105), .005)
        for y in (-.244, .255):
            m.disc(RUBBER, (s*.243, y, .051), .051, .059, "+x", 32)
            m.box(STEEL, (s*.243, y, .095), (.076, .065, .067))
        if m.near:
            m.box(SLATE, (s*.309, .044, .813), (.02, .216, .139), .009)
            m.box(RUBBER, (s*.322, .044, .816), (.022, .152, .04), .009)
    for z in (.134, 1.235):
        m.box(STEEL, (0, .01, z), (.633, .713, .055), .007)
    if m.near:
        for i in (0, 1, 3, 5):
            for x in ([.175] if i in (0, 3) else [-.21+.06*j for j in range(8)]):
                z = 1.133-.128*i
                m.disc(IVORY if i < 2 else GOLD, (x, -.35, z), .019, .032, "+y", 12)
                if m.fine:
                    m.box(BLACK, (x, -.367, z+.01), (.004, .004, .014))
        m.box(CORAL, (.187, -.346, .225), (.046, .026, .052), .006)
        for z in (.41, .98):
            m.box(RUBBER, (0, .358, z), (.493, .014, .292), .004)
            if m.fine:
                for i in range(9):
                    m.box(SLATE, (0, .367, z-.105+i*.026), (.427, .011, .011))
    if m.fine:
        for i, colour in enumerate((GOLD, CORAL, CYAN, MINT)):
            x = -.225+.09*i
            y = -.371-i*.005
            m.rail(colour, [(x, -.33, .598), (x, y, .593), (x, y, .388),
                            (x+.055, y, .259+.012*i), (x+.12, y, .279+.012*i),
                            (x+.15, y, .387), (x+.15, -.33, .387)], .006, .025)
