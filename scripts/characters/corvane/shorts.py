"""Corvane shorts 183–232: trunks, woven boxers, long johns, shapers, bloomers and pettipants."""

from typing import Callable, NamedTuple

import numpy as np

from corvane import sewing
from corvane.shorts_cloth import Cloth
from corvane.shorts_details import (cuff, fall_front, fly_across, fly_wrap, fly_y, lacing, placket, pocket, quilt,
                                    rib, scallop, seat_pocket, windows)
from corvane.shorts_lines import cheeky, dip, level, notch, petals, straight, tulip, uneven, waves
from corvane.shorts_panels import (blocks, contour, curve, front, meridian, outside, oval, overlay, panel, rear, ribs,
                                   side_line, side_panel, spiral, yoke)
from corvane.shorts_trims import apron, bows, buttons, drawstring, hem_lace, ruffle, tie_tails
from corvane.shorts_volume import crumple, flare, hang, pouch, puff, ruche
from underwear.panels import BAND, CLOTH, LACE, LEGS, SKIN, STITCH
from underwear.tangas import fit_waist

SLOTS = {"briefs": range(183, 233)}
FINE, EDGE = 36, 15


class Cut(NamedTuple):
    """One pattern. Heights are millimetres from the pelvis, the knee lies at -440. An ease frees the legs."""

    waist: Callable
    leg: Callable
    band: float = 30
    binding: float = 10
    cloth: tuple = (BAND, STITCH)
    ease: int = 0
    volume: tuple = ()
    details: tuple = ()
    trims: tuple = ()


def lift(side):
    """Lead one supporting band from the waist over the seat into the opposite leg."""
    def field(cloth):
        slope = np.where(side * cloth.x > 0, 0.62, 1.25)
        return (cloth.y - 6 - slope * side * cloth.x) / np.hypot(1, slope)
    return curve(field, 21, BAND, rear)


