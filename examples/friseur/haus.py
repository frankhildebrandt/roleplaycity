"""14 × 13 m envelope. The south threshold is at the origin, the floor at 12 mm."""

from examples.cladding import open_box
from fassade import frontage
from material import BRASS, CREAM, DEEP, GLASS, LINEN, TEAL, WALNUT, reeded, terrazzo, zellige


def floor(m):
    m.put(DEEP, open_box((13.864, 13, .012), "+z", at=(0, 6.5, .006)))
    m.panel(terrazzo, (0, 6.5, .012), 13.864, 13, (-90, 0, 0), (9, 8.45))
    if not m.near:
        return
    for side in (-1, 1):
        for x, w, finish in ((1.38, .079, TEAL), (1.46, .023, BRASS), (5.962, .051, TEAL)):
            m.box(finish, (x*side, 5.01, .014), (w, 8.712, .004))
        for y in (.734, 9.156):
            m.box(TEAL, (3.704*side, y, .014), (4.465, .079, .004))
        m.box(BRASS, (3.72*side, 9.48, .014), (1.32, .312, .004))
    m.box(BRASS, (0, .545, .014), (2.396, .101, .004))


def sidewall(m, s):
    """Continuous sightline through the upper lights, solid wall behind each mirror."""
    x = s*6.81
    at, size = (x, 6.7825, 1.322), (.26, 11.875, 2.644)
    m.solid(f"seite_{s}", at, size)
    m.put(CREAM, open_box(size, "-x", "+x", at=at))
    for sign in (-1, 1):
        turn = (0, 0, sign*90)
        finish = zellige if m.near else (TEAL if sign == s else CREAM)
        m.panel(finish, (x+sign*.13, 6.7825, .553), 11.875, 1.106, turn, (17, 1.56))
        m.panel(CREAM, (x+sign*.13, 6.7825, 1.875), 11.875, 1.538, turn)
    m.wall(f"sturz_{s}", LINEN, (x, 6.68, 3.313), (.26, 12.08, .174))
    for i, (centre, length) in enumerate(((.96, .23), (3.731, .234), (9.365, .454), (12.504, .432))):
        m.wall(f"strebe_{s}_{i}", TEAL, (x, centre, 2.935), (.26, length, .582))
    if s > 0:
        m.put(GLASS, open_box((.081, 2.697, .562), "-x", "+x", at=(x, 10.946, 2.93)))
        for sign in (-1, 1):
            m.panel(reeded if m.near else GLASS, (x+sign*.0405, 10.946, 2.93), 2.697, .562,
                    (0, 0, sign*90), (5, 1))
    if not m.near:
        return
    for h, d, w, finish in ((.146, .292, .338, DEEP), (1.078, .08, .339, WALNUT),
                             (1.143, .024, .317, BRASS), (2.643, .094, .335, TEAL),
                             (3.23, .097, .304, TEAL)):
        m.box(finish, (x, 6.685, h), (w, 12.077, d))
    for y in (1.91, 2.76, 4.672, 5.574, 6.476, 7.378, 8.28, 10.501, 11.39):
        m.box(DEEP, (x, y, 2.943), (.151, .058, .571))
    for y in (1.03, 3.72, 5.574, 7.378, 9.36, 12.54):
        m.box(TEAL, (s*6.947, y, 1.454), (.089, .245, 2.32))
        if m.fine:
            m.box(BRASS, (s*6.994, y, 1.62), (.012, .04, 1.87))


