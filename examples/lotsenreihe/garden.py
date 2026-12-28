"""Garden boundaries, dense beach roses and small-format brick paving."""

from functools import lru_cache, partial
from math import cos, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.cladding import open_box
from finishes import ASH, FOAM, GOLD, INK, LINEN, OAK, WHITE, timber

CEDAR = partial(timber, (173, 131, 96))


@lru_cache
def clinker():
    image = Image.new("RGB", (192, 192), "#BCA696")
    draw, rng = ImageDraw.Draw(image), Random(81)
    for row in range(8):
        for col in range(5):
            x, y = 48*col - (row % 2)*24, 24*row
            paint = rng.choice(("#A85F46", "#B27059", "#B9684B", "#AD7056", "#BD8161"))
            draw.rounded_rectangle((x+1, y+1, x+47, y+23), 2, paint)
            draw.line((x+3, y+2, x+43, y+2), "#CE8C70")
    return image


def paving(m, brick):
    """The narrow brick path extends to the pavement. Decks tile along the terrace."""
    w, d = (1.84, 1.76) if brick else (3.20, 4)
    paint = clinker if brick else CEDAR
    body = m.box(OAK if not brick else INK, (0, 0, .006), (w, d, .012), .002)
    m.top(body, paint)
    m.parts[-1][1].uv0[:] *= (2, 2) if brick else (1, 3)
    if m.near:
        for side in (-1, 1):
            at = (side*(w/2-.038), 0, .014)
            m.put(ASH if not brick else LINEN, open_box((.065, d-.011, .004), "-z", at=at))
    if m.fine and not brick:
        for side in (-1, 1):
            for i in range(8):
                m.disc(INK, (side*(w/2-.039), i*.505-1.771, .017), .009, .002, sides=6)


def fence(m, tall):
    w, h = (2.68, 1.68) if tall else (2.18, .90)
    colour = INK if tall else WHITE
    m.solid("fence", (0, 0, h/2), (w, .122, h))
    for side in (-1, 1):
        x = side*(w/2-.057)
        m.box(colour, (x, 0, h/2), (.108, .122, h))
        if m.near:
            m.box(ASH if tall else WHITE, (x, 0, h+.026), (.113, .145, .052))
            if m.fine:
                m.put(colour, gw.loft([(.108, .137), (.021, .021)], .068, at=(x, 0, h+.052)))
    if tall:
        for i in range(13 if m.near else 5):
            step = 1.56/(13 if m.near else 5)
            m.box(OAK if i % 2 else ASH, (0, 0, .065+(i+.5)*step), (w-.222, .058, step-.026))
    else:
        for z in (.226, .647):
            m.box(FOAM, (0, .031, z), (w-.222, .041, .081))
        count = (13, 11, 7)[m.lod]
        for i in range(count):
            x = (i-(count-1)/2)*1.95/count
            top = .714 + .117*(x*x)
            width = 1.12/count
            m.box(WHITE, (x, -.014, .5*(top+.036)), (width, .048, top-.036))
            if m.fine:
                m.put(WHITE, gw.loft([(width, .048), (.01, .047)], .076, at=(x, -.014, top)))


def flower(m, x, y, z, radius, pink):
    """A low-poly folded corolla, with a bright centre in the close model."""
    points = [(0, 0, -.024)]
    count = 10 if m.fine else 5
    for i in range(count):
        r = radius*(1 if i % 2 else .8)
        points.append((r*cos(tau*i/count), r*sin(tau*i/count), .023 if i % 2 else .005))
    faces = [(0, i+1, (i+1) % count+1) for i in range(count)]
    angle = 42 if y < 0 else -42
    m.put(pink, gw.mesh(points, faces, at=(x, y, z), turn=(angle, 0, 0), crease_deg=38))
    if m.fine:
        m.oval(GOLD, (x, y, z-.004), (.021, .021, .021), sides=5)


def roses(m):
    """One uneven bed spans a single picket bay. Leaves stay above a low root collider."""
    m.solid("roots", (0, 0, .278), (1.948, .501, .556))
    rng = Random(31)
    m.box("#654532", (0, 0, .036), (2.043, .575, .072), .021)
    for i in range(5):
        x = (i-2)*.404
        y = .043*sin(i*1.94)
        h = (.51, .66, .624, .747, .611)[i]
        m.oval(("#46733E", "#30593A", "#698641")[i % 3], (x, y, h/2), (.356, .331, h/2), sides=8)
        if not m.near:
            continue
        for sign in (-1, 1):
            m.oval("#688D48" if sign == 1 else "#537939", (x+.076*sign, y+.183*sign, h*.747),
                   (.198, .177, .186), sides=6)
        for j in range(7 if m.fine else 3):
            u = x+rng.uniform(-.165, .165)
            v = y+rng.uniform(-.305, .305)
            z = h+.065-abs(v)*.36+rng.uniform(-.022, .066)
            flower(m, u, v, z, rng.uniform(.066, .103), ("#E65C76", "#FCADA8", "#FFE0C7")[(i+j) % 3])
