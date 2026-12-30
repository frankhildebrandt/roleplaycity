"""Rear wing. The open front mates with the shop's existing brick wall."""

import room_finishes as finish
import surfaces
from examples.cladding import open_box
from finishes import grain
from model import BLUE, BRASS, CREAM, FOAM, GOLD, NAVY, OAK, SEA, WHITE


def partition(m, side, suffix):
    """Leave a 1.24 m opening between the jambs and a clear pocket beside it."""
    x = side * 1.48
    for y, depth in ((.585, 1.17), (3.505, 1.99)):
        m.add(CREAM, open_box((.2, depth, 3.04), "-z"), (x, y, 1.52))
        m.box(BLUE, (side * 1.38, y, .545), (.021, depth - .02, 1.078), "detail")
        m.box(OAK, (side * 1.38, y, 1.094), (.032, depth - .04, .041), "detail")
    m.solid("vorn" + suffix, (side * 1.43, .623, 1.52), (.33, 1.194, 3.04))
    m.solid("hinten" + suffix, (side * 1.43, 3.48, 1.52), (.33, 2.04, 3.04))
    for y, depth, part in ((.603, 1.028, "kurz"), (3.53, 1.94, "lang")):
        finish_name, h = ("paneel", 1.09) if side < 0 else (part, 1.32)
        m.print(finish_name, (side * 1.584, y, h / 2), depth, h, "detail", (0, 0, side * 90))
        m.box(NAVY, (side * 1.587, y, .064), (.035, depth - .008, .116), "detail")
        m.box(OAK if side < 0 else SEA, (side * 1.587, y, h), (.033, depth - .008, .044), "detail")
    for y in (1.17, 2.51):
        m.add(NAVY, open_box((.24, .10, 2.326), "-z"), (x, y, 1.163))
        m.box("jamb", (x, y, 1.159), (.245, .066, 2.302), "detail")
        m.box(NAVY, (side * 1.338, y, 1.166), (.058, .096, 2.324))
    m.box(CREAM, (x, 1.84, 2.68), (.2, 1.34, .72))
    m.box(BLUE, (x, 1.84, 2.36), (.258, 1.444, .10))
    m.solid("sturz" + suffix, (x, 1.84, 2.675), (.25, 1.24, .73))
    m.box(NAVY, (1.29 * side, 2.54, 2.465), (.196, 2.956, .12), "detail")
    m.box(BRASS, (1.187 * side, 2.54, 2.467), (.022, 2.874, .036), "fine")
    for y in (1.14, 2.49, 3.94):
        m.disc(GOLD, (side * 1.17, y, 2.465), .023, .017, "fine", "x", 8)


def window(m, side):
    """Ribbed glass and a raised sill over the sanitary fixtures."""
    x = 3.43 * side
    z, height = (1.84, 1.24) if side < 0 else (2.16, .69)
    for sign, wall in ((-1, 4.5), (1, 4.72)):
        turn = (0, 0, 180 if sign > 0 else 0)
        panel = 2.16, height
        frame = open_box((2.33, .054, height + .14), window=panel)
        m.add(NAVY, frame, (x, wall + sign * .022, z), turn=turn)
        m.facing("glas", NAVY, (x, wall + sign * .049, z), *panel, turn)
        for dx in (-1.09, -.36, .36, 1.09):
            m.box(CREAM, (x + dx, wall + sign * .064, z), (.065, .065, height + .066), "detail")
        for h in (z + height / 2, z - height / 2, z + height * .21):
            m.box(WHITE, (x, wall + sign * .058, h), (2.24, .064, .052), "detail")
        m.box(OAK if sign < 0 else CREAM, (x, wall + sign * .104, z - height / 2 - .043),
              (2.42, .24, .082), "detail")
        for dx in (-.91, .91):
            m.box(BLUE, (x + dx, wall + sign * .08, z - height / 2 - .133), (.08, .123, .104), "fine")


def lining(m, side):
    """Cover the original exterior plinth without altering the stand-alone shop."""
    turn = (0, 0, -side * 90)
    x = side * 3.39
    name = "paneel" if side < 0 else "kacheln"
    h = 1.09 if side < 0 else 1.32
    m.add(CREAM, open_box((3.62, .076, 3.04), "-z"), (x, .051, 1.52))
    m.print(name, (x, .094, h / 2), 3.62, h, "detail", (0, 0, 180))
    m.print(name, (x, 4.494, h / 2), 3.62, h, "detail")
    m.print(name, (side * 5.194, 2.295, h / 2), 4.41, h, "detail", turn)
    for z, colour, height in ((.063, NAVY, .118), (h, OAK if side < 0 else SEA, .044)):
        for y in (.099, 4.49):
            m.box(colour, (x, y, z), (3.63, .055, height), "detail")
        m.box(colour, (side * 5.194, 2.29, z), (.047, 4.416, height), "detail")
    window(m, side)


