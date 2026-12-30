"""Checkout joinery, paper carriers and a passive countertop card reader."""

from branding import brand
from houses import ATELIER, COAL, COAST, CREAM, SILK, VINTAGE
from surfaces import surface


def till(m, shop):
    """Keep 1.03 m free for the separately placed terminal and packaging."""
    radius = .248 if shop is SILK else .067
    m.slab(shop.ink, (0, 0, .066), (2.556, .726, .132), radius)
    m.slab(shop.panel, (0, 0, .544), (2.675, .779, .862), radius)
    m.slab(shop.counter, (0, 0, .992), (2.792, .908, .076), radius)
    m.solid("kasse", (0, 0, .515), (2.74, .881, 1.03))
    if not m.near:
        return
    m.slab(shop.metal, (0, 0, .944), (2.711, .817, .034), radius)
    m.slab(shop.accent, (0, 0, .143), (2.692, .795, .036), radius)
    m.box(shop.metal, (0, -.428, .563), (1.289, .087, .424), .018)
    m.panel(brand(shop, True), (0, -.474, .563), 1.235, .371)
    if shop is VINTAGE:
        m.panel(surface(shop), (0, -.393, .546), 2.47, .713)
        for x in (-1.229, 1.229):
            m.box(shop.accent, (x, -.398, .549), (.036, .037, .752))
    if shop is COAST:
        for i in range(-10, 11):
            m.box(shop.counter, (i*.12, -.407, .547), (.074, .041, .741))
    if shop is SILK:
        for side in (-1, 1):
            for i in range(7):
                m.disc(shop.metal, (side*(.713+i*.062), -.391, .546), .015, .727, sides=10)
    if shop is ATELIER:
        for x in (-.973, .973):
            m.panel(surface(shop), (x, -.395, .552), .552, .736, turn=(0, 0, 0))
            m.box(shop.metal, (x, -.402, .549), (.021, .014, .741))
    if m.fine:
        if shop is not VINTAGE:
            m.panel(surface(shop), (0, 0, 1.032), 2.54, .827, (-90, 0, 0))
        for x in (-.734, 0, .734):
            for z in (.295, .542, .789):
                m.box(shop.counter, (x, .399, z), (.704, .03, .226), .009 if shop is ATELIER else 0)
                m.box(shop.metal, (x, .431, z+.04), (.203, .041, .026), .008 if shop is ATELIER else 0)


def reader(m):
    """A sloping customer keypad with a separate receipt slot. No transaction logic."""
    m.slab(COAL, (0, 0, .023), (.247, .212, .046), .029)
    m.box("#384b56", (-.041, .016, .088), (.136, .216, .058), .014, (31, 0, 0))
    if not m.near:
        return
    m.box("#92d4c6", (-.041, .038, .141), (.105, .078, .006), turn=(31, 0, 0))
    m.box("#384b56", (.077, .012, .064), (.084, .156, .077), .011)
    m.box(CREAM, (.077, -.011, .127), (.062, .004, .064), turn=(19, 0, 0))
    if m.fine:
        for j in range(4):
            for i in range(3):
                paint = ("#ec7361", "#e7bb68", "#55b099")[i] if j == 0 else CREAM
                m.box(paint, (-.076+i*.035, -.078+j*.019, .073+j*.0114), (.026, .016, .009), .002 if j == 0 else 0, turn=(31, 0, 0))
        for i in range(4):
            m.box(COAL, (.077, -.023+i*.003, .149-i*.009), (.044 if i % 2 else .033, .002, .002))
        m.box(COAL, (.077, -.002, .103), (.073, .012, .004))
        m.box("#23645a", (-.041, .035, .144), (.062, .013, .005), turn=(31, 0, 0))


def carrier(m, shop):
    m.box(shop.ink, (0, 0, .179), (.354, .152, .358))
    if not m.near:
        return
    m.box(shop.accent, (0, 0, .026), (.359, .156, .026))
    for side in (-1, 1):
        m.panel(brand(shop), (0, side*.078, .19), .336, .101, turn=(0, 0, 180 if side > 0 else 0))
        y = side*.065
        m.rail(shop.metal, [(-.081, y, .339), (-.081, y, .475), (.081, y, .475), (.081, y, .339)], .008, .053)
    if m.fine:
        for i, a in enumerate((-16, 8, 24)):
            m.box(CREAM, ((i-1)*.083, -.018+i*.019, .363), (.135, .009, .116), turn=(0, a, i*7))
        for side in (-1, 1):
            m.box(shop.panel, (side*.177, 0, .18), (.004, .131, .344))
