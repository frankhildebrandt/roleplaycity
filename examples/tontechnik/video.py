"""Static video tripod and octagonal softbox. Both point along +Y before export."""

from math import cos, pi, sin, tau

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from .finishes import BLACK, BLUE, CORAL, CYAN, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL, front, label, meter


def tripod(m, filming):
    """Telescoping legs with spreaders, rubber shoes and locking collars."""
    m.solid("tripod", (0, 0, .71), (.59, .59, 1.42))
    top = 1.123 if filming else .513
    for x, y in ((-.36, -.265), (.36, -.265), (0, .387)):
        foot, hub = (x, y, .031), (.076*x, .076*y, top)
        m.disc(RUBBER, (x, y, .019), .034, .038, sides=12)
        mid = tuple(.48*a+.52*b for a, b in zip(foot, hub))
        m.rail(STEEL, [foot, mid if m.near else hub], .016, sides=10)
        if m.near:
            m.rail(BLACK, [mid, hub], .024, sides=10)
            m.rail(SLATE, [(0, 0, top*.41), (.74*x, .74*y, top*.284)], .01, sides=8)
            m.disc(BLACK, mid, .029, .052, sides=10)
            if m.fine:
                m.disc(CORAL, mid, .03, .014, sides=12)
                sign = 1 if x >= 0 else -1
                u, v, h = mid
                m.disc(STEEL, (u+sign*.032, v, h), .009, .032, "+x", 10)
                m.disc(BLACK, (u+sign*.049, v, h), .024, .015, "+x", 12)
    m.disc(BLACK, (0, 0, top), .068, .089, sides=20)
    m.disc(SLATE, (0, 0, (.4*top+1.423)/2), .027, 1.423-.4*top, sides=12)
    if m.near:
        m.disc(RUBBER, (0, 0, top*.41), .046, .075, sides=16)
        m.disc(CORAL, (0, 0, top+.049), .05, .014, sides=16)
        m.disc(STEEL, (0, 0, 1.241), .031, .134, sides=12)
        m.disc(BLACK, (0, 0, 1.175), .039, .048, sides=12)


def glass():
    """Layer coating reflections over the six blades of an aperture."""
    image = Image.new("RGB", (192, 192), RUBBER)
    d = ImageDraw.Draw(image)
    for r, colour in ((89, "#38315B"), (82, "#376783"), (74, "#1F3450"), (61, BLACK)):
        d.ellipse((96-r, 96-r, 96+r, 96+r), colour)
    for i in range(6):
        a = i*tau/6
        d.line((96+32*cos(a), 96+32*sin(a), 96+60*cos(a+.83), 96+60*sin(a+.83)), STEEL, 2)
    d.regular_polygon((96, 96, 34), 6, 0, "#0A0C19")
    d.arc((25, 23, 167, 165), 190, 258, CYAN, 4)
    d.ellipse((52, 37, 89, 72), "#6F94AD")
    d.ellipse((63, 44, 80, 57), IVORY)
    d.ellipse((118, 124, 137, 141), "#635389")
    return image


def viewfinder():
    """A fixed framing reticle, battery gauge and two sample level meters."""
    image = Image.new("RGB", (320, 186), BLUE)
    d = ImageDraw.Draw(image)
    d.rectangle((15, 14, 304, 171), outline=STEEL, width=2)
    for x in (106, 213):
        d.line((x, 14, x, 171), STEEL)
    for y in (62, 124):
        d.line((15, y, 304, y), STEEL)
    d.ellipse((141, 74, 179, 112), outline=IVORY, width=2)
    d.line((129, 93, 191, 93), IVORY, 2)
    d.line((160, 62, 160, 124), IVORY, 2)
    label(d, 64, 32, "STBY", 20, GOLD)
    label(d, 99, 151, "25p     1/50     F4.0", 16)
    d.rectangle((237, 24, 288, 41), outline=IVORY, width=2)
    d.rectangle((241, 28, 273, 37), MINT)
    for i in range(2):
        meter(d, 267+13*i, 157, 8, 15, 9+i*3)
    return image


def focus():
    """Ribbed rubber grip with witness marks along the lens barrel."""
    image = Image.new("RGB", (384, 32), RUBBER)
    d = ImageDraw.Draw(image)
    for x in range(0, 384, 6):
        d.line((x, 4, x, 24), SLATE, 2)
        if x%24 == 0:
            d.line((x, 26, x, 31), GOLD if x%96 == 0 else SILVER, 2)
    return image


