"""Draft the suspender belts 283-295. Every belt lies as a layer of its own over full briefs."""

import numpy as np

from underwear.panels import BAND, CLOTH, STITCH


def side(v):
    return abs(v["x"])


def front(v):
    """Positive on the front only, steep enough to leave a cut at the side seam."""
    return 400 * (0.5 - v["back"])


def rear(v):
    return -front(v)


def level(v):
    return 0


def below(height, curve=level):
    """Keep everything under a horizontal or curved line."""
    return lambda v: height + curve(v) - v["y"]


def above(height, curve=level):
    return lambda v: v["y"] - height - curve(v)


def within(field, half):
    """Keep a strip on both sides of a line."""
    return lambda v: half - abs(field(v))


def straps(trim, belt, *turns, hands=(-1, 1), **options):
    """Hang straps from the lower edge of a belt at the given turns, from 0 in front to 180 degrees behind."""
    for turn in turns:
        for hand in hands:
            top, angle = trim.start(belt, hand, turn)
            trim.suspender(hand, angle, top, **options)


def ribs(*starts, lean=0.10, width=5, role=CLOTH):
    """Stitch leaning bone channels into a panel."""
    def stitch(panel):
        for start in starts:
            v = panel.values
            panel.seam(side(v) - start + lean * (v["y"] - 60), width, role)
    return stitch


def edged(field, width, role=STITCH):
    """Bind one edge of a panel in a contrasting tone."""
    return lambda panel: panel.binding(field(panel.values), width, role)


def tailored(piece, trim):
    """Set topstitched sun rays into the tummy panel below a straight buttoned belt."""
    for x in (0, 24, 48):
        v = piece.values
        piece.seam(side(v) - x * (1.5 - v["y"] / 120) + 300 * v["back"], 2.5)
    belt = trim.panel(below(106), above(64))
    trim.buttons((-9, 94), (-9, 76), (9, 94), (9, 76))
    straps(trim, belt, 35, 95)


def girdle(piece, trim):
    """Bone a deep girdle that arches high over each thigh."""
    def arch(v):
        return 52 * np.exp(-((side(v) - 92) / 44)**2) * (1 - v["back"]) + 26 * v["back"]
    belt = trim.panel(below(122), above(-20, arch), details=ribs(22, 56, 94, 132))
    straps(trim, belt, 24, 62, 145)


def dropped(piece, trim):
    """Lay a scalloped belt low around the hips, as worn below a drop waist."""
    belt = trim.panel(below(66), above(16, lambda v: -11 * abs(np.cos(np.radians(v["turn"] * 9)))), role=CLOTH, fine=(4, 22))
    trim.panel(below(68), above(52), lift=3.6)
    trim.tie(74, 60, 1.6, ribbons=58, lift=4)
    straps(trim, belt, 40, 100, width=15, role=CLOTH)


def yoke(piece, trim):
    """Point a buttoned yoke towards the middle of the front."""
    def point(v):
        return (0.66 - 0.30 * v["back"]) * side(v)
    edge = above(-26, point)
    belt = trim.panel(below(112), edge, role=CLOTH, details=edged(edge, 10, BAND))
    trim.buttons(*((0, y) for y in (97, 72, 47, 22)))
    straps(trim, belt, 48, 128)


def ruffled(piece, trim):
    """Gather two tiers of ruffles below a narrow belt."""
    belt = trim.panel(below(92), above(64))
    v = piece.values
    trim.flounce(v["y"] - 42, 36, flare=0.25, fold=4.5, pitch=32)
    trim.flounce(v["y"] - 68, 36, flare=0.34, fold=4.5, pitch=32)
    trim.tie(0, 78, 1.8, ribbons=60)
    straps(trim, belt, 40, 105)


def ladder(piece, trim):
    """Step three free bands up the waist and join them with upright bars."""
    for start in (22, 88):
        trim.band(lambda v: side(v) - start, 8, below(120), above(24), lift=1.8)
    trim.band(lambda v: v["turn"] - 92, 8, below(120), above(24), lift=1.8)
    for height in (118, 94, 70):
        trim.band(lambda v: v["y"] - height, 10, lift=3)
    belt = trim.panel(below(44), above(18), lift=3)
    straps(trim, belt, 40, 92)


