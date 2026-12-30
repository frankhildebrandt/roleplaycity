"""Plant containers and their contents can be mixed and matched."""

from math import cos, sin, tau

from greenware import mesh


def blumenvase(k):
    k.lathe(
        "milch",
        (0, 0, 0),
        [
            (0.045, 0),
            (0.06, 0.009),
            (0.068, 0.023),
            (0.072, 0.075),
            (0.071, 0.098),
            (0.048, 0.154),
            (0.034, 0.179),
            (0.033, 0.202),
            (0.027, 0.202),
            (0.025, 0.167),
        ],
        "fine", sides=32,
    )
    for group, n in (("middle", 16), ("distant", 8)):
        k.lathe("milch", (0, 0, 0), [(0.045, 0), (0.069, 0.024), (0.071, 0.098),
                                    (0.034, 0.175), (0.033, 0.202)], group, n)
    k.disc("tanne", (0, 0, 0.026), 0.07, 0.014, "fine", sides=32)
    k.disc("messing", (0, 0, 0.201), 0.037, 0.013, "fine", sides=32)
    k.disc("eibe", (0, 0, 0.208), 0.029, 0.004, "near")
    for j in range(12):
        a = j * tau / 12
        k.oval(
            "creme",
            (0.067 * cos(a), 0.067 * sin(a), 0.076),
            (0.007, 0.009, 0.052),
            "fine",
            (0, 0, j * 30),
            n=6,
        )


def tulpen(k):
    for i, colour in enumerate(("rosa", "rot", "orange", "rosa", "rot")):
        a = i * tau / 5
        r = (0.068, 0.093, 0.09, 0.078, 0)[i]
        x, y = r * cos(a), r * sin(a)
        h = (0.283, 0.241, 0.251, 0.298, 0.339)[i]
        k.rail(
            "laub",
            [(0, 0, 0), (0.005 * cos(a), 0.005 * sin(a), 0.124), (x, y, h)],
            0.004,
            "near",
            bend=0.042,
            sides=5,
        )
        k.rail("laub", [(0, 0, 0), (x, y, h)], 0.004, "distant", sides=3)
        k.oval(colour, (x, y, h), (0.039, 0.039, 0.055), "fine", n=10)
        k.oval(colour, (x, y, h), (0.039, 0.039, 0.055), "middle", n=7)
        k.lathe(colour, (x, y, h), [(0.019, -0.05), (0.04, 0), (0.029, 0.054)], "distant", sides=6)
        k.oval(
            "linde" if i % 2 else "laub",
            (0.048 * cos(a), 0.048 * sin(a), 0.162),
            (0.009, 0.024, 0.094),
            "near",
            (0, 36, i * 72),
            n=6,
        )
        for j in range(3):
            angle = j * tau / 3 + a
            k.oval(
                {"rosa": "lachs", "rot": "koralle", "orange": "aprikose"}[colour],
                (x + 0.025 * cos(angle), y + 0.025 * sin(angle), h + 0.018),
                (0.018, 0.027, 0.043),
                "fine",
                (0, 11, i * 72 + j * 120),
                n=6,
            )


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
