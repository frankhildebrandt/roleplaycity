"""Wache Westgrund. Drive-through rescue shed, harbour watch and a launch in its cradle."""

from functools import lru_cache
from math import atan, degrees

from PIL import Image, ImageDraw

from dock import BONE, BRASS, EMBER, GLASS, INK, IRON, RED, ZINC
from hulls import shell, tilt
from paint import lettering

ORANGE, WHITE, NAVY = "#EF651F", "#F8F3DE", "#193447"


@lru_cache
def drill():
    image = Image.new("RGB", (432, 102), NAVY)
    d = ImageDraw.Draw(image)
    d.rectangle((4, 4, 427, 97), outline=WHITE, width=3)
    lettering(d, 216, 53, "ÜBUNG   W 02", 53)
    return image.quantize(32, method=Image.Quantize.MEDIANCUT)


def watchtower(m):
    m.block("watch", WHITE, (6.98, 6.93, 4.68), (3.99, 4.59, 9.36))
    for z in (2.12, 7.63):
        m.box(RED, (6.98, 6.93, z), (4.064, 4.662, 2.24))
    m.box(NAVY, (6.98, 6.93, 9.48), (5.18, 5.61, .24))
    m.box(GLASS, (6.98, 6.93, 10.49), (4.51, 4.94, 1.78))
    m.box(RED, (6.98, 6.93, 11.57), (5.24, 5.71, .385))
    m.box(WHITE, (6.98, 6.93, 11.8), (4.95, 5.36, .12))
    m.disc(IRON, (6.98, 6.93, 13.95), .081, 4.31, sides=10)
    m.disc(EMBER, (6.98, 6.93, 16.19), .167, .25, sides=10)
    for i in range(5):
        x, y, z = 7.44+i*.43, 6.93+i*.064, 15.51-.088*i
        m.disc(ORANGE if i % 2 == 0 else WHITE, (x, y, z), .39-i*.054, .446, "+x", 12)
    if not m.near:
        return
    m.box(WHITE, (6.98, 6.93, 13.36), (2.39, .235, .254))
    m.beam(IRON, (6.98, 6.93, 15.45), (7.26, 6.95, 15.83), .041)
    m.beam(IRON, (6.98, 6.93, 15.45), (7.26, 6.95, 15.18), .041)
    for side in (-1, 1):
        for i in range(-2, 3):
            m.box(WHITE, (6.98+1.106*i, 6.93+side*2.444, 10.49), (.094, .116, 1.79))
            m.box(WHITE, (6.98+2.227*side, 6.93+i*1.217, 10.49), (.114, .098, 1.79))
        m.box(RED, (6.98+side*1.12, 4.576, 4.968), (.305, .142, 1.69))
    if m.fine:
        for i in range(7):
            m.box(NAVY, (6.98, 4.626, 4.28+i*.23), (1.636, .13, .091))
        for y in (4.886, 8.992):
            m.box(ZINC, (8.995, y, 4.716), (.117, .136, 9.424))


def shed(m):
    watchtower(m)
    m.box("#A2ABA3", (0, 4.9, -.066), (9.94, 9.8, .172))
    m.solid("roof", (0, 4.9, 5.715), (10.45, 10.58, .24))
    for side in (-1, 1):
        x = side*4.86
        m.block(f"wall{side}", WHITE, (x, 4.9, 2.79), (.24, 9.8, 5.58))
        m.box(NAVY, (x, 4.9, .65), (.256, 9.826, 1.301))
        m.beam(RED, (side*5.34, 4.9, 5.5), (0, 4.9, 7.51), 10.884, .23)
        m.box(GLASS, (x, 4.94, 3.59), (.271, 8.92, 1.365))
        for y in (.122, 9.678):
            m.block(f"jamb{side}_{y}", RED, (side*4.086, y, 2.135), (1.312, .244, 4.27))
        if m.near:
            m.box(BRASS, (side*3.13, 4.904, .025), (.092, 9.77, .008))
            for i in range(4):
                y = 1.84+i*2.087
                m.beam(WHITE, (side*1.67, y, .028), (side*1.267, y+.377, .028), .105, .011)
                m.beam(WHITE, (side*.864, y, .028), (side*1.267, y+.377, .028), .105, .011)
            for y in (.46, 3.39, 6.33, 9.3):
                m.box(RED, (x, y, 2.809), (.344, .13, 5.6))
                m.box(BONE, (x, y+1.423, 3.58), (.331, .084, 1.41))
                m.beam(NAVY, (side*4.76, y, 4.069), (side*3.28, y, 5.51), .122)
            if m.fine:
                for i in range(12):
                    m.beam("#922828", (side*5.381, i*.931, 5.649), (0, i*.931, 7.65), .052, .044)
                for i in range(4):
                    m.box(WHITE, (4.081*side, -.021, .44+i*.239), (1.263, .059, .099))
    for y in (.122, 9.678):
        m.block(f"head{y}", WHITE, (0, y, 4.925), (9.51, .244, 1.31))
        m.face(RED, (-4.976, y, 5.576), (4.976, y, 5.576), (0, y, 7.514))
        if m.near:
            m.box(WHITE, (0, y, 6.318), (1.211, .33, .244))
            m.box(WHITE, (0, y, 6.318), (.245, .332, 1.23))
    if m.near:
        for y in (3.39, 6.33):
            m.box(NAVY, (0, y, 5.516), (9.597, .147, .194))


