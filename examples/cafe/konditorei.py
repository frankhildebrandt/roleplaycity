"""Pastries are independent of plates, so a tray can hold any assortment."""

from math import cos, radians, sin, tau

from greenware import loft
from greenware.geom import profile_circle
from oberflaechen import crust


def dessertteller(k):
    k.lathe("tanne", (0, 0, 0), [(0.129, 0.021), (0.131, 0.024), (0.127, 0.023),
                                (0.129, 0.021)], "fine", sides=40)
    k.lathe(
        "milch",
        (0, 0, 0),
        [
            (0.076, 0),
            (0.114, 0.007),
            (0.149, 0.02),
            (0.147, 0.027),
            (0.135, 0.024),
            (0.096, 0.012),
            (0.053, 0.01),
        ],
        sides=40,
    )
    k.lathe(
        "messing",
        (0, 0, 0),
        [(0.145, 0.025), (0.147, 0.027), (0.142, 0.027), (0.145, 0.025)],
        "fine",
        sides=40,
    )


def croissant(k):
    """Fold a tapering roll of pastry around an arc, with a toasted crest on each fold."""
    k.texture("eiche", crust())
    steps = [-68, -60, -49, -44, -31, -25, -14, -9, 10, 16, 27, 34, 45, 51, 61, 68]
    radii = [5, 14, 22, 18, 33, 26, 41, 38, 43, 33, 38, 24, 29, 17, 14, 4]

    def centre(t):
        return 0.105 * sin(radians(t)), 0.116 * cos(radians(t)) - 0.076, 0.042 - 0.025 * (t / 68) ** 2

    path = [centre(t) for t in steps]
    for group, sides, stride in (("fine", 16, 1), ("middle", 9, 2), ("distant", 6, 3)):
        indices = [*range(0, len(path) - 1, stride), len(path) - 1]
        sections = [profile_circle(radii[i] / 1000, sides=sides) for i in indices]
        roll = loft(sections, path=[path[i] for i in indices], up=(0, 0, 1))
        k.put("eiche", roll, (0, 0, 0), group)
    for j in (2, 4, 6, 9, 11, 13):
        t = radians(steps[j])
        x, y, z = path[j]
        r = (radii[j] + 0.8) / 1000
        arc = [
            (x + r * cos(a) * sin(t), y + r * cos(a) * cos(t), z + r * sin(a))
            for a in (i * tau / 20 for i in range(1, 10))
        ]
        k.rail("gold", arc, 0.0026, "fine", sides=5)
    k.oval("kirsche", (0.003, 0.051, 0.081), (0.016, 0.017, 0.005), "fine")


def beerentarte(k):
    k.texture("eiche", crust())
    k.lathe("eiche", (0, 0, 0), [(0.14, 0), (0.166, 0.024), (0.166, 0.097), (0.155, 0.111)], sides=40)
    k.disc("milch", (0, 0, 0.104), 0.151, 0.03, sides=40)
    k.disc("bordeaux", (0, 0, 0.119), 0.135, 0.015, sides=40)
    for i in range(14):
        a = i * tau / 14
        x, y = 0.123 * cos(a), 0.123 * sin(a)
        k.oval("rost", (x, y, 0.139), (0.029, 0.024, 0.034), "fine", (0, -23, 360 * i / 14), n=10)
        k.oval("bordeaux", (0.082 * cos(a), 0.082 * sin(a), 0.138), (0.018, 0.018, 0.02), "fine", n=6)
        k.oval("creme", (0.153 * cos(a), 0.153 * sin(a), 0.114), (0.011, 0.013, 0.012), "fine", n=6)
    k.disc("creme", (0, 0, 0.131), 0.069, 0.026, "near", sides=14)
    for i in (-1, 1):
        k.oval("gruen", (i * 0.029, 0.01, 0.163), (0.041, 0.019, 0.009), "near", (0, i * -26, i * 33), n=7)
