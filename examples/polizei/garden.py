"""Loose planter, foliage and coastal flowers. Only the pot blocks a player."""

from math import cos, sin, tau

import greenware as gw


def topf(m):
    m.solid("pot", (0, 0, .264), (.603, .603, .528))
    m.lathe("ivory", (0, 0, 0), [(.232, 0), (.244, .059), (.309, .465), (.305, .501)], 24)
    if m.lod < 2:
        m.disc("navy", (0, 0, .48), .327, .096, sides=24)
        m.disc("bark", (0, 0, .526), .295, .012, sides=24)
        if not m.lod:
            m.disc("gold", (0, 0, .453), .33, .021, sides=24)
            m.disc("navy", (0, 0, .052), .25, .059, sides=24)
            for i in range(14):
                with m.frame((0, 0, 0), 360*i/14):
                    m.box("sand", (0, -.278, .247), (.029, .026, .321), turn=(9, 0, 0))


def leaf(m, at, length, width, colour, yaw, tilt):
    """Fold a pointed blade along its midrib, visible from both sides."""
    points = [(0, 0, 0), (.49*length, -width, .013), (length, 0, -.061),
              (.49*length, width, .013), (.51*length, 0, .059)]
    faces = [(4, i, (i+1) % 4) for i in range(4)]
    back = [(c+5, b+5, a+5) for a, b, c in faces]
    m.part(colour, gw.mesh(points*2, faces+back, at=at, turn=(0, tilt, yaw), crease_deg=36))


def gruenlilie(m):
    if m.lod == 2:
        m.oval("jade", (0, 0, .464), (.364, .364, .495))
        return
    for i in range(18 if not m.lod else 9):
        angle = i*137.5
        a = angle*tau/360
        reach = .059+.126*(i % 5)/4
        high = .269+.507*(i % 6)/5
        p = (cos(a)*reach, sin(a)*reach, high)
        colour = ("jade", "pine", "grass", "leaf", "spruce")[i % 5]
        m.pipe("pine", [(0, 0, -.017), p], .009, sides=5 if not m.lod else 3)
        if not m.lod:
            leaf(m, (p[0]/2, p[1]/2, high*.404), .34, .095, "jade", angle+56, -28)
        leaf(m, p, .365, .112, colour, angle, -12-(i % 6)*10)


def hortensie(m):
    if m.lod == 2:
        m.oval("grass", (0, 0, .166), (.417, .413, .243), sides=6)
        return
    for i in range(14 if not m.lod else 8):
        leaf(m, (0, 0, .047), .434, .144, ("pine", "grass", "leaf")[i % 3], 137*i, -14-9*(i % 3))
    for j in range(6):
        a = j*tau/5
        r = .271 if j < 5 else 0
        x, y = r*cos(a), r*sin(a)
        z = .363+.066*sin(2*a) if j < 5 else .508
        tint = ("lavender", "sky", "white")[j % 3]
        m.oval(tint, (x, y, z), (.156, .156, .133), sides=7)
        m.pipe("pine", [(0, 0, 0), (x, y, z)], .016, sides=5 if not m.lod else 3)
        if not m.lod:
            for i in range(6):
                b = i*tau/6
                m.oval(tint, (x+.105*cos(b), y+.105*sin(b), z+.051), (.074, .076, .071), sides=5)
