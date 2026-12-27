"""Recognisable drills, latched cases, hammer heads, saw blades and spirit levels."""

from printshop import (BLACK, BLUE, DARK, DEEP, GOLD, INK, LIME, OAK, PETROL, RED, SILVER, STEEL, WHITE,
                       label, price, wood)
from rack import stock


def drill(m, at, color=PETROL):
    """The battery base rests on the local origin, with the bit pointing left."""
    with m.frame(at):
        m.box(BLACK, (.042, .035, 0), (.203, .07, .117))
        m.box(color, (.041, .073, 0), (.174, .027, .106))
        with m.frame((.05, .147, 0), roll=11):
            m.box(DARK, (0, 0, 0), (.076, .186, .075))
        m.bar(color, (-.067, .263, 0), (.136, .263, 0), .068, 14)
        m.bar(BLACK, (-.144, .263, 0), (-.065, .263, 0), .051, 12)
        m.bar(SILVER, (-.204, .263, 0), (-.144, .263, 0), .016, 8)
        if m.lod == 0:
            m.box(RED, (-.006, .185, 0), (.046, .044, .051))
            m.panel(label("18 V", BLACK, WHITE, (64, 32)), (.032, .036, .06), .085, .044)
            m.bar(DARK, (.119, .263, 0), (.155, .263, 0), .057, 10)
            for x in (.034, .055, .076, .097):
                m.box(DARK, (x, .264, .067), (.009, .035, .006))


def case(m, at, color, name="18 V   /   SET"):
    with m.frame(at):
        m.box(color, (0, .195, 0), (.545, .39, .382))
        if m.lod < 2:
            m.panel(label(name, BLACK, WHITE, (160, 48)), (0, .102, .194), .306, .092)
        if m.lod == 0:
            m.box(BLACK, (0, .199, 0), (.554, .036, .399))
            for x in (-.177, .177):
                m.box(SILVER, (x, .224, .198), (.062, .081, .027))
                m.box(DARK, (x, .411, 0), (.044, .065, .051))
            m.box(DARK, (0, .45, 0), (.387, .04, .052))


def machines(m, side):
    for i in range(4):
        x = (i - 1.5) * .59
        color = (PETROL, BLUE, RED, PETROL)[(i + side) % 4]
        case(m, (x, .25, .415), color)
        if m.lod == 2:
            m.box(color, (x, 1.116, .404), (.52, .43, .32))
            continue
        for y in (.922, 1.562):
            m.box(DEEP, (x, y - .036, .414), (.49, .072, .394))
            drill(m, (x, y, .442), color if y < 1 else GOLD)
        m.box(DARK, (x, 2.153, .117), (.474, .218, .092),
              front=label("18 V" if i % 2 else "2,5 Ah", GOLD, INK, (124, 56)))


def maschinen(m):
    stock(m, "Akkuschrauber   /   Zubehör", (.25, .85, 1.49), machines,
          (("Kofferset", "89,00"), ("Akkuschrauber", "79,90"), ("Bohrmaschine", "59,95")), peg=True)


def hammer(m, at, color=GOLD):
    with m.frame(at):
        m.box(OAK, (0, -.171, 0), (.047, .342, .042), front=wood(OAK, True))
        m.box(color, (0, -.307, 0), (.059, .156, .054))
        m.box(DARK, (0, .006, 0), (.161, .076, .079))
        if m.lod:
            return
        m.box(SILVER, (-.09, .006, 0), (.028, .077, .081))
        with m.frame((.096, -.013, 0), roll=-25):
            m.box(STEEL, (0, 0, 0), (.072, .036, .067))


def saw(m):
    m.face(SILVER, ((-.18, -.279, 0), (.19, -.356, 0), (.19, -.256, 0), (-.18, -.113, 0)))
    m.box(GOLD, (-.184, -.165, 0), (.071, .225, .047))
    m.box(INK, (-.185, -.161, .025), (.033, .115, .014))
    if m.lod == 0:
        for i in range(12):
            x = -.172 + .03 * i
            y = -.275 - i * .0063
            m.face(STEEL, ((x, y, .001), (x + .016, y - .028, .001), (x + .03, y - .006, .001)))


def hand_tools(m, side):
    for i in range(4):
        case(m, ((i - 1.5) * .59, .25, .42), RED if side else DARK, "Werkzeug")
    if m.lod == 2:
        return
    for i in range(5):
        x = (i - 2) * .472
        with m.frame((x, 1.29, .164)):
            saw(m)
        if not m.lod:
            m.bar(DARK, (x - .185, 1.192, .038), (x - .185, 1.192, .203), .014)
        hammer(m, (x, 1.817, .158), (RED, PETROL, GOLD)[(i + side) % 3])
        if not m.lod:
            m.box(DARK, (x, 1.769, .11), (.165, .023, .158))
    if m.lod == 0:
        for y, product, amount in ((1.373, "Handsäge", "9,90"), (1.967, "Hammer", "12,90")):
            m.box(DARK, (0, y, .072), (.242, .101, .066), front=price(product, amount))
    for i in (-1, 1):
        m.box(GOLD, (i * .587, 2.152, .094), (1.074, .117, .109))
        if m.lod:
            continue
        for x in (-.358, 0, .358):
            m.box(INK, (i * .587 + x, 2.152, .15), (.136, .081, .013))
            m.box(LIME, (i * .587 + x, 2.152, .156), (.09, .034, .012))


def handwerk(m):
    stock(m, "Handwerkzeuge   /   Messen", (.25,), hand_tools, (("Werkzeugkoffer", "49,90"),), peg=True)
