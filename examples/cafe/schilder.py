"""Self-contained signage. The painted face of each board looks toward local -Y."""

import schrift
from oberflaechen import walnut
from PIL import Image, ImageDraw


def schild_linde(k):
    """Make the lettering the actual front of the board, including its distant mesh."""
    k.texture("schrift", schrift.title())
    w, h, d = 5.995, 0.727, 0.09
    k.print("schrift", (0, -d / 2, 0.365), w, h)
    k.print("eibe", (0, d / 2, 0.365), w, h, turn=(0, 0, 180))
    for sign in (-1, 1):
        k.print("eibe", (sign * w / 2, 0, 0.365), d, h, turn=(0, 0, sign * 90))
        k.print("eibe", (0, 0, 0.365 + sign * h / 2), w, d, turn=(-sign * 90, 0, 0))
    for z in (0.018, 0.712):
        k.block("messing", (0, -0.057, z), (6, 0.026, 0.031), group="near")
    for x in (-2.969, 2.969):
        k.block("messing", (x, -0.057, 0.365), (0.03, 0.026, 0.721), group="near")
        for z in (0.018, 0.712):
            k.disc("gold", (x, -0.082, z), 0.029, 0.025, "fine", axis="+y", sides=10)


def ausleger(k):
    image = Image.new("RGB", (384, 384), schrift.PINE)
    d = ImageDraw.Draw(image)
    d.ellipse((9, 9, 374, 374), outline=schrift.GOLD, width=6)
    schrift.coffee(d, 181, 212, 129)
    k.texture("logo", image)
    k.disc("messing", (0, -0.62, 0.419), 0.398, 0.102, axis="+x", sides=48)
    for sign in (-1, 1):
        k.print("logo", (sign * 0.053, -0.62, 0.419), 0.752, 0.752, turn=(0, 0, sign * 90), circle=True)
    k.block("eibe", (0, -0.51, 1.005), (0.063, 1.061, 0.067))
    k.disc("gold", (0, -1.044, 1.005), 0.055, 0.084, "near", axis="+y")
    for y in (-0.76, -0.48):
        k.disc("tinte", (0, y, 0.865), 0.018, 0.22, sides=8)
    k.rail("messing", [(0, -0.037, 0.699), (0, -0.182, 0.94), (0, -0.45, 0.977)], 0.023, "fine", bend=0.054)


def speisekarte(k):
    k.texture("nuss", walnut())
    k.texture("karte", schrift.menu())
    k.block("nuss", (0, 0, 0.787), (3.139, 0.101, 1.574), 0.022)
    k.block("messing", (0, -0.054, 0.787), (3.049, 0.029, 1.514), group="near")
    k.print("karte", (0, -0.074, 0.787), 3.025, 1.484)
    for x in (-1.55, 1.55):
        for z in (0.031, 1.542):
            k.disc("gold", (x, -0.069, z), 0.018, 0.035, "fine", axis="+y", sides=16)


def aufsteller(k):
    k.texture("tafel", schrift.daily())
    k.block("eiche", (0, -0.179, 0.67), (0.794, 0.092, 1.105), 0.013)
    k.print("tafel", (0, -0.228, 0.67), 0.699, 0.983)
    for sign in (-1, 1):
        x = sign * 0.351
        k.block("kirsche", (x, -0.174, 0.596), (0.083, 0.084, 1.192), 0.007)
        k.block("kirsche", (x, 0.052, 0.59), (0.083, 0.084, 1.222), 0.007, turn=(19, 0, 0))
        k.rail("messing", [(x, -0.17, 0.423), (x, 0.16, 0.423)], 0.012, "near")
        k.disc("messing", (x, -0.228, 1.178), 0.025, 0.042, "fine", axis="+y", sides=12)
    k.solid("tafel", (0, 0, 0.611), (0.795, 0.501, 1.222))
