"""Recessed shopfront with fanlights and a 2.40 m clear sliding entrance at Y=0."""

from math import cos, pi, sin

from material import BRASS, BRONZE, CREAM, DEEP, GOLD, INK, LINEN, TEAL, TIDE, WALNUT


def fan(m, x, width):
    """Sunburst transom between the two tall display lights."""
    r, y, z = width/2-.055, .445, 2.452
    m.box(DEEP, (x, y, z), (width, .142, .094))
    if m.fine:
        m.box(BRASS, (x, y-.078, z), (width, .021, .023))
    if not m.near:
        return
    for i in range(1, 8):
        t = i*pi/8
        m.rail(BRASS, [(x, y, z), (x+r*cos(t), y, z+.54*sin(t))], .017, sides=6)
    if m.fine:
        m.rail(BRONZE, [(x+r*cos(i*pi/28), y, z+.54*sin(i*pi/28)) for i in range(29)], .027)
        m.disc(GOLD, (x, y, z+.038), .081, .134, "+y", 16)


def showcase(m, side):
    """Keep the entire display clear of the fully retracted entrance panels."""
    x = 4.38*side
    m.wall(f"bruestung_{side}", TEAL, (x, .475, .247), (3.84, .334, .494))
    m.wall(f"sprosse_{side}", DEEP, (x, .47, 1.864), (.108, .207, 2.74))
    m.wall(f"riegel_{side}", DEEP, (x, .45, 3.12), (3.84, .401, .22))
    for sign in (-1, 1):
        m.box(DEEP, (x+sign*1.88, .467, 1.783), (.102, .164, 2.55))
        fan(m, x+sign*.94, 1.88)
    if not m.near:
        return
    for z, paint, w, h in ((.091, INK, .389, .18), (.441, BRASS, .36, .038),
                           (.51, CREAM, .476, .093), (3.173, BRASS, .433, .034)):
        m.box(paint, (x, .473, z), (3.853, w, h))
    for dx in (-1.88, 0, 1.88):
        m.box(BRASS, (x+dx, .354, 1.524), (.036, .038, 1.951))
    if m.fine:
        for i in range(4):
            u = x+(i-1.5)*.939
            m.trim(TIDE, (u, .294, .307), .869, .186, .025, .04)
            m.box(BRASS, (u, .276, .301), (.09, .037, .09), turn=(0, 45, 0))


def pocket(m, x, side):
    """The recessed sliding leaf and both handles fit between the two pier faces."""
    m.solid(f"tasche_{x}", (x, .5, 1.61), (1.26, .44, 3.22))
    for y in (.301, .699):
        m.box(TEAL, (x, y, 1.61), (1.26, .042, 3.22))
    m.box(DEEP, (x, .5, 2.99), (1.26, .356, .46))
    m.box(DEEP, (2.44*side, .5, 1.389), (.032, .37, 2.778))
    if m.near:
        m.trim(DEEP, (x, .274, 1.786), .834, 1.943, .058, .026)
        m.trim(BRASS, (x, .258, 1.786), .765, 1.874, .015, .015)


def pier(m, sign, inner):
    """The inner pair houses the entrance leaves and carries both shop signs."""
    x = sign*(1.83 if inner else 6.62)
    front = .28 if inner else .155
    width = 1.26 if inner else .64
    if inner:
        pocket(m, x, sign)
    else:
        m.wall(f"pfeiler_{x}", TEAL, (x, .5, 1.61), (width, .69, 3.22))
    if not m.near:
        return
    if inner:
        width -= .092
        x += sign*.046
    for low, high, finish in ((0, .248, INK), (.248, .6285, DEEP), (.6285, .6755, BRASS),
                              (2.897, 3.055, DEEP), (3.055, 3.144, CREAM), (3.144, 3.178, BRASS)):
        m.box(finish, (x, front-.03975, (low+high)/2), (width, .0795, high-low))
    if m.fine:
        for s in (-1, 1):
            m.box(TIDE, (x+s*(width/2-.061), front-.051, 1.779), (.086, .091, 2.262))
            m.box(GOLD, (x+s*(width/2-.059), front-.103, 1.779), (.018, .018, 2.223))
        if not inner:
            for i in range(-2, 3):
                m.box(DEEP, (x+i*.075, front-.003, 1.784), (.039, .035, 2.229))


def parapet(m):
    """Stack the cap and mouldings on the parapet without hidden faces behind the bands."""
    m.solid("attika", (0, .398, 3.82), (13.88, .488, 1.2))
    low, high, trim = (3.261, 4.2075, 4.3225) if m.near else (3.22, 4.202, 4.202)
    m.box(DEEP, (0, .398, (low+high)/2), (13.88, .488, high-low))
    m.box(TEAL, (0, .339, (trim+4.4015)/2), (13.964, .56, 4.4015-trim))
    m.box(CREAM, (0, .318, 4.458), (14, .564, .113))
    if m.near:
        m.box(BRASS, (0, .349, 3.229), (13.931, .531, .064))
        m.box(INK, (0, .324, 4.247), (13.98, .566, .079))
        m.box(GOLD, (0, .312, 4.3045), (13.929, .54, .036))


def frontage(m):
    for side in (-1, 1):
        pier(m, side, True)
        pier(m, side, False)
        showcase(m, side)
        m.wall(f"zarge_{side}", DEEP, (1.246*side, .2315, 1.34), (.092, .097, 2.68))
        if m.near:
            m.box(BRASS, (1.246*side, .18, 1.342), (.035, .018, 2.664))
            m.box(WALNUT, (1.246*side, .725, 1.342), (.091, .043, 2.666))
    m.wall("eingang", DEEP, (0, .35, 2.953), (2.4, .66, .546))
    parapet(m)
    if not m.near:
        return
    for sign in (-1, 1):
        for i in range(3):
            m.box(BRASS if i == 1 else TIDE, (sign*(5.361-i*.093), .123, 3.69+i*.109),
                  (2.03-i*.185, .091, .054))
        if m.fine:
            for i in range(5):
                m.box(TEAL, (sign*(6.499+i*.075), .113, 3.776), (.047, .13, .99))
    m.box(LINEN, (0, .217, 2.691), (2.391, .365, .018))
    m.box(BRASS, (0, .032, 2.727), (2.426, .041, .07))
    for sign in (-1, 1):
        for i in range(3):
            m.box(BRASS, (sign*(.552-.045*i), .014, 2.893+i*.064), (.734-.09*i, .016, .019))
    if m.fine:
        m.box(GOLD, (0, .015, 2.957), (.176, .02, .176), turn=(0, 45, 0))
        m.box(TEAL, (0, .009, 2.957), (.123, .016, .123), turn=(0, 45, 0))
