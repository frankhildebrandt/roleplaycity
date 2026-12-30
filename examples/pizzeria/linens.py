"""Branded staff aprons on walnut pegs, hanging beside the lockers."""

import greenware as gw
from PIL import Image, ImageDraw

from brand import bird
from palette import CREAM, GOLD, HONEY, LINEN, MOSS, OAK, PINE, RED, WINE


def patch():
    image = Image.new("RGB", (192, 192), PINE)
    d = ImageDraw.Draw(image)
    d.ellipse((4, 4, 187, 187), outline=GOLD, width=6)
    bird(d, 96, 103, 82)
    return image


def aprons(m):
    m.box(OAK, (0, 0, 0), (1.871, .076, .176), .016)
    for i, (fabric, pocket) in enumerate(((MOSS, PINE), (LINEN, RED), (RED, WINE))):
        x = (i-1)*.612
        m.disc(HONEY, (x, -.086, 0), .024, .128, "+y", 12)
        m.disc(GOLD, (x, -.152, 0), .043, .027, "+y", 24 if m.fine else 16)
        m.rail(fabric, [(x-.118, -.10, -.264), (x, -.116, .052),
                        (x+.118, -.10, -.264)], .018, .046)
        hem = [(-.238, -1.163), (.241, -1.17), (.216, -.587), (.145, -.468),
               (.127, -.243), (-.127, -.243), (-.145, -.468), (-.216, -.587)]
        m.put(fabric, gw.loft([hem], .025, axis="-y", at=(x, -.085, 0)))
        if m.near:
            m.box(pocket, (x, -.112, -.792), (.319, .017, .20), .006)
            m.box(pocket, (x, -.112, -.576), (.447, .018, .049))
            m.panel(patch, (x, -.112, -.387), .185, .185, circle=True)
            for s in (-1, 1):
                m.rail(pocket, [(x+s*.21, -.106, -.576), (x+s*.263, -.083, -.762),
                                (x+s*.253, -.124, -.915)], .01, .034)
            if m.fine:
                m.box(CREAM, (x, -.121, -.728), (.309, .008, .015))
                for side in (-1, 1):
                    m.disc(GOLD, (x+side*.138, -.123, -.709), .009, .009, "+y", 12)
                m.box(GOLD, (x+.103, -.128, -.735), (.042, .01, .057), .003)
