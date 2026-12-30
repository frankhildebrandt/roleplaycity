"""Maritime details, planted separately so container and shrub can be reused."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle

import art
import finishes
import paint
from palette import (BRASS, BRONZE, CORAL, FOAM, GOLD, HONEY, LEAF, LIME, MINT, PEACH, PETROL,
                     PINE, SEA, SUN, WALNUT, WHITE)
from turning import handle, turned


def tub(m):
    turned(m, finishes.ENAMEL, [(.221, 0), (.23, .046), (.307, .399), (.29, .45)],
           (0, 2, 3), (0, 3), sides=36)
    m.disk(BRASS, (0, 0, .057), .244, .036, sides=36, last=0)
    turned(m, SEA, [(.302, .387), (.312, .391), (.316, .402), (.316, .437),
           (.311, .446), (.302, .451), (.272, .451)], (0, 2, 3, 5), (2, 5), sides=36)
    m.disk(WALNUT, (0, 0, .45), .271, .013, sides=24, last=1)
    for i in range(12):
        c, s = cos(tau*i/12), sin(tau*i/12)
        m.tube(MINT, [(.236*c, .236*s, .07), (.304*c, .304*s, .398)], .009, 0, sides=5)
    m.solid("topf", (0, 0, .227), (.535, .535, .454))


def blossom(m, color, x, y, z, radius):
    """Cup five overlapping petals around the pollen, with a folded underside."""
    for i in range(5):
        a = i*tau/5
        points = [(x+radius*(u*cos(a)-v*sin(a)), y+radius*(v*cos(a)+u*sin(a)), z+radius*h)
                  for u, v, h in ((.1, 0, -.2), (.57, -.47, .11), (.93, -.28, .34),
                                  (1, 0, .32), (.87, .32, .36), (.52, .45, .05),
                                  (.61, 0, .01), (.61, 0, -.19))]
        faces = [(j, (j+1)%6, 6) for j in range(6)] + [((j+1)%6, j, 7) for j in range(6)]
        m.put(color, gw.mesh(points, faces, crease_deg=65), 0)
    m.put(SUN, gw.ellipsoid(radius*.36, radius*.36, radius*.27, at=(x, y, z+radius*.12),
                             rings=4, segments=10), 0)


def rose(m):
    """Sparse folded leaves and five-petal dog roses on a compact coastal shrub."""
    for i in range(5):
        c, s = cos(2.4*i), sin(2.4*i)
        crown = gw.ellipsoid(.176, .174, .185, at=(.16*c, .16*s, .152+i*.029),
                             rings=6, segments=8)
        m.put(PINE if i%2 else LEAF, crown, first=1, last=1)
    m.put(LEAF, gw.ellipsoid(.344, .337, .254, at=(0, 0, .211), rings=4, segments=8), first=2)
    for i in range(96):
        a = i*2.399
        c, s = cos(a), sin(a)
        h = .133 + .038*(i%9)
        r = .414 - (i%9)*.024 + .02*sin(i*3.1)
        points = [(c*.041, s*.041, max(0, h-.223)), (r*c*.71-s*.057, r*s*.71+c*.057, h-.036),
                  (c*r, s*r, h+.052), (r*c*.71+s*.057, r*s*.71-c*.057, h-.036),
                  (r*c*.72, r*s*.72, h+.006), (r*c*.72, r*s*.72, h-.041)]
        faces = [((j+1)%4, j, 4) for j in range(4)]
        faces += [(j, (j+1)%4, 5) for j in range(4)]
        uv = [(0, .5), (.7, 1), (1, .5), (.7, 0), (.72, .5), (.72, .5)]
        m.put((finishes.foliage, LEAF, PINE, finishes.foliage, LIME)[i%5], gw.mesh(points, faces, uv0=uv), 0)
    for i in range(9):
        x, y = .266*cos(i*2.4), .268*sin(i*2.4)
        z = .31 + .051*(i%4)
        color = PEACH if i%3 == 0 else CORAL
        m.tube(PINE, [(x*.18, y*.18, 0), (x, y, z)], .006, 0, sides=5)
        blossom(m, color, x, y, z, .068)
        m.put(color, gw.ellipsoid(.069, .067, .055, at=(x, y, z), rings=3, segments=6),
              first=1, last=2 if i in (0, 2, 4) else 1)


def ring(m):
    m.lathe(CORAL, (0, 0, 0), [(.346, -.061), (.392, 0), (.353, .071), (.255, .071),
                                  (.226, 0), (.253, -.061)], 32, axis="-y")
    for i in range(4):
        angle = 45+i*90
        a = tau*angle/360
        m.box(WHITE, (.307*cos(a), -.006, .307*sin(a)), (.161, .16, .151),
              .029, 1, (0, -angle, 0))
    path = []
    for i in range(40):
        a = tau*i/40
        r = .399+.029*cos(a*4)
        path.append((r*cos(a), -.004, r*sin(a)))
    m.put(HONEY, gw.sweep(profile_circle(.014, sides=6), path, closed=True), 0)
    m.box(BRONZE, (0, .031, .321), (.062, .157, .249), .009, 1)


def nameplate(m):
    paint.panel(m, art.wordmark, BRASS, (0, -.012, 0), (2.561, .13, .544), .04,
                ((5, PETROL), (10, BRASS)))


def pitcher(m):
    turned(m, FOAM, [(.068, 0), (.079, .013), (.086, .033), (.092, .066), (.093, .105),
           (.085, .127), (.069, .149), (.055, .167), (.047, .192), (.048, .223),
           (.061, .239), (.063, .244), (.058, .25), (.051, .252), (.042, .239),
           (.04, .219), (.033, .204), (0, .204)],
           (0, 2, 4, 7, 9, 11, 13, 16, 17), (0, 4, 7, 13), sides=28)
    handle(m, PETROL, [(.052, 0, .168), (.145, 0, .168), (.146, 0, .071), (.081, 0, .065)],
           .012, .04)
    for z, r in ((.055, .093), (.077, .094), (.111, .093)):
        m.disk(SEA, (0, 0, z), r, .009, sides=28, last=0)


def bouquet(m):
    """The pivot sits at the mouth of a vase with 53 mm of stem below it."""
    for i in range(5):
        c, s = cos(i*2.4), sin(i*2.4)
        x, y, z = .08*c, .08*s, .107 + .045*(i%3)
        m.tube(PINE, [(x*.18, y*.18, -.053), (x, y, z)], .004, 1, sides=4)
        flower = CORAL if i%2 else GOLD
        blossom(m, flower, x, y, z, .039)
        m.put(flower, gw.ellipsoid(.036, .035, .023, at=(x, y, z), rings=4, segments=8),
              first=1, last=1)
        m.oval(finishes.foliage, (.066*c, .066*s, z-.041), (.062, .019, .01), 0, (0, -34, i*137), 8)
    m.put(LEAF, gw.ellipsoid(.077, .072, .077, at=(0, 0, .074), rings=3, segments=6), first=2)
    m.put(GOLD, gw.ellipsoid(.077, .072, .049, at=(0, 0, .154), rings=3, segments=6), first=2)


def flowerbox(m):
    """Rail-mounted timber planter. Soil surface at 25 cm takes separate rose bushes."""
    m.box(PETROL, (0, 0, .121), (1.614, .307, .242), .013)
    m.box(WALNUT, (0, 0, .231), (1.543, .298, .038), last=1)
    for sign in (-1, 1):
        m.box(HONEY, (0, .159*sign, .222), (1.684, .042, .076), .006, 1)
        m.box(SEA, (0, .152*sign, .069), (1.617, .027, .088), last=0)
        m.box(BRONZE, (.584*sign, .184, .097), (.073, .208, .263), last=1)
        m.box(BRASS, (.584*sign, -.165, .124), (.047, .039, .222), last=0)