CUTS = {
    # Trunks and boxer briefs
    183: Cut(level(58), straight(-150, -140), 36, 8, volume=(pouch,), details=(contour(56),)),
    184: Cut(level(82), straight(-232, -222), 34, 14, volume=(pouch,), details=(fly_y,)),
    185: Cut(level(76), straight(-372), 38, 22, (BAND, BAND), volume=(pouch,), details=(side_panel(), fly_across)),
    186: Cut(level(80), straight(-226, -212), 26, 12, (BAND, STITCH), 12, (hang(3), ruche()),
             (placket(-52, width=34), curve(lambda c: c.ax - 62 + 0.12 * c.y, 3, within=rear)), (buttons(26, -12),)),
    187: Cut(level(70), notch(straight(-172, -158), 74, 40, rounded=True), 30, 9, (BAND, BAND), 10,
             (hang(5), ruche(36))),
    188: Cut(level(70), straight(-205), 12, 9, (BAND, STITCH), volume=(pouch,),
             details=(
        placket(-78, width=32, role=BAND),
        overlay(lambda c: c.ax - 108 + 0.5 * c.y, within=lambda c: np.minimum(200 * rear(c), c.ax - 35))),
             trims=(buttons(44, 16, -12, -40),)),
    189: Cut(level(66), straight(-262), 42, 6, details=(
        panel(lambda c: abs(side_line(c)) - 0.42 * np.maximum(0, -52 - c.y), seam=3),
        curve(lambda c: c.y + 0.5 * c.ax - 14, 3, within=front))),
    190: Cut(level(72), cheeky(-160, -72, -72), 28, 11, (BAND, BAND), 9, (hang(2),),
             (curve(side_line, 9, BAND, outside),)),
    191: Cut(level(104, 112), straight(-300, -290), 6, 14, (STITCH, STITCH), 10, (hang(2),),
             (yoke(30, 0, point=1), placket(-40, width=36)), (buttons(88, 64, 40, 4, scale=1.1),)),
    192: Cut(level(84), straight(-735), 32, 4, (BAND, BAND),
             details=(rib(12, width=62), placket(-34, width=38)),
             trims=(buttons(16, scale=1.3),)),
    193: Cut(level(76), straight(-690), 22, 9, (BAND, STITCH), volume=(flare(-380, 9),),
             details=(side_panel(74, 106), placket(-60, width=26))),
    194: Cut(level(90), straight(-560), 34, 16, (BAND, BAND), details=(ribs(10),)),
    195: Cut(level(88), straight(-720), 30, 12, (BAND, STITCH), details=(
        quilt(-540, -350, half=46, pitch=36), yoke(38, -56, where=rear, point=1.3),
        placket(-56, width=28)),
             trims=(buttons(38, 4, -30),)),
    196: Cut(level(74), straight(-342), 40, 10, details=(
        quilt(-318, -128, half=70, at=12, pitch=44),
        curve(lambda c: c.ax - 70 - 0.2 * c.y, 3, within=lambda c: c.y + 84))),
    197: Cut(level(76), straight(-345, -335), 32, 16, (BAND, STITCH), 12, (hang(3), ruche(30, folds=40)),
             (pocket(90, -150, width=84, depth=92, flap=30),), (drawstring(62),)),
    198: Cut(level(62), straight(-216, -206), 28, 3, (BAND, STITCH), 12, (hang(2),),
             (cuff(40, height=3.4, role=BAND), seat_pocket(72, 26)), (drawstring(48, ribbons=60),)),
    199: Cut(level(68), straight(-318), 26, 10, (BAND, STITCH), details=(spiral(0.6, 12),)),
    200: Cut(level(72), uneven(straight(-190), straight(-352)), 34, 8, (BAND, BAND),
             details=(panel(lambda c: -c.x - 3),)),
    201: Cut(level(86), straight(-186, -170), 4, 9, (CLOTH, STITCH), 9, (hang(4),),
             (overlay(lambda c: c.v["rise"] - 62, 5, 2.5, BAND),)),
    202: Cut(level(72), straight(-330), 34, 8, (BAND, BAND), details=(
        overlay(lambda c: -196 - c.leg - 0.1 * c.ax, 11, within=lambda c: np.minimum(0.35 * (-20 - c.y), c.ax - 5)),
        panel(lambda c: c.leg + 0.1 * c.ax + 196))),
    203: Cut(level(94), straight(-262, -250), 26, 24, details=(fall_front(76, -40),),
             trims=(buttons(70, 32, -6, across=(-60, 60), scale=1.25),)),
    204: Cut(dip(74, 56, 78), straight(-172, -128), 14, 10, (BAND, BAND), volume=(pouch,), details=(fly_wrap(),)),
    205: Cut(level(88), straight(-520), 34, 40, (BAND, BAND), volume=(puff(34, cuff=40, over=9, folds=16),),
             details=(placket(-50, width=30),), trims=(buttons(38, 0, scale=1.2),)),
    206: Cut(level(84), straight(-330, -330), 46, 24, (BAND, BAND), 14, (hang(12),),
             (overlay(lambda c: c.x + 0.45 * (c.y - 40),
                      within=lambda c: np.minimum(200 * front(c), np.maximum(c.x, c.y))),),
             (tie_tails(-62, 60),)),
    207: Cut(level(66), straight(-286), 30, 12, details=(lacing(-262, -20, at=42),)),
    208: Cut(level(82), straight(-352), 34, 12, details=(
        windows(-150, -190, -230, -270, -310, at=68), meridian(0, 3, high=-60))),
    # Short legs with a curved line
    209: Cut(dip(88, 44, 84, point=True), cheeky(-138, -62, -96), 16, 7, details=(
        yoke(30, -48, where=rear, point=1),), trims=(buttons(12, scale=1.1),)),
    210: Cut(waves(level(54), 5, 20), petals(cheeky(-140, -84, -100), 9, 18), 22, 26, (LACE, LACE)),
    211: Cut(level(62), cheeky(-136, -92, -70), 12, 6, volume=(
        crumple(lambda c: c.x, lambda c: c.y, within=lambda c: np.minimum(c.back - 0.5, 0.02 * (c.y + 85))),),
             details=(curve(lambda c: c.x, 5, BAND, rear),), trims=(bows(0, 44, 0.9),)),
    # Hanging legs, pleats and ruffles
    212: Cut(dip(122, 116, 122), straight(-172, -152), 9, 5, (STITCH, STITCH), 14,
             (hang(26, folds=6, depth=9),), (yoke(46, 40, point=1.4),),
             (buttons(98, 76, across=(-44, 44), scale=1.15),)),
    213: Cut(level(112, 116), straight(-400), 28, 8, (BAND, STITCH), 16, (hang(16, folds=8, depth=10),)),
    214: Cut(level(100), straight(-362), 16, 12, (BAND, BAND),
             volume=(puff(36, folds=18), ruche(30, folds=60, depth=1.4)),
             trims=(ruffle(lambda c: c.v["hem"] - 4, 34, flare=0.5, fold=4, pitch=22),
                    bows(118, -318, 1.2, ribbons=40, both=True))),
    215: Cut(level(82), straight(-292, -284), 10, 4, (BAND, STITCH), 10, (hang(4),), (),
             (hem_lace(26), ruffle(lambda c: c.v["hem"] - 34, 30, role=LACE, rows=4, flare=0.14, fold=2, pitch=26))),
    216: Cut(level(108), straight(-585), 18, 10, (BAND, BAND), volume=(puff(27, folds=14, reach=60),),
             details=tuple(curve(lambda c, i=i: c.leg + 400 + 22 * i, 5, BAND) for i in range(3)),
             trims=(ruffle(lambda c: c.v["hem"] - 3, 44, role=LACE, flare=0.42, fold=4, pitch=28),)),
    217: Cut(level(90), straight(-268), 20, 8, (BAND, BAND), trims=tuple(
        ruffle(lambda c, i=i: c.leg + 132 + 44 * i - 0.1 * c.ax, 48, flare=0.34, fold=5, pitch=32)
        for i in range(3))),
    218: Cut(level(96), straight(-212), 24, 6, trims=(apron(196), buttons(84, across=(-104, 104), scale=1.3))),
    219: Cut(level(84), straight(-188, -172), 24, 16, (BAND, STITCH), 12, (hang(6), ruche(60, folds=44, depth=3)), (),
             (ruffle(lambda c: c.v["rise"] - 1, 30, out=1, flare=0.16, fold=4, pitch=24),
              tie_tails(0, 72, length=90))),
    220: Cut(dip(92, 84, 96), tulip(straight(-226, -190), 92, at=70), 14, 9, (BAND, BAND), 12, (hang(8),),
             (overlay(lambda c: c.away(70), within=lambda c: np.minimum(85 - abs(c.away(70)), -60 - c.y)),)),
    221: Cut(level(78), petals(straight(-236, -222), 42, 6), 18, 5, (BAND, BAND), 12, (hang(9),)),
    # Smooth and shaping
    222: Cut(level(62), straight(-292), 14, 3, (BAND, LACE), details=(scallop(76, 12),)),
    223: Cut(waves(level(116), 6, 8), petals(straight(-252), 14, 9), 3, 3, (CLOTH, CLOTH), details=(
        curve(side_line, 3, within=outside),)),
    224: Cut(level(121), straight(-312), 30, 14, details=(
        contour(60, role=BAND), curve(side_line, 3, within=outside)),
             trims=(buttons(80, 60, 40, 20, 0, scale=0.8),)),
    225: Cut(level(126), straight(-206), 14, 12, (BAND, BAND), details=(
        lift(1), lift(-1),
        panel(lambda c: c.ax * 0.9 + abs(c.y - 34) - 66 + 300 * c.back, seam=3))),
    226: Cut(dip(120, 108, 124, point=True), cheeky(-152, -118, -132), 10, 28, (BAND, LACE), details=(
        contour(46, role=LACE), curve(lambda c: (c.girth - 62) * 2.2, 5, BAND),
        curve(lambda c: c.girth * 2.2 - 260, 5, BAND)),
             trims=(bows(0, 86, 1.0),)),
    227: Cut(level(104), straight(-402), 40, 16, (BAND, BAND), details=(blocks(-120, -185, -250, -315),)),
    # Long legs
    228: Cut(level(90), straight(-560), 26, 10, (BAND, BAND), volume=(
        crumple(lambda c: c.away(90), lambda c: c.y, reach=40, pitch=17, depth=3.4,
                within=lambda c: 0.02 * (-330 - c.leg)),),
             details=(meridian(90, 6, BAND, high=-320),), trims=(bows(150, -350, 1.1, ribbons=60, both=True),)),
    229: Cut(level(112), notch(straight(-700), 110, 30, at=0), 46, 8, (BAND, STITCH), 8, (flare(-400, 44),),
             (meridian(0, 3),)),
    230: Cut(level(94), petals(straight(-630), 12, 8), 16, 4, (BAND, LACE), details=(
        scallop(70, 8),
        curve(lambda c: c.leg + 330 - 0.35 * abs(c.away(90)), 26, LACE, lambda c: 0.02 * (-150 - c.leg)))),
    231: Cut(level(96), straight(-735), 48, 34, (BAND, BAND),
             volume=(puff(46, folds=15, cuff=34, over=30, reach=120),),
             trims=(drawstring(70),)),
    232: Cut(level(100), straight(-735), 36, 8, (BAND, BAND), details=(
        panel(oval(5, -452, 40, 64), seam=3), panel(oval(180, -570, 34, 82), seam=3),
        panel(oval(75, -190, 44, 96), seam=3),
        curve(lambda c: c.y - 44 + 0.4 * c.ax, 14, BAND, rear))),
}


