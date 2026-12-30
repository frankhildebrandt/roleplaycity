"""Tables at 77 cm, freestanding cane chairs and a two-person upholstered banquette."""

import greenware as gw
from greenware.geom import profile_rounded_rect

from colour import CEDAR, CHILLI, CORAL, CREAM, GOLD, INK, JADE, MINT, NAVY, NUT, OAK, SEA
from surfaces import cane, oak, paprika, teal


def pedestal(m, x):
    if not m.near:
        m.box(INK, (x, 0, 0.35), (0.17, 0.17, 0.7))
        return
    m.lathe(INK, (x, 0, 0), [(0.233, 0), (0.243, 0.025), (0.198, 0.056), (0.133, 0.076),
                              (0.09, 0.142), (0.072, 0.219), (0.072, 0.608), (0.159, 0.686)],
            sides=24 if m.fine else 20)
    m.disc(CEDAR, (x, 0, 0.687), 0.266, 0.062)
    if m.fine:
        for h, r in ((0.035, 0.239), (0.14, 0.094), (0.198, 0.082), (0.594, 0.074)):
            m.disc(GOLD, (x, 0, h), r, 0.014, sides=24)


def tisch(m):
    for x in (-0.475, 0.475):
        pedestal(m, x)
    if m.near:
        m.disc(GOLD, (0, 0, 0.179), 0.028, 0.948, "+x", 12)
        m.box(CEDAR, (0, 0, 0.681), (1.66, 0.816, 0.062), 0.018)
        m.box(GOLD, (0, 0, 0.718), (1.815, 1.034, 0.023), 0.008)
    slab = m.box(OAK, (0, 0, 0.744), (1.84, 1.06, 0.054), 0.017)
    if m.near:
        m.top(slab, oak)
    m.solid("top", (0, 0, 0.385), (1.8, 1.03, 0.77))


def rundtisch(m):
    pedestal(m, 0)
    if m.near:
        m.disc(CEDAR, (0, 0, 0.698), 0.514, 0.054, sides=32)
        m.disc(GOLD, (0, 0, 0.718), 0.604, 0.022, sides=36)
    if m.fine:
        slab = m.lathe(OAK, (0, 0, 0), [(0.611, 0.717), (0.62, 0.726),
                                       (0.62, 0.762), (0.611, 0.771)], sides=56)
    else:
        slab = m.disc(OAK, (0, 0, 0.744), 0.62, 0.054, sides=48)
    if m.near:
        m.top(slab, oak)
    m.solid("top", (0, 0, 0.385), (1.04, 1.04, 0.77))


def legs(m):
    for side in (-1, 1):
        for end in (-1, 1):
            foot = (side * 0.219, end * 0.216, 0.004)
            if not m.near:
                m.box(NUT, (foot[0], foot[1], 0.189), (0.045, 0.045, 0.378))
                continue
            head = (side * 0.178, end * 0.165, 0.403)
            if m.fine:
                cap = (side * 0.214, end * 0.209, 0.057)
                m.put(GOLD, gw.sweep((0.041, 0.041), [foot, cap], scale=[0.94, 1]))
                foot = (cap[0], cap[1], 0.055)
            m.put(NUT, gw.sweep((0.052, 0.052), [foot, head], scale=[0.7, 1]))
        if m.near:
            m.box(CEDAR, (side * 0.203, 0, 0.161), (0.022, 0.397, 0.034), 0.004)
    if m.near:
        m.box(CEDAR, (0, 0, 0.162), (0.41, 0.029, 0.029), 0.005)


def stuhl(m):
    legs(m)
    if not m.near:
        m.box(CHILLI, (0, 0, 0.414), (0.504, 0.463, 0.112))
        m.box(NUT, (0, 0.218, 0.675), (0.469, 0.057, 0.551))
        return

    def outline(width, depth):
        return profile_rounded_rect(width, depth, 0.083, corner_steps=4 if m.fine else 1).tolist()

    m.put(NUT, gw.loft([outline(0.516, 0.466)], 0.066, at=(0, -0.018, 0.349), crease_deg=50))
    if m.fine:
        cushion = [outline(0.477, 0.428), outline(0.505, 0.46),
                   outline(0.5, 0.455), outline(0.453, 0.405)]
        seat = m.put(CHILLI, gw.loft(cushion, 0.058, at=(0, -0.018, 0.412), crease_deg=68))
        m.top(seat, paprika)
        m.put(CREAM, gw.loft([outline(0.508, 0.463)], 0.006, at=(0, -0.018, 0.431), crease_deg=55))
    else:
        m.put(CORAL, gw.loft([outline(0.505, 0.46)], 0.056, at=(0, -0.018, 0.414), crease_deg=50))
    for sign in (-1, 1):
        m.rail(NUT, [(sign * 0.183, 0.157, 0.365), (sign * 0.213, 0.21, 0.716),
                     (sign * 0.221, 0.224, 0.908)], 0.027, sides=12)
    m.framed(CEDAR, (0, 0.219, 0.79), (0.449, 0.052, 0.283), cane, (0.374, 0.195),
             0.025, both=True, tiles=(3, 1.5))
    m.box(NUT, (0, 0.22, 0.933), (0.511, 0.079, 0.062), 0.023)
    if m.fine:
        for sign in (-1, 1):
            m.disc(GOLD, (sign * 0.213, 0.219, 0.93), 0.012, 0.089, "+y", 12)
    m.solid("chair", (0, 0, 0.475), (0.505, 0.497, 0.95))


def bank(m):
    m.box(INK, (0, 0.03, 0.081), (1.83, 0.557, 0.162))
    m.box(NAVY, (0, 0, 0.247), (1.98, 0.673, 0.262), 0.023)
    seat = m.box(SEA, (0, -0.069, 0.415), (1.966, 0.557, 0.11), 0.037)
    if m.fine:
        m.top(seat, teal)
    m.box(SEA, (0, 0.257, 0.796), (1.971, 0.178, 0.777), 0.056, (-6, 0, 0))
    if m.near:
        m.box(GOLD, (0, -0.332, 0.318), (1.982, 0.026, 0.021))
        m.box(CEDAR, (0, 0.286, 1.18), (2.007, 0.218, 0.064), 0.021)
        for sign in (-1, 1):
            m.box(CEDAR, (sign * 0.974, 0.235, 0.722), (0.07, 0.211, 0.914), 0.024, (-6, 0, 0))
        for i in range(-5, 6):
            m.box(JADE, (i * 0.17, 0.151, 0.815), (0.164, 0.106, 0.653), 0.039, (-6, 0, 0))
        if m.fine:
            m.box(MINT, (0, -0.345, 0.409), (1.922, 0.013, 0.015), 0.004)
            for i in range(-5, 6):
                m.disc(SEA, (i * 0.17, 0.089, 0.789), 0.016, 0.029, "+y", 12)
    m.solid("bench", (0, 0.016, 0.601), (2, 0.684, 1.202))
