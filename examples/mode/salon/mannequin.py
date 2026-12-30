"""Original faceless display figures with relaxed elbows and offset weight-bearing legs."""

from cloth import sleeve
from houses import ATELIER, COAL, COAST, CREAM, GOLD, LEATHER, SILK, VINTAGE
from shoes import shoe


def head(m, resin, style, reverse):
    """Give the blank head a narrow chin, a longer cranium and a slight sideways glance."""
    with m.frame((0, -.012, 1.53), -18 if reverse else 13):
        m.drape(resin, [(-.055, .066, .068), (.09, .051, .059)], 14)
        sides = 24 if m.fine and style in ("anzug", "mantel", "fleece", "parka") else 20
        m.drape(resin, [(.044, .034, .047, 0, -.046), (.079, .066, .086, 0, -.024),
                        (.143, .088, .105), (.203, .085, .098, 0, .007),
                        (.245, .058, .07, 0, .01), (.261, .026, .035, 0, .012)], sides)
        if style in ("college", "parka", "fleece"):
            colour = {"college": "#e9ab3e", "parka": "#1d5e60", "fleece": "#c05230"}[style]
            m.drape(colour, [(.163, .097, .112), (.224, .102, .113), (.273, .075, .081, 0, .015),
                             (.306, .021, .033, 0, .027)], 20)
            if m.near:
                m.drape(colour, [(.153, .104, .117), (.207, .108, .119)], 18)
                m.box(CREAM, (.025, -.115, .181), (.037, .008, .034), turn=(0, 0, 13))
        if style in ("shirts", "mantel"):
            felt = "#bf544c" if style == "shirts" else "#493534"
            m.drape(felt, [(.166, .103, .114), (.224, .128, .123, -.024),
                           (.266, .098, .103, -.029), (.284, .067, .071, -.018)], 22)
            if style == "mantel":
                m.drape(felt, [(.165, .19, .211), (.18, .189, .208)], 28)
                if m.near:
                    m.drape(LEATHER, [(.179, .116, .124), (.208, .126, .129, -.019)], 22)
            elif m.near:
                m.oval(felt, (-.021, 0, .29), (.014, .014, .018), sides=8)


def hands(m, resin, x, y, z, s):
    m.drape(resin, [(z-.138, .013, .023, x-.006*s, y-.018), (z-.094, .023, .042, x, y-.008),
                     (z-.038, .027, .048, x, y), (z+.023, .024, .031, x, y)], 10)
    if m.fine:
        m.oval(resin, (x-.012*s, y-.044, z-.059), (.014, .015, .039), turn=(-18, 0, 0), sides=8)


def arms(m, shop, style, reverse, resin, cloth, trim):
    """The free hand is slightly forward. The other follows the outer seam."""
    for side in (-1, 1):
        active = (side == -1) == reverse
        x, y = (.238 if active else .278)*side, (-.141 if active else -.037)
        z = .974 if active else .915
        elbow = (.316 if active else .277)*side
        cuff = .044 if shop is SILK else .053
        shoulder = .068 if shop is SILK else .082
        paint = CREAM if style in ("fleece", "college") else cloth
        if m.fine and style in ("shirts", "college", "parka"):
            paint = sleeve(style, paint, trim)
        m.drape(paint, [(z, cuff, cuff, x, y), (z+.082, cuff+.01, cuff+.016, x+.011*side, y+.04),
                        (1.166, .063, .072, elbow, .015), (1.342, shoulder, shoulder+.009, .235*side, .013),
                        (1.435, shoulder, shoulder+.003, .201*side, 0), (1.48, .056, .064, .187*side, 0),
                        (1.498, .034, .032, .171*side, 0)], 14)
        if m.near:
            m.drape(trim, [(z-.01, cuff+.004, cuff+.006, x, y),
                           (z+.046, cuff+.01, cuff+.018, x+.006*side, y+.022)], 14)
        hands(m, resin, x, y, z, side)


def legs(m, shop, style, reverse, resin, cloth):
    """Offset one shoe and turn it outwards while keeping both soles on the floor."""
    skirt = style in ("shirts", "kleider")
    wide = style == "blazer"
    kind, shoe_colour = {
        VINTAGE: ("trainer", "#d34f43" if not reverse else "#4975a3"),
        COAST: ("boot", "#925235" if not reverse else "#583e37"),
        SILK: ("court", "#895066"),
        ATELIER: ("riding" if reverse else "oxford", COAL),
    }[shop]
    for s in (-1, 1):
        forward = (s == 1) == reverse
        x, y = (.135 if forward else .089)*s, (-.065 if forward else .04)
        with m.frame((x, y, 0), s*(18 if forward else 7)):
            shoe(m, kind, shoe_colour, GOLD if shop is COAST else CREAM)
        ankle = {"riding": .049, "boot": .051}.get(kind, .042 if skirt else .091 if wide else .062)
        knee = .055 if skirt else .088 if wide else .072
        hem = {"riding": .292, "boot": .178}.get(kind, .057 if wide else .078)
        calf = .382 if kind == "riding" else .318
        m.drape(resin if skirt else cloth,
                [(hem, ankle, ankle+.004, x, y), (calf, knee, knee+.004, x*.95, y+.013),
                 (.505, knee-.006, knee+.007, x*.88, y-.008), (.747, .082, .091, s*.086, 0),
                 (.948, .079, .082, s*.078, 0)], 14)
        if m.near and style == "college":
            m.drape("#96b5c5", [(.08, .069, .074, x, y), (.154, .071, .076, x, y+.003)], 12)
        if m.fine and shop is COAST:
            m.box(cloth, (s*.175, -.015, .698), (.042, .117, .143), .008)
            m.box(shop.ink, (s*.195, -.015, .761), (.018, .118, .031), .005)
