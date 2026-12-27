"""Two separate, head-to-toe looks for each storefront."""

from cloth import fabric
from houses import ATELIER, COAST, CREAM, GOLD, LEATHER, PORCELAIN, SILK, VINTAGE
from mannequin import arms, head, legs


LOOKS = {
    VINTAGE: (("college", "#d74a4b", "#45688b", "#263751"), ("shirts", "#48789c", "#b5435a", "#ba4351")),
    COAST: (("parka", "#f0a321", "#273d45", "#115355"), ("fleece", "#236a70", "#b46a41", "#c75832")),
    SILK: (("kleider", "#d68b8d", "#d68b8d", "#873f5b"), ("blazer", "#f8e5c7", "#658977", "#865976")),
    ATELIER: (("anzug", "#33394b", "#282b3c", "#171d2d"), ("mantel", "#bf8b5a", "#39323b", "#6f3135")),
}


def bodice(m, style, colour, trim):
    """Shape waist, shoulders and collar independently of the garment print."""
    waist = .139 if style in ("kleider", "blazer") else .173
    hem = {"mantel": .535, "parka": .773, "shirts": 1.01, "kleider": 1.053}.get(style, .87)
    width = waist+.02 if hem >= 1 else .199
    rows = [(hem, width, .145 if hem < .8 else .133), (1.094, waist, .112),
            (1.285, .192, .138, 0, -.008), (1.435, .228, .128),
            (1.49, .177, .105), (1.521, .077, .081)]
    if style == "mantel":
        rows[:1] = [(hem, .258, .204, 0, -.01), (.817, .219, .152)]
    if style == "fleece" and m.fine:
        rows = [(.864+i*.084+step, .203+extra, .133+extra)
                for i in range(6) for step, extra in ((0, 0), (.04, .011))] + rows[-3:]
    m.drape(fabric(style, colour) if m.near else colour, rows, 28)
    if not m.near:
        return
    if style in ("parka", "fleece"):
        m.drape(trim, [(1.469, .128, .124), (1.56, .099, .102)], 18)
        if style == "parka":
            m.oval(colour, (0, .113, 1.433), (.171, .115, .148), sides=16)
            m.drape(trim, [(1.497, .151, .164, 0, .05), (1.552, .129, .135, 0, .065)], 20)
            for s in (-1, 1):
                m.box(colour, (s*.103, -.11, .877), (.12, .037, .137), .01, turn=(0, 0, s*22))
                m.box(trim, (s*.103, -.13, .927), (.116, .013, .029), turn=(0, 0, s*22))
    if style in ("college", "shirts"):
        m.drape(trim, [(hem-.009, width+.003, .137), (hem+.049, width+.004, .139)], 28)
        m.drape(trim, [(1.493, .11, .102), (1.531, .086, .09)], 16)
    if style in ("anzug", "blazer"):
        m.drape(CREAM, [(1.489, .097, .095), (1.556, .074, .076)], 18)
        if style == "anzug":
            for s in (-1, 1):
                m.box(trim, (s*.035, -.095, 1.506), (.062, .022, .052), .008, turn=(0, s*14, 0))
            m.box(trim, (0, -.105, 1.505), (.024, .026, .042), .006)


def accessories(m, style, colour, trim):
    if style in ("shirts", "kleider"):
        length = .541 if style == "shirts" else .302
        m.drape(colour, [(length, .31, .224), (.834, .225, .151), (1.078, .15, .12)], 48, pleats=.105)
    if not m.near:
        return
    if style in ("kleider", "mantel"):
        m.drape(trim, [(1.057, .184, .128), (1.107, .177, .124)], 24)
        m.box(GOLD, (0, -.132, 1.081), (.062, .012, .043), .004)
        m.box(trim, (0, -.14, 1.081), (.046, .01, .027))
    if style == "kleider":
        m.rail(GOLD, [(-.046, -.027, 1.527), (-.065, -.119, 1.472), (0, -.141, 1.397),
                      (.065, -.119, 1.472), (.046, -.027, 1.527)], .005)
        m.oval(CREAM, (0, -.144, 1.39), (.013, .011, .022), sides=8)
    if style in ("blazer", "mantel"):
        m.drape(trim, [(1.461, .129, .122), (1.509, .135, .125), (1.572, .095, .097)], 20)
        m.box(trim, (-.064, -.136, 1.341), (.082, .024, .328), .009, (3, 10, -14))
        m.box(trim, (.038, -.147, 1.387), (.071, .03, .226), .009, (3, -9, 15))
    if style == "shirts":
        m.rail(LEATHER, [(-.151, .075, 1.472), (-.148, -.012, 1.505), (-.105, -.126, 1.424),
                         (.016, -.164, 1.265), (.153, -.133, 1.074), (.182, -.103, 1.01)], .012)
        m.slab(LEATHER, (.163, -.125, .944), (.193, .087, .154), .032)
        m.box(GOLD, (.163, -.173, .948), (.035, .013, .03))


def figure(m, shop, reverse):
    style, colour, trousers, trim = LOOKS[shop][reverse]
    resin = "#57505a" if shop is ATELIER else PORCELAIN
    head(m, resin, style, reverse)
    legs(m, shop, style, reverse, resin, trousers)
    arms(m, shop, style, reverse, resin, colour, trim)
    bodice(m, style, colour, trim)
    accessories(m, style, trousers, trim)
    m.solid("figur", (0, 0, .89), (.55, .426, 1.78))
