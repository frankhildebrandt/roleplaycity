"""House juice, kitchen stores and the restaurant's signature dish."""

from math import cos, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from colour import (CEDAR, CHILLI, CREAM, GOLD, HONEY, ICE, INK, JADE, KELP, LEAF,
                    LIME, MINT, OAK, SALT, SEA)
from prints import clover, text


def apple():
    image = Image.new("RGB", (192, 256), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((6, 6, 185, 249), outline=CHILLI, width=5)
    clover(d, 96, 86, 47, SEA)
    text(d, (96, 173), "Apfel", 49, INK, "italic")
    text(d, (96, 217), "D I R E K T S A F T", 12, CHILLI, "sans")
    return image


def flasche(m):
    if not m.near:
        m.disc(KELP, (0, 0, 0.175), 0.071, 0.35, sides=20)
        return
    profile = [(0.061, 0), (0.073, 0.021), (0.073, 0.223), (0.061, 0.261),
               (0.031, 0.286), (0.027, 0.353)]
    if m.fine:
        profile[3:5] = [(0.071, 0.245), (0.061, 0.261), (0.036, 0.28), (0.029, 0.291)]
    m.lathe(KELP, (0, 0, 0), profile, sides=28 if m.fine else 14)
    m.disc(CHILLI, (0, 0, 0.352), 0.033, 0.04, sides=20 if m.fine else 12)
    m.disc(GOLD, (0, 0, 0.328), 0.033, 0.008, sides=20 if m.fine else 12)
    label(m)
    if m.fine:
        m.rail(MINT, [(-0.058, -0.043, 0.131), (-0.058, -0.043, 0.222),
                      (-0.055, -0.041, 0.247)], 0.0025, sides=5)


def label(m):
    """Follow the cylinder without burying the paper edges in the glass."""
    segments = 8 if m.fine else 4
    vertices, uv, faces = [], [], []
    for i in range(segments + 1):
        a = (i / segments - 0.5) * 1.4
        for v in (0, 1):
            vertices.append((0.074 * sin(a), -0.074 * cos(a), 0.066 + v * 0.129))
            uv.append((i / segments, 1 - v))
        if i:
            j = 2 * i
            faces.extend(((j - 2, j, j + 1), (j - 2, j + 1, j - 1)))
    m.put(apple, gw.mesh(vertices, faces, uv0=uv, crease_deg=45))


def vorrat(m):
    if not m.near:
        m.disc(CREAM, (0, 0, 0.13), 0.096, 0.26, sides=20)
        return
    n = 24 if m.fine else 16
    m.lathe(CREAM, (0, 0, 0), [(0.081, 0), (0.098, 0.021), (0.098, 0.222), (0.08, 0.231)], sides=n)
    m.disc(SEA, (0, 0, 0.243), 0.102, 0.034, sides=n)
    m.disc(OAK, (0, 0, 0.273), 0.039, 0.029, sides=12)
    if m.fine:
        m.disc(GOLD, (0, 0, 0.058), 0.1, 0.011, sides=n)
        m.disc(CHILLI, (0, -0.095, 0.149), 0.047, 0.017, "+y", 16)
        m.disc(CREAM, (0, -0.107, 0.149), 0.031, 0.009, "+y", 16)


def krug(m):
    n = 28 if m.fine else 18
    profile = [(0.088, 0), (0.123, 0.071), (0.115, 0.169), (0.077, 0.231),
               (0.09, 0.286), (0.081, 0.286), (0.066, 0.236)]
    if m.fine:
        profile[1:4] = [(0.108, 0.017), (0.123, 0.071), (0.121, 0.131), (0.115, 0.169),
                        (0.087, 0.21), (0.077, 0.231), (0.078, 0.254)]
    m.lathe(ICE, (0, 0, 0), profile, sides=n)
    if m.near:
        m.rail(SEA, [(0.087, 0, 0.218), (0.187, 0, 0.206), (0.186, 0, 0.125),
                     (0.109, 0, 0.066)], 0.018, 0.046, sides=12 if m.fine else 8)
        m.lathe(SEA, (0, 0, 0), [(0.092, 0.271), (0.093, 0.289), (0.08, 0.289), (0.08, 0.271)], sides=n)
        if m.fine:
            for z in (0.094, 0.115):
                m.disc(JADE, (0, 0, z), 0.123, 0.008, sides=n)
            m.put(ICE, gw.loft([[(0, -0.045), (0, 0.045), (-0.069, 0)]], 0.041, at=(-0.066, 0, 0.244)))


def peel():
    image = Image.new("RGB", (96, 48), "#FFCB37")
    d = ImageDraw.Draw(image)
    rng = Random(21)
    for _ in range(530):
        x, y = rng.randrange(96), rng.randrange(48)
        d.point((x, y), rng.choice(("#FFDF59", "#EFA22C")))
    return image


def zitrone(m):
    m.oval(peel if m.fine else "#F9C539", (0, 0, 0.042),
           (0.061, 0.042, 0.042), sides=18 if m.fine else 10)
    if m.near:
        m.oval(HONEY, (0.054, 0, 0.042), (0.015, 0.016, 0.016), sides=6)
        if m.fine:
            m.oval(LEAF, (-0.058, 0.009, 0.05), (0.023, 0.013, 0.005), turn=(0, 20, -23), sides=6)


def seared():
    image = Image.new("RGB", (128, 64), "#F6C589")
    d = ImageDraw.Draw(image)
    rng = Random(3)
    for _ in range(500):
        x, y = rng.randrange(128), rng.randrange(64)
        d.line((x, y, x + rng.randrange(1, 6), y), rng.choice(("#EDAE62", CREAM, "#E69841")))
    for x in range(10, 128, 21):
        d.line((x + 12, 0, x - 12, 64), "#CE7432", 5)
        d.line((x + 12, 0, x - 12, 64), CEDAR, 2)
    return image


def dorsch(m):
    """One portion of cod with dill potatoes. The porcelain service is a separate asset."""
    m.oval("#FFC263", (0, -0.003, 0.005), (0.103, 0.096, 0.006), sides=16)
    m.box(CREAM, (-0.012, -0.021, 0.023), (0.149, 0.077, 0.037), 0.015, (0, 0, 14))
    if not m.near:
        return
    fillet = m.box("#F6C589", (-0.014, -0.021, 0.04), (0.136, 0.068, 0.013), 0.006, (0, 0, 14))
    for x, y in ((-0.077, 0.026), (-0.032, 0.063), (0.019, 0.064)):
        m.oval(HONEY, (x, y, 0.028), (0.029, 0.025, 0.026), sides=12 if m.fine else 8)
    for i in range(4):
        m.rail(LEAF if i % 2 else LIME, [(0.026 + i * 0.012, -0.065, 0.018),
                                        (0.081 + i * 0.009, 0.033, 0.023)], 0.005, sides=5)
    m.oval(CHILLI, (0.077, 0.057, 0.025), (0.025, 0.022, 0.021), sides=14 if m.fine else 9)
    if m.fine:
        m.top(fillet, seared)
        m.disc("#EFAA27", (-0.051, -0.033, 0.052), 0.034, 0.01, sides=24)
        m.disc(SALT, (-0.051, -0.033, 0.058), 0.03, 0.003, sides=24)
        for i in range(7):
            a = tau * i / 7
            m.oval("#FFCA39", (-0.051 + 0.016 * cos(a), -0.033 + 0.016 * sin(a), 0.06),
                   (0.011, 0.006, 0.002), turn=(0, 0, 360 * i / 7), sides=6)
        for x, y in ((-0.077, 0.026), (-0.032, 0.063), (0.019, 0.064)):
            for i in range(3):
                m.oval(KELP, (x + 0.009 * sin(2 * i), y + 0.009 * cos(2 * i), 0.051),
                       (0.005, 0.0025, 0.002), turn=(0, 0, 65 * i), sides=5)
