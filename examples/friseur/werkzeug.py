"""Loose styling equipment. Tools lie flat on a station, with no collision volumes."""

from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from material import BLACK, BRASS, BRONZE, CHARCOAL, CHROME, CORAL, DEEP, GOLD, INK, LINEN, STEEL, TEAL


def rubber():
    """Raised transverse ribs on the wipe-clean tool mat."""
    image = Image.new("RGB", (192, 96), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((1, 1, 190, 94), 5, outline=STEEL)
    for y in range(5, 92, 4):
        d.line((5, y, 186, y), CHARCOAL)
    return image


def shears(m):
    """Open shears with two finger bows, a pivot pin and a little finger rest."""
    for s in (-1, 1):
        m.box(CHROME, (-.088, -.059-s*.008, .015), (.106, .009, .004), turn=(0, 0, 11*s))
        m.box(BRASS, (-.007, -.059+s*.009, .015), (.066, .01, .005), turn=(0, 0, 16*s))
        x, y = .036, -.059+s*.022
        m.lathe(GOLD, (x, y, .012), [(.02, 0), (.02, .006), (.015, .006), (.015, 0)], sides=16)
    m.disc(BRONZE, (-.04, -.059, .018), .006, .005, sides=10)
    m.box(GOLD, (.062, -.086, .015), (.025, .005, .005), turn=(0, 0, -21))


def werkzeug(m):
    """Anti-slip pad with a cutting comb, shears and a cordless clipper."""
    mat = m.box(INK, (0, 0, .005), (.446, .243, .01), .004)
    if m.fine:
        m.top(mat, rubber)
    if not m.near:
        return
    m.box(BLACK, (-.054, .05, .016), (.271, .047, .009))
    m.box(BRASS, (-.054, .074, .018), (.273, .011, .011))
    m.box(TEAL, (.139, -.007, .033), (.065, .157, .044), .016)
    m.box(CHROME, (.139, .08, .036), (.073, .038, .024), .005)
    if not m.fine:
        m.box(CHROME, (-.04, -.057, .014), (.188, .019, .008))
        return
    shears(m)
    for i in range(25):
        m.panel(LINEN, (-.182+i*.008, .05, .022), .004, .039, (-90, 0, 0))
    m.box(BLACK, (.139, -.013, .055), (.038, .113, .008), .003)
    m.box(GOLD, (.139, .017, .061), (.023, .033, .009), .003)
    for i in range(-5, 6):
        m.panel(STEEL, (.139+i*.006, .097, .049), .003, .017, (-90, 0, 0))


def foehn(m):
    """A tapered dryer with a side switch, intake grille, concentrator and coiled lead."""
    if not m.near:
        m.box(DEEP, (0, -.053, .061), (.308, .109, .112))
        m.box(BLACK, (.032, .042, .061), (.051, .171, .046))
        return
    m.put(DEEP, gw.revolve([(.031, 0), (.043, .048), (.064, .166), (.061, .214), (.052, .23)],
                           axis="+x", sides=28 if m.fine else 10, at=(-.103, -.058, .065)))
    m.disc(BRASS, (.093, -.058, .065), .064, .011, "+x", 28 if m.fine else 20)
    m.disc(BLACK, (.127, -.058, .065), .048, .012, "+x", 16)
    m.put(BLACK, gw.loft([(.039, .08), (.06, .058)], .071, axis="+x", at=(-.174, -.058, .065)))
    if m.fine:
        m.disc(BRASS, (.131, -.058, .065), .052, .003, "+x", 24)
        m.box(CHARCOAL, (-.175, -.058, .065), (.004, .028, .068), .001)
    m.box(CHARCOAL, (.045, .056, .063), (.055, .174, .058), .014, (0, 0, -12))
    m.box(CORAL, (.016, .045, .067), (.024, .034, .032), .006)
    if m.fine:
        for i in range(-2, 3):
            m.box(STEEL, (.134, -.058+i*.015, .065), (.004, .004, .063))
        path = [(.064, .134, .057), (.075, .178, .027), (.044, .207, .007)]
        path += [(-.052+.092*cos(tau*i/19), .156+.051*sin(tau*i/19), .006) for i in range(5, 23)]
        m.rail(BLACK, path, .005, sides=5)


def pflege(m):
    """Two pump dispensers and a tin on a rimmed brass tray."""
    m.box(BRASS, (0, 0, .009), (.345, .158, .018), .007)
    for x, h, finish in ((-.109, .202, BRONZE), (0, .158, TEAL)):
        if not m.near:
            m.box(finish, (x, 0, h/2+.015), (.084, .085, h))
            continue
        sides = 16 if m.fine else 10
        m.lathe(finish, (x, 0, .017), [(.046, 0), (.046, h*.81), (.041, h*.91), (.018, h)], sides=sides)
        m.disc(LINEN, (x, 0, h*.47+.019), .047, h*.37, sides=sides)
        m.disc(BLACK, (x, 0, h+.036), .022, .038, sides=8)
        m.box(BRASS, (x-.013, 0, h+.059), (.064, .022, .011), .004)
        if m.fine:
            for z in (.47, .55):
                m.panel(DEEP, (x, -.048, z*h+.016), .042, .004)
    m.disc(CORAL, (.108, -.004, .045), .051, .055, sides=20 if m.fine else 12)
    if m.near:
        m.disc(GOLD, (.108, -.004, .079), .052, .018, sides=20 if m.fine else 12)
