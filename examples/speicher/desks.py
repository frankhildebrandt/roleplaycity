"""Small static studio screens and paperwork, with no external fonts or footage."""

from functools import lru_cache

from PIL import Image, ImageDraw

from examples.glow import screen
from finishes import BRASS, GOLD, INK, IRON, IVORY, JADE, MIST, PAPER, RED, SLATE, STEEL, TIDE, WINE
from signs import schedule, text


@lru_cache
def cut():
    """A hand-drawn harbour preview above a four-track video edit."""
    image = Image.new("RGB", (384, 216), INK)
    d = ImageDraw.Draw(image)
    text(d, 88, 14, "WESTHAFEN  /  7B", 15, IVORY)
    for i, label in enumerate(("Mole", "Leuchtturm", "Fischerweg", "Abspann")):
        y = 33+i*25
        d.rectangle((8, y, 142, y+20), JADE if i == 1 else SLATE)
        text(d, 75, y+10, label, 14, PAPER)
    d.rectangle((155, 6, 375, 131), "#E89062")
    d.ellipse((278, 18, 351, 91), GOLD)
    d.rectangle((155, 79, 375, 131), TIDE)
    for i in range(7):
        d.line((282+i*4, 82+i*6, 347-i*3, 82+i*6), GOLD, 2)
    d.polygon([(155, 78), (213, 67), (258, 81), (299, 112), (155, 123)], INK)
    d.polygon([(196, 74), (204, 24), (222, 24), (230, 74)], PAPER)
    d.polygon([(199, 54), (202, 39), (224, 39), (227, 54)], RED)
    d.rectangle((200, 15, 226, 27), INK)
    d.rectangle((207, 18, 219, 23), GOLD)
    for j, colour in enumerate((JADE, RED, BRASS, MIST)):
        y = 143+17*j
        for i in range(4):
            x = 10+i*92+(j*19+i*11)%25
            d.rectangle((x, y, x+63, y+12), colour)
    d.line((189, 138, 189, 212), IVORY, 2)
    return image


def monitor(m):
    m.box(IRON, (0, 0, .011), (.38, .223, .022), .006)
    m.box(STEEL, (0, .055, .185), (.079, .041, .335))
    m.framed(INK, (0, 0, .329), (.748, .073, .446), screen(cut), (.705, .397), .009)
    if m.near:
        m.box(JADE, (.305, -.038, .118), (.036, .004, .006))
        if m.fine:
            m.box(IRON, (0, .084, .341), (.16, .052, .148), .012)
            m.rail(INK, [(.092, .039, .272), (.091, .123, .147), (.144, .108, .012)], .009, .036)


@lru_cache
def booking():
    image = Image.new("RGB", (288, 162), INK)
    d = ImageDraw.Draw(image)
    text(d, 144, 18, "SPEICHER 7   /   DISPO", 19, GOLD)
    for i, (name, time) in enumerate((("Probe", "12.00"), ("Stimmen", "15.00"), ("Lichttest", "18.00"))):
        y = 38+i*41
        d.rounded_rectangle((7, y, 281, y+34), 5, TIDE)
        d.ellipse((18, y+11, 30, y+23), (MIST, RED, GOLD)[i])
        text(d, 94, y+17, name, 18, IVORY)
        text(d, 233, y+17, time, 17, IVORY)
    return image


def laptop(m):
    m.box(IRON, (0, 0, .012), (.435, .284, .024), .008)
    m.framed(INK, (0, .132, .154), (.435, .019, .26), screen(booking), (.402, .226), .005)
    if m.near:
        m.box(STEEL, (0, -.087, .025), (.147, .078, .002))
        m.box(JADE, (0, .144, .154), (.058, .005, .029))
        if m.fine:
            for j in range(4):
                m.box(INK, (0, .086-.034*j, .026), (.389, .027, .004))
            m.disc(BRASS, (0, .129, .026), .013, .361, "+x", 12)


def schedule_pad(m):
    m.box(WINE, (0, 0, .015), (.304, .384, .03), .007)
    sheet = m.box(PAPER, (0, 0, .036), (.279, .36, .012))
    m.top(sheet, schedule)
    if m.near:
        m.box(IRON, (0, .173, .046), (.14, .037, .008))
        if m.fine:
            m.disc(BRASS, (-.139, -.026, .04), .006, .206, "+y", 10)
