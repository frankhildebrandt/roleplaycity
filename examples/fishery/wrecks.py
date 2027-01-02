"""Kielbruch. Three different states of decay and a lean-to sewn from scraps of sail."""

from functools import lru_cache
from math import pi, sin

from PIL import Image, ImageDraw, ImageOps

from examples.hearth import firebox
from dock import BRASS, GLASS, IRON, OAK, RUST, SEA, TAR, TEAL, ZINC
from examples.gaengeviertel.surfaces import boards, driftwood
from hulls import shell, tilt
from paint import lettering, weather

GREY, RAIL, FLAX = "#76746B", "#503B31", "#CCAB7E"
OXIDE, WASH, PINE = "#8B3F29", "#D2C7A7", "#A7774D"


@lru_cache
def peeling():
    planks = driftwood().convert("L")
    return ImageOps.colorize(planks, RAIL, FLAX, OXIDE, 41, 176, 88).quantize(32, method=Image.Quantize.MEDIANCUT)


@lru_cache
def stern():
    image = Image.new("RGB", (432, 134), TEAL)
    d = ImageDraw.Draw(image)
    d.rectangle((6, 6, 425, 127), outline=WASH, width=3)
    lettering(d, 216, 45, "LEEWIND", 52, WASH)
    lettering(d, 216, 98, "W H   0 4", 29, FLAX)
    return weather(image)


def cutter(m):
    """The old wheelhouse lists with the hull, even the boom and the broken stay."""
    stations = [(-5.42, 1.53, 2.26), (-3.61, 2.093, 2.102), (-1.18, 2.228, 2.046),
                (1.09, 2.22, 2.07), (3.28, 1.92, 2.281), (5.24, 1.05, 2.637), (6.51, .069, 3.09)]
    planks = [(TAR, (0, .28), (.41, .823)), (peeling if m.near else OXIDE, (.41, .823), (.716, .941)),
              (RUST, (.716, .941), (.853, .987)), (WASH, (.853, .987), (1, 1))]
    shell(m, stations, planks, RAIL, OAK, {(-1, 1, 2), (-1, 4, 1), (1, 3, 2)})
    m.box(SEA, (0, -2.183, 2.655), (2.766, 3.166, 1.143))
    m.box(GLASS, (0, -2.16, 3.702), (2.634, 3.121, .969))
    m.box(RAIL, (0, -2.138, 4.261), (3.108, 3.475, .172))
    m.box(TEAL, (0, -2.13, 4.389), (2.941, 3.32, .089))
    m.beam(PINE, (0, .44, 2.051), (-.219, .644, 8.277), .177)
    m.beam(RAIL, (-2.048, .542, 6.831), (2.451, .537, 6.376), .123)
    m.face(OXIDE, (-.19, .628, 8.193), (.941, .66, 7.955), (-.159, .623, 7.622))
    m.face(OXIDE, (-.159, .623, 7.622), (.941, .66, 7.955), (1.317, .777, 7.516))
    if m.near:
        m.panel(stern, (0, -5.438, 1.324), 1.922, .596)
        m.beam(PINE, (-1.65, 3.28, 1.078), (-1.461, 3.846, 1.184), .101, .132)
        m.beam(RAIL, (-.968, 5.242, 1.581), (-1.279, 4.494, 1.425), .119, .163)
        m.beam(GREY, (0, 6.439, 3.068), (-.219, .644, 8.277), .039)
        m.disc(IRON, (.631, -3.159, 4.94), .208, 1.147, sides=10)
        m.disc(OXIDE, (.631, -3.159, 5.518), .262, .12, sides=10)
        for side in (-1, 1):
            m.panel(driftwood, (side*1.392, -2.184, 2.657), 3.131, 1.102, (0, 0, side*90))
            m.beam(TAR, (2.163*side, -1.18, 2.088), (-.218, .644, 8.239), .042)
            m.beam(TAR, (1.525*side, -5.375, 2.266), (-.218, .644, 8.239), .038)
            for i, y in enumerate((-3.68, -2.702, -1.669, -.647)):
                m.box(WASH, (side*1.307, y, 3.702), (.11, .129, .994))
                m.box(WASH, (i*.842-1.263, -2.162+side*1.54, 3.702), (.107, .103, .984))
            for a, b in zip(stations, stations[1:]):
                y, x, h = a
                v, u, z = b
                m.beam(GREY, (side*.954*x, y, h*.758), (side*.954*u, v, z*.758), .064)
        m.panel(driftwood, (0, -.579, 2.659), 2.747, 1.087, (0, 0, 180))
        m.beam(RAIL, (.54, -.544, 3.222), (-1.23, -.539, 4.101), .054, .216)
    if m.fine:
        for i in range(7):
            m.box(FLAX if i % 2 else OAK, (-.536+i*.154, 5.17, 2.695),
                  (.131, .846, .075), turn=(9, 0, 0))
        m.beam(RAIL, (1.341, -3.462, 4.074), (1.344, -1.835, 3.264), .093, .182)
    tilt(m, pitch=-3, roll=24, rise=-.084)
    m.solid("stern", (.729, -3.971, 1.701), (3.98, 3.022, 3.551))
    m.solid("centre", (.739, -.176, 1.455), (4.288, 4.707, 3.113))
    m.solid("bow", (.814, 3.222, 1.177), (3.661, 2.182, 2.687))
    m.solid("stem", (.978, 5.164, 1.047), (2.016, 1.956, 2.354))
    m.solid("cabin", (1.373, -2.105, 3.069), (2.862, 3.249, 2.213))


