"""Korn & Koje's order screen, delivery docket and weekly rota."""

from random import Random

from PIL import Image, ImageDraw

from examples.glow import screen
from finishes import grain
from lettering import gull, sailboat, text, waves
from model import BEECH, BLUE, BRASS, CREAM, FOAM, GOLD, INK, NAVY, OAK, RED, SEA, WHITE, WOOD

ORDERS = (("Äpfel", "Deichhof", "3 Kisten"), ("Vollmilch", "Molkerei", "24 Liter"),
          ("Kaffee", "Rösterei", "8 Beutel"), ("Salz", "Hafenkontor", "12 Dosen"))


def monitor(m):
    image = Image.new("RGB", (640, 360), "#E1F1E9")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 640, 72), NAVY)
    sailboat(d, 46, 56, 23, GOLD, WHITE, FOAM)
    text(d, 209, 36, "Korn & Koje", 40, CREAM, "serif")
    text(d, 503, 37, "Bestellungen", 27, FOAM)
    for i, (product, source, quantity) in enumerate(ORDERS):
        y = 116 + 65 * i
        d.rounded_rectangle((17, y - 27, 623, y + 27), 9, fill=WHITE)
        d.ellipse((35, y - 10, 55, y + 10), (RED, SEA, GOLD, BLUE)[i])
        for x, label, colour in ((141, product, NAVY), (324, source, BLUE), (522, quantity, SEA)):
            text(d, x, y, label, 25, colour)
    m.paint("liste", screen(image))
    m.eased(NAVY, (0, 0, .318), (.619, .047, .372), .013)
    m.box(BLUE, (0, .044, .314), (.406, .055, .241), "detail", edge=.013)
    m.box(INK, (0, .053, .13), (.064, .06, .251))
    m.eased(NAVY, (0, .011, .012), (.292, .21, .024), .007)
    m.print("liste", (0, -.025, .324), .584, .328, "detail")
    m.box(BRASS, (0, -.025, .145), (.075, .006, .007), "fine")
    m.disc(FOAM, (.281, -.024, .145), .004, .004, "fine", "y", 8)
    for i in range(-5, 6):
        m.box(INK, (i * .027, .072, .366), (.009, .004, .064), "fine")


def docket(m):
    image = Image.new("RGB", (285, 395), WHITE)
    d = ImageDraw.Draw(image)
    d.rectangle((12, 12, 272, 84), SEA)
    text(d, 143, 49, "Korn & Koje", 34, WHITE, "serif")
    text(d, 143, 122, "Lieferschein", 29, NAVY)
    for i, (product, _, qty) in enumerate(ORDERS):
        y = 175 + i * 41
        d.line((19, y + 18, 268, y + 18), FOAM, 2)
        text(d, 78, y, product, 19, BLUE)
        text(d, 205, y, qty, 19, NAVY)
    d.ellipse((187, 301, 266, 380), outline=RED, width=4)
    text(d, 226, 340, "OK", 22, RED)
    m.paint("papier", image)
    m.eased(BLUE, (0, 0, .007), (.255, .335, .014), .004)
    m.box(WHITE, (0, 0, .017), (.223, .309, .009), "detail")
    m.print("papier", (0, 0, .022), .221, .307, "detail", (-90, 0, 0))
    m.box(BRASS, (0, .149, .024), (.093, .032, .012), "fine", edge=.004)
    m.disc(RED, (.117, -.035, .021), .006, .16, "fine", "y")
    m.disc(BRASS, (.117, -.111, .021), .0065, .012, "fine", "y")
    m.box(BRASS, (.117, .026, .027), (.003, .037, .002), "fine")


def rota():
    image = Image.new("RGB", (512, 400), WHITE)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 512, 94), NAVY)
    text(d, 256, 46, "Dienstplan", 51, CREAM, "serif")
    for x, heading in ((232, "Früh"), (405, "Spät")):
        text(d, x, 126, heading, 29, BLUE)
    for i, day in enumerate(("Mo", "Di", "Mi", "Do", "Fr", "Sa")):
        y = 171 + i * 38
        d.rectangle((20, y - 17, 492, y + 17), "#D7EBE3" if i % 2 == 0 else CREAM)
        text(d, 72, y, day, 24, NAVY)
        for j in range(2):
            text(d, 232 + j * 173, y, ("Nora", "Karim", "Lina")[(i + j) % 3], 24, BLUE)
    return image


def noticeboard(m):
    m.box(WOOD, (0, -.027, .52), (1.69, .054, 1.04))
    m.box(BEECH, (0, -.053, .52), (1.64, .02, .99), "detail")
    cork = Image.new("RGB", (192, 112), "#B97750")
    rng = Random(21)
    for _ in range(1700):
        cork.putpixel((rng.randrange(192), rng.randrange(112)), rng.choice(((159, 97, 63), (208, 144, 99))))
    m.paint("cork", cork)
    m.paint("ledge", grain(OAK))
    m.box("cork", (0, -.065, .52), (1.58, .014, .93), "detail")
    m.box("ledge", (0, -.083, .041), (1.66, .134, .073), "detail")
    m.paint("plan", rota())
    m.print("plan", (-.253, -.076, .527), .961, .75, "detail")
    card = Image.new("RGB", (256, 209), FOAM)
    d = ImageDraw.Draw(card)
    d.ellipse((120, 21, 227, 128), GOLD)
    gull(d, 74, 59, 27)
    sailboat(d, 123, 144, 55, NAVY, WHITE, RED)
    waves(d, 0, 167, 256, SEA, 6, 9)
    text(d, 129, 191, "LINDENHOLM", 18, BLUE)
    m.paint("postkarte", card)
    m.print("postkarte", (.487, -.075, .712), .434, .354, "detail", (0, -6, 0))
    note = Image.new("RGB", (256, 174), "#FFE289")
    text(ImageDraw.Draw(note), 128, 58, "7 Uhr", 42, BLUE, "italic")
    text(ImageDraw.Draw(note), 128, 118, "Obst abholen!", 32, NAVY)
    m.paint("notiz", note)
    m.print("notiz", (.482, -.075, .319), .405, .275, "detail", (0, 4, 0))
    for x, z, colour in ((-.698, .859, RED), (.182, .859, GOLD), (.48, .85, SEA), (.48, .435, RED)):
        m.disc(colour, (x, -.083, z), .013, .023, "fine", "y")
        m.disc(colour, (x, -.098, z), .026, .013, "fine", "y", 16)