def draft(cut):
    """Cut waist and legs, shape the cloth, then add seams and loose trim."""
    def sew(piece, block):
        fit_waist(piece, block.hip)
        cloth = Cloth(piece, block)
        cloth.refine(FINE, lambda c: np.minimum(cut.waist(c) - c.y, c.leg - cut.leg(c)))
        cloth.refine(EDGE, lambda c: 5 - np.minimum(abs(cut.waist(c) - c.y), abs(c.leg - cut.leg(c))))
        cloth.store("y", cloth.y)
        cloth.store("rise", cut.waist(cloth) - cloth.y)
        cloth.store("hem", cloth.leg - cut.leg(cloth))
        cloth.store("band", np.full(len(cloth.y), float(cut.band)))
        piece.cut(cloth.v["rise"], SKIN)
        piece.cut(cloth.v["hem"], LEGS)
        for shape in cut.volume:
            shape(cloth)
        piece.binding(cloth.v["rise"], cut.band, cut.cloth[0])
        piece.binding(cloth.v["hem"], cut.binding, cut.cloth[1])
        for detail in cut.details:
            detail(cloth)
        cloth.shade()
        trim = cloth.trim()
        for pin in cut.trims:
            pin(cloth, trim)
        return trim
    return sew


def bake(room, _, index):
    cut = CUTS[index]
    sewing.lower(room.block, index, draft(cut), ease=cut.ease)
