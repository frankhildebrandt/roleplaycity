"""Shared compass, curved silhouettes and repeating layouts in a 192-unit square."""

from cmath import rect
from math import cos, sin, tau

from tile import SIZE, curve


THREAD = (236, 0, 133)
GOLD = (0, 230, 131)
HALF = (91, 0, 125)
DUSK = (0, 0, 80)


def grid(columns, rows, stagger=True):
    """One centre per repeat, with alternate rows offset by half a cell."""
    for row in range(rows):
        for col in range(columns):
            yield complex((col + (.5 if row % 2 == 0 or not stagger else 1))*SIZE/columns,
                          (row+.5)*SIZE/rows)


def arc(center, radius, start=0, span=1, steps=48):
    return [center + rect(radius, tau*(start + span*i/steps)) for i in range(steps+1)]


def box(x, y, w, h):
    p = complex(x, y)
    return [p, p+w, p+w+h*1j, p+h*1j]


def leaf(a, b, width=.42):
    mid = (a+b)/2
    side = (b-a)*width*1j
    return curve(a, mid+side, b) + curve(b, mid-side, a)


def star(p, radius, count=5, inside=.46, angle=-.25):
    return [p + rect(radius*(inside if i % 2 else 1), tau*(angle+i/(2*count))) for i in range(2*count)]


def heart(p, radius):
    right = (curve(p+.91j*radius, p+radius*(1.4-.32j), p+radius*(.68-.71j))
             + curve(p+radius*(.68-.71j), p+radius*(.34-.91j), p-.45j*radius))
    return right + [complex(2*p.real-z.real, z.imag) for z in reversed(right)]


def wave(p, width, height, count=1):
    return [p + width*i/96 + 1j*height*sin(tau*i*count/96) for i in range(97)]


def conch(p, radius):
    """A scallop shell with a fluted edge and short hinge."""
    hinge = p + radius*.71j
    tips = [hinge + rect(radius*(1.38 + .29*cos(tau*i/9)), tau*(i/26-.25)) for i in range(-4, 5)]
    edge = []
    for a, b in zip(tips, tips[1:]):
        edge.extend(curve(a, (a+b)*.5+(a-hinge)*.17, b))
    return hinge, tips, [hinge-radius*.24, *edge, hinge+radius*.24]


def anchor(tile, p, radius, ink, center):
    """Ring, stock and asymmetric flukes in one continuous ink."""
    top = p - .68j*radius
    tile.dot(top, .26*radius, ink)
    tile.dot(top, .125*radius, center)
    tile.stroke([top + .2j*radius, p + .8j*radius], ink, radius*.18)
    tile.stroke([p-(.47+.28j)*radius, p+(.47-.28j)*radius], ink, radius*.16)
    for sign in (-1, 1):
        tip = p+radius*(sign*.79+.19j)
        tile.stroke(curve(p+.8j*radius, p+radius*(sign*.67+.67j), tip), ink, .15*radius)
        tile.fill([tip+radius*(sign*.13-.27j), tip+radius*(sign*.22+.26j),
                   tip+radius*(-sign*.28+.055j)], ink)


def compass(tile, p, radius, ink, shade, center):
    tile.stroke(arc(p, radius*.69), ink, radius*.06)
    for i in range(8):
        v = rect(radius, tau*i/8)
        tip = p+v*(.69 if i%2 else 1)
        tile.fill([p, p+v*(.12-.14j), tip], ink)
        tile.fill([p, p+v*(.12+.14j), tip], shade)
    tile.dot(p, radius*.14, ink)
    tile.dot(p, radius*.075, center)
