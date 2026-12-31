"""Plant containers and their contents can be mixed and matched."""

from math import cos, sin, tau

from greenware import mesh


def pflanzkuebel(k):
    k.lathe(
        "ton",
        (0, 0, 0),
        [
            (0.244, 0),
            (0.258, 0.055),
            (0.26, 0.131),
            (0.331, 0.478),
            (0.337, 0.557),
            (0.305, 0.562),
            (0.29, 0.418),
        ],
        sides=28,
    )
    k.disc("rost", (0, 0, 0.103), 0.27, 0.065, "near", sides=28)
    k.disc("rost", (0, 0, 0.504), 0.356, 0.087, sides=28)
    k.disc("creme", (0, 0, 0.493), 0.361, 0.027, "near", sides=28)
    k.disc("nuss", (0, 0, 0.551), 0.316, 0.012, sides=28)
    for i in range(28):
        t = i * tau / 28
        k.rail(
            "rost",
            [(0.26 * cos(t), 0.26 * sin(t), 0.129), (0.328 * cos(t), 0.328 * sin(t), 0.466)],
            0.008,
            "fine",
            sides=5,
        )
    k.solid("topf", (0, 0, 0.282), (0.64, 0.64, 0.564))


def sprig(k, p, a, incline, colour, group):
    """Give the underside separate vertices for the game's back-face culling."""
    points = [
        (0, 0, 0),
        (0.065, 0.055, 0.017),
        (0.142, 0.044, 0.023),
        (0.223, 0, -0.013),
        (0.142, -0.044, 0.023),
        (0.065, -0.055, 0.017),
        (0.1, 0, 0.047),
    ]
    faces = [(6, (j + 1) % 6, j) for j in range(6)]
    underside = [(c + 7, b + 7, u + 7) for u, b, c in faces]
    blade = mesh(points * 2, faces + underside, crease_deg=60)
    k.put(colour, blade, p, group, (0, incline, a))


def zitrusbaum(k):
    k.rail(
        "nuss", [(0, 0, 0), (0.041, 0.02, 0.37), (-0.012, 0, 0.66), (0.037, 0.013, 1.121)], 0.046, bend=0.115
    )
    for i in range(11):
        t = i * 2.4
        x, y = cos(t), sin(t)
        r = 0.272 if i < 8 else 0.118
        z = 0.53 + i * 0.071
        k.rail(
            "kirsche",
            [(0, 0, z - 0.193), (0.135 * x, 0.135 * y, z), (0.315 * x, 0.315 * y, z + 0.089)],
            0.013,
            "near",
            sides=6,
        )
        k.oval("wald" if i % 2 else "laub", (r * x, r * y, z + 0.107), (0.173, 0.173, 0.176), "distant", n=8)
        for j in range(13):
            b = t + j * 2.4
            height = z + 0.038 + 0.117 * sin(j * 1.5)
            p = (r * x + 0.098 * cos(b), r * y + 0.098 * sin(b), height)
            sprig(
                k,
                p,
                b * 360 / tau,
                -17 + 52 * sin(j * 2.7 + t),
                ("tanne", "laub", "linde", "wald", "laub")[(i + j) % 5],
                "fine" if j > 6 else "near",
            )
        if i < 9:
            k.oval("orange", (0.396 * x, 0.396 * y, z + 0.023), (0.063, 0.063, 0.071), n=9)
    k.solid("stamm", (0, 0, 0.646), (0.121, 0.121, 1.292))
