"""A much-handled field guide, with a Wellenbrecher bookmark still in the page block."""

from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

import art
import paper
from examples.finish import Finish
from palette import (BRASS, CORAL, FOAM, GOLD, INK, MINT, NAVY, PEACH, PETROL,
                     RUST, SAND, SEA, SHELL, WHITE)


def oystercatcher(d):
    """Red bill, long legs, black hood and a white wing bar in the guide's two-colour cut."""
    for x, knee, foot in ((142, 135, 141), (167, 172, 197)):
        d.line([(x, 294), (knee, 337), (foot, 381), (foot+17, 382)], fill=RUST, width=8)
        d.line([(x+2, 294), (knee+2, 337), (foot+2, 380)], fill=CORAL, width=4)
    d.polygon([(118, 254), (32, 273), (98, 293)], fill=INK)
    d.ellipse((76, 222, 243, 318), fill=WHITE)
    d.polygon([(65, 280), (127, 229), (183, 217), (204, 178), (244, 211), (240, 273),
               (221, 294), (217, 267), (181, 274), (157, 261)], INK)
    d.ellipse((192, 155, 265, 228), INK)
    d.polygon([(256, 187), (348, 183), (348, 190), (257, 204)], RUST)
    d.polygon([(257, 188), (348, 183), (345, 187), (261, 196)], CORAL)
    d.ellipse((235, 177, 248, 190), CORAL)
    d.ellipse((239, 181, 245, 188), INK)
    d.ellipse((241, 181, 244, 184), WHITE)
    d.polygon([(48, 278), (102, 236), (148, 222), (195, 247), (137, 280)], NAVY)
    d.polygon([(61, 276), (113, 256), (161, 251), (134, 263)], SHELL)
    for i in range(3):
        d.line((103+i*16, 247, 126+i*16, 237), fill=PETROL, width=3)


def cover():
    image = Image.new("RGB", (360, 558), "#183849")
    d = ImageDraw.Draw(image)
    d.rectangle((15, 11, 349, 544), outline=SAND, width=3)
    d.rectangle((23, 18, 341, 435), PEACH)
    d.ellipse((58, 45, 296, 283), GOLD)
    for x, y, w in ((23, 93, 92), (206, 75, 135), (152, 108, 91), (268, 144, 73)):
        d.line((x, y, x+w, y), fill=SHELL, width=7)
    for y, shade in ((233, FOAM), (254, MINT), (290, SEA), (352, PETROL)):
        d.polygon([(x, y+5*sin(x*.047+y)) for x in range(23, 342)] + [(341, 434), (23, 434)], shade)
    for i in range(10):
        x, y = 30+(i*137)%237, 313+11*i
        d.line((x, y, x+44+i*3, y), fill=FOAM, width=2)
    d.ellipse((94, 376, 234, 389), INK)
    oystercatcher(d)
    for i in range(7):
        x = 299+i*5
        d.line((x, 435, x-31+i*5, 335+(i*17)%47), fill=INK, width=3)
    art.lettering(d, (181, 469), "Am Spülsaum", 45, WHITE, "name", width=300)
    art.lettering(d, (181, 518), "K Ü S T E N V Ö G E L", 21, GOLD)
    d = ImageDraw.Draw(image, "RGBA")
    for x in (11, 13, 30):
        d.line((x, 0, x+3, 558), fill=(255, 238, 195, 95), width=2)
    for a, b in ((80, 63), (57, 48), (22, 24)):
        d.line((360-a, 558, 360, 558-b), fill=(236, 195, 141, 130), width=3)
    d.polygon([(307, 0), (360, 0), (360, 48)], (251, 224, 172, 79))
    return paper.rubbed(image, 125)


def bookmark():
    image = Image.new("RGB", (108, 84), "#008985")
    d = ImageDraw.Draw(image)
    d.rectangle((4, 5, 103, 84), outline=GOLD, width=2)
    image.paste(paper.mark(10, 64), (22, 13))
    return image


def field_guide(m):
    """A rounded cloth spine abuts the flexed covers. The projecting tab starts at the cut."""
    m.finishes = {cover: Finish(.7), NAVY: Finish(.77), PETROL: Finish(.79)}
    m.box(NAVY, (.004, 0, .0015), (.118, .186, .003))
    m.box(SHELL, (.002, 0, .015), (.114, .179, .024), first=2)
    m.box(NAVY, (.004, 0, .0285), (.118, .186, .003), first=2, top=cover)
    m.box(PETROL, (-.061, 0, .015), (.012, .186, .03), first=2)
    m.box(BRASS, (.017, .1035, .017), (.036, .028, .001), last=1, top=bookmark)
    for level, steps in enumerate((10, 4)):
        arc = [(-.055-.012*sin(pi*i/steps), .015+.015*cos(pi*i/steps)) for i in range(steps+1)]
        spine = gw.loft([arc], .186, axis="-y", at=(0, .093, 0), crease_deg=50)
        m.put(PETROL, spine, first=level, last=level)
        profile = [(-.055, .03), (-.049, .029), (-.045, .03), (.024, .03),
                   (.044, .031), (.057, .033), (.063, .036)]
        if level:
            profile = [profile[i] for i in (0, 3, 5, 6)]
        paper.spread(m, cover, profile, [(-.093, 0), (.093, 0)], level, thickness=.003, edge=NAVY)
        pages = [(x, z-.003) for x, z in profile[:-1]]
        paper.spread(m, SHELL, pages, [(-.0895, 0), (.0895, 0)], level, base=.003)
