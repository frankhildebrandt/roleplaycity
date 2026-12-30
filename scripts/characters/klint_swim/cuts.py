"""Klint swim patterns in stock order: sport, retro, beach, pool, runway. Dimensions in mm."""

from swimwear.cuts import Cut


def top(style, front, back, inside, outside, drop, sleeve=0):
    return Cut(style, front, back, inside, outside, drop, 70, -68, -148, sleeve)


def bottom(style, rise, side, inner):
    return Cut(style, 31, 58, 81, 163, 280, rise, side, inner)


TOPS = (
    top("racer", 15, 9, 77, 157, 265),
    top("brief", 46, 74, 91, 147, 283),
    top("boxer", 23, 11, 89, 0, 366, 0.52),
    top("board", 37, 19, 84, 138, 350),
    top("guard", -4, -11, 77, 0, 359, 1.68),
    top("tank", 39, 68, 87, 124, 273),
    top("square", 43, 62, 89, 148, 264),
    top("race", 22, 16, 86, 148, 265),

    top("triangle", 153, 145, 76, 104, 233),
    top("bandeau", 72, 92, 0, 0, 253),
    top("square", 79, 118, 101, 133, 239),
    top("retro", 73, 132, 85, 115, 251),
    top("tank", 68, 123, 94, 120, 369),
    top("laced", 78, 104, 94, 132, 244),
    top("slim", 82, 103, 0, 0, 215),
    top("pool", 75, 156, 95, 140, 271),

    top("triangle", 171, 152, 80, 103, 223),
    top("bandeau", 65, 112, 0, 0, 235),
    top("laced", 86, 136, 104, 126, 234),
    top("string", 161, 167, 79, 98, 203),
    top("board", 67, 83, 101, 160, 350),
    top("guard", -8, -15, 75, 0, 362, 1.21),
    top("tank", 79, 151, 110, 135, 381),
    top("bias", 19, 52, 94, 136, 244),

    top("bandeau", 81, 122, 0, 0, 242),
    top("square", 62, 111, 97, 147, 285),
    top("racer", 44, 13, 87, 150, 233),
    top("retro", 62, 95, 81, 121, 232),
    top("brief", 18, 30, 78, 150, 283),
    top("boxer", 13, 0, 78, 0, 272, 0.71),
    top("string", 171, 151, 77, 101, 196),
    top("tank", 59, 88, 98, 140, 298),

    top("laced", 82, 145, 109, 133, 265),
    top("triangle", 158, 158, 85, 113, 211),
    top("slim", 93, 120, 0, 0, 200),
    top("board", 26, 48, 77, 158, 350),
    top("guard", -8, -18, 72, 0, 281, 1.84),
    top("tank", 83, 175, 103, 123, 269),
    top("racer", 34, 20, 92, 131, 275),
    top("bias", 51, 24, 76, 142, 288),
)

BOTTOMS = (
    bottom("guard", 85, -217, -240),
    bottom("brief", 66, -13, -138),
    bottom("race", 91, -225, -249),
    bottom("race", 110, -348, -360),
    bottom("racer", 77, -95, -163),
    bottom("guard", 55, -281, -307),
    bottom("board", 93, -399, -408),
    bottom("boxer", 92, -257, -267),

    bottom("square", 130, -17, -139),
    bottom("retro", 119, -81, -165),
    bottom("boxer", 127, -119, -147),
    bottom("bandeau", 78, -139, -168),
    bottom("triangle", 82, 24, -133),
    bottom("brief", 92, -67, -153),
    bottom("laced", 86, -9, -140),
    bottom("board", 113, -248, -261),

    bottom("slim", 66, 14, -140),
    bottom("string", 83, 42, -130),
    bottom("tank", 74, -56, -156),
    bottom("board", 77, -381, -398),
    bottom("guard", 67, -189, -227),
    bottom("board", 104, -303, -342),
    bottom("boxer", 64, -164, -197),
    bottom("board", 89, -222, -234),

    bottom("brief", 54, -78, -159),
    bottom("race", 73, -216, -233),
    bottom("race", 82, -394, -402),
    bottom("retro", 106, -113, -161),
    bottom("brief", 77, 3, -137),
    bottom("tank", 97, -31, -148),
    bottom("square", 130, -56, -157),
    bottom("laced", 72, -39, -144),

    bottom("slim", 81, 36, -133),
    bottom("string", 74, 49, -132),
    bottom("racer", 111, -136, -175),
    bottom("boxer", 78, -228, -238),
    bottom("board", 100, -346, -388),
    bottom("guard", 104, -323, -344),
    bottom("retro", 100, -73, -150),
    bottom("guard", 76, -143, -189),
)

SUITS = (
    Cut("race", 9, 2, 77, 152, 0, 0, -346, -352),
    Cut("shorty", -8, -15, 75, 0, 0, 0, -249, -265, 0.58),
    Cut("surf", -5, -12, 78, 0, 0, 0, 0, 0, 1.81),
    Cut("racer", 29, 11, 86, 140, 0, 0, -103, -166),

    Cut("retro", 63, 122, 84, 115, 0, 0, -71, -148),
    Cut("pool", 74, 220, 100, 138, 0, 0, -21, -152),
    Cut("bias", 22, 44, 95, 141, 0, 0, -48, -142),
    Cut("shorty", -6, -13, 78, 0, 0, 0, -167, -194, 1.36),

    Cut("pool", 89, 253, 103, 124, 0, 0, 19, -136),
    Cut("square", 76, 110, 100, 145, 0, 0, -65, -161),
    Cut("bias", 43, 65, 81, 127, 0, 0, 11, -137),
    Cut("surf", -10, -16, 75, 0, 0, 0, 0, 0, 0.91),

    Cut("pool", 63, 154, 90, 119, 0, 0, 1, -143),
    Cut("race", 32, 21, 86, 142, 0, 0, -212, -226),
    Cut("bias", 25, 30, 90, 141, 0, 0, -85, -152),
    Cut("retro", 78, 104, 89, 124, 0, 0, -8, -139),

    Cut("bias", 57, 48, 73, 135, 0, 0, 28, -133),
    Cut("shorty", -5, -12, 80, 0, 0, 0, -371, -382, 0.45),
    Cut("surf", -7, -13, 76, 0, 0, 0, 0, 0, 1.64),
    Cut("square", 86, 132, 108, 139, 0, 0, 5, -143),
)