def shell(m, side, suffix):
    """Keep the inside edge of the yard exit on its jamb, clear of brick and plinth."""
    x = side * 3.16
    outward = "+x" if side > 0 else "-x"
    m.add(CREAM, open_box((4.48, .22, 3.04), "-x", "+x", "+y", "-z"), (x, 4.61, 1.52))
    m.facing("stein", CREAM, (x, 4.72, 1.52), 4.48, 3.04, (0, 0, 180))
    m.add(CREAM, open_box((.2, 4.5, 3.04), outward, "-z"), (side * 5.3, 2.25, 1.52))
    m.facing("stein", CREAM, (side * 5.4, 2.36, 1.52), 4.72, 3.04, (0, 0, 90 * side))
    m.solid("hof" + suffix, (x, 4.61, 1.52), (4.48, .29, 3.04))
    m.solid("wand" + suffix, (side * 5.3, 2.263, 1.52), (.245, 4.474, 3.04))
    m.solid("anschluss" + suffix, (side * 3.39, .061, 1.52), (3.62, .071, 3.04))
    m.box(NAVY, (side * 1.013, 4.61, 1.232), (.186, .355, 2.456))
    m.box(BLUE, (side * 3.28, 4.753, .174), (4.348, .081, .336), "detail")
    m.box(BLUE, (side * 5.426, 2.36, .174), (.082, 4.705, .336), "detail")
    m.disc(BLUE, (side * 5.13, 4.845, 1.55), .069, 3.056, "fine", sides=20)
    m.disc(BLUE, (side * 5.13, 4.845, 1.55), .069, 3.056, "mid", sides=10)
    for z in (.35, 1.69, 2.97):
        m.disc(BRASS, (side * 5.13, 4.845, z), .079, .062, "fine", sides=20)
        m.box(BRASS, (side * 5.13, 4.747, z), (.045, .081, .035), "fine")
    lining(m, side)
    partition(m, side, suffix)


def annex(m):
    m.paint("jamb", grain(OAK, vertical=True))
    m.paint("stein", surfaces.brick().crop((0, 0, 474, 312)))
    m.paint("paneel", surfaces.panels().crop((0, 0, 400, 112)))
    m.paint("glas", finish.glass())
    m.paint("holz", finish.oak())
    m.paint("flur", finish.tiles(9, 15))
    m.paint("boden", finish.tiles(12, 15))
    m.paint("kacheln", finish.tiles(16, 5, wall=True))
    m.paint("kurz", finish.tiles(4, 5, wall=True))
    m.paint("lang", finish.tiles(7, 5, wall=True))
    m.add(CREAM, open_box((10.812, 4.736, .074), "+z"), (0, 2.358, -.027))
    for name, x, width in (("holz", -3.443, 3.926), ("flur", 0, 2.96), ("boden", 3.443, 3.926)):
        m.print(name, (x, 2.358, .01), width, 4.736, "detail", (-90, 0, 0))
    m.print(CREAM, (0, 2.358, .01), 10.812, 4.736, "far", (-90, 0, 0))
    for side, suffix in ((-1, "_w"), (1, "_o")):
        m.box(BRASS, (side * 1.48, 1.84, .011), (.26, 1.26, .012), "detail")
        shell(m, side, suffix)
    m.box(BLUE, (0, 4.61, 2.72), (1.84, .22, .64))
    m.box(NAVY, (0, 4.61, 2.42), (2.29, .367, .172))
    m.box(OAK, (0, 4.61, 2.353), (2.21, .395, .048), "detail")
    m.solid("sturz_hof", (0, 4.61, 2.685), (1.84, .37, .71))
    m.box(WHITE, (0, 2.36, 3.07), (10.8, 4.72, .06))
    m.solid("decke", (0, 2.3955, 3.095), (10.8, 4.649, .11))
    m.box(NAVY, (0, 2.51, 3.16), (11.27, 5.02, .12))
    m.box(GOLD, (0, 2.51, 3.158), (11.305, 5.056, .036), "detail")
    m.box(SEA, (0, 2.51, 3.251), (11.298, 5.02, .062))
    for i in range(-10, 11):
        m.box(FOAM, (i * .549, 2.51, 3.3), (.035, 4.996, .045), "fine")
