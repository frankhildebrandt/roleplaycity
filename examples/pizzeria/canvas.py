"""Striped, scalloped canvas, cast brackets and a strand of warm opaline bulbs."""

from math import cos, pi, sin

import greenware as gw

from examples.glow import lamp
from palette import BRASS, BUTTER, IRON, LINEN, RED, WINE


def awning(m):
    n = 19
    w = 6.46/n
    for i in range(n):
        paint = RED if i % 2 == 0 else LINEN
        x = w*(i-n//2)
        m.box(paint, (x, -.731, -.313), (w, 1.604, .045), turn=(23.2, 0, 0))
        if m.near:
            p = [(w*.5*cos(j*pi/8), -.84+.116*sin(j*pi/8)) for j in range(8, 17)]
            m.put(paint, gw.loft([p+[(w/2, -.61), (-w/2, -.61)]], .046, axis="-y", at=(x, -1.439, 0)))
    m.solid("canopy", (0, -.76, -.478), (6.46, 1.52, .955))
    for x in (-3.095, 0, 3.095):
        m.rail(IRON, [(x, -.057, -.98), (x, -1.45, -.67), (x, -.046, -.022)], .033)
    if m.near:
        m.disc(WINE, (0, -.087, 0), .068, 6.66, "+x")
        m.disc(BRASS, (0, -1.435, -.642), .032, 6.55, "+x")
        m.disc(IRON, (0, -1.28, -.702), .014, 6.27, "+x", 8)
        for i in range(-5, 6):
            x = i*.57
            m.disc(BRASS, (x, -1.28, -.844), .027, .278, sides=8)
            m.oval(lamp(BUTTER), (x, -1.28, -1.046), (.066, .066, .084), sides=9)
