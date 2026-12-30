"""Compact seaside apartment kitchen. Independent units share a 90 cm worktop height."""

from functools import partial
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

import paint
from palette import (BRASS, BRONZE, CEDAR, CORAL, FOAM, GLASS, HONEY, INK, MINT, NAVY,
                     OAK, PEACH, PETROL, RUST, SEA, SHELL, WHITE)
from turning import handle, turned


def pull(m, x, y, z, width):
    m.tube(BRASS, [(x-width/2, y, z), (x-width/2, y-.054, z), (x+width/2, y-.054, z),
                   (x+width/2, y, z)], .012, 1, .022)


def base(m):
    m.box(NAVY, (0, 0, .064), (.712, .501, .128), .012, 1)
    m.box(PETROL, (0, .008, .478), (.748, .556, .718), .008)
    m.box(CEDAR, (0, -.003, .846), (.749, .605, .026), last=1)
    m.solid("unterschrank", (0, 0, .45), (.75, .615, .90))


def basin(m):
    base(m)
    for s in (-1, 1):
        m.box(SEA, (s*.182, -.273, .478), (.357, .041, .681), .01, 1)
        m.box(MINT, (s*.182, -.292, .477), (.282, .013, .579), .006, 1)
        m.disk(BRASS, (s*.059, -.32, .738), .023, .06, "y", 10, 0)
        m.box(HONEY, (s*.326, 0, .878), (.098, .636, .044), .005)
        m.box(SHELL, (s*.262, -.045, .876), (.034, .422, .076), .009, 1)
    for y, d in ((-.276, .084), (.231, .174)):
        m.box(HONEY, (0, y, .878), (.558, d, .044), .005)
    m.box(WHITE, (0, -.046, .864), (.526, .39, .027), .012)
    for y in (-.237, .143):
        m.box(SHELL, (0, y, .876), (.523, .036, .076), .009, 1)
    m.disk(GLASS, (0, .012, .878), .046, .007, sides=14, last=1)
    m.disk(INK, (0, .012, .883), .027, .005, sides=10, last=0)
    m.tube(BRASS, [(0, .233, .89), (0, .233, 1.194), (0, -.026, 1.194),
                   (0, -.026, 1.133)], .017, 1, .052)
    for x, color in ((-.111, CORAL), (.111, SEA)):
        m.disk(BRONZE, (x, .231, .942), .025, .09, sides=12, last=1)
        m.box(BRASS, (x, .231, .991), (.099, .031, .02), .005, 1)
        m.disk(color, (x, .231, 1.002), .012, .007, sides=8, last=0)


def ceramic_hob():
    """Keep the concentric rings on a single surface even at distant world coordinates."""
    image = Image.new("RGB", (602, 435), INK)
    draw = ImageDraw.Draw(image)
    for x, radius in ((162, 134), (449, 101)):
        for inset, color in ((0, GLASS), (9, NAVY), (30, INK)):
            r = radius-inset
            draw.ellipse((x-r, 181-r, x+r, 181+r), fill=color)
    draw.ellipse((290, 364, 312, 386), fill=CORAL)
    return image


def stove(m):
    base(m)
    for z, height in ((.267, .272), (.51, .201), (.724, .201)):
        m.box(SEA, (0, -.276, z), (.713, .047, height-.009), .011, 1)
        pull(m, 0, -.298, z+.029, .182)
    m.box(HONEY, (0, 0, .878), (.75, .636, .044), .006)
    surface = gw.box(.602, .435, .022, at=(0, 0, .91))
    paint.faces(m, surface, GLASS, ceramic_hob, axis=2, sign=1)
    for x in (-.139, .148):
        m.disk(BRONZE, (x, -.156, .927), .032, .018, sides=12, last=1)
        m.disk(BRASS, (x, -.156, .94), .029, .022, sides=12, last=1)
        m.box(INK, (x, -.144, .953), (.005, .017, .004), last=0)


def fridge(m):
    """Under-counter enamel fridge with louvred toe kick and a curved grab handle."""
    m.solid("geraet", (0, 0, .45), (.626, .622, .90))
    m.box(INK, (0, .034, .447), (.616, .524, .882), .027)
    m.box(HONEY, (0, 0, .878), (.63, .636, .044), .006)
    m.box(RUST, (0, -.24, .468), (.608, .102, .748), .042, 1)
    m.box(CORAL, (0, -.274, .469), (.599, .119, .734), .046)
    for i in range(4):
        m.box(GLASS, (0, -.226, .021+i*.019), (.506, .032, .007), last=0)
    for z in (.176, .754):
        m.box(BRASS, (.299, -.274, z), (.023, .058, .084), .01, 0)
    pull(m, -.135, -.327, .692, .195)
    m.oval(SHELL, (.156, -.336, .694), (.072, .011, .032), 1)
    for i in range(3):
        m.box(PETROL, (.154, -.347, .704-i*.011), (.07-.015*i, .004, .004), last=0)


