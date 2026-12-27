"""Small seasonal items for the shade house and the lower shelves of the flower tables."""

from math import cos, sin, tau

import greenware as gw

from examples.baudi.hof.druck import ALU, ASH, CLAY, CREAM, DARK, GOLD, LEAF, LIME, PETROL, STEEL
from examples.baudi.hof.pflanzen import SOIL, STEM, blossom


def giesskanne(m):
    """Keep the bow handle below the 37 cm clearance of the lower shelf."""
    m.lathe(GOLD, (0, 0, 0), [(.095, 0), (.107, .026), (.093, .193), (.068, .208)], sides=16)
    m.rail(PETROL, [(-.073, 0, .036), (-.174, 0, .068), (-.172, 0, .169), (-.074, 0, .183)],
           .012, bend=.035, sides=6)
    m.rail(PETROL, [(0, -.081, .173), (0, -.078, .312), (0, .078, .312), (0, .081, .173)],
           .013, bend=.051, sides=6)
    m.rail(GOLD, [(.075, 0, .051), (.132, 0, .076), (.267, 0, .221)], .019)
    m.lathe(STEEL, (.253, 0, .207), [(.021, 0), (.045, .031), (.046, .044)], sides=12, turn=(0, 43, 0))
    if m.near:
        m.disc(DARK, (0, 0, .21), .062, .007, sides=16)
        m.disc(PETROL, (0, 0, .036), .108, .018, sides=16)
    if m.fine:
        m.disc(ASH, (0, 0, .313), .017, .087, "+y", 12)
        m.lathe(ALU, (.285, 0, .241), [(.044, 0), (.041, .005)], sides=16, turn=(0, 43, 0))
        for i in range(7):
            c, s = cos(tau*i/7), sin(tau*i/7)
            m.oval(DARK, (.29+.018*c, .025*s, .246-.017*c), (.004, .004, .004), sides=5)


def blumenampel(m):
    """The suspension ring sits 0.925 m above the local origin, under a timber rafter."""
    m.lathe(CLAY, (0, 0, .049), [(.116, 0), (.192, .038), (.242, .147), (.234, .203)], sides=16)
    m.disc(SOIL, (0, 0, .25), .231, .012, sides=16)
    m.disc(PETROL, (0, 0, .219), .245, .044, sides=16)
    if m.near:
        for i in range(3):
            t = i*tau/3
            m.rail(STEEL, [(.233*cos(t), .233*sin(t), .21), (0, 0, .871)], .007, sides=5)
        m.rail(DARK, [(0, 0, .857), (0, 0, .918), (.04, 0, .918)], .012, sides=5)
    else:
        m.box(DARK, (0, 0, .58), (.022, .022, .689))
    m.oval(LEAF, (0, 0, .328), (.278, .265, .14), sides=8)
    for i in range((21, 12, 6)[m.lod]):
        t = i*2.4
        x, y = cos(t), sin(t)
        size = .285 + .071*sin(i*1.126)
        leaf = [(.068*x, .068*y, .305), (.271*x-.073*y, .271*y+.073*x, .297),
                (size*x, size*y, .142+.138*sin(i*3.1)), (.25*x+.077*y, .25*y-.077*x, .323),
                (.24*x, .24*y, .379)]
        faces = [(j, (j+1) % 4, 4) for j in range(4)]
        m.put((LIME, STEM, LEAF)[i % 3], gw.mesh(leaf, faces, two_sided=True))
    for i in range(8 if m.fine else 5):
        t = i*tau/(8 if m.fine else 5)
        centre = (.225*sin(t), -.225*cos(t), .403+.047*cos(t*3))
        paint = (CREAM, "#ED5370", "#FF8D70")[i % 3]
        if m.fine:
            blossom(m, "Petunien", centre, paint, t*360/tau)
        else:
            m.oval(paint, centre, (.073, .073, .068), sides=6)
