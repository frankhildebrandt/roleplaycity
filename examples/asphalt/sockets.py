"""A hinged socket set with a stamped size guide and a used reversible ratchet."""

from math import cos, sin, sqrt, tau

import greenware as gw

from examples.restaurant.model import Model, take_face
from examples.tontechnik.finishes import front, mount

from paint import BLACK, IRON, STEEL, TEAL, ZINC
from socket_art import RIBS, RUBBER, SIZES, chrome, insert, lid, map_grip, map_strip


def socket(m, x, size, angle):
    """Face a round, chamfered barrel into a hexagonal recess of the marked width."""
    bore = size/(1000*sqrt(3))
    radius, height = bore+.0037, .049+size*.00045
    if not m.near:
        body = m.disc(ZINC, (x, .033, (height+.026)/2), radius, height-.026, sides=24)
        take_face(body, 2, -1)
        m.top(body, IRON)
        return
    profile = [(radius, .026, .97)]
    if m.fine:
        profile.append((radius, height-.0012, .34))
    profile.extend(((radius-.0008, height, .31), (bore, height, .24), (bore, .026, .02)))
    points, uv, faces = [], [], []
    n = 12 if m.fine else 6
    for row, (radius, z, v) in enumerate(profile):
        for j in range(n+1):
            a = tau*j/n
            r = radius*cos(tau/12) if radius == bore and n == 12 and j%2 else radius
            points.append((r*cos(a), r*sin(a), z))
            uv.append((j/n, v))
            if row and j:
                i = len(points)-1
                faces.extend(((i-n-2, i-n-1, i), (i-n-2, i, i-1)))
    m.put(chrome, gw.mesh(points, faces, uv0=uv, crease_deg=38, at=(x, .033, 0), turn=(0, 0, angle)))


def grip(m):
    """Round both ends onto the two 13.5 mm collars that carry the handle on the insert."""
    if not m.near:
        m.disc(RUBBER, (-.082, -.032, .0395), .0135, .108, "+x", 32)
        return
    profile = [(0, 8), (5, 13.5), (8, 13.5), (53, 10.6), (95, 13.5), (99, 13.5), (108, 10.4)]
    if m.fine:
        profile = [(0, 8), (.6, 10.3), (2.3, 12.4), (5, 13.5), (8, 13.5), (12, 12.7)]
        for x in RIBS:
            r = 10.5+.0014*(x-53)**2
            profile.extend(((x-2.6, r), (x, r+.75), (x+2.6, r)))
        profile.extend(((90, 12.5), (95, 13.5), (99, 13.5), (103, 12.8), (106, 11.6), (108, 10.4)))
    section = [(r/1000, x/1000) for x, r in profile]
    body = m.put(insert, gw.revolve(section, axis="+x", sides=12 if m.fine else 8,
                                    crease_deg=48, at=(-.136, -.032, .0395)))
    map_grip(body)


def ratchet(m):
    grip(m)
    m.box(ZINC, (.029, -.032, .0395), (.148, .015, .012), .003)
    if m.fine:
        m.lathe(ZINC, (.112, -.032, .026), [(.018, 0), (.020, .001), (.021, .003),
                                             (.021, .019), (.020, .021), (.018, .022)], 20)
    else:
        m.disc(ZINC, (.112, -.032, .037), .021, .022, sides=20)
    if m.near:
        m.disc(IRON, (.112, -.032, .049), .016, .003, sides=16)
        m.disc(ZINC, (.112, -.032, .052), .008, .004, sides=12)
    if m.fine:
        m.box(BLACK, (.100, -.039, .052), (.015, .007, .004), .001, (0, 0, 28))


def shell(m, at, size, radius):
    """Leave a broad continuous roundover where the enamel wraps the pressed edges."""
    if m.fine:
        return m.put(TEAL, gw.bevel(gw.box(*size), radius, segments=2, at=at))
    return m.box(TEAL, at, size)


def sockets(m):
    cover = Model(m.lod)
    panel = shell(cover, (0, 0, .075), (.348, .016, .15), .004)
    if m.near:
        front(cover, panel, lid)
    mount(m, cover, (0, .075, .033), tilt=-22)
    tray = shell(m, (0, 0, .013), (.348, .154, .026), .005)
    m.top(tray, insert if m.near else BLACK)
    if m.near:
        map_strip(m.parts[-1][1], 0, 144)
        front(m, tray, insert)
        map_strip(m.parts[-1][1], 149, 16)
        for side in (-1, 1):
            m.box(TEAL, (0, side*.069, .03), (.338, .006, .008), .001)
            m.box(TEAL, (side*.166, 0, .03), (.006, .132, .008), .001)
            m.disc(STEEL, (side*.095, .075, .033), .007, .058, "+x", 12)
            m.box(ZINC, (side*.095, -.079, .02), (.031, .005, .021), .002)
            if m.fine:
                m.box(IRON, (side*.095, -.082, .023), (.023, .004, .008), .001)
                m.disc(ZINC, (side*.095, -.085, .022), .003, .002, "+y", 8)
    else:
        m.box(TEAL, (0, .072, .031), (.338, .01, .01))
    for i, size in enumerate(SIZES):
        socket(m, (i-3.5)*.038, size, 47*i+13)
    ratchet(m)
