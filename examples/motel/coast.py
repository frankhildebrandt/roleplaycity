"""Maritime details, planted separately so container and shrub can be reused."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle

import art
import paint
from palette import (BRASS, BRONZE, CORAL, FOAM, GOLD, HONEY, LEAF, LIME, MINT, PEACH, PETROL,
                     PINE, SEA, SUN, WALNUT, WHITE)


def tub(m):
    m.lathe(PETROL, (0, 0, 0), [(.221, 0), (.23, .046), (.307, .399), (.29, .45)], 20)
    m.disk(BRASS, (0, 0, .057), .244, .036, sides=20, last=1)
    m.disk(SEA, (0, 0, .419), .316, .063, sides=20)
    m.disk(WALNUT, (0, 0, .45), .271, .013, sides=20, last=1)
    for i in range(12):
        c, s = cos(tau*i/12), sin(tau*i/12)
        m.tube(MINT, [(.238*c, .238*s, .08), (.306*c, .306*s, .384)], .009, 0, sides=5)
    m.solid("topf", (0, 0, .227), (.535, .535, .454))


def rose(m):
    """Sparse folded leaves and five-petal dog roses on a compact coastal shrub."""
    for i in range(5):
        c, s = cos(2.4*i), sin(2.4*i)
        m.oval(PINE if i%2 else LEAF, (.16*c, .16*s, .152+i*.029),
               (.176, .174, .185), 1, sides=8)
    m.put(LEAF, gw.ellipsoid(.344, .337, .254, at=(0, 0, .211), rings=4, segments=8), first=2)
    for i in range(36):
        a = i*2.399
        c, s = cos(a), sin(a)
        h = .18 + .035*(i%9)
        r = .431 - (i%9)*.026
        points = [(c*.066, s*.066, h-.176), (r*c*.71-s*.057, r*s*.71+c*.057, h-.036),
                  (c*r, s*r, h+.052), (r*c*.71+s*.057, r*s*.71-c*.057, h-.036),
                  (r*c*.72, r*s*.72, h+.006), (r*c*.72, r*s*.72, h-.041)]
        faces = [((j+1)%4, j, 4) for j in range(4)]
        faces += [(j, (j+1)%4, 5) for j in range(4)]
        m.put((LIME, LEAF, PINE)[i%3], gw.mesh(points, faces), 0)
    for i in range(9):
        x, y = .266*cos(i*2.4), .268*sin(i*2.4)
        z = .31 + .051*(i%4)
        color = PEACH if i%3 == 0 else CORAL
        for j in range(5):
            a = tau*j/5
            m.put(color, gw.ellipsoid(.034, .032, .027, rings=3, segments=6,
                                      at=(x+.036*cos(a), y+.036*sin(a), z)), 0)
        m.disk(SUN, (x, y, z+.019), .027, .028, sides=8, last=0)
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
    m.lathe(FOAM, (0, 0, 0), [(.068, 0), (.086, .033), (.093, .105), (.055, .167),
                              (.048, .223), (.063, .243), (.051, .252), (.042, .239),
                              (.04, .219), (.033, .204), (0, .204)], 16, 1)
    m.put(FOAM, gw.revolve([(.084, 0), (.093, .11), (.055, .252)], sides=6), first=2)
    m.tube(PETROL, [(.062, 0, .168), (.145, 0, .168), (.146, 0, .071), (.081, 0, .065)],
           .012, 1, .034)
    for z, r in ((.055, .092), (.077, .093), (.111, .093)):
        m.disk(SEA, (0, 0, z), r, .012, sides=16, last=1)


def bouquet(m):
    """The pivot sits at the mouth of a vase with 53 mm of stem below it."""
    for i in range(5):
        c, s = cos(i*2.4), sin(i*2.4)
        x, y, z = .08*c, .08*s, .107 + .045*(i%3)
        m.tube(PINE, [(x*.18, y*.18, -.053), (x, y, z)], .004, 1, sides=4)
        m.oval(CORAL if i%2 else GOLD, (x, y, z), (.029, .028, .031), 1, sides=8)
        m.oval(LEAF, (.066*c, .066*s, z-.041), (.062, .019, .01), 0, (0, -34, i*137), 8)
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