def tiles():
    tile = 48
    image = Image.new("RGB", (tile*16, tile*5), WHITE)
    d = ImageDraw.Draw(image)
    for x in range(16):
        for y in range(5):
            u, v = x*tile+24, y*tile+24
            color = [FOAM, SHELL, WHITE, FOAM, SHELL][(x+2*y)%5]
            d.rounded_rectangle((u-23, v-23, u+22, v+22), 3, fill=color, outline=MINT, width=1)
            if y == 1:
                for i in range(4):
                    a = tau*i/4
                    d.ellipse((u+10*cos(a)-6, v+10*sin(a)-6, u+10*cos(a)+6, v+10*sin(a)+6),
                              PETROL if x%2 else SEA)
                d.ellipse((u-5, v-5, u+5, v+5), CORAL)
    return image


def cupboard(m):
    """Back pivot at counter height. Open crockery cubby with one free shelf."""
    backsplash = gw.box(2.126, .043, .678, at=(0, -.022, .339))
    paint.faces(m, backsplash, MINT, tiles)
    m.box(OAK, (0, -.041, 1.001), (2.125, .075, .653))
    for x in (-1.038, -.352, .352, 1.038):
        m.box(HONEY, (x, -.184, 1.003), (.044, .361, .696), .007, 1)
    for z in (.655, 1.348):
        m.box(HONEY, (0, -.194, z), (2.158, .409, .055), .008)
    m.box(HONEY, (0, -.201, .976), (.682, .334, .032), .005, 1)
    for s in (-1, 1):
        m.box(SHELL, (s*.694, -.36, 1.003), (.674, .056, .632), .019)
        m.box(WHITE, (s*.694, -.389, 1.003), (.559, .011, .513), .005, 1)
        m.disk(BRASS, (s*.441, -.413, .809), .026, .046, "y", 10, 1)
    m.box(NAVY, (0, -.068, 1), (.657, .075, .643), first=2)
    m.solid("haengeschrank", (0, -.206, 1.005), (2.142, .413, .738))


def stripes(bands):
    """Greenware's V coordinate follows the length of the turned porcelain profile."""
    image = Image.new("RGB", (16, 256), WHITE)
    draw = ImageDraw.Draw(image)
    for start, end, color in bands:
        draw.rectangle((0, (1-end)*255, 15, (1-start)*255), fill=color)
    return image


def mug(m):
    glaze = partial(stripes, ((.17, .235, PEACH), (.43, .509, SEA)))
    turned(m, glaze, [(.034, 0), (.042, .004), (.046, .013), (.052, .111),
           (.051, .114), (.047, .114), (.046, .111), (.043, .021), (0, .021)],
           (0, 2, 4, 5, 7, 8), (0, 2, 4, 5, 8), sides=28)
    handle(m, SEA, [(.043, 0, .083), (.094, 0, .083), (.094, 0, .024), (.043, 0, .024)],
           .008, .022)


def kettle(m):
    """A small enamel kettle with a hinged wooden carrying handle."""
    m.lathe(CORAL, (0, 0, 0), [(.091, .009), (.117, .026), (.128, .106), (.099, .172),
                                 (.073, .198)], 20)
    m.disk(INK, (0, 0, .012), .103, .024, sides=20, last=1)
    m.disk(PEACH, (0, 0, .195), .081, .021, sides=18, last=1)
    m.disk(BRASS, (0, 0, .221), .024, .031, sides=12, last=1)
    m.tube(CORAL, [(-.09, 0, .073), (-.148, 0, .112), (-.182, 0, .174)], .023, 1, .042)
    m.tube(INK, [(0, -.105, .121), (0, -.105, .302), (0, .105, .302),
                 (0, .105, .121)], .011, 1, .045)
    m.disk(OAK, (0, 0, .302), .019, .123, "y", 10, 0)


def bowl(m):
    """Nesting porcelain with a turquoise rim. Stack at 3 cm intervals."""
    glaze = partial(stripes, ((.032, .086, CORAL), (.363, .473, SEA)))
    m.lathe(glaze, (0, 0, 0), [(.054, 0), (.055, .013), (.081, .033), (.11, .069),
                               (.108, .081), (.099, .081), (.076, .042), (.044, .017),
                               (0, .017)], 18)
