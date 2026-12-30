"""Pin fastenings and decoration to the same weighted shell as the bodice."""

import numpy as np

from dresses.details import bow, line, placket
from layers_trim import Facing
from underwear.panels import BAND, STITCH

from .details import folds
from .halters import nape
from .hardware import brooch, eyelet, lacing, stays
from .night_details import busk, tavern
from .volume import peplum


def fan(front, y, count, spread):
    """Run paired satin tapes down to a single metal clasp."""
    for side in (-1, 1):
        for i in range(count):
            x = side * (.039 + .064*i/(count-1))
            end = side * (.006 + i*.006)
            front.tape(line([x, y-.122], [end, y-spread], 12), .006, BAND, .007)
    eyelet(front, 0, y-spread, .019, .012)


def loops(front, y, count, reach):
    """Hang progressively deeper swags between the steel buttons."""
    t = np.linspace(-1, 1, 23)
    for i in range(count):
        z = y - (.041 + i*.024)*(1-t*t)
        front.tape(np.column_stack((reach*t, z)), .005, STITCH, .006 + .003*i)
    for side in (-1, 1):
        front.button(side*reach, y, .008, .016)


def decorate(shell, block, index, piece):
    front = Facing(shell)
    y = block.shoulder
    if index == 99:
        front.tape(line([0, y-.089], [0, y-.38], 17), .009, STITCH)
    elif index == 100:
        placket(front, y-.105, y-.369, 5)
    elif index == 101:
        for side in (-1, 1):
            front.tape(line([.082*side, y-.078], [.011*side, y-.343], 16), .008, BAND)
    elif index == 102:
        lacing(Facing(shell, back=True), y)
    elif index == 103:
        bow(front, 0, y-.157, .76)
    elif index == 104:
        tavern(front, y)
    elif index == 105:
        for x, depth, radius in ((-.046, .136, .019), (0, .148, .026), (.046, .136, .019)):
            brooch(front, x, y-depth, radius)
    elif index == 106:
        loops(front, y-.109, 2, .089)
        bow(front, .057, y-.276, .74)
    elif index == 107:
        lacing(front, y)
        bow(front, 0, y-.326, .52)
    elif index == 108:
        fan(front, y, 4, .298)
    elif index == 109:
        for n in range(3):
            start = [-.089, y-.098-.041*n]
            front.tape(line(start, [.086, y-.226-.041*n], 18), .015, BAND)
            eyelet(front, *start, .009, .011)
    elif index == 110:
        nape(shell, piece, y)
        loops(front, y-.154, 3, .103)
        brooch(front, 0, y-.29, .029)
    elif index == 111:
        for side in (-1, 1):
            front.tape(line([side*.098, y-.08], [-side*.087, y-.339], 20),
                       .019, BAND, .008+.004*side)
        eyelet(front, 0, y-.218, .026, .016)
    elif index == 112:
        stays(front, y)
    elif index == 113:
        folds(front, y, "bandeau")
    elif index == 114:
        placket(front, y-.09, y-.24, 4)
    elif index == 115:
        fan(front, y, 2, .214)
    elif index == 116:
        brooch(front, .078, y-.081, .025)
        loops(front, y-.132, 2, .079)
    elif index == 117:
        nape(shell, piece, y)
        eyelet(front, 0, y-.126, .018)
    elif index == 118:
        for side in (-1, 1):
            x = side*.035
            front.tape(line([x, y-.119], [x, y-.405], 21), .018, BAND)
            for h in y-np.linspace(.139, .383, 5):
                front.button(x, h, .007, .01)
    elif index == 119:
        tavern(front, y)
        brooch(front, 0, y-.365, .023)
    elif index == 120:
        lacing(front, y)
        lacing(Facing(shell, back=True), y)
    elif index == 121:
        busk(front, y, block.width/.175)
    elif index == 122:
        peplum(shell, y)
        bow(front, 0, y-.266, .80)
