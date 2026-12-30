"""One counter bay, two tables and independently placeable storage units."""

from functools import lru_cache
from math import cos, radians, sin

from PIL import Image, ImageDraw

from finishes import planks
from printshop import NAVY, mark


@lru_cache
def medallion():
    image = Image.new("RGB", (256, 256), NAVY)
    mark(ImageDraw.Draw(image), 128, 128, 125)
    return image


def schalter(m, artwork=medallion):
    """The public face is +Z in game. Bays join at exactly 2.04 m."""
    m.solid("counter", (0, 0, .52), (2.04, .84, 1.04))
    m.box("navy", (0, 0, .495), (2.012, .729, .92), .027)
    m.box("lime", (0, 0, 1), (2.04, .84, .08), .023)
    if m.lod == 2:
        return
    m.box("ink", (0, 0, .076), (2.018, .772, .152))
    m.box("gold", (0, 0, .154), (2.024, .758, .022))
    m.box("veneer", (0, 0, .928), (2.037, .799, .069))
    m.box("sea", (0, -.361, .537), (1.862, .041, .593))
    m.box("navy", (0, -.387, .537), (1.807, .026, .559))
    m.disc("brass", (0, -.414, .542), .253, .052, "+y", 48 if not m.lod else 32)
    m.panel(artwork(), (0, -.441, .542), .468, .468, sides=48 if not m.lod else 32)
    if not m.lod:
        for side in (-1, 1):
            for i in range(7):
                x = side*(.344+i*.084)
                m.box("maple" if i % 2 else "veneer", (x, -.416, .539), (.046, .044, .542), .008)
            m.box("spruce", (side*.494, .367, .514), (.945, .024, .657), .009)
            for i in range(3):
                z = .301+i*.209
                m.box("teal", (side*.494, .384, z), (.902, .03, .176), .012)
                m.box("brass", (side*.494, .407, z+.03), (.28, .04, .026), .007)
        m.box("brass", (0, -.396, .882), (2.03, .03, .025))
        m.box("mint", (0, -.418, .985), (1.97, .009, .021))


def top(m, w, d):
    m.box("maple", (0, 0, .73), (w, d, .06), .018)
    if m.lod < 2:
        m.box("nut", (0, 0, .693), (w-.028, d-.029, .026))
        m.panel(planks(), (0, 0, .761), w-.038, d-.038, (-90, 0, 0))


def schreibtisch(m):
    m.solid("desk", (0, 0, .38), (1.84, .86, .76))
    top(m, 1.84, .86)
    for x in (-.782, .782):
        m.box("navy", (x, 0, .357), (.09, .567, .686), .018)
        shoe = .008 if not m.lod else 0
        m.box("brushed", (x, 0, .026+shoe/2), (.13, .751, .052-shoe), .016)
        if not m.lod:
            m.box("zinc", (x, 0, .347), (.102, .435, .562), .01)
            for y in (-.301, .301):
                m.box("ink", (x, y, .019), (.146, .107, .038), .012)
    if m.lod < 2:
        m.box("sea", (0, .316, .511), (1.651, .053, .342), .012)
        if not m.lod:
            for x in (-.55, .55):
                m.disc("carbon", (x, .361, .764), .041, .008)
                m.disc("coal", (x, .361, .767), .03, .006)
            m.box("teal", (0, .343, .398), (1.546, .02, .057))


def besprechungstisch(m):
    m.solid("table", (0, 0, .38), (1.18, 2.12, .76))
    top(m, 1.18, 2.12)
    for y in (-.733, .733):
        m.box("spruce", (0, y, .378), (.343, .134, .636), .018)
        m.box("navy", (0, y, .036), (.83, .235, .072), .024)
        if m.lod < 2:
            m.box("veneer", (0, y, .148), (.36, .152, .084))
            m.box("navy", (0, y, .653), (.751, .192, .071))
            if not m.lod:
                for x in (-.328, .328):
                    m.disc("brass", (x, y, .074), .021, .016, sides=8)
    if not m.lod:
        m.box("teal", (0, 0, .761), (.202, 2.073, .005))
        for x in (-.113, .113):
            m.box("brass", (x, 0, .762), (.008, 2.073, .004))


def schliessfach(m):
    """Single locker with sloping vent slats, label pocket, hinges and cam lock."""
    m.solid("locker", (0, 0, 1.032), (.58, .598, 2.064))
    if m.lod == 2:
        m.box("brushed", (0, 0, 1.047), (.58, .555, 2.004))
    else:
        m.box("brushed", (0, 0, 1.076), (.58, .555, 1.884), .013)
    m.box("enamel", (0, -.284, 1.064), (.534, .043, 1.882), .013)
    if m.lod == 2:
        return
    m.box("carbon", (0, 0, .067), (.578, .571, .134))
    m.box("zinc", (0, -.008, 2.041), (.58, .584, .046))
    m.box("navy", (0, -.306, 1.049), (.468, .018, 1.747))
    m.box("enamel", (0, -.318, 1.049), (.439, .015, 1.724))
    m.box("silver", (-.149, -.338, 1.037), (.092, .035, .249), .009)
    if not m.lod:
        angle = radians(22)
        depth = (.014+.017)/2
        for z in (.288, 1.667):
            for i in range(4):
                h = z+i*.045
                m.box("ink", (0, -.33, h), (.312, .014, .014), turn=(-22, 0, 0))
                m.box("teal", (0, -.33-depth*cos(angle), h+depth*sin(angle)),
                      (.312, .017, .011), turn=(-22, 0, 0))
        m.box("steel", (0, -.339, 1.464), (.283, .023, .112), .008)
        m.box("paper", (0, -.354, 1.464), (.231, .014, .071))
        m.box("gold", (-.072, -.363, 1.464), (.039, .01, .058))
        for z in (.39, 1.597):
            m.disc("silver", (.251, -.32, z), .017, .143, sides=8)
        m.disc("brass", (-.149, -.356, 1.102), .03, .033, "+y", 12)
        m.box("ink", (-.149, -.377, 1.102), (.006, .012, .039))
        m.box("coal", (-.149, -.371, .998), (.037, .045, .12), .012)


def regal(m):
    """Shelf tops at 0.19, 0.61, 1.03 and 1.45 metres carry separate binder instances."""
    m.solid("cabinet", (0, 0, .954), (1.34, .391, 1.908))
    if m.lod == 2:
        m.box("nut", (0, 0, .954), (1.34, .391, 1.908))
        return
    m.box("bark", (0, .17, .978), (1.30, .047, 1.818))
    m.box("enamel", (0, 0, .076), (1.31, .362, .152))
    for x in (-.637, .637):
        m.box("veneer", (x, 0, 1.015), (.063, .38, 1.737), .009)
    for i in range(5):
        h = .19+i*.42
        m.box("veneer", (0, 0, h-.022), (1.271, .376, .044))
        if not m.lod:
            m.box("nut", (0, -.184, h-.032), (1.25, .02, .015))
    m.box("navy", (0, 0, 1.879), (1.34, .396, .058), .013)


def ordner(m):
    """Cloth spine, paper block and steel finger pull. Keep hundreds of files in one batch."""
    m.box("ink", (0, 0, .164), (.088, .28, .328), .004)
    if m.lod < 2:
        m.panel("binder", (0, -.142, .164), .08, .319)
        if not m.lod:
            m.box("linen", (0, .007, .167), (.075, .27, .326))
            m.disc("steel", (0, -.143, .055), .022, .007, "+y", 20)
            m.disc("ink", (0, -.147, .055), .016, .003, "+y", 16)
