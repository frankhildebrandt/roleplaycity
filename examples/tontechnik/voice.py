"""Condenser microphone in an elastic suspension, with a pop screen and headphones."""

from math import cos, pi, sin, tau

import numpy as np
from PIL import Image

from .finishes import BLACK, BRASS, GOLD, IVORY, MAPLE, MINT, RUBBER, SILVER, SLATE, STEEL, front


def gauze():
    """Two diagonal sets of threads with a softer patch in the centre of the screen."""
    y, x = np.indices((192, 192))
    thread = ((x+y) % 6 < 2) | ((x-y) % 6 < 2)
    light = np.maximum(0, 1-((x-103)**2+(y-90)**2)/9700)
    value = 12 + thread*15 + light*19
    return Image.fromarray((value[..., None]+[0, 5, 11]).astype("uint8"))


def grille():
    """Cross gold wire over dark foam and roll the weave over the crown."""
    y, x = np.indices((144, 240))
    value = np.where((x+y)%6 < 2, 1., np.where((x-y)%6 < 2, .75, .32))
    value *= 1-.22*(y/144)**5
    return Image.fromarray((value[..., None]*[255, 202, 110]).astype("uint8"))


def headphones(m):
    """Hang the padded headband from a short peg on the pole."""
    m.rail(STEEL, [(0, .027, 1.304), (.128, .027, 1.304), (.128, -.098, 1.304),
                   (.128, -.098, 1.334)], .009, .014)
    arc = [(.13+.088*cos(pi*i/12), -.044, 1.231+.093*sin(pi*i/12)) for i in range(13)]
    m.rail(BLACK, [(.218, -.044, 1.16), *arc, (.042, -.044, 1.16)], .012)
    for s in (-1, 1):
        m.disc(RUBBER, (.13+s*.068, -.044, 1.16), .058, .026, "+x", 20)
        m.disc(SLATE, (.13+s*.093, -.044, 1.16), .052, .029, "+x", 20)
        if m.fine:
            m.disc(MAPLE, (.13+s*.109, -.044, 1.16), .038, .009, "+x", 20)
            m.disc(BLACK, (.13+s*.115, -.044, 1.16), .017, .006, "+x", 14)
    if m.fine:
        m.rail(RUBBER, [(.22, -.044, 1.12), (.224, -.053, .948), (.168, -.067, .795),
                        (.072, -.062, .787), (.011, .023, .944)], .004, .056)


def suspension(m):
    for h in (1.486, 1.565):
        m.lathe(STEEL, (0, .028, h), [(.079, 0), (.086, 0), (.086, .011), (.079, .011), (.079, 0)], 24)
    for i in range(6):
        a = i*tau/6
        m.rail(SLATE, [(.082*cos(a), .028+.082*sin(a), z) for z in (1.49, 1.571)], .005, sides=6)
        if m.fine:
            for direction in (-1, 1):
                b = a + direction*.93
                m.rail(IVORY, [(.082*cos(a), .028+.082*sin(a), 1.494),
                               (.038*cos(b), .028+.038*sin(b), 1.563)], .0025, sides=5)


def microphone(m):
    m.solid("stand", (0, 0, .8825), (.34, .34, 1.765))
    m.disc(RUBBER, (0, 0, .014), .235, .028, sides=40)
    m.lathe(SLATE, (0, 0, .028), [(.228, 0), (.217, .014), (.067, .031), (.05, .079)], 32)
    m.disc(BLACK, (0, .028, .453), .024, .758, sides=12)
    m.disc(SILVER, (0, .028, 1.14), .013, .672, sides=12)
    m.disc(BLACK, (0, .028, 1.516), .042, .184, sides=20)
    m.lathe(grille, (0, .028, 1.605), [(.047, 0), (.048, .128), (.045, .141),
                                        (.036, .153), (.022, .16)], 32)
    m.disc(BRASS, (0, .028, 1.608), .05, .018, sides=24)
    m.rail(BLACK, [(0, .028, 1.393), (-.034, -.119, 1.4),
                   (-.041, -.156, 1.488), (-.041, -.156, 1.559)], .009, .036)
    pop = m.disc(RUBBER, (-.041, -.156, 1.639), .106, .016, "+y", 40)
    front(m, pop, gauze)
    front(m, pop, gauze, rear=True)
    m.lathe(BLACK, (-.041, -.156, 1.639), [(.097, -.012), (.109, -.012), (.109, .012),
                                         (.097, .012), (.097, -.012)], 40, (90, 0, 0))
    if m.near:
        suspension(m)
        headphones(m)
        for z, r in ((.105, .042), (.818, .034), (1.303, .023), (1.423, .026)):
            m.disc(BRASS, (0, .028, z), r, .038, sides=12)
        m.disc(MINT, (0, -.014, 1.59), .007, .005, "+y", 10)
        m.rail(RUBBER, [(0, .029, 1.47), (-.091, .065, 1.39), (-.079, .07, 1.228),
                        (-.02, .04, 1.057), (-.012, .05, .84), (-.071, .091, .41),
                        (-.09, .088, .112), (-.035, .037, .059)], .006, .06)
    if m.fine:
        for z in (1.627, 1.729):
            m.disc(BRASS, (0, .028, z), .049, .004, sides=32)
        for side in (-1, 1):
            m.box(SILVER, (side*.047, .028, 1.681), (.006, .014, .135))
        m.box(BLACK, (0, .028, 1.491), (.03, .176, .016))
        m.disc(BLACK, (-.045, .028, .819), .014, .061, "+x", 10)