def ribs(m):
    stations = [(-5.19, 1.052, 1.79), (-3.753, 1.626, 1.53), (-2.114, 1.851, 1.445),
                (-.704, 1.92, 1.414), (1.067, 1.849, 1.449), (2.601, 1.49, 1.571),
                (4.014, .87, 1.83), (5.195, .066, 2.225)]
    m.beam(RAIL, (0, -5.195, .012), (0, 5.181, .016), .226)
    for side in (-1, 1):
        for i, (y, x, h) in enumerate(stations):
            knee = (.713*side*x, y, h*.31)
            end = (x*side, y, h*(.75 if (i, side) in ((1, 1), (3, -1)) else 1))
            if m.near:
                m.beam(TAR, (0, y, 0), knee, .155, .178)
                m.beam(RAIL, knee, end, .163, .195)
            else:
                m.beam(TAR, (0, y, 0), end, .172)
            if not i:
                continue
            v, u, z = stations[i-1]
            m.face(TEAL, (0, v, 0), (0, y, 0), knee, (.713*side*u, v, z*.31))
            if side == 1 or i in (1, 2, 5, 6, 7):
                m.beam(SEA, (side*.925*u, v, z*.795), (side*.925*x, y, h*.795), .116, .269)
                if m.near and i != 5:
                    m.beam(GREY, (side*u, v, z), (side*x, y, h), .111, .126)
            if m.fine and (side == 1 or i % 2 == 0):
                m.beam(OAK, (side*.841*u, v, z*.605), (side*.841*x, y, h*.605), .126, .177)
    m.beam(TAR, (0, 5.16, .01), (0, 5.17, 2.224), .187)
    if m.fine:
        for i in range(10):
            m.box(PINE if i % 3 else OAK, (-.163, -2.795+i*.47, .367),
                  (2.358, .274, .062), turn=(0, 4, (i % 3-1)*6))
    tilt(m, pitch=3, roll=-28, rise=.071)
    m.solid("aft", (-.556, -3.727, .686), (2.712, 2.98, 1.696))
    m.solid("middle", (-.593, -.116, .781), (3.381, 4.342, 2.173))
    m.solid("stem", (-.711, 3.319, 1.108), (2.208, 2.686, 2.348))


def capsized(m):
    stations = [(-3.52, .69, .88), (-2.603, 1.084, .791), (-.242, 1.278, .763),
                (1.915, 1.098, .873), (3.64, .035, 1.14)]
    planks = [(TEAL, (0, .246), (.46, .842)), (ZINC, (.46, .842), (.78, .955)),
              (WASH, (.78, .955), (1, 1))]
    shell(m, stations, planks, OAK)
    m.beam(RAIL, (0, -3.548, 0), (0, 3.666, 0), .164)
    if m.near:
        for s in (-1, 1):
            m.beam(SEA, (s*.748, -2.62, .279), (s*.739, 2.18, .273), .095)
            if m.fine:
                for i in range(8):
                    m.box(TAR, (s*.558, -2.39+i*.626, .162), (.29, .181, .046), turn=(0, -15*s, 0))
    tilt(m, pitch=2, roll=155, rise=.82)
    m.solid("dinghy", (.29, -.081, .492), (2.168, 6.511, 1.018))


