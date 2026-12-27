"""Ground-floor studio. Coordinates are X across the front, Y inland, Z above the threshold."""

import greenware as gw

from exterior import facade, roof
from finishes import FOAM, LIME, METAL, SAND, SHELL, WHITE, ash, terrazzo
from walls import HEIGHT, VIDEO, Opening, Wall, door


def floors(m):
    def cover(paint, x0, x1, y0, y1):
        w, d = x1-x0, y1-y0
        u, v = (w/2.88, d/1.92) if paint == ash else (w/1.8, d/1.8)
        points = [(x0, y0, .012), (x1, y0, .012), (x1, y1, .012), (x0, y1, .012)]
        m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=[(0, v), (u, v), (u, 0), (0, 0)]))

    cover(terrazzo, -12.7, 12.7, .3, 7.65)
    cover(ash, -12.7, -1.35, 7.65, 22.5)
    cover(terrazzo, -1.35, 8.35, 7.65, 14)
    cover(ash, 8.35, 12.7, 7.65, 14)
    cover(terrazzo, -1.35, 12.7, 14, 22.5)
    m.box(METAL, (0, .15, .007), (2.4, .3, .014))


def offices(m):
    for x in (-8.45, -4.2, 4.2):
        Wall(m, x=x).run(.3, 4.95)
    wall = Wall(m, y=5.1, paint=LIME)
    wall.run(-12.7, -4.05, door(-10), door(-5.65))
    wall.run(4.05, 12.7, door(5.82), Opening(8.42, 12.14, 1.03, 2.62, 3))


def tracking(m):
    """Regie and isolation room see each other and the live floor through three large reveals."""
    Wall(m, y=7.65).run(-12.7, -4.65, door(-6.55))
    Wall(m, x=-4.8, paint=SAND).run(7.8, 13.7, Opening(10.65, 13.12, 1.09, 2.51))
    Wall(m, y=10.15, paint=FOAM).run(-4.65, -1.5)
    Wall(m, x=-1.35).run(10, 13.7, door(11.2))
    Wall(m, y=13.85, paint=SAND).run(-12.7, -1.5, Opening(-11.1, -6.4, 1, 2.58),
                                     Opening(-4.32, -1.96, 1.09, 2.51))
    Wall(m, x=-1.35).run(13.7, 22.5, door(15.55))


def production(m):
    Wall(m, y=7.65).run(1.5, 12.7, door(5.85), door(9.6))
    Wall(m, x=1.35).run(7.5, 13.85, door(8.55), door(11.65))
    Wall(m, y=10.7, paint=FOAM).run(1.5, 4.5)
    Wall(m, x=4.65).run(7.8, 13.85)
    Wall(m, x=8.35).run(7.8, 13.85)
    Wall(m, x=1.35, paint=WHITE, height=VIDEO).run(13.85, 22.5, door(15.55))
    Wall(m, y=14, paint=WHITE, height=VIDEO).run(1.5, 12.7, Opening(2.1, 12.05, 3.9, 4.96, 7))


def shell(m):
    floors(m)
    offices(m)
    tracking(m)
    production(m)
    facade(m)
    Wall(m, x=-12.85).run(0, 22.8, Opening(5.52, 7.2, .66, 2.92),
                           Opening(15.6, 20.86, 2.48, 3.16, 5))
    Wall(m, x=12.85).run(0, 13.85, Opening(.78, 4.24, .6, 2.9, 3),
                          Opening(5.52, 7.2, .66, 2.92))
    Wall(m, x=12.85, paint=WHITE, height=VIDEO).run(13.85, 22.8, Opening(14.55, 22.1, .46, 4.89, 5))
    Wall(m, y=22.65, paint=SHELL).run(-12.7, 1.2, Opening(-.98, .98, .61, 2.92, 2))
    Wall(m, y=22.65, paint=WHITE, height=VIDEO).run(1.2, 12.7, Opening(2.08, 12.1, 4.35, 4.91, 6))
    roof(m, HEIGHT, VIDEO)
