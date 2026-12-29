"""Last stop in the woods. The sale hatch is nailed shut but the side door is gone."""

from functools import cache

from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering
from examples.woodland.materials import (
    CEDAR, CREAM, GOLD, IRON, OAK, OXIDE, STEEL, TAR, TEAL, ZINC,
    beam, panel, placard, planks, printwork, weather,
)


def kiosk(m):
    boards, cream = planks("#61867A", True, 21), weather("#D3C39B")
    m.box(planks(OAK), (-2.25, 2.26, .012), (7.5, 4.5, .024))
    panel(m, boards, (-2.25, 4.46, 1.53), (7.5, .154, 3.06))
    for x in (-5.924, 1.424):
        panel(m, boards, (x, 2.19, .544), (.152, 4.38, 1.088))
        panel(m, cream, (x, 2.19, 2.753), (.152, 4.38, .614))
        for y in (.22, 1.51, 2.86, 4.16):
            panel(m, CEDAR, (x, y, 1.73), (.16, .15, 1.48))
        if m.near:
            for z in (1.094, 2.411):
                m.box(TEAL, (x, 2.19, z), (.244, 4.4, .103))
            for z, pitch in ((1.38, 4), (1.65, 2), (1.99, -4)):
                m.box(OAK, (x+.09, 2.19, z), (.055, 4.181, .182), turn=(pitch, 0, 0))
    panel(m, boards, (-3.384, .073, .49), (5.232, .146, .98))
    panel(m, boards, (1.133, .073, 1.235), (.735, .146, 2.47))
    panel(m, boards, (-5.612, .073, 1.704), (.768, .146, 1.457))
    panel(m, boards, (-1.147, .073, 1.704), (.759, .146, 1.457))
    panel(m, cream, (-2.25, .073, 2.736), (7.5, .146, .62))
    panel(m, OAK, (-3.375, .019, 1.024), (4.11, .863, .104))
    panel(m, weather("#525751", True), (-2.25, 1.4, 3.065), (8.14, 7.1, .162))
    m.box(OXIDE, (-2.25, -2.146, 3.021), (8.184, .11, .329))
    for x in (-5.924, 1.424):
        panel(m, weather(TEAL, True), (x, -1.9, 1.515), (.14, .14, 3.03))
    if m.near:
        for i in range(13):
            m.box(cream if i%2 else weather("#A35840", True), (-6.042+i*.632, -2.137, 2.736),
                  (.627, .085, .267), turn=(0, 2 if i == 2 else 0, 0))
        for x in (-5.97, -5.24, -1.49, -.77, .77, 1.46):
            m.box(TEAL, (x, -.043, 1.49), (.134, .134, 2.98))
        for z, tilt in ((1.25, 1), (1.47, 2), (1.92, -6), (2.183, -3)):
            beam(m, planks("#966F52", False, 2), (-5.39, z), (-1.39, z+.046*tilt), -.137, .061, .165)
        beam(m, CEDAR, (-5.07, 1.13), (-2.15, 2.366), -.229, .087, .154)
        if m.fine:
            for x in (-5.26, -1.49):
                for z in (1.29, 1.52, 1.76, 2.12):
                    m.disc(IRON, (x, -.177, z), .017, .024, "+y", 8)
            m.box(ZINC, (.761, -.107, 1.02), (.058, .047, .209))


def nameplate(m):
    placard(m, (0, 0, 0), (4.05, .115, .91),
            printwork("Letzte Runde", "WALDKIOSK   •   EIS   •   KAFFEE", "#893C2A", CREAM, True, "italic"))
    for x in (-1.55, 1.55):
        m.box(IRON, (x, .11, -.175), (.079, .097, .972))


@cache
def timetable():
    image = Image.new("RGB", (240, 336), "#E4D7B3")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 240, 53), TEAL)
    lettering(d, (120, 27), "27  •  Kurpark", 29, CREAM, 216)
    for i, stop in enumerate(("Lindenkai", "Weidenring", "Waldkiosk", "Kurpark")):
        y = 81+i*45
        if i < 3:
            d.line((27, y, 27, y+45), TEAL, 5)
        d.ellipse((17, y-10, 37, y+10), OXIDE if i == 2 else TEAL)
        lettering(d, (124, y), stop, 23, TAR, 163)
    d.line((12, 258, 228, 258), OXIDE, 3)
    lettering(d, (120, 294), "LINIE EINGESTELLT", 25, OXIDE, 218)
    return image


def stop(m):
    m.solid("pole", (0, 0, 1.53), (.196, .196, 3.06))
    m.disc(weather(STEEL, True), (0, 0, 1.465), .057, 2.93, sides=12)
    m.disc(TEAL, (0, 0, 2.795), .365, .117, "+y", 28)
    m.disc(GOLD, (0, 0, 2.795), .311, .126, "+y", 28)
    for side in (-1, 1):
        m.box(TEAL, (side*.108, 0, 2.795), (.071, .139, .354))
    m.box(TEAL, (0, 0, 2.795), (.16, .14, .07))
    m.box(IRON, (0, -.076, 1.477), (.469, .08, .641))
    if m.near:
        m.panel(timetable(), (0, -.118, 1.477), .431, .605)
        placard(m, (0, -.079, 2.201), (1.24, .061, .273),
                printwork("WALDKIOSK", "", TEAL, CREAM, True))
        if m.fine:
            m.box(ZINC, (0, -.109, 1.832), (.51, .171, .038))


def register(m):
    """A mechanical till with the drawer still open and a roll of yellowed paper."""
    m.box(TEAL, (0, 0, .091), (.432, .346, .182), .019)
    m.box(IRON, (0, -.171, .076), (.403, .289, .093), .01)
    m.box(TEAL, (0, .074, .251), (.42, .158, .235), .035)
    if m.near:
        m.box(TAR, (0, -.012, .289), (.28, .021, .088))
        m.box(GOLD, (0, -.324, .079), (.168, .038, .034))
        m.disc(CREAM, (-.098, .069, .383), .059, .132, "+x", 12)
        m.box(OAK, (0, -.224, .123), (.381, .174, .012))
        if m.fine:
            for u in (-.112, 0, .112):
                m.box(IRON, (u, -.224, .138), (.012, .174, .03))
            for i in range(7):
                for j in range(3):
                    m.disc(CREAM if i < 6 else OXIDE, ((i-3)*.05, -.042-.05*j, .203), .017, .045, sides=8)


models = {"wald_kiosk": kiosk, "wald_letzte_runde": nameplate, "wald_haltestelle": stop, "wald_kasse": register}
