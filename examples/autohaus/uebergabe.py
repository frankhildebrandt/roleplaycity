"""A flat delivery bay, removable gift bow and suspended showroom lighting."""

from math import cos, sin, tau

import greenware as gw

from examples.glow import lamp
from oberflaechen import wheel_tracks


def uebergabefeld(m):
    m.slab("petrol", (0, 0, .002), (4.11, 6.78, .004), .239)
    m.slab("mist", (0, 0, .005), (3.865, 6.561, .004), .159)
    if m.lod == 2:
        return
    if not m.lod:
        m.images["spur"] = wheel_tracks()
        m.panel("spur", (0, 0, .009), 2.13, 4.322, (-90, 0, 0))
    for s in (-1, 1):
        m.panel("gold", (1.848*s, 0, .009), .039, 6.12, (-90, 0, 0))
        if m.lod == 1:
            m.panel("turquoise", (.796*s, 0, .009), .241, 4.57, (-90, 0, 0))
        if not m.lod:
            for j in range(13):
                m.panel("white", (1.653*s, j*.435-2.61, .01), .177, .217, (-90, 0, s*26))
            for y in (-2.569, -2.943):
                m.panel("petrol", (.206*s, y, .009), .454, .101, (-90, 0, s*25))


def schleife(m):
    """Four swept loops and folded tails, tied at the centre of the roof."""
    m.box("honey", (0, 0, .075), (.214, .19, .149), .047)
    if m.lod == 2:
        return
    for s in (-1, 1):
        path = [(.04*s, 0, .067), (.298*s, 0, .039), (.471*s, 0, .093),
                (.51*s, 0, .214), (.391*s, 0, .294), (.23*s, 0, .258), (.067*s, 0, .115)]
        m.add("gold", gw.sweep((.174, .026), path, up=(0, 0, 1), crease_deg=68))
        m.box("gold", (.249*s, -.211, .029), (.147, .541, .022), turn=(0, 0, s*42))
        if not m.lod:
            m.add("lemon", gw.sweep((.086, .022), [(x*.741, y+.097, z*.878) for x, y, z in path],
                                     up=(0, 0, 1), crease_deg=68))
            m.box("honey", (.26*s, -.204, .041), (.032, .526, .006), turn=(0, 0, 42*s))


def ringlicht(m):
    if m.lod == 2:
        m.disc(lamp("white"), (0, 0, .063), .891, .126, sides=40)
        return
    m.lathe("petrol", (0, 0, 0), [(.796, .013), (.889, .013), (.898, .152),
                                  (.792, .152), (.796, .013)], sides=36)
    m.ring(lamp("white"), (0, 0, .009), .894, .793, turn=(180, 0, 0), sides=36)
    m.disc("navy", (0, 0, .867), .175, .065, sides=16)
    for i in range(3):
        t = i*tau/3
        m.rail("slate", [(.853*cos(t), .853*sin(t), .111), (.112*cos(t), .112*sin(t), .864)], .011)
    if not m.lod:
        m.lathe("gold", (0, 0, 0), [(.873, .037), (.912, .037), (.912, .066),
                                    (.873, .066), (.873, .037)], sides=36)
        m.disc("gold", (0, 0, .816), .088, .048, sides=16)
