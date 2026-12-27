"""Footwear shared by the windows, boot tables and second-hand shoe shelves."""

from houses import CREAM, GOLD, LEATHER, RUBBER


def shoe(m, kind, leather, contrast=CREAM):
    """Shape the sole around the toe, then pull the upper back towards the heel."""
    boot = kind == "boot"
    tall = kind == "riding"
    dress = kind in ("oxford", "court", "riding")
    sole = RUBBER if boot or dress else CREAM
    width = .061 if boot else .048 if dress else .056
    top = .321 if tall else .195 if boot else .105
    if not m.near:
        m.drape(leather, [(0, width, .145, 0, -.063), (top, width*.86, .068)], 16)
        return
    m.drape(sole, [(0, width*.96, .143, 0, -.061), (.029, width, .148, 0, -.061)], 14)
    opening = .061 if tall else width*.91
    m.drape(leather, [(.026, width, .146, 0, -.061), (.066, width, .142, 0, -.061),
                       (.091, width*.98, .104, 0, -.027), (top, opening, .068)], 14)
    if boot:
        m.drape(contrast, [(.151, .064, .089), (.18, .064, .081), (.202, .062, .073)], 14)
    if not m.fine:
        return
    if kind in ("riding", "court"):
        m.drape(GOLD, [(top-.018, opening+.003, .076), (top-.01, opening+.003, .076)], 14)
    else:
        for i in range(3 if not boot else 4):
            y, z = (-.134+i*.012, .094+i*.018) if boot else (-.129+i*.019, .094+i*.004)
            m.box(contrast, (0, y, z), (.056-i*.004, .011, .008), turn=(56 if boot else 12, 0, 0))
    if boot:
        m.box(LEATHER, (0, .068, .168), (.024, .012, .102))
        for i in range(5):
            m.box("#494040", (0, -.134+.042*i, .014), (.108, .023, .017))
    if kind == "trainer":
        for side in (-1, 1):
            m.box(contrast, (side*.052, -.055, .061), (.01, .072, .023), turn=(22, 0, 0))
