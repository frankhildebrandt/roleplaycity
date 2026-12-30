"""Freestanding furniture with real clearances below and behind the seat."""

from math import cos, pi, sin

from oberflaechen import stone, upholstery, walnut


def bistrotisch(k):
    k.texture("marmor", stone())
    k.lathe(
        "tinte",
        (0, 0, 0),
        [
            (0.303, 0),
            (0.303, 0.018),
            (0.297, 0.034),
            (0.248, 0.062),
            (0.134, 0.086),
            (0.105, 0.158),
            (0.072, 0.2),
            (0.053, 0.62),
            (0.11, 0.684),
            (0.222, 0.704),
            (0.222, 0.72),
        ],
        "fine",
        sides=36,
    )
    for z, r in ((0.126, 0.122), (0.202, 0.074), (0.623, 0.068), (0.664, 0.096)):
        k.disc("messing", (0, 0, z), r, 0.017, "fine")
    k.disc("nuss", (0, 0, 0.711), 0.503, 0.036, "fine", sides=40)
    k.lathe("messing", (0, 0, 0),
            [(0.539, 0.718), (0.549, 0.724), (0.552, 0.736), (0.55, 0.75), (0.542, 0.758)], "fine", sides=56)
    k.lathe("marmor", (0, 0, 0), [(0.539, 0.747), (0.539, 0.773), (0.533, 0.779)], "fine", sides=56)
    for group, n in (("middle", 24), ("distant", 12)):
        k.lathe("tinte", (0, 0, 0), [(0.303, 0), (0.298, 0.04), (0.11, 0.1),
                                    (0.07, 0.2), (0.053, 0.62), (0.22, 0.715)], group, n)
        k.disc("messing", (0, 0, 0.736), 0.552, 0.052, group, sides=n)
        k.disc("marmor", (0, 0, 0.769), 0.539, 0.02, group, sides=n)
    k.solid("platte", (0, 0, 0.3895), (1.01, 1.01, 0.779))


def bugholzstuhl(k):
    k.texture("nuss", walnut())
    k.texture("gruen", upholstery())
    k.lathe("nuss", (0, 0, 0), [(0.244, 0.362), (0.252, 0.37), (0.252, 0.426), (0.248, 0.43)], "fine", sides=36)
    k.disc("messing", (0, 0, 0.426), 0.253, 0.011, "fine", sides=36)
    k.lathe("gruen", (0, 0, 0), [(0.229, 0.43), (0.24, 0.442), (0.242, 0.455),
                                (0.236, 0.467), (0.221, 0.474), (0.18, 0.478)], "fine", sides=36)
    for sign in (-1, 1):
        for end in (-1, 1):
            x, y = 0.199 * sign, 0.166 * end
            k.rail("nuss", [(x, y, 0.019), (0.148 * sign, 0.121 * end, 0.391)], 0.0256, "fine")
            k.disc("messing", (x, y, 0.021), 0.027, 0.042, "fine", sides=10)
        k.rail(
            "kirsche",
            [(0.16 * sign, 0.126, 0.379), (0.218 * sign, 0.147, 0.659), (0.222 * sign, 0.128, 0.781)],
            0.023,
            "fine",
        )
    k.lathe(
        "nuss",
        (0, 0, 0),
        [(0.218, 0.18), (0.237, 0.18), (0.237, 0.205), (0.218, 0.205), (0.218, 0.18)],
        "fine",
        32,
    )

    def back(r, h, steps):
        return [
            (r * cos(i * pi / steps), 0.116 + 0.108 * sin(i * pi / steps), h + r * sin(i * pi / steps))
            for i in range(steps + 1)
        ]

    for group, steps, sides in (("fine", 24, 10), ("middle", 12, 6), ("distant", 6, 4)):
        arch = [(0.224, 0.1, 0.414)] + back(0.224, 0.778, steps) + [(-0.224, 0.1, 0.414)]
        k.rail("nuss", arch, 0.027, group, sides=sides)
    for group, steps, sides in (("fine", 18, 8), ("middle", 8, 5)):
        inner = [(0.136, 0.186, 0.448)] + back(0.136, 0.699, steps) + [(-0.136, 0.186, 0.448)]
        k.rail("kirsche", inner, 0.017, group, sides=sides)
    for x in (-0.075, 0, 0.075):
        k.rail("messing", [(x, 0.204, 0.45), (x, 0.219, 0.787)], 0.008, "fine", sides=6)
    for group, n in (("middle", 20), ("distant", 10)):
        k.disc("nuss", (0, 0, 0.396), 0.252, 0.068, group, sides=n)
        k.disc("gruen", (0, 0, 0.454), 0.237, 0.048, group, sides=n)
        for x in (-1, 1):
            for y in (-1, 1):
                k.rail("nuss", [(0.199 * x, 0.166 * y, 0.006), (0.148 * x, 0.121 * y, 0.391)], 0.026, group, sides=5)
    k.solid("stuhl", (0, 0, 0.51), (0.50, 0.50, 1.02))
