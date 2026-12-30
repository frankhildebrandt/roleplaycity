"""Open walk-in bathroom. The partition uses the same facade datum as the guest room."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle

import finishes
import surfaces
from examples.cladding import open_box
from palette import (BRASS, BRONZE, CORAL, FOAM, GLASS, GOLD, INK, MINT, NAVY, OAK,
                     PETROL, SEA, SHELL, WHITE)
from turning import handle, turned


def partition(m):
    """Keep 1.12 m clear between the jambs. No threshold or solid on the tiled floor."""
    for name, pos, size in (("links", (-2.476, 4.58, 1.52), (.748, .12, 3.04)),
                            ("rechts", (-.712, 4.58, 1.52), (.532, .12, 3.04)),
                            ("sturz", (-1.54, 4.58, 2.665), (1.124, .12, .75)),
                            ("wand", (-.506, 5.83, 1.52), (.12, 2.38, 3.04))):
        if name == "wand":
            m.put(SHELL, open_box(size, "-x", at=pos), last=1)
            m.box(SHELL, pos, size, first=2)
        else:
            m.box(SHELL, pos, size)
        m.solid(name, pos, size)
    for x in (-2.137, -.943):
        m.box(PETROL, (x, 4.58, 1.17), (.088, .184, 2.34), .008, 1)
    m.box(PETROL, (-1.54, 4.58, 2.30), (1.264, .163, .09))
    m.box(OAK, (-1.54, 4.48, 2.36), (1.315, .094, .061), .009, 1)
    m.print(surfaces.ceramic, (-1.67, 6.95, 1.4), 2.2, 2.77, last=1)
    m.print(surfaces.ceramic, (-2.778, 5.808, 1.4), 2.345, 2.77, (0, 0, 90), 1)
    m.print(surfaces.ceramic, (-.566, 5.83, 1.3925), 2.38, 2.785, (0, 0, -90), 1)
    m.print(SHELL, (-.566, 5.83, 2.9125), 2.38, .255, (0, 0, -90), 1)
    m.print(surfaces.tiles, (-1.665, 5.751, .017), 2.26, 2.428, (-90, 0, 0), 1)
    for x in (-2.476, -.712):
        m.box(SEA, (x, 4.51, .566), (.748 if x < -2 else .532, .02, 1.115), last=1)
    m.box(MINT, (-.431, 5.784, .566), (.032, 2.457, 1.129), last=1)
    m.box(PETROL, (-.41, 5.793, 1.141), (.069, 2.46, .06), last=1)


def basin(m):
    """Vanity, ceramic basin and brass mixer share a floor pivot under the bowl."""
    m.box(NAVY, (0, .016, .145), (.598, .377, .255), last=1)
    m.box(PETROL, (0, 0, .452), (.692, .426, .637), .015)
    for s in (-1, 1):
        m.box(MINT, (s*.167, -.216, .456), (.316, .026, .56), .009, 1)
        m.disk(BRASS, (s*.049, -.242, .624), .021, .04, "y", 10, 0)
    m.box(finishes.BIRCH, (0, 0, .761), (.747, .50, .07), .016)
    turned(m, WHITE, [(.108, 0), (.146, .015), (.182, .046), (.197, .088), (.2, .106),
           (.198, .114), (.193, .118), (.181, .118), (.176, .114), (.151, .061),
           (.106, .024), (0, .024)], (0, 2, 6, 8, 10, 11), (0, 6), sides=36, at=(0, -.035, .796))
    m.disk(INK, (0, -.035, .822), .026, .006, sides=12, last=0)
    m.tube(BRASS, [(0, .181, .795), (0, .181, 1.029), (0, -.012, 1.029),
                   (0, -.012, .986)], .017, 1, .038, 12)
    for x, color in ((-.105, CORAL), (.105, SEA)):
        m.disk(BRASS, (x, .187, .832), .032, .081, sides=16, last=0)
        m.disk(color, (x, .187, .875), .024, .012, sides=16, last=0)
    m.solid("waschtisch", (0, 0, .457), (.74, .493, .914))


def mirror(m):
    m.disk(BRONZE, (0, 0, 0), .347, .069, "y", 48)
    m.lathe(finishes.spun_brass, (0, 0, 0), [(.325, .027), (.325, .041), (.321, .049),
            (.312, .053), (.289, .053), (.282, .048)], 48, 0, axis="-y")
    m.put(BRASS, gw.cylinder(.325, .03, axis="-y", at=(0, -.022, 0), sides=48), first=1, last=1)
    m.disk(GLASS, (0, -.051, 0), .283, .027, "y", 48)
    for i in range(8):
        m.disk(GOLD, (.305*cos(tau*i/8), -.054, .305*sin(tau*i/8)), .011, .015, "y", 8, 0)
    for i in range(2):
        m.box(FOAM, (-.123 + i*.047, -.066, .065), (.018, .003, .227+i*.092),
              last=1, turn=(0, 35, 0))


def porcelain(m, finish, z, height, radii, profile):
    """Press a sequence of oval rings into a continuous bowl or lid."""
    w, d = radii
    for level, count in enumerate((36, 16, 8)):
        rings = (profile, (profile[0], 1, profile[-1]), (profile[0], profile[-1]))[level]
        oval = [(w*cos(i*tau/count), d*sin(i*tau/count)) for i in range(count)]
        forms = [[(r*x, r*y) for x, y in oval] for r in rings]
        m.put(finish, gw.loft(forms, height, at=(0, -.068, z), crease_deg=55), first=level, last=level)


def wc(m):
    m.box(SHELL, (0, .189, .164), (.231, .188, .328), .026, 1)
    m.box(SHELL, (0, .233, .541), (.424, .179, .538), .034)
    m.box(WHITE, (0, .231, .813), (.442, .20, .053), .014, 1)
    m.disk(BRONZE, (0, .216, .842), .037, .008, sides=24, last=0)
    m.disk(BRASS, (0, .216, .847), .029, .005, sides=24, last=0)
    turned(m, SHELL, [(.17, 0), (.173, .012), (.172, .043), (.149, .14),
           (.144, .184), (.15, .226), (.176, .291)], (0, 2, 4, 6), (0, 6), at=(0, -.048, 0))
    porcelain(m, WHITE, .177, .24, (.206, .285), (.52, .69, .81, .9, .965, .994, 1, .99))
    porcelain(m, FOAM, .416, .034, (.203, .278), (.964, 1, 1, .97))
    porcelain(m, WHITE, .449, .037, (.208, .285), (.97, 1, 1, .983, .942))
    m.solid("becken", (0, -.011, .243), (.426, .68, .486))
    m.solid("kasten", (0, .233, .656), (.419, .181, .351))


def shower(m):
    """Place against the north wall. A half-height side screen leaves the front open."""
    m.box(WHITE, (0, 0, .013), (.938, .961, .026), .008)
    m.box(FOAM, (0, 0, .026), (.872, .889, .009), last=1)
    m.disk(BRONZE, (0, .215, .032), .055, .004, sides=28, last=0)
    for i in range(-2, 3):
        m.box(INK, (0, .215+i*.014, .034), (.08-.011*abs(i), .006, .002), last=0)
    m.box(PETROL, (.452, .211, .536), (.042, .523, 1.052))
    m.box(SHELL, (.452, .211, 1.079), (.078, .55, .045), .01, 1)
    m.solid("spritzwand", (.452, .211, .55), (.057, .523, 1.10))
    handle(m, BRASS, [(-.034, .382, .92), (-.034, .382, 2.261), (-.034, -.019, 2.261),
                      (-.034, -.019, 2.181)], .021, .055)
    m.lathe(NAVY, (-.034, -.019, 2.173), [(.123, -.024), (.138, -.021), (.141, -.013),
            (.141, .012), (.132, .02), (.04, .03), (0, .03)], 36, 1)
    m.disk(WHITE, (-.034, -.019, 2.146), .127, .01, sides=36, last=1)
    for count, r in ((7, .041), (15, .092)):
        for i in range(count):
            angle = tau*i/count
            m.disk(INK, (r*cos(angle)-.034, r*sin(angle)-.019, 2.14), .005, .005, sides=6, last=0)
    m.disk(BRASS, (-.034, .38, 1.016), .035, .311, "x", 20, 1)
    for x, color in ((-.193, CORAL), (.125, SEA)):
        m.disk(color, (x, .38, 1.016), .04, .023, "x", 20, 0)
    m.disk(BRASS, (-.034, .451, 1.016), .028, .156, "y", 10, 1)
    m.disk(BRASS, (-.034, .451, 2.092), .022, .156, "y", 10, 1)
    m.disk(BRONZE, (-.018, -.392, 2.244), .016, .973, "x", 10, 1)
    for x in (-.484, .452):
        m.disk(BRONZE, (x, -.392, 2.628), .014, .797, sides=12, last=1)
        m.disk(BRASS, (x, -.392, 3.012), .043, .034, sides=18, last=0)
    shower_curtain(m)


def shower_curtain(m):
    """One continuous pleated panel hangs from the rail, gathered away from the entry."""
    for level, steps in enumerate((40, 16)):
        points, uv, faces = [], [], []
        for i in range(steps+1):
            t = i/steps
            x, y = -.471+.22*t, -.392+.028*sin(4*tau*t)
            points.extend([(x, y, .226), (x, y, 2.196)])
            uv.extend([(t, 0), (t, 1)])
            if i:
                a = 2*i
                faces.extend([(a-2, a, a+1), (a-2, a+1, a-1)])
        m.put(surfaces.curtain, gw.mesh(points, faces, uv0=uv, two_sided=True, crease_deg=78),
              first=level, last=level)
    for i in range(4):
        x = -.4435+i*.055
        path = [(x, -.392+.028*cos(tau*j/12), 2.222+.044*sin(tau*j/12)) for j in range(12)]
        m.put(BRASS, gw.sweep(profile_circle(.004, sides=5), path, closed=True, crease_deg=80), last=0)
        m.box(BRASS, (x, -.392, 2.211), (.012, .012, .051), first=1, last=1)


def towel_rail(m):
    """Wrap the terry cloth over the rail, with a shorter return behind the front hem."""
    m.disk(BRASS, (0, -.123, 0), .021, .661, "x", 20)
    for s in (-1, 1):
        m.disk(BRONZE, (s*.309, -.061, 0), .02, .129, "y", 14, 1)
        m.disk(BRASS, (s*.309, -.015, 0), .045, .03, "y", 18, 0)
    for y, length in ((-.154, .6565), (-.10, .535)):
        m.box(finishes.towel, (0, y, -length/2), (.458, .033, length), .012, 0)
    m.disk(finishes.towel, (0, -.127, 0), .042, .456, "x", sides=20, last=0)
    m.box(finishes.towel, (0, -.127, -.308), (.458, .087, .697), first=1)
    for z, h in ((-.583, .033), (-.531, .012)):
        m.box(CORAL, (0, -.171, z), (.445, .008, h), last=1)
    m.box(SHELL, (0, -.171, -.634), (.442, .006, .012), last=0)
