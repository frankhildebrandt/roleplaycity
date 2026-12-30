"""Travel accessories and drawn curtains, independent of the rooms."""

from functools import partial

import greenware as gw

import art
import finishes
from palette import (BRASS, BRONZE, CEDAR, CORAL, GOLD, HONEY, NAVY, OAK, PETROL, RUST, SHELL,
                     WALNUT)


def rack(m):
    """Folding X-frame with four straps. The bearing plane is at 0.54 m."""
    webbing = partial(finishes.weave, NAVY)
    for side in (-1, 1):
        for other in (-1, 1):
            x = side*(.396 + .023*other)
            strut = gw.cylinder(.026, .687, at=(x, other*.264, .019), turn=(other*46, 0, 0), sides=16)
            m.put(finishes.JOINERY, strut, last=1)
            m.disk(WALNUT, (x, other*.264, .018), .032, .036, sides=16, last=0)
        m.disk(BRASS, (side*.396, 0, .271), .031, .145, "x", 20, 0)
        m.disk(BRONZE, (side*.469, 0, .271), .015, .006, "x", 16, 0)
        m.disk(finishes.VENEER, (0, side*.23, .492), .031, .919, "x", 20, 1)
    for x in (-.312, -.104, .104, .312):
        m.box(webbing, (x, 0, .528), (.092, .515, .024), .005, 1)
        for side in (-1, 1):
            m.box(PETROL, (x, side*.248, .505), (.093, .032, .057), last=0)
            m.disk(BRASS, (x, side*.264, .502), .01, .008, "y", 12, 0)
    m.box(OAK, (0, 0, .472), (.91, .49, .136), first=2)
    for x in (-.391, .391):
        m.box(CEDAR, (x, 0, .215), (.064, .45, .43), first=2)
    m.solid("gestell", (0, 0, .27), (.903, .532, .54))


def case(m):
    shell = gw.box(.75, .466, .21, at=(0, 0, .109))
    m.put(RUST, gw.bevel(shell, .043, segments=3), last=0)
    m.put(RUST, shell, first=1, last=1)
    m.box(RUST, (0, 0, .107), (.75, .466, .214), first=2)
    lid = gw.box(.751, .469, .147, at=(0, 0, .19))
    m.put(CORAL, gw.bevel(lid, .039, segments=3), last=0)
    m.put(CORAL, lid, first=1)
    m.box(WALNUT, (0, 0, .127), (.754, .472, .029), .011, 1)
    for side in (-1, 1):
        x = side*.232
        m.box(finishes.saddle_leather, (x, 0, .134), (.066, .478, .268), .022, 1)
        m.box(BRASS, (x, -.242, .132), (.078, .019, .089), .006, 1)
        m.box(WALNUT, (x, -.252, .126), (.045, .007, .045), last=0)
        m.box(BRASS, (x*.47, -.245, .12), (.049, .031, .063), .007, 0)
        for sy in (-1, 1):
            m.box(BRONZE, (side*.332, sy*.19, .221), (.092, .093, .084), .026, 0)
            m.box(BRONZE, (side*.332, sy*.19, .044), (.092, .093, .084), .026, 0)
    m.tube(WALNUT, [(-.109, -.24, .12), (-.109, -.311, .12), (.109, -.311, .12),
                    (.109, -.24, .12)], .017, 1, .031)
    m.print(art.poster, (.019, .025, .265), .126, .163, (-90, 0, 16), 0)


def curtains(m):
    """Tiebacks gather the cloth at waist height. The windows remain visually open."""
    m.disk(BRONZE, (0, 0, 2.144), .023, 3.066, "x", 12)
    for side in (-1, 1):
        x = side*1.197
        m.disk(BRONZE, (1.486*side, -.067, 2.144), .017, .14, "y", 8, 1)
        m.disk(BRASS, (1.486*side, -.125, 2.144), .043, .021, "y", 12, 0)
        m.oval(BRASS, (1.546*side, 0, 2.144), (.064, .042, .042), 1)
        m.box(CORAL, (x, 0, 1.055), (.533, .087, 2.097), first=2)
        for i in range(7):
            offset = (i-3)*.094
            shade = SHELL if i % 2 else CORAL
            front = .028 if i % 2 else -.029
            path = [(x+offset, front, .021*(i%2)),
                    (x+.076*side+offset*.55, front*.6, .933),
                    (x+.091*side+offset*.62, front, 1.095),
                    (x-.126*side+offset*1.21, front, 2.099)]
            widths = [(.134, .079), (.073, .073), (.081, .074), (.146, .087)]
            m.put(shade, gw.loft(widths, path=path, up=(0, 1, 0)), 1)
            m.disk(BRASS, (path[-1][0], 0, 2.118), .022, .086, sides=8, last=0)
        m.box(GOLD, (x+.079*side, 0, .947), (.411, .162, .068), .021, 1)
        m.disk(BRASS, (x+.175*side, .093, .928), .036, .029, "y", 12, 0)
        m.lathe(HONEY, (x+.175*side, .096, .79), [(.039, 0), (.025, .092), (.009, .131)], 8, 0)
