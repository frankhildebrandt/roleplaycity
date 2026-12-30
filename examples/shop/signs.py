"""Freestanding and wall-mounted signs for Korn & Koje."""

from PIL import Image, ImageDraw

from examples.cladding import open_box
from examples.glow import sign
from lettering import ear, emblem, gull, text, waves
from model import BEECH, BRASS, CREAM, FOAM, GOLD, INK, NAVY, OAK, RED, SEA, WHITE, WOOD


def fascia(m):
    image = Image.new("RGB", (1920, 208), NAVY)
    d = ImageDraw.Draw(image)
    for x in (136, 1784):
        ear(d, x, 104, 79, GOLD)
        for y in (95, 116):
            d.line((x - 81, y, x - 38, y), GOLD, 5)
            d.line((x + 38, y, x + 81, y), GOLD, 5)
    for x, word in ((563, "K O R N"), (1357, "K O J E")):
        text(d, x, 110, word, 154, INK, "serif", 570)
        text(d, x, 104, word, 154, WHITE, "serif", 570)
    text(d, 960, 102, "&", 147, GOLD, "italic")
    m.paint("letters", sign(image))
    panel = 6.13, .664
    m.add(NAVY, open_box((6.28, .096, .72), window=panel), (0, -.048, .36))
    m.print("letters", (0, -.096, .36), *panel, "body")
    for x in (-3.122, 3.122):
        m.box(GOLD, (x, -.096, .36), (.026, .024, .715), "detail")
        for z in (.09, .63):
            m.disc(BRASS, (x * .978, -.104, z), .018, .021, "fine", "y")
    for z in (.015, .705):
        m.box(GOLD, (0, -.096, z), (6.26, .024, .026), "detail")


def roundel(m):
    m.paint("boot", sign(emblem()))
    m.disc(BRASS, (0, -.054, .56), .56, .108, axis="y", sides=32)
    m.disc(NAVY, (0, -.099, .56), .544, .052, "detail", "y", 32)
    m.print("boot", (0, -.127, .56), 1.076, 1.076, "body", circle=True)
    for x in (-1, 1):
        for height, width in ((.42, .42), (.56, .72), (.7, .54)):
            m.box(GOLD, (x * (.64 + width / 2), -.042, height), (width, .048, .056), "fine", edge=.015)


def bracket(m):
    m.paint("boot", sign(emblem()))
    m.box(NAVY, (0, -.045, .66), (.16, .09, .9))
    m.box(NAVY, (0, -.69, 1.04), (.082, 1.4, .078))
    m.tube(BRASS, [(0, 0, .52), (0, -.24, .93), (0, -.62, 1.04)], .023, "detail", bend=.12)
    m.disc(NAVY, (0, -.82, .4), .4, .117, axis="x", sides=28)
    for side in (-1, 1):
        m.disc(GOLD, (side * .053, -.82, .4), .39, .03, "detail", "x", 28)
        m.print("boot", (side * .07, -.82, .4), .74, .74, "detail", (0, 0, side * 90), True)
        m.disc(BRASS, (0, -.82 + side * .17, .857), .018, .3, axis="z", sides=8)
        m.disc(BRASS, (0, -.09, .66 + side * .36), .035, .031, "fine", "y", 8)
    m.oval(GOLD, (0, -1.39, 1.04), (.079, .079, .079), "fine")


def chalkboard(m):
    image = Image.new("RGB", (480, 624), "#183F42")
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((12, 12, 467, 611), radius=22, outline=FOAM, width=4)
    gull(d, 197, 66, 34, WHITE)
    gull(d, 274, 57, 22, GOLD)
    text(d, 240, 139, "Moin!", 98, WHITE, "italic")
    waves(d, 64, 224, 352, FOAM, 6, 4)
    text(d, 240, 298, "Heute frisch", 57, GOLD, "serif", 400)
    text(d, 240, 380, "Äpfel vom Deich", 48, WHITE, width=420)
    text(d, 240, 484, "2,49 €", 88, WHITE, "serif")
    text(d, 240, 567, "J E   K I L O", 28, FOAM)
    m.paint("kreide", image)
    for side in (-1, 1):
        for x in (-.34, .34):
            m.box(WOOD, (x, side * .144, .56), (.069, .067, 1.132), turn=(side * 12, 0, 0))
        m.box(OAK, (0, side * .108, .677), (.68, .055, .915), turn=(side * 12, 0, 0))
        m.print("kreide", (0, side * .141, .684), .62, .811, "detail",
                (-12, 0, 0 if side < 0 else 180))
        m.disc(BRASS, (side * .377, 0, 1.066), .046, .02, "fine", "x")
        m.tube(BRASS, [(side * .36, -.18, .34), (side * .36, .18, .34)], .013, "detail")
    m.disc(BEECH, (0, 0, 1.123), .049, .736, axis="x")
    m.solid("tafel", (0, 0, .564), (.75, .55, 1.13))


def mat(m):
    image = Image.new("RGB", (704, 320), "#C28A53")
    d = ImageDraw.Draw(image)
    for n in range(4, 321, 8):
        d.line((0, n, 704, n), "#B27748", 2)
    for x in range(3, 699, 8):
        for y in range(3, 314, 16):
            d.line((x, y, x + 3, y + 3), "#D59D63")
            d.line((x + 3, y + 10, x, y + 13), "#9D633A")
    d.rounded_rectangle((15, 15, 688, 304), 13, outline=NAVY, width=9)
    text(d, 352, 145, "Moin!", 166, NAVY, "italic")
    waves(d, 175, 248, 354, NAVY, 8, 8)
    m.paint("gruss", image)
    m.eased(NAVY, (0, 0, .006), (1.84, .857, .012), .004)
    m.print("gruss", (0, 0, .013), 1.79, .814, "detail", (-90, 0, 0))
    for x in (-.907, .907):
        m.box(BRASS, (x, 0, .012), (.012, .828, .005), "fine")


def exit_sign(m):
    image = Image.new("RGB", (448, 112), SEA)
    d = ImageDraw.Draw(image)
    text(d, 224, 56, "A U S G A N G", 56, WHITE, width=402)
    m.paint("ausgang", image)
    m.eased(NAVY, (0, -.04, .117), (.87, .08, .234), .013)
    m.print("ausgang", (0, -.082, .117), .81, .203, "detail")
    for x in (-.459, .459):
        m.box(GOLD, (x, -.025, .117), (.052, .044, .15), "fine", edge=.005)
        m.disc(BRASS, (x, -.048, .117), .011, .006, "fine", "y")


def hours(m):
    image = Image.new("RGB", (632, 328), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 624, 320), 22, outline=GOLD, width=6)
    text(d, 316, 95, "Geöffnet", 116, RED, "italic", 563)
    text(d, 316, 198, "Montag bis Samstag", 45, NAVY, width=565)
    text(d, 316, 267, "7 bis 19 Uhr", 54, NAVY)
    m.paint("zeiten", image)
    m.box(NAVY, (0, 0, .224), (.836, .052, .448))
    m.print("zeiten", (0, -.027, .224), .763, .391, "detail")
    m.disc(BRASS, (0, 0, .78), .036, .107, "detail", "y")
    m.tube(BRASS, [(-.283, 0, .433), (0, 0, .78), (.283, 0, .433)], .013, bend=.047)
    for x in (-.286, .286):
        m.disc(GOLD, (x, 0, .431), .021, .063, "fine", "y", 8)
    m.paint("boot", emblem())
    m.print("boot", (0, .027, .221), .366, .366, "detail", (0, 0, 180), True)
