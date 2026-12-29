"""Fresh cod and smoked herring. Local +Z points from the nose towards the forked tail."""

from math import cos, radians, sin, tau

import greenware as gw
from dock import INK

FRESH = ("#36535B", "#749592", "#DBDFCB", "#63908C")
SMOKED = ("#8A431E", "#DF8736", "#F8B250", "#B95D24")


def fish(m, centre, colours, size=1, on_side=None):
    """The same fish can hang in the smoker or rest on its side in a tray of ice."""
    cx, cy, cz = centre
    dark, flank, belly, fin = colours
    angle = radians(on_side or 0)
    c, s = cos(angle), sin(angle)

    def point(x, y, z):
        if on_side is not None:
            x, y, z = x*c-z*s, x*s+z*c, -y
        return cx+x*size, cy+y*size, cz+z*size

    sections = [(-.299, .012, .012), (-.206, .08, .066), (-.081, .097, .069),
                (.085, .076, .049), (.243, .024, .021)]
    n = 8 if m.fine else 5
    skin = {dark: [], flank: [], belly: []}
    vertices = [point(w*cos(i*tau/n), d*sin(i*tau/n), z)
                for z, w, d in sections for i in range(n)]
    for i in range(n):
        side = cos((i+.5)*tau/n)
        layer = skin[dark if side > .62 else belly if side < -.62 else flank]
        for j in range(len(sections)-1):
            a, b = j*n+i, j*n+(i+1) % n
            layer.extend([(a, b, b+n), (a, b+n, a+n)])
    for colour, faces in skin.items():
        m.put(colour, gw.mesh(vertices, faces))
    for sign in (-1, 1):
        m.face(fin, point(sign*.022, 0, .21), point(sign*.115, 0, .413),
               point(0, 0, .347), point(0, 0, .218))
    m.face(dark, point(.086, 0, -.09), point(.14, 0, .038), point(.067, 0, .072))
    if m.fine:
        m.face(fin, point(.017, -.072, -.148), point(-.068, -.06, -.021), point(-.041, -.068, -.138))
        m.beam(dark, point(.041, -.062, -.184), point(-.027, -.067, -.165), size*.011)
        m.oval(INK, point(.013, -.06, -.234), (.016*size,)*3, sides=6)