def ramp(m):
    """The launch lane drops one metre for each eight metres of horizontal run."""
    m.beam("#868E8B", (0, .021, -.116), (0, 26.021, -3.366), 7.48, .279)
    for side in (-1, 1):
        for x, colour, w in ((.93, IRON, .114), (3.19, BRASS, .133)):
            m.beam(colour, (x*side, 0, .027), (x*side, 25.97, -3.219), w, .027)
        x = 3.528*side
        for i in range(6):
            y = .68 + (i+.5)*3.3
            m.solid(f"rail{side}_{i}", (x, y, .366-y/8), (.246, 3.52, 1.284))
        for i in range(4):
            y = .68+6.6*i
            z = -y/8
            m.disc(NAVY, (x, y, z+.37), .128, .93, sides=10)
            if m.near:
                m.disc(ORANGE, (x, y, z+.669), .133, .114, sides=10)
        if m.near:
            m.beam(ZINC, (side*3.528, .66, .72), (side*3.528, 20.48, -1.7575), .082)
    if m.fine:
        for i in range(31):
            y = .32+i*.77
            m.box("#707B79", (0, y, .025-y/8), (5.73, .053, .012), turn=(-7.125, 0, 0))


def launch(m):
    """Broad rescue launch on a training carriage, bow pointing out to sea."""
    stations = [(-3.64, 1.26, 1.01), (-2.25, 1.42, 1.021), (.66, 1.44, 1.092),
                (2.26, 1.17, 1.24), (3.44, .48, 1.49), (3.95, .044, 1.68)]
    planks = [(NAVY, (0, .41), (.39, .79)), (ORANGE, (.39, .79), (.76, .93)),
              (WHITE, (.76, .93), (.87, .969)), (ORANGE, (.87, .969), (1, 1))]
    shell(m, stations, planks, NAVY, ZINC)
    m.box(ORANGE, (0, -.26, 1.414), (1.912, 2.66, .773), .053)
    m.box(GLASS, (0, -.219, 2.226), (1.866, 2.498, .858), .043)
    m.box(WHITE, (0, -.219, 2.733), (2.12, 2.745, .163), .041)
    m.disc(NAVY, (0, -.847, 3.536), .044, 1.472, sides=8)
    m.box(WHITE, (0, -.847, 3.601), (1.39, .157, .139))
    m.disc(EMBER, (0, -.847, 4.272), .09, .156, sides=8)
    if m.near:
        m.panel(drill, (0, -1.596, 1.433), 1.599, .383)
    for side in (-1, 1):
        m.box(IRON, (side*.743, -.56, -.096), (.124, 6.23, .216))
        for y in (-2.96, 1.81):
            m.disc(INK, (.93*side, y, -.222), .222, .159, "+x", 14)
            if m.near:
                m.disc(ZINC, (1.017*side, y, -.222), .095, .03, "+x", 10)
        if m.near:
            m.panel(drill, (side*.969, -.26, 1.447), 1.802, .433, (0, 0, side*90))
            for y in (-1.463, -.273, 1.018):
                m.box(ORANGE, (.933*side, y, 2.24), (.064, .074, .875))
            m.box(WHITE, (0, side*1.246-.215, 2.239), (.085, .102, .831))
            for i in range(2, 5):
                y, w, h = stations[i]
                m.beam(WHITE, (.93*w*side, y, h), (.93*w*side, y, h+.492), .041)
            m.rail(WHITE, [(.93*w*side, y, h+.492) for y, w, h in stations[2:]], .029, sides=6)
        if m.fine:
            m.box(NAVY, (side*.641, -3.76, 1.024), (.537, .493, .795), .085)
            m.box(WHITE, (side*.641, -3.76, 1.223), (.542, .501, .082))
            for y in (-2.462, 1.924):
                m.disc(IRON, (side*1.224, y, 1.147), .065, .213, sides=8)
            m.disc("#387BB8", (side*.668, -.791, 2.923), .116, .195, sides=12)
    tilt(m, pitch=-degrees(atan(.125)), rise=.495)
    m.solid("stern", (0, -1.16, 1.063), (2.783, 5.246, 1.928))
    m.solid("bow", (0, 2.254, .856), (2.134, 1.627, 1.579))
    m.solid("stem", (0, 3.46, 1.11), (1.012, .852, 1.131))
    m.solid("wheelhouse", (0, -.05, 2.524), (1.913, 2.657, 1.781))


def jackets(m):
    """Four open-front rescue vests hang from a common oak peg rail."""
    m.box(IRON, (0, 0, 1.02), (2.984, .11, 2.04))
    m.block("locker", NAVY, (0, -.191, .218), (3, .562, .436))
    m.solid("rack", (0, -.126, 1.23), (2.976, .36, 1.529))
    m.box(WHITE, (0, -.09, 1.866), (2.97, .102, .102))
    for j in range(4):
        x = (j-1.5)*.705
        for sign in (-1, 1):
            u = x+sign*.146
            m.box(ORANGE, (u, -.204, 1.323), (.253, .233, .726), .05)
            if m.near:
                m.box(ZINC, (u, -.33, 1.51), (.187, .029, .146))
                m.box(NAVY, (u, -.33, 1.142), (.26, .038, .064))
                m.beam(ORANGE, (u, -.204, 1.566), (x, -.181, 1.794), .162, .107)
        if m.fine:
            m.disc(BRASS, (x, -.183, 1.866), .042, .224, "+y", 8)
            m.box(ZINC, (x, -.349, 1.142), (.1, .049, .062))
