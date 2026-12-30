"""An empty ground-floor bay. The street supplies the working door and the upper storeys."""

from math import atan, cos, degrees, hypot, pi, sin

from oberflaechen import butt, mosaic, planks, tiles, timber


def floor(k):
    """Set the mosaic between the planks. Their joints are painted, because real gaps would break up into dots."""
    k.texture("holz", planks())
    k.texture("stoss", butt())
    k.texture("fliesen", mosaic())
    k.block("nuss", (0, 5.5, -0.039), (12.78, 11.25, 0.05))
    for j in range(32):
        y = 0.02 + (j + 0.5) * 0.34
        turn = (-90, 0, 180 * (j % 2))
        if j >= 21:
            k.print("holz", (0, y, 0.008), 12.35, 0.34, turn=turn, tiles=(3, 1))
        for sign in (-1, 1):
            if j < 21:
                k.print("holz", (sign * 3.7875, y, 0.008), 4.775, 0.34, turn=turn)
            x = sign * (2.45 + (j * 17 % 11) * 0.29)
            k.print("stoss", (x, y, 0.010), 0.08, 0.34, turn=turn, group="fine")
    k.print("fliesen", (0, 3.58, 0.008), 2.8, 7.16, turn=(-90, 0, 0), tiles=(3, 8))
    for side in (-1, 1):
        for x, w, colour in ((1.42, 0.05, "nuss"), (1.46, 0.018, "messing"), (1.52, 0.083, "tanne")):
            k.block(colour, (side * x, 3.58, 0.01), (w, 7.16, 0.012), group="near")


def walls(k):
    k.texture("keramik", tiles())
    k.block("putz", (0, 11, 2), (12.8, 0.28, 4))
    k.solid("rueckwand", (0, 11, 2), (12.8, 0.28, 4))
    k.print("keramik", (1.1, 10.856, 1.99), 9, 3.8, tiles=(9, 4))
    k.block("kalk", (0, 5.575, 4.005), (12.32, 10.57, 0.11))
    k.solid("decke", (0, 5.48, 4.005), (12.8, 11.31, 0.11))
    for y in (0.22, 2.85, 6.85, 10.65):
        k.block("nuss", (0, y, 3.85), (12.45, 0.21, 0.206))
        k.block("kirsche", (0, y, 3.75), (12.45, 0.17, 0.052), group="near")
    for sign, side in ((-1, "west"), (1, "ost")):
        k.block("putz", (sign * 6.28, 5.43, 2.03), (0.24, 10.86, 4.06))
        k.solid(side, (sign * 6.28, 5.5, 2), (0.24, 11, 4))
        k.block("tanne", (sign * 6.13, 5.5, 0.581), (0.071, 10.82, 1.162))
        for i in range(12):
            y = 0.58 + 0.89 * i
            k.block("eibe", (sign * 6.095, y, 0.58), (0.045, 0.786, 0.864), group="near")
            k.block("gruen", (sign * 6.07, y, 0.58), (0.02, 0.714, 0.792), group="near")
        for z, w, h, finish in (
            (0.086, 0.16, 0.17, "nuss"),
            (1.105, 0.18, 0.112, "nuss"),
            (1.166, 0.2, 0.04, "messing"),
            (3.53, 0.1, 0.03, "messing"),
            (3.66, 0.14, 0.15, "tanne"),
            (3.77, 0.22, 0.11, "nuss"),
        ):
            k.block(finish, (sign * 6.11, 5.5, z), (w, 10.82, h))


def pilaster(k, x):
    k.block("tanne", (x, 0, 1.532), (0.38, 0.477, 3.064))
    k.block("gruen", (x, -0.263, 1.689), (0.29, 0.067, 2.364), group="near")
    for i in range(-2, 3):
        k.block("tanne", (x + i * 0.05, -0.301, 1.689), (0.021, 0.017, 2.28), group="fine")
    for z, width, height, colour in (
        (0.222, 0.465, 0.444, "eibe"),
        (0.466, 0.45, 0.05, "messing"),
        (2.887, 0.422, 0.06, "messing"),
        (2.99, 0.485, 0.15, "gruen"),
    ):
        k.block(colour, (x, -0.048, z), (width, 0.545, height), 0.012, group="near")


def window(k, x):
    k.block("tanne", (x, 0, 0.307), (5.3, 0.33, 0.614))
    k.block("eibe", (x, -0.083, 0.075), (5.3, 0.29, 0.15))
    k.block("kalk", (x, -0.01, 0.63), (5.3, 0.515, 0.095))
    k.block("tanne", (x, 0, 2.51), (5.3, 0.21, 0.119))
    for i in range(-2, 3):
        px = x + 0.956 * i
        k.block("gruen", (px, -0.175, 0.365), (0.864, 0.039, 0.368), group="near")
        k.block("tanne", (px, -0.199, 0.365), (0.78, 0.02, 0.29), group="near")
        k.block("messing", (px, 0, 2.81), (0.033, 0.07, 0.5), group="fine")
    for i in (-1.5, -0.5, 0.5, 1.5):
        px = x + 1.008 * i
        k.block("tanne", (px, 0, 1.85), (0.077, 0.151, 2.39))
        k.block("messing", (px, -0.076, 1.623), (0.014, 0.02, 1.77), group="near")


def cafe_linde(k):
    floor(k)
    walls(k)
    k.block("eibe", (0, 0, 3.52), (12.785, 0.58, 1.08))
    k.block("tanne", (0, -0.294, 3.546), (12.74, 0.073, 0.827))
    for z, w, h, finish in (
        (3.075, 0.68, 0.131, "tanne"),
        (3.154, 0.701, 0.033, "messing"),
        (3.93, 0.7, 0.038, "messing"),
        (4.002, 0.769, 0.103, "gruen"),
    ):
        k.block(finish, (0, 0, z), (12.792, w, h))
    k.solid("sturz", (0, 0, 3.52), (12.8, 0.58, 1.08))
    for side, label in ((-1, "links"), (1, "rechts")):
        window(k, side * 3.694)
        pilaster(k, side * 1.142)
        pilaster(k, side * 6.143)
        k.solid(label, (side * 3.7, 0, 1.49), (5.4, 0.33, 2.98))


def markise(k):
    """One awning with a scalloped hem, contained entirely above the street."""
    pitch = degrees(atan(0.558 / 1.82))
    for i in range(-7, 8):
        x, colour = i * 0.34, "gruen" if i % 2 else "creme"
        k.block(colour, (x, -0.91, 0.427), (0.34, hypot(0.558, 1.82), 0.041), turn=(pitch, 0, 0))
        k.block(colour, (x, -1.82, 0.095), (0.34, 0.051, 0.14))
        k.disc(colour, (x, -1.82, 0.03), 0.17, 0.045, "near", axis="+y", sides=20)
        k.block(colour, (x, -1.82, -0.036), (0.34, 0.05, 0.139), group="distant")
        line = [(x + 0.164 * cos(j * pi / 10), -1.85, 0.03 - 0.164 * sin(j * pi / 10)) for j in range(11)]
        k.rail("gold", line, 0.009, "fine", sides=5)
    k.disc("tanne", (0, 0, 0.681), 0.079, 5.21, axis="+x", sides=12)
    k.disc("messing", (0, -1.785, 0.124), 0.035, 5.24, "near", axis="+x", sides=10)
    for x in (-2.34, 2.34):
        for z in (0.573, -0.047):
            k.rail("tinte", [(x, 0, z), (x, -1.781, 0.12)], 0.026, "near")
