"""A leather briefcase and a sports bag, both closed and carried by their handles."""

import greenware as gw

from examples.taschen.materials import (BLACK, LEATHER, OLD_GOLD, PALE, SPORT, SPORT_DARK, STEEL, WINE, track, winged)
from examples.taschen.shapes import cord, sack, webbing


def aktentasche(m):
    """A flap briefcase of Fleetleder with two straps and a small stamped mark."""
    body = gw.box(.40, .092, .285, at=(0, 0, .1445))
    m.put(LEATHER, gw.bevel(body, .016, segments=3), 0)
    m.put(LEATHER, body, 2, 1)
    flap = [(.047, .290), (-.040, .2915), (-.0515, .283), (-.0565, .262), (-.0575, .135), (-.0535, .122), (-.0475, .122),
            (-.046, .28), (.046, .284)]
    m.put(LEATHER, gw.loft([flap] * 2, .404, axis="+x", at=(-.202, 0, 0), crease_deg=40), 1)
    for side in (-1, 1):
        x = side * .118
        webbing(m, WINE, [(x, -.02, .293), (x, -.046, .2925), (x, -.0605, .268), (x, -.0615, .1), (x, -.0505, .06)], .028,
                .004, 1, up=(1, 0, 0))
        m.box(OLD_GOLD, (x, -.064, .104), (.038, .006, .032), .002, 0)
        m.box(WINE, (x, -.0665, .104), (.020, .004, .020), last=0)
        m.tube(OLD_GOLD, [(side * .066, -.009, .289), (side * .066, -.009, .303), (side * .066, .009, .303),
                          (side * .066, .009, .289)], .003, 0, .006, 6)
        for y in (-.034, .034):
            m.disk(OLD_GOLD, (side * .17, y, .002), .009, .004, sides=10, last=0)
    handle = [(-.066, 0, .298), (-.062, 0, .326), (-.030, 0, .342), (.030, 0, .342), (.062, 0, .326), (.066, 0, .298)]
    cord(m, LEATHER, handle, .0095, .016, last=1)
    m.print(winged, (0, -.0582, .215), .075, .0375, last=1)


def sporttasche(m):
    """A barrel bag of Ironhook Athletic. The two long handles meet above the zip."""
    half = [(.0, 0, .225, .215), (.015, .012, .255, .240), (.05, .014, .262, .248)]
    length = .50
    rows = [*half, (.25, .014, .266, .252), *[(length - z, back, w, d) for z, back, w, d in reversed(half)]]
    centred = [(z, d / 2, w, d) for z, _, w, d in rows]
    sack(m, SPORT, centred, power=2.7, sides=24, at=(-length / 2, 0, .128), turn=(0, 90, 0))
    for side in (-1, 1):
        cap = [(0, .132, .252, .246), (.055, .135, .272, .258)]
        x = side * .222 - .0275
        sack(m, SPORT_DARK, [(z, d / 2, w, d) for z, _, w, d in cap], power=2.7, sides=24, at=(x, 0, .128), turn=(0, 90, 0),
             last=1)
        grip = [(-.12, side * .02, .012), (-.12, side * .118, .04), (-.12, side * .1345, .13), (-.115, side * .118, .225),
                (-.085, side * .066, .315), (-.050, side * .013, .398), (.050, side * .013, .398), (.085, side * .066, .315),
                (.115, side * .118, .225), (.12, side * .1345, .13), (.12, side * .118, .04), (.12, side * .02, .012)]
        cord(m, BLACK, grip, .0085, .02, 6)
        m.print(track, (0, side * .1345, .125), .15, .075, (0, 0, 180 if side > 0 else 0), 1)
    m.box(BLACK, (0, 0, .398), (.088, .044, .024), .008, 1)
    webbing(m, BLACK, [(-.235, 0, .2605), (.235, 0, .2605)], .022, .005, 1)
    m.box(STEEL, (.20, 0, .268), (.024, .008, .005), last=0)
    m.tube(PALE, [(-.2, .05, .2555), (.2, .05, .2555)], .002, 0, sides=5)
    m.tube(PALE, [(-.2, -.05, .2555), (.2, -.05, .2555)], .002, 0, sides=5)