def shelter(m):
    """Tarpaulins sag along the salvaged ridge pole. A slot in the back opens onto the bay."""
    m.block("rear", RAIL, (0, 5.614, .617), (5.684, .146, 1.254))
    m.block("lintel", RAIL, (0, 5.614, 2.375), (5.684, .146, .395))
    m.solid("sail", (0, 2.806, 2.742), (6.138, 6.096, .172))
    m.box(OAK, (0, 2.813, -.038), (5.754, 5.728, .111))
    if m.near:
        m.panel(boards, (0, 2.811, .022), 5.742, 5.743, (-90, 0, 0), (2, 4))
        m.panel(driftwood, (0, 5.528, .621), 5.671, 1.219, tiles=(2.51, 1))
    for side in (-1, 1):
        x = side*2.822
        for y in (.127, 5.595):
            m.block(f"post{side}_{y}", TAR, (x, y, 1.377), (.173, .176, 2.821))
            m.beam(RAIL, (x, y, 2.571), (0, y, 3.804), .135)
        m.beam(TAR, (x, -.226, 2.577), (x, 5.942, 2.577), .133)
        m.block(f"side{side}", TEAL, (x, 4.127, 1.306), (.129, 2.894, 2.612))
        if m.near:
            m.panel(driftwood, (x-side*.079, 4.139, 1.306), 2.867, 2.536, (0, 0, -90*side), (1.1, 1.9))
            m.beam(TAR, (x, 1.212, 2.591), (x, .131, 1.451), .124)
            m.box(IRON, (x, .13, 1.438), (.205, .219, .141))
            m.rail(FLAX, [(x, -.093, 2.536), (side*3.214, .622, 1.171), (side*3.518, 1.462, .089)], .024)
            m.box(RAIL, (side*3.514, 1.457, .244), (.152, .136, .562))
        if m.fine:
            for i in range(5):
                m.box(FLAX, (x, .127, 2.273+i*.057), (.208, .216, .043))
    m.beam(TAR, (0, -.514, 3.754), (0, 6.164, 3.754), .181)
    m.box(RAIL, (0, .05, 2.701), (5.729, .143, .143))
    m.box(RAIL, (0, 5.629, 1.734), (.131, .217, 1.024))
    tarpaulin(m)


def tarpaulin(m):
    """All strips share the same seam points, even at the channel where rainwater collects."""
    def vertex(x, i):
        y = -.472+6.6*i/rows
        h = 3.849-.427*abs(x) - .172*sin(i*pi/rows) - .119*abs(sin(x*1.087))
        return x, y, h

    rows = (8, 4, 2)[m.lod]
    panels = (8, 6, 4)[m.lod]
    for i in range(rows):
        for j in range(panels):
            a, b = -3.18+j*6.36/panels, -3.18+(j+1)*6.36/panels
            color = WASH if a < 0 else RUST
            if (i, j) in ((1, 1), (rows-2, panels-1)):
                color = SEA
            m.face(color, vertex(a, i), vertex(a, i+1), vertex(b, i+1), vertex(b, i))
            if m.fine and j % 2 == 0:
                m.beam(FLAX, vertex(a, i), vertex(a, i+1), .019)
    if m.near:
        for i in range(2):
            m.beam(FLAX, (-.83+1.66*i, -.073, 3.457), (-.83+1.66*i, -.075, 2.911), .026)


def heater(m):
    m.solid("stove", (0, 0, .573), (.689, .693, 1.146))
    m.disc(OXIDE, (0, 0, .573), .348, 1.146, sides=20)
    m.disc(IRON, (0, 0, 1.156), .366, .042, sides=20)
    firebox(m, TAR, (0, -.34, .545), (.329, .053, .304), (.302, .28), inset=.016)
    if m.near:
        for h in (.081, .325, .839, 1.083):
            m.disc(IRON, (0, 0, h), .366, .064, sides=18)
        for i in (-1, 0, 1):
            m.box(TAR, (i*.102, -.371, .545), (.027, .035, .343))
        m.disc(IRON, (0, 0, 1.303), .224, .254, sides=14)
        m.disc(ZINC, (0, 0, 1.446), .24, .047, sides=14)
        m.disc(TAR, (0, 0, 1.501), .067, .092, sides=10)
        if m.fine:
            for side in (-1, 1):
                m.box(TAR, (side*.235, 0, 1.347), (.173, .096, .049), .012)
            m.disc(BRASS, (.218, -.317, .624), .037, .127, "+y", 12)
