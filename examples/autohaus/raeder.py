"""An alloy face can sit on a car axle or on the showroom rack."""

from math import cos, degrees, sin, tau

from karosserie import AXLES, RADIUS


def rim(m, centre, side=0, spokes=5, paint="chrome"):
    axis = {0: "-y", 1: "+x", -1: "-x"}[side]
    x, y, z = centre

    def point(dx, dz, depth):
        if not side:
            return x+dx, y-depth, z+dz
        return x+side*depth, y+side*dx, z+dz

    turn = (90, 0, 90*side)
    m.disc("silver", point(0, 0, 0), .229, .035, axis, 24)
    if m.lod == 2:
        return
    m.ring("graphite", point(0, 0, .019), .198, turn=turn, sides=24)
    for i in range(spokes):
        a = tau*i/spokes
        p = point(.121*sin(a), .121*cos(a), .032)
        angle = (0, degrees(a)+12, side*90)
        width = .061 if spokes < 7 else .034
        if m.lod:
            m.panel(paint, p, width, .173, turn=angle)
        else:
            m.box(paint, p, (width, .025, .173), turn=angle)
    m.disc(paint, point(0, 0, .044), .073, .024, axis, 16)
    if not m.lod:
        m.ring("ink", point(0, 0, .058), .043, turn=turn, sides=16)
        m.ring("gold", point(0, 0, .06), .023, turn=turn, sides=12)


def wheels(m):
    for axle in AXLES:
        for s in (-1, 1):
            axis = "+x" if s == 1 else "-x"
            if m.lod == 0:
                tyre = [(.293, 0), (RADIUS, .043), (RADIUS, .17), (.327, .204), (.292, .221)]
                m.lathe("rubber", (.683*s, axle, RADIUS), tyre, axis=axis, sides=24)
                m.ring("cream", (.906*s, axle, RADIUS), .284, .263, turn=(0, 90*s, 0), sides=24)
            else:
                m.disc("rubber", (.792*s, axle, RADIUS), RADIUS, .225, axis, 32)
            rim(m, (.902*s, axle, RADIUS), s)
