"""A spring balance in the corner of the fruit stall."""

from functools import cache
from math import cos, sin, tau

from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front
from .finishes import BRASS, CREAM, INK, RED, SILVER, TEAL, ZINC, lettering


@cache
def dial():
    image = Image.new("RGB", (192, 192), CREAM)
    d = ImageDraw.Draw(image)
    d.ellipse((4, 4, 187, 187), outline=TEAL, width=4)
    for i in range(50):
        a = tau*i/50
        u, v = sin(a), -cos(a)
        r = 71 if i%10==0 else 78
        d.line((96+r*u, 96+r*v, 96+83*u, 96+83*v), INK, 3 if i%10==0 else 2)
        if i%10 == 0:
            lettering(d, (96+55*u, 96+55*v), str(i//10), 25, INK, 26)
    lettering(d, (96, 123), "kg", 16, TEAL, 35)
    d.polygon(((90, 107), (96, 23), (102, 107)), RED)
    d.ellipse((89, 89, 103, 103), BRASS)
    return image


def scale(m):
    if not m.near:
        return
    x, y = .816, -.52
    m.rail(TEAL, [(x, -.636, 2.213), (x, y, 2.16), (x, y, 1.601)], .008, .034, 6)
    body = m.disc(TEAL, (x, y, 1.788), .109, .073, "+y", 28)
    front(m, body, dial())
    front(m, body, dial(), rear=True)
    for i in range(3):
        a = tau*i/3+.48
        edge = (x+.142*cos(a), y+.142*sin(a), 1.341)
        m.rail(ZINC, [(x, y, 1.614), edge], .004, sides=5)
    m.lathe(BRASS, (x, y, 1.271), [(.064, 0), (.119, .032), (.15, .076),
                                  (.141, .076), (.105, .034), (.055, .008)], sides=24)
    if m.fine:
        m.disc(SILVER, (x, y, 1.617), .016, .038, sides=10)
        m.disc(BRASS, (x, y, 1.925), .02, .087, sides=10)
