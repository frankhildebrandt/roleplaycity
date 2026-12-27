"""Brass and enamel wayfinding for the kitchen and the back of house."""

from PIL import Image, ImageDraw

from colour import CREAM, GOLD, HONEY, INK, MINT, NAVY
from prints import clover, text


def legend(words):
    image = Image.new("RGB", (912, 208), INK)
    d = ImageDraw.Draw(image)
    text(d, (456, 112), words, 113, CREAM, width=662)
    for x in (74, 838):
        clover(d, x, 101, 39, MINT)
        d.line((x - 29, 166, x + 29, 166), fill=HONEY, width=5)
    return image


def delivery():
    return legend("Anlieferung")


def pickup():
    return legend("Ausgabe")


def sign(m, image, lift):
    m.box(GOLD, (0, 0, lift + 0.231), (1.922, 0.088, 0.462), 0.024)
    m.panel(image, (0, -0.048, lift + 0.231), 1.877, 0.425)
    if m.near:
        m.box(INK, (0, 0.051, lift + 0.231), (1.854, 0.024, 0.376))
        if m.fine:
            for x in (-0.905, 0.905):
                for z in (0.057, 0.404):
                    m.disc(HONEY, (x, -0.054, lift + z), 0.012, 0.012, "+y", 8)


def anlieferung(m):
    sign(m, delivery, 0)


def ausgabe(m):
    sign(m, pickup, 0.117)
    for x in (-0.636, 0.636):
        m.box(NAVY, (x, 0, 0.074), (0.044, 0.049, 0.148))
        if m.near:
            m.box(GOLD, (x, 0, 0.018), (0.098, 0.202, 0.036), 0.008)


def office():
    return legend("Büro")


def washroom():
    return legend("WC")


def direction():
    image = Image.new("RGB", (912, 208), INK)
    d = ImageDraw.Draw(image)
    for x, step, words in ((80, -1, "Büro"), (832, 1, "WC")):
        d.line((x - step * 44, 104, x + step * 34, 104), fill=HONEY, width=14)
        d.line([(x, 65), (x + step * 41, 104), (x, 143)], fill=HONEY, width=14, joint="curve")
        text(d, (x - step * 190, 112), words, 104, CREAM, width=245)
    clover(d, 456, 101, 35, MINT)
    return image


def bueroschild(m):
    sign(m, office, 0)


def wc_schild(m):
    sign(m, washroom, 0)


def wegweiser(m):
    sign(m, direction, 0)
