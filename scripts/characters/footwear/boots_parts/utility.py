"""Moulded rubber, safety leather, hiking gear and tall lace-up boots."""

from math import cos

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD

from .lacing import lace
from .shaft import Shaft
from .trim import buckle, quarter, tab, toe_cap, treads


def rain(s):
    s.sole(height=21, width=1.05, rim=ACCENT)
    s.upper(collar=99, throat=123, toe=46)
    boot = Shaft(s, [(118, 5), (140, 8), (173, 10), (215, 11), (260, 10),
                     (310, 9), (327, 10), (340, 12)])
    quarter(s, SHADE, [(5, 0, 20), (12, 0, 29), (32, 0, 32), (61, 0, 26),
                       (94, 0, 13), (132, 0, 9), (166, 0, 11), (195, 0, 15), (218, 0, 22)])
    toe_cap(s, 217, SHADE)
    boot.band(LIGHT, (302, 1), (307, 1))
    boot.band(ACCENT, (313, 0), (316, 3), (337, 4), (340, 0))
    boot.panel(SHADE, [(y, 170, 190) for y in boot.levels[:-1]], 3)
    boot.panel(ACCENT, [(216, 87, 93), (224, 67, 113), (266, 62, 118), (277, 86, 94)], 7, 2.2)
    for path in ([(263, 90), (257, 96), (251, 90), (257, 84), (263, 90)],
                 [(251, 90), (229, 90)], [(246, 78), (246, 102)],
                 [(239, 74), (232, 80), (229, 90), (232, 100), (239, 106)]):
        s.tube(LIGHT, [boot.at(y, a, 3.4) for y, a in path], 1.9, 5)
    s.box(SHADE, (1, 38, 0), (43, 9, 14))
    treads(s, (24, 53, 141, 168, 195, 222), 9)


def safety(s):
    s.sole(height=24, heel=11, width=1.07, style="block", role=SOLE, rim=GUM)
    s.upper(collar=105, throat=118, toe=52)
    boot = Shaft(s, [(118, 3), (130, 7), (141, 8), (149, 5)])
    boot.band(LINING, (124, 0), (129, 5), (141, 6), (148, 1))
    toe_cap(s, 191)
    quarter(s, SHADE, [(7, 0, 20), (18, 0, 36), (40, 0, 39), (73, 0, 24), (94, 0, 2)])
    quarter(s, ACCENT, [(43, 6, 12), (78, 20, 33), (105, 35, 51), (120, 45, 59)], 3.4)
    quarter(s, LIGHT, [(60, 16, 20), (85, 27, 31), (107, 40, 44)], 4.6)
    lace(boot, (173, 153, 133), (111, 130), THREAD, GOLD)
    treads(s, (23, 49, 74, 133, 161, 188, 215, 242), 14)


def hiking(s):
    s.sole(height=28, width=1.08, rim=LIGHT)
    s.upper(collar=107, throat=122, toe=43, role=SHADE)
    boot = Shaft(s, [(122, 5), (139, 7), (147, 6), (160, 10), (174, 9), (181, 6)],
                 crown=lambda a: 12 * cos(a))
    boot.band(ACCENT, (146, 0), (151, 3), (161, 3), (166, 0))
    boot.band(LINING, (167, 0), (173, 3), (181, 0))
    toe_cap(s, 224)
    quarter(s, MAIN, [(5, 1, 23), (22, 1, 56), (58, 1, 60), (89, 1, 39),
                      (121, 1, 19), (153, 1, 33), (174, 1, 26), (203, 1, 13), (225, 1, 19)])
    quarter(s, ACCENT, [(42, 17, 26), (62, 3, 35), (77, 0, 16), (87, 0, 18),
                        (114, 28, 48), (128, 45, 53)], 3.4)
    quarter(s, ACCENT, [(104, 0, 3), (127, 0, 25), (145, 22, 42), (157, 36, 39)], 3.4)
    lace(boot, (188, 166, 145), (117, 139, 161), ACCENT, METAL)
    tab(boot, 180)
    treads(s, (25, 55, 96, 142, 174, 206, 237), 15)


def combat(s):
    s.sole(height=30, heel=12, width=1.04, style="block", rim=SOLE)
    s.upper(collar=110, throat=120, toe=47)
    boot = Shaft(s, [(125, 3), (144, 2), (165, 4), (188, 5), (213, 6), (246, 6)])
    toe_cap(s, 199, SHADE)
    treads(s, (22, 46, 70, 97, 134, 159, 184, 209, 234), 17, SHADE)
    quarter(s, SHADE, [(6, 2, 22), (14, 2, 44), (31, 2, 52), (66, 2, 40),
                       (90, 2, 23), (111, 2, 4)])
    boot.panel(SHADE, [(y, 162, 198) for y in boot.levels], 5)
    for side in (-1, 1):
        welt = (10, 25, 43, 61, 80, 105, 127, 150, 169, 190, 213, 230, 249)
        s.grid(ACCENT, [[(s.edge(z, side) + side, s.bed(z) - h, z) for z in welt]
                        for h in (4, 6.5)])
        boot.panel(ACCENT, [(y, side * a, side * (a + 9)) for y, a in
                           ((110, 108), (144, 95), (165, 70), (188, 62), (230, 60))], 2)
    lace(boot, (167, 152, 137), (116, 135, 154, 173, 192, 211))
    buckle(boot, 229)
    tab(boot, 180, SHADE)
