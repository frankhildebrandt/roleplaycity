"""An upholstered tub chair, round consultation table and woven compass rug."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_rounded_rect

from oberflaechen import oak


def shell(m):
    """The armrests grow into the back while the lower edge stays attached to the seat."""
    path = [(-.318, -.183), (-.319, .104), (-.273, .216), (-.177, .274), (0, .292),
            (.177, .274), (.273, .216), (.319, .104), (.318, -.183)]
    heights = [.241, .319, .442, .512, .546, .512, .442, .319, .241]
    outlines = [profile_rounded_rect(.092, h, .039, corner_steps=2 if not m.lod else 1)
                + (0, h/2) for h in heights]
    m.add("petrol", gw.loft(outlines, path=[(x, y, .373) for x, y in path],
                            up=(0, 0, 1), crease_deg=57))
    if m.lod == 0:
        m.rail("foam", [(x, y, .369+h) for (x, y), h in zip(path, heights)], .009)
        m.slab("lagoon", (0, .209, .672), (.439, .341, .094), .109, (79, 0, 0))
        for x in (-.106, .106):
            m.disc("petrol", (x, .153, .671), .018, .013, axis="-y", sides=8)


def sessel(m):
    if m.lod == 2:
        m.box("petrol", (0, .259, .631), (.684, .127, .541))
        m.box("lagoon", (0, 0, .392), (.695, .578, .14))
        m.box("oak", (0, 0, .17), (.42, .355, .34))
    else:
        shell(m)
        m.slab("oak", (0, -.014, .355), (.694, .611, .065), .156)
        m.slab("lagoon", (0, -.035, .421), (.583, .551, .086), .143)
        if not m.lod:
            m.slab("foam", (0, -.035, .403), (.587, .555, .013), .144)
        for sx in (-1, 1):
            for sy in (-1, 1):
                foot = (.264*sx, .222*sy, .027)
                m.rail("cedar", [foot, (.204*sx, .154*sy, .35)], .038, sides=6)
                m.disc("gold", foot, .039, .054, sides=8)
    m.solid("sessel", (0, .01, .46), (.687, .62, .92))


def beratungstisch(m):
    if m.lod == 2:
        m.disc("petrol", (0, 0, .36), .12, .72, sides=24)
        m.disc("ash", (0, 0, .722), .562, .076, sides=40)
    else:
        profile = [(.311, 0), (.337, .019), (.299, .057), (.137, .085),
                   (.079, .179), (.055, .628), (.163, .672), (.25, .717)]
        m.lathe("petrol", (0, 0, 0), profile, sides=24)
        m.disc("navy", (0, 0, .687), .507, .041, sides=32)
        m.disc("gold", (0, 0, .708), .56, .019, sides=36)
        m.disc("ash", (0, 0, .738), .565, .044, sides=40)
        if not m.lod:
            for z, r in ((.035, .328), (.158, .099), (.627, .072)):
                m.disc("gold", (0, 0, z), r, .023)
            m.images["eiche"] = oak()
            m.ring("eiche", (0, 0, .761), .543, sides=40)
    m.solid("platte", (0, 0, .38), (1.01, 1.01, .76))


def teppich(m):
    m.disc("navy", (0, 0, .003), 1.843, .006, sides=56)
    if m.lod == 2:
        return
    m.ring("lagoon", (0, 0, .007), 1.766, sides=56)
    m.ring("cream", (0, 0, .008), 1.685, 1.649, sides=56)
    if not m.lod:
        m.ring("foam", (0, 0, .008), 1.422, 1.409, sides=56)
        for i in range(48):
            t = i*tau/48
            radius = .122 if i % 4 == 0 else .024
            m.panel("gold" if i % 4 == 0 else "foam", (1.54*sin(t), 1.54*cos(t), .009),
                    .024, radius, turn=(-90, 0, -i*7.5))
