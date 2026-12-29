"""Sunset-coloured bowstring bridge, open sight lines over the southern ridge."""

from functools import partial
from math import cos, pi, sin, tau

import greenware as gw
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from examples.glow import lamp
from examples.inselleben.finishes import lettering
from examples.stories.paint import BONE, CREAM, GOLD, GRAIN, INK, OAK, ORANGE, RUST, SEA, STEEL, ZINC, notice

PITCH = 3.84


def rose():
    """Cardinal points viewed from above, with south at the far railing."""
    image = Image.new("RGB", (512, 512), SEA)
    d = ImageDraw.Draw(image)
    for w, color in ((7, GOLD), (17, CREAM), (64, BONE)):
        d.ellipse((w, w, 511-w, 511-w), outline=color, width=5 if w < 15 else 2)
    for i in range(72):
        a = i*tau/72

        def point(r, b=0):
            return 256+sin(a+b)*r, 256-cos(a+b)*r

        d.line((point(187), point(171 if i % 3 == 0 else 178)), CREAM, width=3)
        if i % 9 == 0:
            end = 163 if i % 18 == 0 else 111
            for sign, color in ((1, GOLD), (-1, CREAM)):
                d.polygon((point(0), point(43, sign*pi/8), point(end)), color)
        if i % 18 == 0:
            lettering(d, point(210), "NOSW"[i//18], 31, CREAM, 40)
    d.ellipse((239, 239, 273, 273), INK, outline=GOLD, width=6)
    return image


def truss(m, sign):
    x = sign*6.79
    for i, y in enumerate((-.52, -9.48)):
        m.box(STEEL, (x, y, .21), (.89, .93, .42), .048)
        m.box(SEA, (x, y, 1.89), (.42, .49, 3.34))
        m.box(ORANGE, (x, y, 3.72), (.79, .79, .71), .05)
        m.solid(f"fuss{sign}_{i}", (x, y, 1.95), (.78, .82, 3.9))
        for h in (.48, 3.21):
            m.box(RUST, (x, y, h), (.55, .65, .108), last=1)
        for side in (-1, 1):
            m.disk(GOLD, (x+.41*side, y, 3.75), .114, .064, "x", 12, 0)

    def bow(t):
        return x, -.52-8.96*t, PITCH+5.23*sin(pi*t)**.72

    for level, count in enumerate((24, 14, 8)):
        arc = [bow(i/count) for i in range(count+1)]
        m.put(ORANGE, gw.sweep((.36, .51), arc), first=level, last=level)
        if level < 2:
            stripe = [(u+sign*.189, v, h) for u, v, h in arc]
            m.put(GOLD, gw.sweep((.026, .111), stripe), first=level, last=level)
    for i in range(1, 10):
        top = bow(i/10)
        m.tube(STEEL, [(x, top[1], 3.57), top], .033, 1, sides=6)
        m.disk(BONE, (x, top[1], top[2]-.35), .066, .18, sides=8, last=0)
    m.tube(SEA, [(x, -.6, 3.36), (x, -9.4, .45)], .12, 1)
    m.tube(SEA, [(x, -9.4, 3.36), (x, -.6, .45)], .12, 1)
    m.solid(f"fachwerk{sign}", (x, -5, 1.73), (.31, 8.86, 3.46))


def fence(m, name, x, y, w, d, posts):
    height = PITCH+1.12
    m.box(GRAIN, (x, y, height), (w+.109, d+.109, .096), .015)
    for h in (.13, .52, .81):
        m.box(ZINC, (x, y, PITCH+h), (w+.034, d+.034, .031), last=1)
    for i in range(posts+1):
        t = i/posts-.5
        u, v = x+t*w, y+t*d
        m.box(SEA, (u, v, PITCH+.53), (.099, .099, 1.1))
        m.box(ORANGE, (u, v, PITCH+.97), (.108, .108, .078), last=1)
        m.box(STEEL, (u, v, PITCH+.043), (.196, .196, .086), last=0)
    m.solid(name, (x, y, PITCH+.56), (w+.104, d+.104, 1.12))


def platform(m):
    """Deck at 3.84 m, clear entry between the two north rail ends."""
    m.box(SEA, (0, -5, 3.597), (14, 10, .318))
    m.box(OAK, (0, -5, 3.79), (14, 10, .10), first=2)
    m.solid("deck", (0, -5, 3.64), (14, 10, .4))
    for j in range(40):
        m.box(GRAIN, (0, -.125-j*.25, 3.788), (14, .243, .104), last=1)
        for x in (-5.85, 5.85):
            m.disk(STEEL, (x, -.125-j*.25, 3.841), .016, .006, sides=8, last=0)
    for x in (-4.2, 0, 4.2):
        m.box(STEEL, (x, -5, 3.29), (.23, 9.95, .34), last=1)
    for y in (-.6, -9.4):
        m.box(INK, (0, y, 3.14), (13.7, .27, .38))
    for side in (-1, 1):
        truss(m, side)
        fence(m, "seite"+str(side), side*6.3, -5, 0, 9.77, 8)
        fence(m, "zugang"+str(side), side*3.79, -.115, 5.02, 0, 4)
        for y in (-.54, -9.46):
            m.box(lamp("#FFD081"), (side*6.29, y, 4.758), (.14, .18, .155), .022, 1)
    fence(m, "blick", 0, -9.885, 12.6, 0, 10)
    m.disk(SEA, (0, -5, 3.844), 1.93, .01, sides=56)
    m.put(rose, gw.panel(profile_circle(1.924, sides=56), at=(0, -5, 3.851)), 1)


def bench(m):
    """Bolt the same bent steel brackets to the landing and the observation deck."""
    for i in range(4):
        m.box(GRAIN, (0, -.191+i*.138, .438), (2.067, .127, .073), .012)
    for i in range(3):
        m.box(GRAIN, (0, .292+i*.028, .652+.14*i), (2.067, .064, .127), .011, turn=(-11, 0, 0))
    for s in (-1, 1):
        x = s*.855
        m.box(SEA, (x, .037, .065), (.193, .641, .131), .024)
        m.tube(SEA, [(x, -.189, .058), (x, -.189, .375), (x, .306, .375), (x, .39, 1.01)], .057)
        m.tube(ORANGE, [(x, .26, .722), (x, -.182, .722), (x, -.209, .435)], .033, 1, .063)
        for i in range(3):
            m.disk(GOLD, (x, .248+i*.028, .652+.14*i), .025, .04, "y", 8, 0)
    m.solid("sitz", (0, .042, .49), (2.067, .61, .98))


def viewer(m):
    m.disk(INK, (0, 0, .057), .364, .114, sides=24)
    m.lathe(SEA, (0, 0, .11), [(.267, 0), (.19, .13), (.123, .16), (.104, 1.16), (.168, 1.22)])
    m.disk(GOLD, (0, 0, 1.335), .196, .11)
    for s in (-1, 1):
        x = s*.124
        m.disk(ORANGE, (x, 0, 1.561), .112, .48, "y")
        m.disk(INK, (x, -.211, 1.561), .122, .138, "y")
        m.disk("#469AA5", (x, -.282, 1.561), .093, .011, "y", 16, 1)
        m.disk(INK, (x*.66, .266, 1.561), .062, .105, "y", 16, 1)
        m.disk(ZINC, (x, .161, 1.561), .118, .028, "y", 20, 0)
        m.box(SEA, (s*.276, 0, 1.435), (.06, .115, .384), .024, 1)
        m.disk(GOLD, (s*.307, 0, 1.56), .084, .053, "x", 16, 0)
        m.tube(INK, [(s*.245, -.084, 1.54), (s*.369, -.084, 1.54),
                     (s*.369, .098, 1.28)], .028, 0, .05)
    m.box(STEEL, (0, 0, 1.438), (.57, .146, .18))
    m.solid("glas", (0, 0, .82), (.582, .516, 1.64))


def wind(m):
    m.disk(SEA, (0, 0, .19), .28, .38)
    m.disk(BONE, (0, 0, 2.3), .063, 4.6)
    for i in range(5):
        m.disk(ORANGE, (0, 0, .55+i*.83), .068, .27, last=1)
    m.oval(GOLD, (0, 0, 4.6), (.121, .121, .147), last=1)
    m.disk(STEEL, (.303, 0, 4.37), .03, .612, "x", 8)
    for i in range(4):
        a = i*pi/2
        m.tube(INK, [(0, 0, 4.37), (.59, cos(a)*.335, 4.37+sin(a)*.335)], .022, 1)
    for i in range(7):
        r = .355-i*.037
        m.put(ORANGE if i%2 == 0 else CREAM, gw.revolve(
            [(r, 0), (r-.037, .326)], axis="+x", sides=20, at=(.59+i*.313, 0, 4.37-i*.0665), turn=(0, 12, 0)))
    m.solid("mast", (0, 0, 2.31), (.27, .27, 4.62))


assets = {
    "story_bogen": platform,
    "story_bogenbank": bench,
    "story_fernrohr": viewer,
    "story_windsack": wind,
    "story_ostkamm": partial(notice, title="Himmelsbogen", subline="OSTKAMM   /   332 M   /   SÜDBLICK"),
}
