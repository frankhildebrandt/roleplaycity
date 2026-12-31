"""Painted scenery and a playbill for the open-air theatre's own island fable."""

from functools import cache
from random import Random

from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering, wood
from examples.woodland.coating import coat, planar
from examples.woodland.materials import CEDAR, CREAM, GOLD, OAK, TEAL, panel, placard

BLUE, DARK, LIGHT = "#1A3855", "#0D2539", "#F8C562"


def pine(d, x, y, h, colour):
    d.rectangle((x-h*.026, y-h*.6, x+h*.026, y), colour)
    for i in range(3):
        w = h*(.22-i*.041)
        top = y-h*(.674+.154*i)
        d.polygon([(x-w, top+h*.518), (x, top), (x+w, top+h*.518)], colour)


@cache
def coast():
    """Paint the water, moon and lighthouse in layers, all on the same broad piece of canvas."""
    rng = Random(727)
    image = Image.new("RGB", (1024, 512), BLUE)
    d = ImageDraw.Draw(image)
    for i, colour in enumerate(("#193852", "#275877", "#397997", "#6BB0B6", "#F6B978", "#E7865B")):
        d.rectangle((0, i*59, 1024, (i+1)*59), colour)
    for _ in range(91):
        x, y = rng.randrange(1024), rng.randrange(166)
        d.line((x-2, y, x+2, y), CREAM, 2)
        d.line((x, y-2, x, y+2), CREAM, 2)
    for r, colour in ((89, "#DF8B51"), (79, LIGHT), (66, CREAM)):
        d.ellipse((358-r, 153-r, 358+r, 153+r), colour)
    for i, colour in enumerate(("#738698", "#377384", "#23546D")):
        y = 197+i*47
        ridge = [(x, y+rng.randint(-53, 26)) for x in range(-50, 1100, 62)]
        d.polygon([(0, 391), *ridge, (1024, 391)], colour)
    d.rectangle((0, 337, 1024, 512), "#36748A")
    for i in range(157):
        x, y = rng.randrange(1000), rng.randrange(337, 511)
        colour = LIGHT if abs(x-355) < 70 else rng.choice(("#4897A4", "#245974", "#5CAAB3"))
        d.line((x, y, x+rng.randrange(8, 84), y), colour, rng.randrange(2, 6))
    d.polygon([(509, 346), (679, 256), (852, 301), (1024, 231), (1024, 383)], DARK)
    d.polygon([(627, 288), (661, 121), (699, 121), (734, 288)], CREAM)
    for y in (144, 217):
        r = 19+(y-121)*.206
        d.polygon([(680-r, y), (680+r, y), (688+r, y+34), (672-r, y+34)], "#BC5039")
    d.rectangle((642, 111, 718, 127), DARK)
    d.rectangle((656, 75, 704, 111), DARK)
    d.rectangle((661, 80, 699, 106), LIGHT)
    d.polygon([(645, 75), (680, 43), (715, 75)], DARK)
    d.polygon([(661, 84), (661, 100), (462, 141)], CREAM)
    for i in range(3):
        d.rectangle((671, 135+51*i, 689, 157+51*i), DARK)
    for i in range(16):
        pine(d, rng.randrange(778, 1058), 352, rng.randrange(130, 315), DARK)
        pine(d, rng.randrange(-51, 253), 476, rng.randrange(154, 429), DARK)
    d.polygon([(0, 376), (223, 423), (512, 518), (0, 518)], DARK)
    for x, y in ((463, 171), (508, 155), (491, 183)):
        d.line((x-12, y-4, x, y+5, x+12, y-4), DARK, 4)
    return image.resize((896, 448), Image.Resampling.LANCZOS)


@cache
def backdrop_finishes():
    """Share one matte print and one oak strip across all detail levels."""
    return coat(coast().copy(), .93), coat(wood(OAK).copy(), .74, depth=.43)


def backdrop(m):
    """Rest the lower rail, or the bare canvas at distance, directly on the stage."""
    m.solid("canvas", (0, 0, 2.37), (9.441, .248, 4.727))
    bottom = .0135 if m.near else 0
    top = 4.7335
    canvas, oak = backdrop_finishes()
    placard(m, (0, 0, (top+bottom)/2), (9.441, .203, top-bottom), canvas, CEDAR)
    if m.near:
        for x in (-4.65, -2.31, 0, 2.31, 4.65):
            at = (x, .143, 2.3625)
            post = m.box(oak, at, (.097, .099, 4.725))
            post.uv0 = .5+planar(post, at, (2, 0, 1))/(4.725, .93)
            if m.fine:
                at = (x, .279, .068)
                foot = m.box(oak, at, (.419, .712, .136))
                foot.uv0 = .5+planar(foot, at, (1, 0, 2))/(2.13, .419)


@cache
def playbill():
    image = Image.new("RGB", (400, 568), BLUE)
    image.paste(coast().resize((400, 200)), (0, 99))
    d = ImageDraw.Draw(image)
    lettering(d, (200, 36), "Farnbogen", 48, LIGHT, 330, "italic")
    lettering(d, (200, 76), "W A L D T H E A T E R", 19, CREAM, 360)
    lettering(d, (200, 342), "Das letzte", 54, CREAM, 360, "bold")
    lettering(d, (200, 400), "Leuchtfeuer", 57, CREAM, 360, "bold")
    d.line((48, 446, 352, 446), GOLD, 4)
    lettering(d, (200, 477), "HEUTE   •   20 UHR", 31, LIGHT, 340)
    lettering(d, (200, 522), "Freie Platzwahl", 31, CREAM, 343, "italic")
    d.rectangle((5, 5, 394, 562), outline=GOLD, width=5)
    return image


def bill(m):
    panel(m, TEAL, (0, 0, 1.117), (.117, .14, 2.234))
    placard(m, (0, -.096, 1.387), (1.162, .119, 1.65), playbill(), OAK)
    m.solid("bill", (0, -.096, 1.387), (1.162, .119, 1.65))
    if m.near:
        m.box(TEAL, (0, -.066, 2.235), (1.287, .284, .067))
        for x in (-.516, .516):
            m.box(CEDAR, (x, .024, 1.37), (.104, .118, 1.732))


models = {"wald_leuchtfeuer": backdrop, "wald_spielplan": bill}
