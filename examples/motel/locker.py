"""Loose locker key. Two upright lugs take a sea-glass loop above the counter."""

from math import cos, sin, tau
from random import Random

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

import art
import finishes
import wrapping
from examples.finish import Finish
from palette import BRASS, BRONZE, CORAL, FOAM, GOLD, INK, MINT, PETROL, SEA, WHITE


def patina():
    """Keep the brass bright. A few pits and short fine scuffs interrupt the polish."""
    width, height = 192, 112
    rng = Random(87)
    tone = np.random.default_rng(87).integers(-3, 4, (height, width))
    image = finishes.tinted(BRASS, .984 + tone*.004)
    draw = ImageDraw.Draw(image, "RGBA")
    for i in range(112):
        x, y = rng.randrange(width), rng.randrange(height)
        ink = (90, 93, 73, 78) if i%3 else (255, 249, 203, 141)
        draw.line((x, y, x+rng.randrange(-3, 4), y+rng.randrange(-2, 3)), fill=ink)
    return image


def brass(m, shape):
    """Keep the scuffs at half a millimetre per pixel on the bow, blade and bevels."""
    wrapping.projected(m, patina, shape, 2000)


def enamel():
    image = Image.new("RGB", (312, 192), PETROL)
    d = ImageDraw.Draw(image)
    for r, ink in ((81, BRASS), (77, INK), (74, CORAL), (61, GOLD)):
        d.ellipse((156-r, 96-r, 156+r, 96+r), fill=ink)
    for i, ink in enumerate((FOAM, MINT, SEA)):
        d.arc((92, 63+i*10, 220, 147+i*10), 20, 160, fill=ink, width=12)
    art.plover(d, 153, 94, .72)
    for s in (-1, 1):
        for i in range(3):
            x = 156+s*90
            d.line((x, 81+i*15, x+s*(30 if i != 1 else 48), 81+i*15), fill=GOLD, width=5)
    d.arc((79, 19, 233, 173), 193, 265, fill=WHITE, width=3)
    for x, y, r in ((26, 102, 3), (122, 8, 7), (134, 5, 2), (192, 183, 5),
                    (215, 176, 2), (272, 64, 4), (118, 126, 2), (69, 111, 1)):
        d.ellipse((x-r, y-r, x+r, y+r), BRASS, BRONZE)
    return image


def glass():
    """Follow the circumference of the loop with slender turquoise and white streaks."""
    image = Image.new("RGB", (272, 36), SEA)
    d = ImageDraw.Draw(image)
    for y, ink, w in ((3, PETROL, 4), (11, MINT, 9), (13, WHITE, 2), (17, FOAM, 2),
                      (24, PETROL, 5), (29, INK, 2), (33, MINT, 2)):
        d.line((0, y, 271, y), fill=ink, width=w)
    for x in (37, 168):
        d.line((x, 4, x+12, 19), fill=WHITE, width=2)
    return image


def link(m):
    """Leave a real aperture around the ring. Both C-shaped lugs close against the brass."""
    path = [(.02*cos(i*tau/24), .02*sin(i*tau/24), .0035) for i in range(24)]
    loop = gw.sweep(profile_circle(.002, sides=8), path, closed=True, crease_deg=73)
    mesh = gw.draw(loop)
    m.put(glass, gw.mesh(mesh.positions, mesh.indices, normals=mesh.normals, uv0=mesh.uv0[:, ::-1]), last=0)
    lug = [(.024, 0), (.024, .0015), (.018, .0015), (.016, .004), (.018, .0065),
           (.024, .0065), (.024, .008), (.018, .008), (.014, .006), (.014, .002), (.018, 0)]
    for side in (-1, 1):
        outline = [(side*x, z) for x, z in lug[::side]]
        m.put(BRASS, gw.loft([outline], .006, axis="-y", at=(0, .003, 0)), last=0)
    rim = [(.024, 0), (.024, .005), (.017, .005), (.017, 0)]
    m.put(glass, gw.revolve(rim, sides=24), first=1)


def fob(m):
    """Shouldered brass blank, a rolled lip and chipped, slightly raised vitreous enamel."""
    half = [(-.042, -.007), (-.039, -.014), (-.024, -.026), (-.019, -.027),
            (.019, -.027), (.024, -.026), (.039, -.014), (.042, -.007)]
    outline = half + [(x, -y) for x, y in reversed(half)]
    inset = [(x*.925, y*.875) for x, y in outline]
    base = gw.loft([outline], .008, at=(-.066, 0, 0))
    brass(m, gw.bevel(base, .0008, edges="bottom"))
    rim = gw.loft([outline, inset], .0015, at=(-.066, 0, .008))
    m.put(GOLD, rim, last=0, top=enamel)
    for level, indices in ((1, (0, 2, 5, 7)), (2, (0, 3, 4, 7))):
        bottom = [half[i] for i in indices]
        profile = bottom + [(x, -y) for x, y in reversed(bottom)]
        tag = gw.loft([profile], .0095, at=(-.066, 0, 0))
        m.put(BRASS, tag, first=level, last=level, top=enamel)


def key(m):
    """Mill the groove and pierce the bow, keeping the stepped teeth in the middle LOD."""
    m.finishes = {patina: Finish(.34, .84, depth=.08), BRASS: Finish(.32, .85),
                  GOLD: Finish(.24, .9), enamel: Finish(.23), glass: Finish(.13, .06)}
    bow = [(.024, -.008), (.032, -.017), (.047, -.017), (.056, -.008),
           (.056, .008), (.047, .017), (.032, .017), (.024, .008)]
    teeth = [(.056, -.007), (.063, -.007), (.063, -.003), (.073, -.003), (.076, -.006),
             (.08, -.006), (.083, -.003), (.086, -.003), (.089, -.007), (.096, -.007),
             (.099, -.004), (.103, -.004), (.108, 0), (.104, .005), (.056, .005)]
    blank = gw.loft([bow], .008)
    blade = gw.loft([teeth], .004)
    hole = gw.cylinder(.0075, .012, at=(.04, 0, -.002), sides=16)
    slot = gw.box(.055, .002, .003, at=(.094, .0015, .0045))
    brass(m, gw.bevel(gw.cut(blank, hole), .0007, edges="top", segments=1))
    brass(m, gw.bevel(gw.cut(blade, slot), .0004, edges="top", segments=1))
    m.put(BRASS, blank, first=1, last=1)
    m.put(BRASS, blade, first=1, last=1)
    m.box(BRASS, (.04, 0, .004), (.032, .029, .008), first=2)
    m.box(BRASS, (.082, 0, .002), (.052, .011, .004), first=2)
    fob(m)
    link(m)
