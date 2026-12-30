"""Roleplay props for interviews, briefings and the duty-equipment counter."""

from functools import lru_cache

from PIL import Image, ImageDraw

import paper
from joinery import medallion
from printshop import GOLD, NAVY, SEA, SNOW, label


def aufnahmegeraet(m):
    m.box("enamel", (0, 0, .029), (.133, .228, .058), .014)
    if m.lod == 2:
        return
    m.box("teal", (0, -.009, .059), (.108, .052, .009))
    m.disc("red", (0, -.073, .062), .018, .013)
    if not m.lod:
        for i in range(-3, 4):
            m.box("silver", (i*.015, .062, .06), (.008, .053, .007))
        for x in (-.039, .039):
            m.disc("steel", (x, -.073, .061), .009, .01, sides=8)


@lru_cache
def rack_label():
    image = Image.new("RGB", (432, 144), NAVY)
    d = ImageDraw.Draw(image)
    label(d, (216, 39), "DIENSTWAFFEN", 45, width=377)
    d.rectangle((0, 78, 432, 144), SEA)
    label(d, (216, 108), "L I N D E N H O L M", 27, GOLD)
    return image


def waffenschrank(m, artwork=rack_label, badge=medallion):
    m.solid("safe", (0, 0, 1.07), (.986, .676, 2.14))
    m.box("coal", (0, .018, 1.07), (.986, .64, 2.14), .041)
    m.box("brushed", (0, -.303, 1.106), (.89, .091, 1.912), .036)
    if m.lod == 2:
        return
    m.box("ink", (0, -.359, 1.154), (.763, .027, 1.654), .012)
    m.panel(artwork(), (0, -.378, 1.739), .637, .212)
    m.box("steel", (-.246, -.414, 1.103), (.046, .075, .392), .013)
    m.box("carbon", (.063, -.39, 1.159), (.258, .047, .349), .018)
    if not m.lod:
        for z in (.417, 1.81):
            m.disc("silver", (.438, -.356, z), .035, .159)
        for i in range(3):
            for j in range(4):
                m.box("silver", (-.003+i*.067, -.418, 1.204-j*.052), (.043, .014, .03), .006)
        m.box("teal", (.063, -.417, 1.269), (.178, .011, .035))
        m.disc("gold", (0, -.383, .615), .159, .031, "+y", 40)
        m.panel(badge(), (0, -.402, .615), .286, .286, sides=40)


def transportkoffer(m):
    m.box("enamel", (0, 0, .103), (.741, .382, .206), .035)
    if m.lod == 2:
        return
    m.box("slate", (0, 0, .106), (.753, .391, .026))
    m.box("carbon", (0, -.219, .103), (.221, .059, .039), .014)
    for x in (-.228, .228):
        m.box("brass", (x, -.203, .113), (.086, .039, .105), .009)
        m.box("carbon", (x, 0, .204), (.091, .314, .02))
    if not m.lod:
        m.box("gold", (0, 0, .21), (.222, .118, .014), .006)
        for i in range(-3, 4):
            m.box("ink", (i*.021, 0, .218), (.011, .078, .006), turn=(0, 0, -23))


def lagebild(m, artwork=paper.chart):
    """Large wall-mounted presentation screen for the 15-seat briefing room."""
    m.box("ink", (0, -.068, 1.147), (3.616, .136, 2.294), .046)
    if m.lod == 2:
        return
    m.box("brushed", (0, -.142, 1.151), (3.536, .023, 2.223))
    m.panel(artwork(), (0, -.159, 1.155), 3.46, 2.162)
    if not m.lod:
        m.disc("mint", (1.64, -.144, .036), .013, .021, "+y", 10)
        m.box("slate", (0, -.138, .046), (.611, .121, .095), .018)


@lru_cache
def nameplate():
    image = Image.new("RGB", (480, 122), NAVY)
    d = ImageDraw.Draw(image)
    label(d, (240, 56), "WACHLEITUNG", 57, SNOW, width=428)
    d.rectangle((0, 111, 480, 121), GOLD)
    return image


def tischschild(m, artwork=nameplate, wood="oak"):
    m.box("brass", (0, 0, .017), (.532, .124, .034), .012)
    m.box(wood, (0, 0, .097), (.493, .052, .149), .01)
    if m.lod < 2:
        m.panel(artwork(), (0, -.028, .097), .469, .121)