def camera(m):
    tripod(m, True)
    m.solid("camera", (0, -.006, 1.558), (.336, .638, .276))
    m.disc(BLACK, (0, 0, 1.349), .078, .094, sides=20)
    m.disc(STEEL, (0, 0, 1.399), .064, .218, "+x", 16)
    m.box(RUBBER, (0, -.019, 1.449), (.143, .269, .041), .008)
    m.box(SLATE, (0, -.056, 1.541), (.189, .295, .173), .017)
    m.box(BLACK, (.048, -.223, 1.538), (.101, .093, .153), .011)
    m.rail(BLACK, [(0, -.145, 1.617), (0, -.145, 1.704), (0, .076, 1.704),
                   (0, .076, 1.607)], .018, .025)
    m.disc(BLACK, (0, .195, 1.551), .077, .253, "+y", 28)
    m.disc(RUBBER, (0, .307, 1.551), .096, .075, "+y", 28)
    lens = m.disc(BLUE, (0, .345, 1.551), .079, .008, "+y", 32)
    front(m, lens, glass, rear=True)
    m.box(STEEL, (-.109, -.151, 1.59), (.123, .032, .036))
    m.framed(RUBBER, (-.186, -.175, 1.598), (.216, .027, .134), viewfinder, (.192, .11), .006)
    m.rail(BLACK, [(.087, 0, 1.395), (.154, -.095, 1.393), (.201, -.395, 1.282)], .012, .043)
    if m.near:
        m.rail(RUBBER, [(.18, -.261, 1.332), (.202, -.403, 1.279)], .022)
        for y, r, width, colour in ((.11, .081, .023, STEEL), (.154, .086, .044, focus),
                                    (.211, .08, .016, CORAL), (.249, .087, .035, focus)):
            m.disc(colour, (0, y, 1.551), r, width, "+y", 36)
        m.box(CORAL, (0, .094, 1.611), (.059, .012, .014), .004)
        m.box(MINT, (.048, -.271, 1.576), (.036, .005, .012))
        m.disc(CORAL, (.11, -.097, 1.568), .015, .034, "+x", 12)
    if m.fine:
        for i in range(7):
            m.box(RUBBER, (.095, -.039+i*.014, 1.576), (.007, .007, .051))
        for i in range(3):
            m.disc(SILVER, (.097, -.099+i*.051, 1.511), .014, .022, "+x", 12)
        m.rail(RUBBER, [(-.164, -.17, 1.557), (-.16, -.124, 1.464),
                        (-.129, -.081, 1.483), (-.079, -.09, 1.535)], .005, .022)


def diffuser():
    y, x = np.indices((256, 256))
    r = np.hypot(x-127.5, y-127.5)/128
    fold = 2*np.cos(8*np.arctan2(y-127.5, x-127.5))
    weave = 3*((x+y)%4 == 0) + 2*((x-y)%4 == 0)
    light = np.clip(256-r*r*(26+fold)-weave, 0, 255)
    return Image.fromarray((light[..., None]*[1, .99, .933]).astype("uint8"))


def softbox(m):
    """Keep the eight seams and a slightly recessed diffusion cloth at every distance."""
    tripod(m, False)
    z = 1.755
    m.solid("lamp", (0, 0, z), (.59, .59, .67))
    m.rail(BLACK, [(0, 0, 1.382), (0, 0, 1.493), (0, -.211, 1.609),
                   (0, -.211, z)], .024, .031)
    m.disc(SLATE, (0, -.223, z), .106, .235, "+y", 24)
    m.disc(BLACK, (0, -.216, 1.632), .036, .134, "+x", 16)
    outline = np.array([(cos(pi/8+i*pi/4), sin(pi/8+i*pi/4)) for i in range(8)])
    shade = m.put(BLACK, gw.loft([outline*.128, outline*.44], .405,
                                  axis="+y", at=(0, -.136, z)))
    front(m, shade, diffuser, rear=True)
    m.put(RUBBER, gw.revolve([(.398, 0), (.446, 0), (.446, .034), (.398, .034), (.398, 0)],
                             axis="+y", at=(0, .248, z), sides=8, turn=(0, 22.5, 0), crease_deg=0))
    if m.near:
        m.disc(RUBBER, (0, -.345, z), .098, .017, "+y", 24)
        m.disc(STEEL, (0, -.359, z-.026), .031, .019, "+y", 16)
        m.box(MINT, (0, -.355, z+.042), (.083, .009, .019))
        m.disc(CORAL, (0, -.148, z), .112, .018, "+y", 24)
        for x, v in outline:
            m.rail(SLATE, [(x*.129, -.136, z+v*.129), (x*.442, .269, z+v*.442)], .006, sides=6)
    if m.fine:
        m.disc(BLACK, (.08, -.216, 1.632), .042, .03, "+x", 24)
        m.disc(CORAL, (.096, -.216, 1.632), .021, .009, "+x", 16)
        for y in (-.299, -.274, -.249, -.224, -.199):
            m.disc(BLACK, (0, y, z), .108, .011, "+y", 24)
        m.rail(RUBBER, [(.022, -.35, 1.69), (.039, -.375, 1.605), (.041, -.333, 1.441),
                        (.013, -.063, 1.194), (.021, -.018, 1.056)], .006, .044)
