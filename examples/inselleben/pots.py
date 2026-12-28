"""Stacked slatted creels with an open throat, knotted end nets and cork markers."""

from functools import cache
from math import atan2, cos, pi, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front
from .finishes import CEDAR, GOLD, HONEY, IRON, OAK, POPPY, SEA, TEAL, wood
from .rigging import buoy, hemp, netting, ring, tag


@cache
def boards():
    image = Image.new("RGB", (200, 384), IRON)
    d = ImageDraw.Draw(image)
    for i in range(24):
        d.rectangle((0, i*16+1, 199, i*16+12), (OAK, CEDAR, HONEY)[i%3])
        d.line((0, i*16+2, 199, i*16+2), "#DBAA73", 2)
    for x in (11, 72, 128, 189):
        d.rectangle((x, 0, x+7, 383), TEAL)
    return image


def arch(n, r=.291):
    curve = [(r*cos(i*pi/n), .171+r*sin(i*pi/n)) for i in range(n+1)]
    return [(r, .041), *curve, (-r, .041)]


def throat(m):
    """Pull a net from the perimeter through a ring into a recessed, hollow funnel."""
    rim = arch(18)
    rim += [(x*.0582, .041) for x in range(-4, 5)]
    points, uv, faces = [], [], []
    start = atan2(.041-.23, .291)
    for i, (x, z) in enumerate(rim + rim[:1]):
        a = atan2(z-.23, x)
        u = (a-start) % tau/tau if i < len(rim) else 1
        b, c = .134*cos(a), .23+.134*sin(a)
        points.extend([(x, -.377, z), (b, -.393, c), (b, -.393, c),
                       (.079*cos(a), -.152, .23+.079*sin(a))])
        uv.extend([(.5+x/.603, 1-z/.467), (.5+b/.603, 1-c/.467), (u, 0), (u, .48)])
        if i:
            for j in (4*i, 4*i+2):
                faces.extend(((j-4, j, j+1), (j-4, j+1, j-3)))
    m.put(netting(), gw.mesh(points, faces, uv0=uv, crease_deg=38))
    ring(m, (0, -.393, .23), .135, .011)
    ring(m, (0, -.152, .23), .079, .007)
    for i in range(12):
        t = i*pi/6
        m.rail("#AB9C61", [(.131*cos(t), -.395, .23+.131*sin(t)),
                           (.075*cos(t), -.153, .23+.075*sin(t))], .0028, sides=5)


def staves(m):
    """Leave daylight between laths. The middle distance uses a single painted shell."""
    for i in range(15):
        a = pi*i/14
        m.box(wood((OAK, HONEY, "#AE784B")[i%3], i%2, True),
              (.296*cos(a), 0, .171+.296*sin(a)), (.018, .79, .046),
              .003, (0, -180*i/14, 0))
    for s in (-1, 1):
        for z in (.061, .113):
            m.box(wood(HONEY if z > .1 else CEDAR, 1, True), (s*.296, 0, z),
                  (.019, .781, .044), .003)
    for yaw in (0, 180):
        with m.frame((0, 0, 0), yaw=yaw):
            throat(m)


def creel(m, mark, band):
    m.box(wood(CEDAR), (0, 0, .023), (.616, .797, .046), .006)
    if m.fine:
        staves(m)
    else:
        body = m.put(boards(), gw.loft([arch(10 if m.near else 5, .302)], .77,
                                       axis="-y", at=(0, .385, 0), crease_deg=42))
        for rear in (False, True):
            front(m, body, netting(True), rear=rear)
        body.uv0 = body.uv0[:, ::-1].copy()
    if not m.near:
        return
    for y in (-.38, -.128, .128, .38) if m.fine else (-.38, .38):
        path = [(x, y, max(z, .044)) for x, z in arch(18 if m.fine else 10, .305)]
        m.put(band, gw.sweep((.029, .019), path))
    for s in (-1, 1):
        m.box(wood("#78482B"), (0, s*.381, .052), (.628, .044, .051), .004)
    tag(m, (.147, -.408, .054), mark)
    if m.fine:
        for s in (-1, 1):
            m.rail(hemp(), [(s*.306, -.225, .123), (s*.312, -.156, .202),
                            (s*.315, .158, .201), (s*.305, .22, .126)], .009, .036, 6)


def creels(m):
    m.solid("pair", (0, 0, .236), (1.262, .804, .472))
    m.solid("third", (0, 0, .709), (.654, .813, .478))
    for x, z, mark, colour in ((-.32, 0, "LH 28", SEA), (.32, 0, "LH 29", TEAL),
                               (0, .478, "LH 30", IRON)):
        with m.frame((x, 0, z)):
            creel(m, mark, colour)
    if m.near:
        buoy(m, (-.41, -.073, .439), POPPY, -19, 18)
        buoy(m, (.429, .09, .43), GOLD, 26, 22)
        m.rail(hemp(), [(-.435, .005, .676), (-.398, -.07, .723), (-.301, -.118, .757),
                        (-.208, -.137, .884), (0, -.131, .967), (.195, -.115, .903),
                        (.293, -.108, .767), (.315, -.058, .651), (.469, -.012, .653)], .011, .034, 7)
