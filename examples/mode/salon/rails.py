"""Merchandised rails with a front-facing sample, staggered sizes and a price clip."""

from math import atan, degrees, hypot

from branding import card
from cloth import fabric
from houses import ATELIER, COAL, COAST, CREAM, SILK, VINTAGE
from stock import pack, stack

SIZES = {
    "shirts": (.64, .236), "denim": (.7, .206), "parka": (.827, .232), "fleece": (.737, .221),
    "kleider": (1.19, .306), "blazer": (.74, .204), "anzug": (.83, .215), "mantel": (1.108, .246),
}
DENIM = ("#3c5b80", "#879fb1", "#394a60", "#a3b2bb", "#6f8ea5", "#9d6570", "#395172")


def sample(m, style, colour, length, width, hero):
    """The hanger is at zero. Short sleeves and flared hems distinguish adjacent ranges."""
    hem = -.134-length
    if not m.near:
        m.box(colour, (0, 0, -.134-length/2), (width*2.18, .085, length))
        return
    waist = .148 if style in ("kleider", "blazer") else .187
    printed = hero or m.fine
    paint = fabric(style, colour, hanging=True, folded=not hero) if printed else colour
    tailored = style in ("anzug", "mantel", "blazer", "kleider")
    rows = [(hem, width, .052), (hem+length*.56, waist, .059),
            (-.244, .211, .062), (-.173, .186, .049), (-.122, .078, .049)]
    if m.fine and hero and tailored:
        rows.insert(1, (hem+.032, width*.99, .056))
        m.drape(paint, rows, 28, pleats=.029 if style == "kleider" else .016)
    else:
        m.drape(paint, rows, 20 if hero else 10)
    sleeve = -.402 if style in ("shirts", "kleider") else max(hem+.014, -.838)
    for s in (-1, 1):
        if tailored and not m.fine and not hero:
            m.drape(colour, [(sleeve, .041, .039, .239*s), (-.18, .056, .049, .195*s)], 8)
            continue
        m.drape(colour, [(sleeve, .041, .039, .239*s), (-.257, .065, .053, .217*s),
                         (-.169, .035, .043, .176*s)], 10 if hero else 8)
    if m.fine and style in ("fleece", "parka"):
        m.drape(COAST.ink, [(-.174, .102, .058), (-.108, .077, .055)], 12)
    if m.fine and hero:
        m.rail(COAL, [(.091, -.023, -.16), (.121, -.054, -.195), (.136, -.062, -.267)], .003, sides=5)
        m.box(CREAM, (.13, -.061, -.305), (.059, .012, .094), turn=(0, 11, 0))
        m.box(COAL, (.13, -.069, -.322), (.043, .005, .012), turn=(0, 11, 0))


def hanger(m, shop, style, index, x, height):
    palette = DENIM if style == "denim" else shop.cloth
    offset = {"fleece": 3, "mantel": 2, "blazer": 3}.get(style, 0)
    colour = palette[(index+offset) % len(palette)]
    length, width = SIZES[style]
    hero = index == 0
    if m.fine:
        m.rail(shop.metal, [(x, 0, height-.109), (x, 0, height-.033), (x, .033, height),
                            (x, .018, height+.031), (x, -.014, height+.033), (x, -.032, height)], .008, sides=5)
    elif m.near:
        m.box(shop.metal, (x, 0, height-.055), (.014, .014, .11))
    with m.frame((x, 0, height), -5 if hero else 68):
        if m.near:
            m.rail("#bb804d", [(-.206, 0, -.187), (0, 0, -.096), (.206, 0, -.187)], .015, sides=5)
        sample(m, style, colour, length+.014*(index % 3), width, hero)


def uprights(m, shop, h):
    """A rolling steel frame, a timber trestle, a brass arch or a walnut portal."""
    for s in (-1, 1):
        x = s*1.153
        if shop is VINTAGE:
            m.box(shop.metal, (x, 0, h/2+.033), (.056, .056, h-.026))
            m.box(shop.metal, (x, 0, .107), (.079, .782, .068))
            for y in (-.299, .299):
                m.disc(COAL, (x, y, .049), .049, .053, "+x", 12)
                if m.fine:
                    m.disc(CREAM, (x, y, .049), .026, .057, "+x", 10)
        if shop is COAST:
            for t in (-1, 1):
                m.box(shop.counter, (x, t*.171, h/2+.014), (.082, .074, hypot(h, .342)),
                      .009, (degrees(atan(.342*t/h)), 0, 0))
            if m.near:
                m.disc(shop.accent, (x, 0, h-.01), .059, .098, "+x", 12)
        if shop is SILK:
            m.disc(shop.metal, (x, 0, h/2), .027, h-.122, sides=12)
            if m.near:
                m.disc(shop.metal, (x, 0, .162), .072, .065, sides=14)
                m.disc(shop.metal, (x, 0, .229), .046, .075, sides=12)
        if shop is ATELIER:
            m.box(shop.panel, (x, 0, h/2+.086), (.127, .344, h+.04), .013)
            if m.near:
                m.box(shop.metal, (x, -.174, h/2+.081), (.029, .008, h))
    if shop is SILK:
        m.rail(shop.metal, [(-1.153, 0, h-.081), (-1.153, 0, h+.038),
                            (1.153, 0, h+.038), (1.153, 0, h-.081)], .027, .09)
    else:
        m.disc(shop.metal, (0, 0, h), .024, 2.39, "+x", 14)


def rack(m, shop, offer):
    style, description, terms = offer
    h = 1.695 if shop in (COAST, VINTAGE) else 1.824
    uprights(m, shop, h)
    if shop is not VINTAGE:
        m.slab(shop.panel, (0, 0, .053), (2.426, .77, .106), .104)
    m.slab(shop.counter, (0, 0, .139), (2.441, .788, .068), .104)
    if m.fine:
        m.box(shop.accent, (0, -.395, .141), (2.22, .008, .016))
    rail = h+.038 if shop is SILK else h
    hanger(m, shop, style, 0, -.745, rail)
    count = 5 if shop is ATELIER else 7
    for i in range(count):
        hanger(m, shop, style, i+1, -.241+i*1.072/(count-1), rail)
    if m.near and shop is VINTAGE:
        for i in range(3):
            with m.frame(((i-1)*.612, -.047, .173)):
                stack(m, DENIM[i:] if style == "denim" else shop.cloth[i:], 2+i % 2)
    if m.near and shop is COAST:
        with m.frame((-.737, -.018, .173)):
            pack(m, shop.cloth[1 if style == "parka" else 0])
        for x in (.064, .613):
            with m.frame((x, -.03, .173)):
                stack(m, shop.cloth if style == "parka" else shop.cloth[3:], 3)
    card(m, shop, (description, terms), (-.713, 0, rail+.016), .454, stem=.079, both=True)
    m.solid("staender", (0, 0, h/2), (2.409, .775, h))
