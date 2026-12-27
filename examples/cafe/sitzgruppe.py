"""Freestanding furniture with real clearances below and behind the seat."""

from math import cos, pi, sin

from oberflaechen import stone


def bistrotisch(k):
    k.texture("marmor", stone())
    k.lathe(
        "tinte",
        (0, 0, 0),
        [
            (0.303, 0),
            (0.302, 0.034),
            (0.248, 0.062),
            (0.134, 0.086),
            (0.105, 0.158),
            (0.072, 0.2),
            (0.053, 0.62),
            (0.11, 0.684),
            (0.222, 0.704),
            (0.222, 0.72),
        ],
        sides=28,
    )
    for z, r in ((0.126, 0.122), (0.202, 0.074), (0.623, 0.068), (0.664, 0.096)):
        k.disc("messing", (0, 0, z), r, 0.017, "fine")
    k.disc("nuss", (0, 0, 0.711), 0.503, 0.036, sides=40)
    k.disc("messing", (0, 0, 0.738), 0.552, 0.04, sides=40)
    k.disc("marmor", (0, 0, 0.763), 0.539, 0.032, sides=40)
    k.solid("platte", (0, 0, 0.3895), (1.01, 1.01, 0.779))


def bugholzstuhl(k):
    k.disc("nuss", (0, 0, 0.396), 0.252, 0.068, sides=28)
    k.disc("messing", (0, 0, 0.426), 0.251, 0.011, "near", sides=28)
    k.lathe("gruen", (0, 0, 0), [(0.229, 0.431), (0.242, 0.45), (0.226, 0.474), (0.18, 0.478)], sides=28)
    for sign in (-1, 1):
        for end in (-1, 1):
            x, y = 0.199 * sign, 0.166 * end
            k.rail("nuss", [(x, y, 0.019), (0.148 * sign, 0.121 * end, 0.391)], 0.0256)
            k.disc("messing", (x, y, 0.021), 0.027, 0.042, "near", sides=10)
        k.rail(
            "kirsche",
            [(0.16 * sign, 0.126, 0.379), (0.218 * sign, 0.147, 0.659), (0.222 * sign, 0.128, 0.781)],
            0.023,
            "near",
        )
    k.lathe(
        "nuss",
        (0, 0, 0),
        [(0.218, 0.18), (0.237, 0.18), (0.237, 0.205), (0.218, 0.205), (0.218, 0.18)],
        "near",
        20,
    )

    def back(r, h):
        return [
            (r * cos(i * pi / 16), 0.116 + 0.108 * sin(i * pi / 16), h + r * sin(i * pi / 16))
            for i in range(17)
        ]

    k.rail("nuss", [(0.224, 0.1, 0.414)] + back(0.224, 0.778) + [(-0.224, 0.1, 0.414)], 0.027)
    k.rail("kirsche", [(0.136, 0.186, 0.448)] + back(0.136, 0.699) + [(-0.136, 0.186, 0.448)], 0.017, "near")
    for x in (-0.075, 0, 0.075):
        k.rail("messing", [(x, 0.204, 0.45), (x, 0.219, 0.787)], 0.008, "fine", sides=6)
    k.solid("stuhl", (0, 0, 0.51), (0.50, 0.50, 1.02))
