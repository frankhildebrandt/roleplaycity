"""Independently placeable linen, flatware, crockery and menus."""

from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from colour import (CEDAR, CHILLI, CORAL, CREAM, GOLD, HONEY, ICE, INK, JADE, MINT, NAVY,
                    NUT, PEACH, SALT, SEA, STEEL, SURF, TIN, WINE)
from prints import menu


def placemat():
    image = Image.new("RGB", (192, 128), "#DBC39C")
    draw = ImageDraw.Draw(image)
    for y in range(0, 128, 4):
        draw.line((0, y, 191, y), fill="#EFD8B6")
    for x in range(0, 192, 4):
        draw.line((x, 0, x, 127), fill="#C5AE89")
    for x in (6, 14, 177, 185):
        draw.rectangle((x, 0, x + 3, 127), fill=NAVY)
    return image


def tischset(m):
    if not m.near:
        m.panel(CREAM, (0, 0, 0.003), 0.574, 0.362, (-90, 0, 0))
        return
    m.box(CREAM, (0, 0, 0.0015), (0.574, 0.362, 0.003), 0.001)
    m.panel(placemat, (0, 0, 0.0034), 0.574, 0.362, (-90, 0, 0))


def glaze():
    image = Image.new("RGB", (384, 384), SALT)
    d = ImageDraw.Draw(image)
    for offset, colour, width in ((11, SEA, 7), (25, GOLD, 3), (59, CREAM, 3)):
        d.ellipse((offset, offset, 383 - offset, 383 - offset), outline=colour, width=width)
    return image


def teller(m):
    if not m.near:
        m.disc(CREAM, (0, 0, 0.012), 0.154, 0.024, sides=24)
        return
    profile = [(0.084, 0), (0.155, 0.022), (0.154, 0.028), (0.129, 0.027), (0.106, 0.011)]
    if not m.fine:
        profile = [(0.089, 0), (0.154, 0.026), (0.106, 0.011)]
    dish = m.lathe(glaze, (0, 0, 0), profile, sides=28)
    dish.uv0 = dish.positions[:, :2] / 0.316 + 0.5


def glas(m):
    """Faceted blue glass with baked highlights, as the game accepts opaque base colour only."""
    if not m.near:
        m.disc(MINT, (0, 0, 0.079), 0.041, 0.158, sides=20)
        return
    if not m.fine:
        m.lathe(JADE, (0, 0, 0), [(0.041, 0), (0.012, 0.023), (0.012, 0.06), (0.044, 0.082)])
        m.disc("#86D5DC", (0, 0, 0.119), 0.044, 0.082, sides=14)
        return
    m.lathe(JADE, (0, 0, 0), [(0.039, 0), (0.043, 0.005), (0.018, 0.013),
                               (0.011, 0.046), (0.043, 0.088)], sides=12)
    m.lathe("#86D5DC", (0, 0, 0), [(0.042, 0.084), (0.046, 0.129), (0.044, 0.16),
                                    (0.04, 0.16), (0.039, 0.107)], sides=12)
    m.disc(SURF, (0, 0, 0.119), 0.041, 0.005, sides=12)
    m.lathe(ICE, (0, 0, 0), [(0.044, 0.157), (0.045, 0.161), (0.04, 0.161), (0.04, 0.157)], sides=12)
    for i in (0, 3, 6, 9):
        a = (i + 0.5) * tau / 12
        m.box(ICE, (0.044 * cos(a), 0.044 * sin(a), 0.125), (0.003, 0.005, 0.051), turn=(0, 0, 360 * a / tau))


def serviette(m):
    """Three pressed folds standing on the plate in the shape of a cutter's sails."""
    m.box(WINE, (0, 0, 0.014), (0.156, 0.062, 0.028), 0.01)
    m.put(CHILLI, gw.loft([[(-0.08, 0.018), (0.075, 0.018), (-0.013, 0.164)]], 0.036, axis="-y",
                          at=(0, 0.035, 0)))
    if m.near:
        m.put(CORAL, gw.loft([[(-0.078, 0.019), (0.052, 0.019), (0.057, 0.121)]], 0.022,
                             axis="-y", at=(0, 0.003, 0)))
        m.put(PEACH, gw.loft([[(-0.065, 0.016), (0.074, 0.016), (-0.059, 0.081)]], 0.016,
                             axis="-y", at=(0, -0.017, 0)))
        if m.fine:
            m.rail(CREAM, [(-0.057, -0.034, 0.075), (0.066, -0.034, 0.017)], 0.002, sides=6)
            m.box(GOLD, (0, -0.034, 0.019), (0.146, 0.008, 0.015), 0.003)


def handle(m):
    if not m.near:
        m.panel(TIN, (0, 0, 0.009), 0.022, 0.211, (-90, 0, 0))
        return
    m.box(INK, (0, -0.051, 0.006), (0.019, 0.108, 0.012), 0.004)
    m.box(GOLD, (0, -0.004, 0.006), (0.02, 0.014, 0.013), 0.003)
    if m.fine:
        for y in (-0.084, -0.031):
            m.disc(HONEY, (0, y, 0.012), 0.003, 0.002, sides=6)


def gabel(m):
    handle(m)
    if m.near:
        m.box(TIN, (0, 0.025, 0.009), (0.01, 0.061, 0.005), 0.002)
        m.box(ICE, (0, 0.057, 0.011), (0.028, 0.023, 0.004))
        for i in (-1.5, -0.5, 0.5, 1.5):
            m.box(TIN, (i * 0.008, 0.086, 0.013), (0.004, 0.043, 0.004), turn=(7, 0, 0))


def messer(m):
    handle(m)
    if m.near:
        shape = [(-0.008, -0.003), (0.008, -0.003), (0.009, 0.116),
                 (-0.002, 0.114), (-0.013, 0.095), (-0.013, 0.03)]
        m.put(TIN, gw.loft([shape], 0.005, at=(0, 0, 0.004)))
        if m.fine:
            m.box(ICE, (0.007, 0.057, 0.009), (0.003, 0.113, 0.002))


def loeffel(m):
    handle(m)
    if m.near:
        m.box(TIN, (0, 0.022, 0.009), (0.011, 0.054, 0.004))
        m.oval(STEEL, (0, 0.07, 0.008), (0.024, 0.036, 0.008), sides=10)
        m.oval(ICE, (0, 0.07, 0.014), (0.021, 0.031, 0.004), sides=10)


def menue(m):
    if not m.near:
        m.box(CREAM, (0, 0, 0.147), (0.19, 0.013, 0.294))
        return
    m.box(NUT, (0, 0, 0.017), (0.209, 0.083, 0.034), 0.008)
    m.box(CEDAR, (0, 0, 0.157), (0.191, 0.014, 0.273), 0.005)
    for sign in (-1, 1):
        m.panel(menu, (0, sign * 0.009, 0.157), 0.173, 0.253, (0, 0, 180 if sign > 0 else 0))
        if m.fine:
            m.box(GOLD, (0, sign * 0.042, 0.016), (0.156, 0.003, 0.006))
