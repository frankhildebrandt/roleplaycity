"""Salon register with separate customer and operator displays, printer and PIN pad."""

from math import cos, radians, sin

from PIL import Image, ImageDraw

from material import BLACK, BRASS, BRONZE, CHARCOAL, CHROME, CORAL, CREAM, DEEP, GOLD, INK, LINEN, MINT, TEAL, TIDE
from schrift import text, tide


def appointments():
    """A two-page appointment diary distinct from the island guest books."""
    image = Image.new("RGB", (704, 432), LINEN)
    d = ImageDraw.Draw(image)
    for x, name in ((0, "Montag"), (352, "Dienstag")):
        d.rectangle((x+12, 12, x+340, 420), outline=BRASS, width=3)
        text(d, x+176, 54, name, 41, DEEP, True)
        for i in range(7):
            y = 116 + 43*i
            text(d, x+67, y, f"{9+i:02}:00", 23, TEAL)
            d.line((x+27, y+21, x+326, y+21), BRASS, 2)
            if (i+x) % 4:
                service = ("Schnitt", "Farbe", "Bart", "Pflege", "Konturen")[(i+x) % 5]
                text(d, x+208, y, service, 24, INK)
    return image


def terminbuch(m):
    m.box(DEEP, (0, 0, .009), (.523, .335, .018), .006)
    m.box(CREAM, (0, 0, .033), (.503, .309, .037), .006)
    if m.near:
        m.panel(appointments, (0, 0, .052), .49, .301, (-90, 0, 0))
        m.box(BRASS, (0, -.011, .053), (.006, .337, .004))
    if m.fine:
        for i in range(8):
            m.box(TEAL, (.249, -.119+i*.033, .031), (.019, .027, .006), .002)
        m.box(CORAL, (.127, -.13, .052), (.015, .116, .005))
        for y in (-.116, -.058, 0, .058, .116):
            m.disc(BRONZE, (0, y, .055), .004, .028, "+x", 6)


def welcome():
    image = Image.new("RGB", (480, 272), DEEP)
    d = ImageDraw.Draw(image)
    text(d, 240, 66, "KÜSTENSCHNITT", 47, GOLD, True, 418)
    tide(d, 240, 131, 173, MINT, 5)
    text(d, 240, 203, "Willkommen", 58)
    return image


def checkout():
    image = Image.new("RGB", (480, 272), LINEN)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 480, 57), DEEP)
    text(d, 103, 27, "Kasse", 37, GOLD)
    text(d, 392, 28, "0,00 €", 32, LINEN)
    for i, words in enumerate(("Schnitt", "Farbe", "Bart", "Pflege")):
        x, y = 16+231*(i % 2), 73+96*(i//2)
        d.rounded_rectangle((x, y, x+214, y+80), 9, fill=TEAL)
        text(d, x+107, y+40, words, 33)
    return image


def kasse(m):
    """The drawer opens to +Y, towards the operator standing behind the desk."""
    m.box(INK, (0, 0, .052), (.485, .417, .104), .016)
    m.box(CHARCOAL, (0, .014, .212), (.069, .084, .245), .009)
    m.box(BLACK, (0, .014, .369), (.453, .095, .288), .018)
    m.panel(welcome, (0, -.036, .37), .404, .229)
    if not m.near:
        return
    m.panel(checkout, (0, .065, .37), .404, .229, (0, 0, 180))
    m.box(BRASS, (0, .014, .243), (.454, .098, .014))
    m.box(CHARCOAL, (0, .209, .047), (.434, .018, .068))
    m.box(CHROME, (-.021, .222, .049), (.242, .014, .021), .005)
    m.box(BLACK, (-.142, .052, .158), (.152, .197, .108), .012)
    m.box(LINEN, (-.141, .091, .244), (.108, .012, .084), turn=(-18, 0, 0))
    if m.fine:
        m.disc(BRASS, (.174, .221, .049), .015, .016, "+y", 12)
        for i in range(5):
            m.box(CHARCOAL, (-.141, .097+i*.004, .231+i*.011),
                  (.087 if i % 2 else .063, .004, .004))
        m.box(BLACK, (.1, .123, .117), (.201, .144, .026), .005)
        for row in range(4):
            for col in range(6):
                m.box(CORAL if col == 0 else CHROME, (.023+col*.031, .072+row*.033, .134),
                      (.024, .025, .009), .002 if col == 0 else 0)


def terminal(m):
    """Small tilted card reader, with a contactless symbol instead of a fixed price."""
    a = radians(28)

    def above(x, y, z):
        return x, y*cos(a)-z*sin(a), .085+y*sin(a)+z*cos(a)

    m.box(CHARCOAL, (0, .018, .021), (.134, .153, .042), .011)
    m.box(INK, (0, 0, .085), (.152, .243, .057), .012, (28, 0, 0))
    if not m.near:
        return
    m.panel(TIDE, above(0, .055, .029), .128, .093, (-62, 0, 0))
    if m.fine:
        path = [radians(j*15) for j in range(-3, 4)]
        for i in range(1, 5):
            m.rail(LINEN, [above(-.029+.014*i*cos(t), .055+.014*i*sin(t), .031) for t in path], .0024, sides=5)
        for row in range(4):
            for col in range(3):
                colour = (CORAL, GOLD, MINT)[col] if row == 0 else CHROME
                m.box(colour, above((col-1)*.041, -.095+row*.027, .031),
                      (.032, .019, .01), .003 if row == 0 else 0, turn=(28, 0, 0))
