"""Service shirts with tool loops, covered fastenings and utility pockets."""

from hansekontor import bar, work
from hansekontor.collars import leaf, upright
from hansekontor.details import placket, pocket, zip_pull
from hansekontor.pattern import Shirt
from needlework import FACING
from tops.cuts import Cut
from underwear.panels import BAND, STITCH
from underwear.shifts import INSERT, WAFFLE

from .tailor import flank, raglan, yoke
from .trim import fasten, ring


def yard(front, back):
    pocket(front, -74, 287, 85, 88, flap=14)
    for x in (-1, 1):
        back.tape([(x * 108, 48), (x * 66, 207), (x * 109, 353)], 23, BAND, 4)


def garage(front, back):
    leaf(front, back, 7, 64, 69)
    zip_pull(front, [(0, 68), (0, 417)], 21)
    for x in (-79, 79):
        pocket(front, x, 113, 90, 87, flap=8)
    ring(front, 91, 225, 11)
    front.tape([(-102, 122), (-102, 186)], 11, STITCH, 5)


def nets(front, back):
    upright(front, 41, rolled=True)
    front.placket(0, 23, 148, 3)
    front.pocket(0, 208, 198, 139, False)
    ring(front, 79, 231, 10)


def depot(front, back):
    leaf(front, back, 1, 73, 51)
    placket(front, 55, 410, 6)
    pocket(front, -81, 117, 80, 84, flap=8)
    for side in (-1, 1):
        front.tape([(side * 123, 17), (side * 72, 32)], 22, BAND, 4)
        front.stud(side * 79, 30, 6, 6)
    front.tape([(45, 122), (108, 122)], 16, FACING, 4)


def radio(front, back):
    upright(front, 35)
    zip_pull(front, [(0, 26), (0, 397)], 24)
    pocket(front, 85, 119, 68, 109, flap=20)
    front.tape([(-104, 96), (-103, 169), (-62, 169), (-60, 96)], 12, BAND, 5)
    ring(front, -82, 171, 13)
    zip_pull(front, [(-108, 256), (-30, 256)])


def scrub(front, back):
    for x in (-74, 74):
        pocket(front, x, 244, 99, 111, slope=10)
    pocket(front, -88, 98, 56, 76)
    front.tape([(-79, 101), (-79, 171)], 2, STITCH, 5)


def field(front, back):
    leaf(front, back, 21, 60, 71, rise=19)
    placket(front, 81, 152, 2)
    for panel in (front, back):
        for x in (-1, 1):
            panel.tape([(108 * x, 15), (88 * x, 203)], 32, STITCH, 4)
            panel.tape([(108 * x, 15), (88 * x, 203)], 17, BAND, 5)


def steel(front, back):
    upright(front, 22)
    placket(front, 34, 416, 0, width=36, role=BAND)
    fasten(front, 0, 63, 319, 5, 6)
    pocket(front, 81, 104, 71, 111, slope=14)
    for y in (138, 175, 212):
        front.tape([(-104, y), (-50, y)], 14, FACING, 5)


def chalk(front, back):
    front.tape([(0, 108), (51, 157), (51, 411)], 21, BAND, 4)
    fasten(front, 51, 175, 365, 4)
    pocket(front, -53, 174, 122, 102, slope=-19)
    for x in (-81, -62, -43):
        front.tape([(x, 184), (x, 257)], 3, STITCH, 5)


def cargo(front, back):
    leaf(front, back, 35, 83, 91)
    zip_pull(front, [(0, 108), (0, 206)])
    front.welts(243, 99)
    pocket(back, 0, 195, 190, 138, flap=22)


SHIRTS = {
    183: Shirt(Cut("crew", 465, 22, 8, 84, 0, .74, 17, 15, 11), 24, 21, yard, raglan(102, .52, INSERT)),
    184: Shirt(Cut("shirt", 466, 54, -13, 79, 0, 1.36, 16, 8, 13), 36, 15, garage, bar.rolled),
    185: Shirt(Cut("fisher", 472, -9, -23, 78, 0, 1.79, 19, 9, 21), 53, 23, nets, yoke(113, .32), 13),
    186: Shirt(Cut("shirt", 458, 49, -19, 74, 0, .69, 10, 4, 9), 34, 12, depot, yoke(89, .11, INSERT)),
    187: Shirt(Cut("crew", 451, -8, -16, 75, 0, 1.66, 12, 4, 17), 41, 12, radio, flank(149, 122, 135, WAFFLE)),
    188: Shirt(Cut("jersey", 465, 76, 11, 89, 0, .56, 13, 19, 14), 11, 18, scrub, flank(154, 134, 152)),
    189: Shirt(Cut("polo", 459, 73, -9, 79, 0, .83, 12, 8, 14), 27, 16, field, work.warning),
    190: Shirt(Cut("crew", 462, -9, -17, 74, 0, 1.81, 16, 7, 9), 57, 14, steel, work.yoke, 11),
    191: Shirt(Cut("vneck", 473, 99, -3, 92, 0, 1.19, 13, 14, 11), 43, 21, chalk, bar.rolled),
    192: Shirt(Cut("lapel", 462, 101, -11, 89, 0, 1.72, 19, 8, 26), 54, 24, cargo, work.racing, 14),
}
