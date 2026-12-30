"""Objects placed on a shelf, counter or bistro table. Each origin is its own base."""

from math import cos, sin, tau

import schrift
from PIL import Image, ImageDraw
from oberflaechen import walnut


def kaffeemuehle(k):
    k.texture("nuss", walnut())
    k.block("tanne", (0, 0, 0.033), (0.267, 0.414, 0.066), 0.024)
    k.disc("messing", (0, -0.093, 0.072), 0.089, 0.018, "near")
    k.lathe(
        "gruen",
        (0, 0.071, 0),
        [(0.094, 0.039), (0.107, 0.075), (0.08, 0.14), (0.112, 0.319), (0.118, 0.421), (0.106, 0.449)],
        sides=32,
    )
    k.disc("messing", (0, 0.071, 0.392), 0.12, 0.032, sides=32)
    k.lathe("tinte", (0, 0.071, 0), [(0.118, 0.435), (0.119, 0.472), (0.09, 0.487), (0.066, 0.492)])
    k.lathe("nuss", (0, 0.071, 0), [(0.065, 0.488), (0.134, 0.598), (0.136, 0.719)], sides=32)
    k.disc("messing", (0, 0.071, 0.708), 0.137, 0.017, "fine", sides=32)
    k.lathe("tanne", (0, 0.071, 0), [(0.143, 0.717), (0.143, 0.745), (0.054, 0.76), (0.048, 0.782)], sides=32)
    for i in range(24):
        a = i * tau / 24
        k.disc("messing", (0.118 * cos(a), 0.071 + 0.118 * sin(a), 0.449), 0.005, 0.027, "fine", sides=6)
    for i in range(30):
        a = i * tau / 15 + (i // 15) * 0.15
        k.oval(
            "kirsche",
            (0.134 * cos(a), 0.071 + 0.134 * sin(a), 0.619 + (i // 15) * 0.05),
            (0.029, 0.009, 0.017),
            "fine",
            (30, 0, a * 360 / tau - 90),
            n=6,
        )
    k.block("eibe", (0, -0.069, 0.307), (0.088, 0.13, 0.106), 0.013)
    k.disc("messing", (0, -0.107, 0.249), 0.037, 0.043, sides=12)
    k.disc("creme", (0, -0.14, 0.323), 0.037, 0.013, "near", axis="+y")
    for i in range(-4, 5):
        a = i * tau / 13
        k.rail("tanne", [(r * sin(a), -0.147, 0.323 + r * cos(a)) for r in (0.024, 0.032)],
               0.0015, "fine", sides=4)
    k.rail("rost", [(0, -0.148, 0.323), (0.014, -0.148, 0.34)], 0.002, "fine", sides=5)
    for x in (-0.053, 0.053):
        k.disc("messing", (x, -0.078, 0.164), 0.01, 0.188, "near", axis="+y", sides=8)


def kasse(k):
    image = Image.new("RGB", (384, 232), schrift.PINE)
    d = ImageDraw.Draw(image)
    schrift.leaf(d, 48, 44, 22)
    schrift.text(d, (94, 40), "L I N D E", 29, style="sans", anchor="lm")
    d.line((27, 79, 357, 79), fill=schrift.GOLD, width=2)
    schrift.text(d, (192, 153), "5,90 €", 84, style="bold")
    k.texture("anzeige", image)
    k.block("tinte", (0, 0, 0.029), (0.457, 0.312, 0.058), 0.018)
    k.block("messing", (0, -0.155, 0.029), (0.382, 0.014, 0.013), group="near")
    k.disc("tinte", (0, 0, 0.12), 0.058, 0.176, "near", sides=16)
    k.disc("tinte", (0, 0, 0.12), 0.058, 0.176, "distant", sides=6)
    k.disc("messing", (0, 0, 0.068), 0.083, 0.021, "fine", sides=24)
    k.disc("gold", (0, -0.164, 0.029), 0.011, 0.008, "fine", axis="+y", sides=12)
    k.block("eibe", (0, -0.023, 0.257), (0.42, 0.083, 0.281), 0.022, turn=(-12, 0, 0))
    k.print("anzeige", (0, -0.067, 0.266), 0.376, 0.232, turn=(-12, 0, 0))
    k.block("messing", (0, 0.037, 0.257), (0.113, 0.029, 0.061), group="fine")


def kaffeedose(k):
    k.lathe("creme", (0, 0, 0), [(0.093, 0), (0.106, 0.021), (0.106, 0.221), (0.084, 0.252), (0.084, 0.269)])
    k.disc("tanne", (0, 0, 0.257), 0.094, 0.021)
    k.lathe("gruen", (0, 0, 0), [(0.101, 0.269), (0.104, 0.288), (0.079, 0.302), (0.024, 0.306)])
    k.disc("messing", (0, 0, 0.317), 0.021, 0.031, "near", sides=12)
    k.disc("messing", (0, -0.105, 0.131), 0.056, 0.018, "fine", axis="+y")
    k.disc("tanne", (0, -0.112, 0.131), 0.045, 0.013, "near", axis="+y")


def kaffeepaket(k):
    image = Image.new("RGB", (192, 256), schrift.PINE)
    d = ImageDraw.Draw(image)
    d.rectangle((6, 6, 185, 249), outline=schrift.GOLD, width=3)
    schrift.leaf(d, 96, 79, 49)
    schrift.text(d, (96, 166), "LINDE", 37, style="bold")
    schrift.text(d, (96, 211), "Nº  03", 23, schrift.GOLD, "sans")
    k.texture("banderole", image)
    k.block("eiche", (0, 0, 0.12), (0.188, 0.132, 0.24), 0.012)
    k.block("eiche", (0, -0.029, 0.251), (0.183, 0.016, 0.076), turn=(-45, 0, 0))
    k.block("eiche", (0, 0.029, 0.251), (0.183, 0.016, 0.076), turn=(45, 0, 0))
    k.block("kirsche", (0, 0, 0.29), (0.193, 0.03, 0.044), 0.006)
    k.block("messing", (0, -0.022, 0.298), (0.137, 0.011, 0.01), group="fine")
    k.print("banderole", (0, -0.068, 0.13), 0.125, 0.169, "near")


def cappuccino(k):
    image = Image.new("RGB", (192, 192), "#B1632D")
    d = ImageDraw.Draw(image)
    d.ellipse((6, 6, 185, 185), "#D99658", outline="#E7B97C", width=5)
    for i in range(4):
        r = 72 - i * 15
        d.arc((96 - r, 88 - r, 96 + r, 88 + r), -10, 190, fill="#FFF2D3", width=7)
    schrift.leaf(d, 96, 73, 37, "#FFF4E0", "#FFF4E0")
    k.texture("schaum", image)
    k.lathe(
        "creme",
        (0, 0, 0),
        [(0.049, 0), (0.089, 0.008), (0.1, 0.017), (0.097, 0.024), (0.068, 0.016), (0.049, 0.011)],
        "fine", sides=32,
    )
    k.lathe(
        "gruen",
        (0, 0, 0),
        [(0.028, 0.01), (0.029, 0.023), (0.05, 0.037), (0.061, 0.067), (0.062, 0.098)],
        "fine", sides=32,
    )
    k.lathe("milch", (0, 0, 0), [(0.062, 0.096), (0.063, 0.102), (0.061, 0.105),
                                (0.057, 0.105), (0.055, 0.101)], "fine", sides=32)
    for group, n in (("middle", 16), ("distant", 9)):
        k.lathe("creme", (0, 0, 0), [(0.049, 0), (0.1, 0.017), (0.097, 0.024), (0.048, 0.011)], group, n)
        k.lathe("gruen", (0, 0, 0), [(0.028, 0.01), (0.054, 0.045), (0.062, 0.1)], group, n)
        k.disc("milch", (0, 0, 0.101), 0.062, 0.004, group, sides=n)
    k.print("schaum", (0, 0, 0.104), 0.11, 0.11, "near", turn=(-90, 0, 0), circle=True)
    k.rail(
        "gruen",
        [(0.056, 0, 0.086), (0.089, 0, 0.091), (0.088, 0, 0.054), (0.04, 0, 0.044)],
        0.007,
        bend=0.014,
    )
    k.disc("messing", (0, 0, 0.033), 0.044, 0.004, "fine")
    k.rail("messing", [(-0.086, -0.041, 0.025), (0.044, -0.068, 0.025)], 0.003, "fine", sides=6)
    k.oval("messing", (0.048, -0.067, 0.026), (0.018, 0.012, 0.003), "fine")
