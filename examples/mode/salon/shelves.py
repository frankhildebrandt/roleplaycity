"""A three-bay wall display per house with aisle-facing products and prices."""

from branding import brand, card
from houses import COAST, CREAM, SILK, VINTAGE
from shoes import shoe
from stock import carton, handbag, pack, shirt, stack
from surfaces import surface


def goods(m, shop, row, height):
    if shop is VINTAGE:
        for i in range(5):
            with m.frame(((i-2)*.467, 0, height), 0 if row == 0 else 58-row*17):
                colour = shop.cloth[(i+2*row) % 7]
                if row == 0:
                    carton(m, colour)
                    with m.frame((0, 0, .158)):
                        carton(m, shop.cloth[(i+1) % 7])
                else:
                    shoe(m, "trainer", colour, CREAM if i != 2 else shop.accent)
    elif shop is COAST:
        for i in range(4):
            with m.frame(((i-1.5)*.566, 0, height), 8-i*6):
                pack(m, shop.cloth[(i+3*row) % 7])
    elif shop is SILK:
        for i in range(3):
            with m.frame(((i-1)*.689, 0, height), (1-i)*12):
                handbag(m, shop.cloth[(i+2*row) % 7])
    elif row == 0:
        for i in range(4):
            with m.frame(((i-1.5)*.55, -.021, height)):
                stack(m, (CREAM, "#acbaca", shop.cloth[i]), 4)
    else:
        for i, colour in enumerate((CREAM, "#b6c8cf", "#a48982", "#f3dbb7", "#7d95a5")):
            with m.frame(((i-2)*.442, .011, height)):
                shirt(m, colour if row == 1 else shop.cloth[i])


def shelf(m, shop, offer=None, sign=brand):
    """Place the price on the fascia, below the clerestory and above the stock."""
    m.solid("regal", (0, 0, 1.181), (2.496, .598, 2.362))
    m.box(shop.ink, (0, .23, 1.177), (2.457, .088, 2.352))
    m.box(shop.panel, (0, 0, .124), (2.443, .574, .248))
    if m.fine:
        m.panel(surface(shop), (0, .183, 1.101), 2.382, 1.71)
    for s in (-1, 1):
        if shop is SILK:
            for y in (-.249, .219):
                m.disc(shop.metal, (s*1.196, y, 1.179), .036, 2.358, sides=12)
        else:
            m.box(shop.panel, (s*1.218, 0, 1.179), (.087, .579, 2.358))
            if m.near:
                m.box(shop.metal, (s*1.217, -.297, 1.181), (.025, .02, 2.308))
    for row, height in enumerate((.27, .855, 1.44)):
        m.box(shop.counter, (0, -.013, height-.025), (2.39, .554, .05))
        if m.fine:
            m.box(shop.metal, (0, -.293, height-.031), (2.36, .012, .012))
        goods(m, shop, row, height)
    m.box(shop.ink, (0, -.009, 2.183), (2.501, .608, .358), .017)
    if m.near:
        m.panel(sign(shop), (-.432, -.316, 2.183), 1.094, .328)
        m.box(shop.accent, (.248, -.317, 2.183), (.012, .012, .24))
        card(m, shop, offer or shop.shelves, (.745, -.327, 2.052), .469)
    if m.fine:
        m.box(CREAM, (0, -.222, 1.996), (2.312, .068, .02))
