"""Freestanding bar units, open pastry display and independent ceiling fixture."""

from math import cos, pi, sin

from oberflaechen import stone, timber


def tresenmodul(k):
    w = 6.4 / 3
    k.texture("marmor", stone())
    k.texture("nussbaum", timber(vertical=True))
    k.texture("kirsche", timber(vertical=True)[::4, ::4])
    k.block("eibe", (0, 0, 0.079), (w - 0.05, 0.864, 0.158))
    k.block("nuss", (0, 0, 0.573), (w - 0.024, 0.921, 0.856))
    k.block("tanne", (0, 0.462, 0.569), (w - 0.093, 0.04, 0.779))
    k.print("nussbaum", (0, -0.466, 0.571), w - 0.053, 0.796, tiles=(4, 1))
    for i in range(-10, 11):
        x = i * 0.097
        k.disc("kirsche", (x, -0.463, 0.577), 0.038, 0.79, "fine", sides=14)
        k.block("eiche", (x - 0.009, -0.499, 0.577), (0.012, 0.006, 0.764), group="fine")
    for x in (-1.015, 1.015):
        k.block("nuss", (x, -0.493, 0.541), (0.091, 0.078, 0.833), group="near")
        k.block("messing", (x, -0.537, 0.549), (0.013, 0.029, 0.827), group="fine")
    for z, h, finish in (
        (0.167, 0.067, "tanne"),
        (0.221, 0.025, "messing"),
        (0.916, 0.069, "tanne"),
        (0.972, 0.031, "messing"),
    ):
        k.block(finish, (0, -0.015, z), (w, 1.028, h))
    for x in (-0.81, 0.81):
        k.disc("messing", (x, -0.565, 0.191), 0.019, 0.203, "near", axis="+y", sides=10)
        k.disc("gold", (x, -0.656, 0.191), 0.036, 0.051, "fine", axis="+x", sides=12)
    k.disc("messing", (0, -0.656, 0.191), 0.025, w, "near", axis="+x", sides=18)
    k.block("marmor", (0, 0, 1.035), (w, 1.11, 0.09), 0.009)
    k.solid("bar", (0, -0.039, 0.54), (w, 1.19, 1.08))


def bogenschrank(k):
    k.texture("holz", timber())
    k.block("nuss", (0, 0.016, 0.537), (1.988, 0.707, 1.074))
    k.block("eibe", (0, 0, 0.066), (2.036, 0.738, 0.132))
    k.block("creme", (0, 0, 1.053), (2.116, 0.864, 0.089), 0.011)
    for sign in (-1, 1):
        x = 0.484 * sign
        k.block("tanne", (x, -0.354, 0.569), (0.937, 0.066, 0.838))
        k.block("gruen", (x, -0.391, 0.569), (0.806, 0.031, 0.717), group="near")
        k.disc("messing", (sign * 0.116, -0.422, 0.79), 0.038, 0.073, "near", axis="+y", sides=12)
        k.block("nuss", (sign * 0.974, 0.089, 2.025), (0.097, 0.535, 1.878))
        k.block("messing", (sign * 0.978, -0.187, 2.014), (0.03, 0.022, 1.91), group="near")
    k.block("eibe", (0, 0.303, 2.122), (1.92, 0.1, 2.09))
    for z in (1.554, 2.053, 2.552):
        k.block("nuss", (0, 0.076, z), (1.911, 0.47, 0.073))
        k.print("holz", (0, -0.161, z), 1.909, 0.070)
        k.block("messing", (0, -0.163, z - 0.029), (1.91, 0.018, 0.012), group="fine")
    arch = [(1.012 * cos(i * pi / 24), -0.128, 2.946 + 0.405 * sin(i * pi / 24)) for i in range(25)]
    for i in range(24):
        x = (arch[i][0] + arch[i + 1][0]) / 2
        w = arch[i][0] - arch[i + 1][0]
        top = (arch[i][2] + arch[i + 1][2]) / 2
        k.block("nuss", (x, 0.087, (top + 2.927) / 2), (w + 0.001, 0.492, top - 2.927), group="near")
    k.rail("nuss", arch, 0.069, sides=10)
    k.rail("gold", [(x, -0.202, z) for x, y, z in arch], 0.016, "near", sides=6)
    k.block("nuss", (0, 0.051, 2.941), (2.085, 0.533, 0.106))
    k.solid("schrank", (0, 0.019, 1.616), (2.042, 0.799, 3.232))


def tortenvitrine(k):
    k.texture("creme", stone()[::4, ::4])
    k.block("tanne", (0, 0, 0.058), (1.43, 0.702, 0.116), 0.023)
    k.block("messing", (0, 0, 0.107), (1.426, 0.698, 0.023), 0.007, "near")
    for x in (-0.654, 0.654):
        for y in (-0.30, 0.30):
            k.disc("messing", (x, y, 0.397), 0.023, 0.668, sides=16)
            k.disc("gold", (x, y, 0.479), 0.033, 0.036, "fine", sides=16)
        k.rail(
            "tanne",
            [(x, -0.292, 0.679), (x, -0.292, 0.777), (x, 0.292, 0.777), (x, 0.292, 0.68)],
            0.017,
            "fine",
            bend=0.049,
        )
    for z in (0.135, 0.426, 0.701):
        k.block("creme", (0, 0, z), (1.359, 0.645, 0.03), 0.004)
        k.block("messing", (0, -0.329, z - 0.011), (1.376, 0.033, 0.036), group="near")
    k.block("gruen", (0, 0, 0.735), (1.421, 0.694, 0.064), 0.021)


def pendelleuchte(k):
    k.disc("tinte", (0, 0, 0.869), 0.011, 0.748, sides=8)
    k.disc("tanne", (0, 0, 1.214), 0.102, 0.067, sides=18)
    k.disc("messing", (0, 0, 1.175), 0.075, 0.032, "near", sides=12)
    k.lathe(
        "messing",
        (0, 0, 0),
        [(0.107, 0.369), (0.123, 0.405), (0.098, 0.45), (0.057, 0.48), (0.054, 0.548), (0.038, 0.568)],
    )
    k.lathe(
        "tanne",
        (0, 0, 0),
        [(0.361, 0.218), (0.354, 0.247), (0.281, 0.273), (0.206, 0.362), (0.142, 0.41), (0.088, 0.411)],
        sides=32,
    )
    k.disc("messing", (0, 0, 0.215), 0.366, 0.022, "near", sides=32)
    k.disc("creme", (0, 0, 0.201), 0.336, 0.015, "near", sides=28)
    k.lathe(
        "milch",
        (0, 0, 0),
        [(0.032, 0.006), (0.103, 0.018), (0.153, 0.073), (0.167, 0.152), (0.141, 0.22)],
        sides=24,
    )
    k.disc("gold", (0, 0, 0.007), 0.061, 0.014, "fine", sides=12)
