"""Reusable Euro pallets with cartons, mortar sacks or strapped boards of spruce."""

from etikett import label
from moertelsack import stack
from schnittholz import bundle


def skid(m, height):
    """The underside is open on four sides for the pallet jack."""
    m.solid("ladung", (0, 0, height/2), (1.2, .8, height))
    if m.lod == 2:
        m.box("oak", (0, 0, .072), (1.2, .8, .144))
        return
    if m.lod == 1:
        for x in (-.527, 0, .527):
            m.box("oak", (x, 0, .05), (.143, .8, .1))
        m.box("ash", (0, 0, .122), (1.2, .8, .044))
        return
    for y in (-.329, 0, .329):
        m.box("oak", (0, y, .011), (1.2, .142, .022))
        for x in (-.527, 0, .527):
            m.box("ash", (x, y, .061), (.143, .14, .078))
    for x in (-.526, 0, .526):
        m.box("oak", (x, 0, .111), (.145, .8, .022))
    for i in range(-2, 3):
        m.box("ash", (0, i*.164, .133), (1.2, .144, .022))


def kartons(m):
    skid(m, 1.198)
    if m.lod == 2:
        m.box("sand", (0, 0, .672), (1.164, .779, 1.05))
        return
    m.images["etikett"] = label("Schrauben")
    for row in range(3):
        z = .319+row*.351
        for s in (-1, 1):
            x = s*.296
            m.box("sand" if row == 1 else "ash", (x, 0, z), (.582, .774, .343), .008)
            m.box("stone", (x-.119, 0, z), (.062, .782, .35))
            m.panel("etikett", (x+.073, -.392, z), .339, .162)
            if not m.lod:
                m.panel("etikett", (x+.073, .392, z), .339, .162, (0, 0, 180))
                m.panel("etikett", (s*.59, -.139, z), .339, .162, (0, 0, s*90))
                m.box("walnut", (x, 0, z+.172), (.539, .004, .002))
                m.box("stone", (x, 0, z+.171), (.579, .087, .012))
    for s in (-1, 1):
        m.box("petrol", (.561*s, 0, .655), (.033, .796, 1.098), .004)
        if not m.lod:
            m.box("steel", (.561*s, -.401, .563), (.046, .01, .083), .003)


def saecke(m):
    """One pallet of mortar. The box around it also stops the player and the camera."""
    m.solid("ladung", (0, 0, .5125), (1.2, .8, 1.025))
    stack(m)


def holzpaket(m):
    """A strapped bundle of boards on three skids occupies one full bay."""
    m.solid("bohlen", (0, 0, .55), (2.608, .862, 1.1))
    bundle(m)
