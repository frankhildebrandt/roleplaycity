"""A stitched reception book with a curved gutter, water marks and a fountain pen."""

from math import cos, radians, sin

import greenware as gw
from PIL import Image, ImageDraw

import art
import paper
from examples.finish import Finish
from palette import BRASS, CORAL, GOLD, INK, NAVY, PETROL, RUST, SAND


ENTRIES = ("Danke für den Kaffee!", "Jonte & Ida", "Morgen wieder ans Kap.", "Grüße aus Klint",
           "Zwei Robben am Kai!", "Mira", "Bis zum nächsten Sommer", "Was für ein Licht!", "Ole + Pia")


def leather():
    image = Image.new("RGB", (474, 333), RUST)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 469, 328), 9, outline=BRASS, width=2)
    for x in range(13, 460, 7):
        for y in (10, 322):
            d.line((x, y, x+3, y), fill=SAND)
    for x in (11, 463):
        for y in range(13, 320, 7):
            d.line((x, y, x, y+3), fill=SAND)
    return paper.rubbed(image, 46)


def pages(title="Gästebuch", entries=ENTRIES):
    """Leave the lower right of the ruled spread clear for today's arrivals and the pen."""
    image = Image.new("RGB", (888, 604), "#FFF2D3")
    d = ImageDraw.Draw(image)
    for x in (0, 444):
        d.line((x+33, 107, x+409, 107), fill=PETROL, width=3)
        d.line((x+33, 112, x+409, 112), fill=SAND, width=2)
        d.line((x+111, 112, x+111, 551), fill="#E1A288", width=2)
        for i in range(7):
            d.line((x+33, 176+i*62, x+409, 176+i*62), fill="#CAB18A", width=2)
    art.lettering(d, (221, 55), title, 51, PETROL, "name")
    d.ellipse((628, 22, 704, 98), fill=GOLD)
    for x, y, w in ((659, 51, 24), (687, 37, 13), (677, 74, 16)):
        for side in (-1, 1):
            d.arc((x+w*side-w-2, y, x+w*side+w+2, y+w*2), 210, 330, fill=NAVY, width=3)
    for x in (522, 724):
        for i in range(3):
            d.line((x, 48+i*8, x+80, 48+i*8), fill=BRASS, width=3)
    for i, text in enumerate(entries):
        x, y = 444*(i//7), 145+62*(i%7)
        ink = (NAVY, "#495992", RUST, INK)[i%4]
        art.lettering(d, (x+70, y+3), f"{3+i//2}.6.", 21, ink, "name")
        d.text((x+124+i%3*7, y-15+i%3*4), text, ink, font=art.font(23-i%2, "name"))
        start = x+124+i%3*7
        d.line([(start+j, y+17+sin(j*.077+i)*2-j*.025) for j in range(64+i*6)], fill=ink, width=2)
    for x, y in ((335, 204), (360, 194), (352, 217), (785, 216)):
        for sign in (-1, 1):
            d.arc((x+sign*10-12, y, x+sign*10+12, y+20), 210, 330, fill=NAVY, width=2)
    d.ellipse((300, 439, 333, 472), fill=GOLD)
    for i in range(8):
        c, s = cos(i*.7854), sin(i*.7854)
        d.line((316+c*21, 455+s*21, 316+c*29, 455+s*29), fill=CORAL, width=3)
    for page, x in enumerate((218, 665), 42):
        art.lettering(d, (x, 578), f"—  {page}  —", 20, PETROL, "name")
    d = ImageDraw.Draw(image, "RGBA")
    paper.glass_ring(d, 47, 469, 76)
    for x in range(34):
        d.line((427+x, 0, 427+x, 603), fill=(99, 55, 24, 51-abs(17-x)*3))
    return paper.rubbed(image, 44)


def fountain_pen(m):
    """Seat the cap at the flat part of the right-hand leaf, with the clip facing up."""
    angle = 64
    tip = (.088, -.129, .056)
    for ink, profile in (
        (BRASS, [(.0005, 0), (.004, .014), (.004, .018)]),
        (INK, [(.004, .018), (.005, .029), (.0055, .033), (.0055, .097)]),
        (GOLD, [(.006, .097), (.0065, .099), (.0065, .103)]),
        (NAVY, [(.0065, .103), (.0065, .147), (.005, .151), (.0025, .152)]),
    ):
        part = gw.revolve(profile, sides=12, axis="+x", at=tip, turn=(0, 0, angle))
        m.put(ink, part, last=0)
    clip = [(tip[0]+s*cos(radians(angle)), tip[1]+s*sin(radians(angle)), z)
            for s, z in ((.108, .064), (.144, .064), (.144, .0625))]
    m.tube(GOLD, clip, .0011, last=0, sides=6)


def book(m, spread=pages):
    m.finishes = {BRASS: Finish(.29, .83), GOLD: Finish(.25, .92), INK: Finish(.24),
                  NAVY: Finish(.28), leather: Finish(.61), RUST: Finish(.63)}
    m.box(RUST, (0, 0, .007), (.474, .333, .014), .004, top=leather)
    for level, half in enumerate((
        [(.003, .032), (.012, .038), (.026, .043), (.042, .047), (.069, .0495),
         (.181, .0495), (.211, .046), (.222, .042)],
        [(.023, .044), (.112, .0495), (.222, .042)],
        [(.11, .0495), (.222, .042)],
    )):
        profile = [(-x, z) for x, z in reversed(half)] + [(0, .031)] + half
        paper.spread(m, spread, profile, [(-.151, 0), (.151, 0)], level, base=.014)
    fountain_pen(m)