def rear(m):
    """Keep the staff opening and tile the two blind windows into the outer face."""
    m.solid("rueckwand", (1.92, 12.85, 1.7), (10.04, .26, 3.4))
    m.solid("ecke", (-6.35, 12.85, 1.7), (1.18, .26, 3.4))
    m.solid("fensterbank", (-4.43, 12.85, .62), (2.66, .26, 1.24))
    m.solid("fenstersturz", (-4.43, 12.85, 3.09), (2.66, .26, .62))

    def plaster(left, right, low, high):
        m.box(CREAM, ((left+right)/2, 12.85, (low+high)/2), (right-left, .26, high-low))

    back = (0, 0, 180)
    m.put(CREAM, open_box((13.88, .26, 1.106), "-y", "+y", at=(0, 12.85, .553)))
    m.panel(zellige if m.near else TEAL, (0, 12.98, .553), 13.88, 1.106, back, (20, 1.6))
    m.panel(zellige if m.near else CREAM, (0, 12.72, .553), 13.88, 1.106, tiles=(20, 1.6))
    plaster(-6.94, -5.76, 1.106, 3.4)
    plaster(-5.76, -3.1, 1.106, 1.24)
    plaster(-5.76, -3.1, 2.78, 3.4)
    plaster(-3.1, 6.94, 1.106, 1.858)
    plaster(-3.1, 6.94, 2.632, 3.4)
    for a, b in ((-3.1, -1.636), (1.636, 3.014), (6.286, 6.94)):
        plaster(a, b, 1.858, 2.632)
    for x in (0, 4.65):
        m.panel(CREAM, (x, 12.72, 2.245), 3.272, .774)
        if m.near:
            m.put(TEAL, open_box((3.272, .26, .774), "+y", at=(x, 12.85, 2.245), turn=back,
                                  window=(3.147, .658)))
            m.panel(reeded, (x, 12.98, 2.245), 3.147, .658, back, (6, 1))
            for i in range(-3, 4):
                m.box(DEEP, (x+i*.4, 12.992, 2.245), (.037, .016, .683))
        else:
            m.panel(GLASS, (x, 12.98, 2.245), 3.272, .774, back)
    if not m.near:
        return
    for x in (-5.753, -4.87, -3.991, -3.111):
        m.box(DEEP, (x, 12.857, 2.013), (.071, .161, 1.564))
    for z in (1.23, 2.374, 2.76):
        m.box(TEAL, (-4.43, 12.857, z), (2.708, .176, .082))
    m.box(DEEP, (0, 12.858, .131), (13.895, .284, .262))
    m.box(BRASS, (0, 12.858, 1.138), (13.895, .284, .039))
    m.box(DEEP, (0, 12.967, 3.308), (13.882, .054, .167))
    for x in (-6.83, -2.55, 2.55, 6.83):
        m.box(TEAL, (x, 12.98, 1.787), (.183, .036, 3.056))
        if m.fine:
            m.box(BRASS, (x, 12.998, 2.179), (.033, .004, 1.874))


def rooms(m, side):
    """One pocket-door bay per side, flanking the open shampoo alcove."""
    x = 3.72*side
    m.wall(f"trennung_{side}", CREAM, (2.55*side, 11.165, 1.7), (.18, 3.11, 3.4))
    m.solid(f"innen_{side}", (2.76*side, 9.48, 1.7), (.6, .26, 3.4))
    m.solid(f"aussen_{side}", (5.53*side, 9.48, 1.7), (2.3, .26, 3.4))
    m.solid(f"tuer_{side}", (x, 9.48, 2.92), (1.32, .26, .96))
    jamb, head = (.12, .138) if m.near else (0, 0)
    m.box(CREAM, ((2.76-jamb/2)*side, 9.48, 1.7), (.6-jamb, .26, 3.4))
    m.box(CREAM, ((5.53+jamb/2)*side, 9.48, 1.7), (2.3-jamb, .26, 3.4))
    m.box(CREAM, (x, 9.48, 2.92+head/2), (1.32+2*jamb, .26, .96-head))
    if not m.near:
        return
    for sign in (-1, 1):
        m.box(TEAL, (x+.72*sign, 9.48, 1.22), (jamb, .349, 2.44))
        m.box(BRASS, (x+.709*sign, 9.299, 1.215), (.025, .025, 2.426))
    m.box(DEEP, (x, 9.48, 2.509), (1.32+2*jamb, .361, head))
    m.box(TEAL, (2.499*side, 9.344, 1.712), (.161, .164, 3.345))
    m.box(BRASS, (2.499*side, 9.255, 1.695), (.037, .03, 3.26))
    for u in (2.45, 2.65):
        m.panel(zellige, (side*u, 11.166, .618), 3.106, 1.21,
                (0, 0, side*(-90 if u < 2.55 else 90)), (4.4, 1.72))
    m.box(WALNUT, (side*2.55, 11.17, 1.23), (.264, 3.085, .072))


def roof(m):
    """Standing-seam roof, raised fascia and shallow ceiling beams."""
    m.wall("decke", LINEN, (0, 6.691, 3.51), (13.91, 12.582, .22))
    m.box(DEEP, (0, 6.711, 3.69), (14, 12.578, .14))
    m.box(TEAL, (0, 6.689, 3.814), (13.84, 12.497, .108))
    if not m.near:
        return
    m.box(BRASS, (0, 6.686, 3.588), (13.989, 12.596, .044))
    for x in (-6.604, -2.496, 2.496, 6.604):
        m.box(WALNUT, (x, 6.67, 3.341), (.152, 12.07, .118))
        m.box(BRASS, (x, 6.67, 3.274), (.049, 12.036, .017))
    for y in (.732, 3.751, 9.48, 12.612):
        m.box(TEAL, (0, y, 3.309), (13.287, .173, .158))
    if m.fine:
        for i in range(-13, 14):
            m.box(DEEP, (i*.504, 6.79, 3.886), (.041, 12.19, .053))


def haus(m):
    floor(m)
    frontage(m)
    rear(m)
    for side in (-1, 1):
        sidewall(m, side)
        rooms(m, side)
    roof(m)
    if m.near:
        m.box(WALNUT, (0, 12.689, 1.23), (13.346, .061, .072))