def back_laced(piece, trim):
    """Close a smooth panelled belt with crossed cords and a bow in the small of the back."""
    def gap(v):
        return side(v) - 19 + 400 * (1 - v["back"])
    edge = above(18, lambda v: 26 * np.exp(-((v["turn"] - 78) / 26)**2))
    belt = trim.panel(below(118), edge, gap, role=CLOTH, details=edged(gap, 9, BAND))
    trim.band(lambda v: side(v) - 62, 7, front, below(118), edge, lift=3.4)
    for middle in (36, 58, 80, 102):
        for lean in (-1, 1):
            trim.band(lambda v: v["y"] - middle - 0.55 * lean * v["x"], 4.5, lambda v: 24 - side(v), rear,
                      lift=3 + 0.6 * lean, role=STITCH, elastic=0.0009)
    trim.tie(0, 24, 1.8, ribbons=84, back=True, lift=4)
    straps(trim, belt, 22, 80, 148)


def pointed(piece, trim):
    """Draw eight pointed tabs out of the belt, each with its own strap and button."""
    edge = above(58, lambda v: 58 * abs((v["turn"] / 45) % 1 - 0.5) - 29)
    belt = trim.panel(below(102), edge, details=edged(edge, 6), fine=(28, 64))
    trim.buttons((-37, 47), (37, 47), scale=0.7)
    straps(trim, belt, 22.5, 67.5, 112.5, 157.5, width=9)


def braced(piece, trim):
    """Button braces with forked tabs to the broad waistband of trunks."""
    trim.panel(within(lambda v: v["x"], 13), below(66), above(-62), front, role=CLOTH, lift=1.6)
    for turn in (52, 122):
        tab = trim.panel(lambda v: 5 + 0.13 * (v["y"] - 36) - abs(v["turn"] - turn), below(88), above(34), role=CLOTH, lift=2.6)
        straps(trim, tab, turn, width=16)
    trim.buttons((-9, 80), (9, 80), (-86, 66), (86, 66), scale=0.9)


def long_johns(piece, trim):
    """Button long drawers down the front and end them in a garter with short stocking clips."""
    trim.panel(within(lambda v: v["x"], 15), below(108), above(-58), front, role=CLOTH)
    trim.buttons(*((0, y) for y in (92, 62, 32, 2, -28)))
    trim.panel(above(-180, lambda v: 0.02 * side(v)), below(-158, lambda v: 0.02 * side(v)), lift=4.6)
    for hand in (-1, 1):
        for angle in (8, 95):
            trim.suspender(hand, angle, -174, width=17, slider=0)


def slanted(piece, trim):
    """Slope a broad belt from one hip to the other and close its overlapping end with three buttons."""
    def slope(v):
        return 0.24 * v["x"]
    belt = trim.panel(below(92, slope), above(38, slope))
    flap = lambda v: 52 - v["x"] - 0.5 * (v["y"] - 65)
    trim.panel(below(94, slope), above(36, slope), flap, lambda v: v["x"] + 96, front, lift=4.6, role=CLOTH)
    trim.buttons((44, 90), (52, 74), (60, 58), lift=4.6)
    straps(trim, belt, 32, 85, 150, hands=(1,))
    straps(trim, belt, 45, 130, hands=(-1,))


def tulip(piece, trim):
    """Overlap two rows of rounded petals below a folded cuff."""
    def petals(shift):
        return lambda v: -30 * abs(np.sin(np.radians(3 * v["turn"] + shift)))**0.6
    under = above(36, petals(0))
    belt = trim.panel(below(60), under, role=CLOTH, fine=(4, 40))
    over = above(54, petals(90))
    trim.panel(below(90), over, role=CLOTH, lift=5, fine=(22, 56))
    trim.panel(below(106), above(84), lift=6)
    straps(trim, belt, 30, 90, 150)


def crossed(piece, trim):
    """Cross slim bands in a ring in front and behind and lead them up to the waist and down to the hips."""
    for slope in (0.52, -0.30):
        belt = trim.band(lambda v: v["y"] - 62 - slope * side(v), 11, below(124), lift=2.4 + slope)
    trim.band(lambda v: v["y"] - 118, 9, lift=3.4)
    trim.ring(0, 62, 26, lift=4)
    trim.ring(0, 62, 26, back=True, lift=4)
    straps(trim, belt, 58, 125, width=13)


BELTS = {
    283: tailored, 284: girdle, 285: dropped, 286: yoke, 287: ruffled, 288: ladder, 289: back_laced,
    290: pointed, 291: braced, 292: long_johns, 293: slanted, 294: tulip, 295: crossed,
}
