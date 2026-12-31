"""Independently placeable linen, flatware, crockery and menus."""

from math import cos, sin, sqrt, tau

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from examples.finish import ThinGlass
from colour import (CEDAR, CHILLI, CORAL, CREAM, GOLD, HONEY, ICE, INK, NAVY,
                    NUT, PEACH, SALT, SEA, TIN, WINE)
from model import take_face
from prints import clover, menu


def placemat():
    image = Image.new("RGB", (192, 128), "#DBC39C")
    draw = ImageDraw.Draw(image)
    for y in range(0, 128, 4):
        draw.line((0, y, 191, y), fill="#EFD8B6")
    for x in range(0, 192, 4):
        draw.line((x, 0, x, 127), fill="#C5AE89")
    for x in (6, 14, 177, 185):
        draw.rectangle((x, 0, x + 3, 127), fill=NAVY)
    for x in (24, 167):
        for y in range(2, 128, 8):
            draw.line((x, y, x, y + 4), GOLD, 2)
    return image


def tischset(m):
    if not m.near:
        m.panel(CREAM, (0, 0, 0.003), 0.574, 0.362, (-90, 0, 0))
        return
    cloth = m.box(CREAM, (0, 0, 0.0017), (0.574, 0.362, 0.0034), 0.001)
    m.top(cloth, placemat)


def glaze():
    image = Image.new("RGB", (384, 384), SALT)
    d = ImageDraw.Draw(image)
    for offset, colour, width in ((11, SEA, 7), (25, GOLD, 3), (59, CREAM, 3)):
        d.ellipse((offset, offset, 383 - offset, 383 - offset), outline=colour, width=width)
    for i in range(16):
        a = i * tau / 16
        x, y = 192 + 151 * cos(a), 192 + 151 * sin(a)
        if i % 4:
            d.ellipse((x - 3, y - 3, x + 3, y + 3), GOLD)
        else:
            clover(d, x, y, 9, SEA)
    return image


def teller(m):
    if not m.near:
        m.disc(CREAM, (0, 0, 0.012), 0.154, 0.024, sides=24)
        return
    profile = [(0.084, 0), (0.088, 0.004), (0.114, 0.008), (0.153, 0.021),
               (0.155, 0.025), (0.153, 0.028), (0.129, 0.027), (0.106, 0.011)]
    if not m.fine:
        profile = [(0.089, 0), (0.154, 0.026), (0.106, 0.011)]
    dish = m.lathe(glaze, (0, 0, 0), profile, sides=36 if m.fine else 28)
    dish.uv0 = dish.positions[:, :2] / 0.316 + 0.5


STEM, RIM = "#B5C9C8", "#DDE9E6"
CRYSTAL = ThinGlass((.12, .14, .15, 1 - sqrt(.78)), .10)


def glass_wall(m, profile, sides):
    """Leave both ends open where the bowl meets the stem and the rolled lip."""
    wall = m.lathe(CRYSTAL, (0, 0, 0), profile, sides=sides)
    take_face(wall, 2, -1)
    take_face(wall, 2, 1)
    return wall


def glas(m):
    """Batch the inward-facing lining first so the far side shows through the open mouth."""
    sides = 20 if m.fine else 16
    seat, edge = (.016, .061), (.044, .159)
    if m.fine:
        stem = [(.039, 0), (.043, .005), (.016, .011), (.0055, .020), (.0055, .049), seat]
        bowl = [seat, (.037, .077), (.045, .098), (.046, .127), edge]
        lip = [edge, (.04341, .16041), (.042, .161), (.04059, .16041), (.04, .159)]
    else:
        stem = [(.039, 0), (.006, .013), (.006, .052), seat]
        bowl = [seat, (.046, .098), edge]
        lip = [edge, (.042, .161), (.04, .159)]
    m.lathe(STEM, (0, 0, 0), stem, sides=sides)
    lining = [(r - .003, z) for r, z in bowl[:-1]] + [lip[-1]]
    inner = glass_wall(m, lining, sides)
    inner.indices = inner.indices[:, ::-1]
    inner.normals = -inner.normals
    glass_wall(m, bowl, sides)
    m.put(RIM, gw.revolve(lip, sides=m.sides(sides), crease_deg=50))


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
    m.box(INK, (0, -0.0545, 0.006), (0.019, 0.101, 0.012), 0.004)
    m.box(GOLD, (0, -0.004, 0.006), (0.02, 0.014, 0.013), 0.003)
    if m.fine:
        for y in (-0.084, -0.031):
            m.disc(HONEY, (0, y, 0.012), 0.003, 0.002, sides=8)


def gabel(m):
    handle(m)
    if m.near:
        m.box(TIN, (0, 0.025, 0.009), (0.01, 0.061, 0.005), 0.002)
        shoulder = [(-0.005, 0.043), (0.005, 0.043), (0.015, 0.058),
                    (0.015, 0.068), (-0.015, 0.068), (-0.015, 0.058)]
        m.put(ICE, gw.loft([shoulder], 0.004, at=(0, 0, 0.009)))
        for i in (-1.5, -0.5, 0.5, 1.5):
            m.put(TIN, gw.loft([(0.004, 0.004), (0.002, 0.002)], 0.042, axis="+y",
                               at=(i * 0.008, 0.065, 0.011), turn=(7, 0, 0)))


def messer(m):
    handle(m)
    if m.near:
        shape = [(-0.008, -0.003), (0.008, -0.003), (0.009, 0.116),
                 (-0.002, 0.114), (-0.013, 0.095), (-0.013, 0.03)]
        if m.fine:
            shape[2:5] = [(0.009, 0.111), (0.007, 0.115), (0.003, 0.116),
                          (-0.004, 0.112), (-0.011, 0.102), (-0.013, 0.093)]
        m.put(TIN, gw.loft([shape], 0.005, at=(0, 0, 0.004)))
        if m.fine:
            m.box(ICE, (0.006, 0.056, 0.009), (0.003, 0.113, 0.002))


def loeffel(m):
    handle(m)
    if m.near:
        m.box(TIN, (0, 0.022, 0.009), (0.011, 0.054, 0.004))
        profile = [(0.007, 0), (0.016, 0.004), (0.024, 0.012), (0.023, 0.014),
                   (0.015, 0.006), (0.007, 0.002)]
        if not m.fine:
            profile = [(0.007, 0), (0.024, 0.014), (0.007, 0.002)]
        bowl = m.lathe(TIN, (0, 0, 0), profile, sides=16)
        bowl.positions[:, 1] = bowl.positions[:, 1] * 1.5 + 0.07
        bowl.normals[:, 1] /= 1.5
        bowl.normals /= np.linalg.norm(bowl.normals, axis=1, keepdims=True)


def menue(m):
    if not m.near:
        m.box(CREAM, (0, 0, 0.147), (0.19, 0.013, 0.294))
        return
    m.box(NUT, (0, 0, 0.017), (0.209, 0.083, 0.034), 0.008)
    m.framed(CEDAR, (0, 0, 0.157), (0.191, 0.014, 0.273), menu, (0.173, 0.253), 0.005, both=True)
    if m.fine:
        for sign in (-1, 1):
            m.box(GOLD, (0, sign * 0.042, 0.016), (0.156, 0.003, 0.006))
