"""Reusable Euro pallets with cartons, mortar bags or strapped lengths of pine."""

from functools import lru_cache

import greenware as gw
from greenware.geom import profile_rounded_rect
from PIL import Image, ImageDraw

from grafik import text
from oberflaechen import oak
from wegweiser import GOLD, NAVY, PAPER, TEAL


@lru_cache
def label(name):
    """A two-colour stencil, a roof icon and a short run of stock-control bars."""
    image = Image.new("RGB", (320, 152), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 320, 73), TEAL)
    d.line(((18, 49), (44, 21), (72, 49)), fill=GOLD, width=13, joint="curve")
    text(d, 171, 37, "Baudi", 57, PAPER)
    text(d, 99, 112, name, 39, NAVY, width=167)
    for i, w in enumerate((3, 1, 4, 2, 2, 4, 1, 3, 1, 2, 4, 2, 3, 2, 1)):
        d.rectangle((205+7*i, 91, 205+7*i+w, 131), NAVY)
    return image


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
    """Loft each rounded bag between its two compressed ends. Wrap the stack in two straps."""
    skid(m, 1.025)
    if m.lod == 2:
        m.box("cream", (0, 0, .583), (1.174, .754, .878))
        return
    m.images["etikett"] = label("Mörtel")
    if m.lod == 0:
        body = profile_rounded_rect(.568, .174, .068, corner_steps=2)
        end = body * (.914, .878)
        sack = gw.loft([end, body, end], .76, axis="+y", at=(0, -.38, 0), crease_deg=55)
    for s in (-1, 1):
        m.box("honey", (s*.46, 0, .585), (.065, .785, .882))
        for i in range(5):
            x, z = .29*s+.012*(-1)**i, .232+i*.176
            if m.lod == 0:
                m.add("cream", sack, (x, 0, z))
                m.panel("etikett", (x-.033*s, .385, z), .252, .123, (0, 0, 180))
            else:
                m.box("cream", (x, 0, z), (.567, .759, .167))
            m.panel("etikett", (x-.033*s, -.385, z), .252, .123)


def holzpaket(m):
    """A strapped bundle of boards on three skids occupies one full bay."""
    m.solid("bohlen", (0, 0, .55), (2.608, .862, 1.1))
    for x in (-.967, 0, .967):
        m.box("walnut", (x, 0, .07), (.167, .834, .14))
    if m.lod == 2:
        m.box("ash", (0, 0, .624), (2.6, .836, .967))
        return
    m.images["kiefer"] = oak()
    for j in range(7):
        z = .208+j*.138
        m.box("oak" if j % 3 == 0 else "ash", (0, 0, z), (2.6, .815, .131))
        m.panel("kiefer", (0, -.412, z), 2.59, .121, repeat=(2.51, .51))
        if not m.lod:
            for i in range(-1, 2):
                m.box("sand", (0, .205*i+.102, z), (2.614, .012, .134))
    for x in (-.96, .96):
        m.box("spruce", (x, 0, .609), (.067, .843, 1.014))
        if not m.lod:
            m.box("silver", (x, -.424, .711), (.083, .025, .132))
