"""Klint harbour, from the container berths to the cable bridge and the East Channel."""

from math import sin
from random import Random

import numpy as np
from PIL import ImageDraw, ImageFilter

from film import CLOUD, COPPER, FOG, INK, NIGHT, develop, negative, noise

VIEWS = {
    # Exposure, horizon, focal point, print stock
    "nacht": (21, .71, .59, NIGHT),
    "pylon": (35, .81, .38, CLOUD),
    "werft": (9, .74, .66, COPPER),
    "horizont": (73, .67, .39, INK),
    "viadukt": (209, .73, .62, COPPER),
    "reede": (15, .55, .28, FOG),
    "flint": (37, .66, .72, FOG),
    "crown": (107, .64, .37, NIGHT),
}


def skyline(d, rand, w, base, height, night):
    """Roof plants, curtain wall grids and setbacks at three depths."""
    for layer, ink in ((.35, 101), (.69, 54), (1, 21)):
        x = -12
        while x < w:
            width = rand.randint(11, 57)
            height_scale = .65+.5*sin(x/w*8+layer)
            h = int(height*(.075+height_scale*rand.random()**2)*layer)
            y = base-h
            body = ink+rand.randint(-11, 16)
            d.rectangle((x, y, x+width, base), body)
            d.rectangle((x+width*.73, y, x+width, base), body-13)
            d.rectangle((x+width*.12, y-6, x+width*.8, y+1), body-7)
            if h > height*.38:
                d.line((x+width*.3, y, x+width*.3, y-25), body, 2)
                d.rectangle((x+width*.3, y-28, x+width*.3+2, y-26), 247)
            step = rand.randint(5, 9)
            for j in range(y+4, base, step):
                occupied = rand.random() < .24
                for i in range(x+2, x+width-2, 5):
                    lit = rand.random() < (.48 if occupied else .07)
                    shade = rand.randint(152, 255) if lit and night else body+rand.randrange(-9, 23)
                    d.rectangle((i, j, i+2, j+step//2), shade)
            x += width+rand.randint(-6, 8)


def crane(d, x, y, height, ink):
    """Lattice boom and hanging spreader at the edge of a quay."""
    def line(points, weight=1):
        d.line([(x+u*height, y-v*height) for u, v in points], ink, max(1, int(height*weight/155)))
    for u in (-.105, .105):
        line([(u, 0), (u*.28, .52), (u*.25, .92)], 4)
    line([(-.09, .12), (.09, .12)], 3)
    line([(-.16, .55), (.14, .55)], 8)
    line([(-.19, .67), (.55, 1.15), (-.03, .92), (-.19, .67), (.05, .51)], .9)
    line([(-.2, .61), (.55, 1.15)], 3)
    for i in range(12):
        t = i/12
        line([(-.19+.74*t, .61+.54*t), (-.16+.74*t, .69+.48*t),
              (-.13+.74*t, .655+.54*t)], .65)
    line([(.55, 1.15), (.55, .32), (.533, .32), (.533, 1.13)], .7)
    line([(.52, .31), (.56, .31)], 3)


def bridge(d, w, base, height, anchor, cable):
    deck, top = base-height*.22, base-height
    span = height*1.76
    for pier in (anchor, anchor+span):
        d.polygon([(pier-height*.03, base), (pier-height*.008, top),
                   (pier+height*.012, top), (pier+height*.039, base)], 18)
        d.line((pier+height*.011, top, pier+height*.038, base), 119, 2)
        d.rectangle((pier-2, top-6, pier+2, top-3), 249)
        if cable:
            for i in range(1, 28):
                for sign in (-1, 1):
                    d.line((pier, top+height*(.435-i*.015), pier+sign*i*span/56, deck), 36, 2)
    if not cable:
        for i in range(-4, 5):
            for j in range(41):
                t = j/40
                x = anchor+span*(i+t)
                y = top+height*(.07+2.35*t*(1-t))
                d.line((x, y, x, deck), 28, 1)
                if j:
                    d.line((last, (x, y)), 23, 3)
                last = x, y
            if i not in (0, 1):
                d.line((anchor+i*span, top+height*.07, anchor+i*span, base), 28, 7)
    d.rectangle((0, deck, w, deck+height*.034), 15)
    for i in range(0, w, 44):
        d.line((i, deck, i, deck-9, i+4, deck-9), 31)
        d.line((i+2, deck-9, i+6, deck-9), 242, 2)


def freighter(d, x, y, rand):
    """A loaded coaster at anchor before the morning fog lifts."""
    d.polygon([(x-297, y-58), (x-204, y-45), (x+258, y-45), (x+235, y), (x-260, y)], 11)
    for i in range(-4, 3):
        for j in range(3 if i>-4 else 2):
            u, v = x+49*i, y-47-21*j
            d.rectangle((u, v-19, u+47, v), rand.randrange(19, 62))
    d.rectangle((x+154, y-118, x+214, y-39), 114)
    for j in range(4):
        v = y-117+17*j
        d.rectangle((x+149, v, x+218, v+4), 22)
        for i in range(6):
            d.rectangle((x+158+9*i, v+6, x+163+9*i, v+10), 23)
    d.rectangle((x+216, y-100, x+233, y-43), 23)
    d.line((x+175, y-117, x+175, y-153), 14, 3)
    d.line((x+161, y-139, x+189, y-139), 14, 2)
    d.line((x-267, y-42, x-267, y-97), 21, 3)
    d.line((x-292, y-58, x-267, y-94, x-226, y-46), 21)


def expose(name, size):
    seed, horizon, focus, stock = VIEWS[name]
    rand, rng = Random(seed), np.random.default_rng(seed)
    w, h = full = tuple(x*2 for x in size)
    base = int(h*horizon)
    y, x = np.indices((h, w))
    sky = (24 if stock==NIGHT else 111)+118*y/base
    sky += 42*np.exp(-((x-w*focus)**2+(y-base*.75)**2)/(.18*h)**2)
    for scale, amount in ((95, 18), (44, 9), (19, 5), (7, 3)):
        sky += amount*noise(rng, full, scale, 4)
    image = negative(sky)
    d = ImageDraw.Draw(image)
    city = name in ("nacht", "horizont", "crown")
    skyline(d, rand, w, base, h*(.51 if city else .105), stock==NIGHT)
    if name in ("pylon", "viadukt", "flint", "crown"):
        bridge(d, w, base, h*dict(pylon=.68, viadukt=.51, flint=.46, crown=.3)[name],
               w*focus, name in ("pylon", "flint"))
    if name in ("werft", "reede", "horizont"):
        for i, t in enumerate((.19, .33, .58, .77, .85)):
            crane(d, w*t, base, h*(.18+.1*(i%3))*(1.55 if name=="werft" else .75), 33+11*i)
        for i in range(42):
            u = rand.randrange(w)
            d.rectangle((u, base-rand.randint(8, 24), u+64, base), rand.randint(18, 54))
    for _ in range(w//6):
        u, v = rand.randrange(w), base-rand.randint(2, 13)
        d.rectangle((u, v, u+rand.randint(2, 7), v+2), rand.randint(120, 255))
    if name == "reede":
        image = image.point(lambda tone: 94+.57*tone)
        d = ImageDraw.Draw(image)
        base += round(h*.092)
        freighter(d, .36*w, base, rand)
    if not city:
        image = image.filter(ImageFilter.GaussianBlur(.65))
    frame = np.array(image, float)
    depth = y[base:]-base
    ripples = noise(rng, (w, h-base), 2, 9)
    u = np.clip(x[base:]+ripples*(2+.065*depth), 0, w-1).astype(int)
    v = np.clip(base-1-depth*.85+noise(rng, (w, h-base), 3, 10)*(.12*depth+5), 0, base-1).astype(int)
    water = frame[v, u]
    frame[base:] = water*.71+(.08 if city else .27)*sky[base:]+8*ripples-37*depth/h
    return develop(negative(frame), size, rng, stock)
