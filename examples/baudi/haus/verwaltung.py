"""Small Baudi originals for the manager's office, delivery desk and public corridor."""

from functools import lru_cache

from PIL import Image, ImageDraw

from examples.glow import screen
from grafik import text
from wegweiser import GOLD, NAVY, PAPER, TEAL


@lru_cache
def orders():
    image = Image.new("RGB", (768, 432), "#cfe5df")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 767, 78), fill=TEAL)
    text(d, 104, 39, "Baudi", 49)
    text(d, 554, 39, "Wareneingang", 37, PAPER)
    for i, (name, number) in enumerate((("Schrauben", 12), ("Mörtel", 8), ("Kantholz", 24), ("Farbe", 6))):
        y = 131+i*81
        d.rounded_rectangle((24, y-32, 744, y+32), 8, fill=PAPER)
        d.ellipse((48, y-12, 72, y+12), fill=TEAL if i < 3 else GOLD)
        text(d, 243, y, name, 32, NAVY)
        text(d, 495, y, f"Fach  0{i+1}", 28, TEAL)
        text(d, 667, y, f"{number} St.", 29, NAVY)
    return image


def monitor(m):
    m.box("graphite", (0, 0, .014), (.294, .217, .028), .011)
    m.box("steel", (0, .048, .136), (.067, .055, .24))
    m.box("ink", (0, 0, .343), (.678, .061, .404), .019)
    if m.lod == 2:
        return
    m.images["eingang"] = orders()
    m.panel(screen("eingang"), (0, -.034, .345), .643, .362)
    m.box("slate", (0, .043, .362), (.421, .045, .231), .018)
    if not m.lod:
        m.box("gold", (0, -.034, .154), (.064, .009, .011))
        m.disc("lime", (.297, -.033, .155), .005, .006, "-y", 8)
        for i in range(-5, 6):
            m.box("navy", (.029*i, .066, .429), (.015, .009, .068))


def lieferschein(m):
    m.box("petrol", (0, 0, .008), (.258, .343, .016), .005)
    m.box("white", (0, 0, .019), (.231, .316, .008))
    if m.lod == 2:
        return
    page = Image.new("RGB", (328, 446), PAPER)
    page.paste(orders().resize((302, 171)), (13, 119))
    draw = ImageDraw.Draw(page)
    text(draw, 164, 58, "Lieferschein", 39, NAVY)
    draw.line((28, 378, 303, 378), TEAL, 4)
    draw.ellipse((210, 301, 296, 387), outline="#d04a2d", width=4)
    text(draw, 253, 344, "01", 38, "#d04a2d")
    m.images["frachtbrief"] = page
    m.panel("frachtbrief", (0, 0, .024), .225, .31, (-90, 0, 0))
    if m.lod == 0:
        m.box("steel", (0, .139, .032), (.112, .039, .017), .005)
        m.disc("honey", (.119, -.027, .027), .007, .138, "+y", 8)


@lru_cache
def directory():
    image = Image.new("RGB", (864, 640), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 864, 103), TEAL)
    text(d, 439, 50, "Baudi   /   Orientierung", 55)
    for x0, y0, x1, y1, name, colour in (
        (47, 134, 365, 233, "Personal", "#b9d1c9"),
        (47, 242, 266, 386, "Team-WC", "#b9d1c9"),
        (47, 397, 266, 540, "Kunden-WC", "#ffcb5b"),
        (375, 134, 816, 540, "Büro", "#9dcec5"),
    ):
        d.rounded_rectangle((x0, y0, x1, y1), 8, fill=colour)
        text(d, (x0+x1)/2, (y0+y1)/2, name, 35, NAVY, width=x1-x0-41)
    for x, y in ((268, 468), (268, 316), (375, 389)):
        d.rectangle((x-8, y-21, x+8, y+21), fill=TEAL)
    d.line(((319, 590), (319, 474), (281, 474)), fill=NAVY, width=8)
    d.polygon(((278, 474), (302, 453), (302, 495)), fill=NAVY)
    d.ellipse((301, 569, 337, 605), fill=GOLD, outline=NAVY, width=5)
    text(d, 483, 586, "Zum Markt", 35, NAVY)
    return image


def raumplan(m):
    m.box("navy", (0, -.041, .732), (1.991, .082, 1.464))
    m.images["grundriss"] = directory()
    m.panel("grundriss", (0, -.089, .732), 1.877, 1.39)
    if m.lod < 2:
        for x in (-.96, .96):
            m.box("ash", (x, -.082, .732), (.045, .06, 1.453))
    if not m.lod:
        for z in (.033, 1.431):
            m.box("ash", (0, -.083, z), (1.961, .064, .043))
