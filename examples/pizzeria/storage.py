"""Kitchen stores in reusable crates, a recirculating cooler and staff lockers."""

from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import screen
from examples.kneipe.brand import text
from palette import (BASIL, BRASS, COFFEE, CREAM, GOLD, HONEY, ICE, INK, IRON, LEAF,
                     LINEN, MILK, MOSS, PINE, RED, STEEL, TIN, TOMATO, WINE)


def produce(m, x, z, kind):
    tint = (MOSS, RED, HONEY)[kind]
    m.box(tint, (x, 0, z+.079), (.661, .49, .158), .008)
    if not m.near:
        return
    m.box(INK, (x, 0, z+.161), (.608, .452, .013))
    m.box(tint, (x, -.242, z+.143), (.685, .04, .035))
    m.box(LINEN, (x, -.248, z+.071), (.197, .009, .067))
    if m.fine:
        for side in (-1, 1):
            m.box(INK, (x+side*.208, -.246, z+.081), (.141, .012, .038), .005)
    if kind == 2:
        for i in range(-1, 2):
            for j in (-1, 1):
                u, v = x+.196*i, j*.098
                m.disc(MILK, (u, v, z+.208), .088, .121, sides=12)
                m.disc(PINE, (u, v, z+.277), .091, .022, sides=12)
        return
    for i in range(5):
        for j in range(3 if m.fine else 1):
            u, v = x+.12*(i-2), -.135+j*.134
            if kind == 0:
                m.oval(LEAF if (i+j)%2 else BASIL, (u, v, z+.208),
                       (.058, .104, .061), (32, 0, i*24), 6)
            else:
                m.oval(TOMATO if i % 2 else RED, (u, v, z+.196), (.062, .067, .055), sides=6)
                if m.fine:
                    m.box(BASIL, (u, v, z+.252), (.026, .026, .015))


def shelves(m):
    m.solid("shelves", (0, 0, 1.05), (1.55, .636, 2.10))
    for x in (-.747, .747):
        for y in (-.29, .29):
            m.box(STEEL, (x, y, 1.05), (.053, .056, 2.10))
    for i in range(5):
        h = .231+.462*i
        m.box(TIN, (0, 0, h), (1.47, .627, .055), .013)
        if i < 4:
            produce(m, -.348, h+.028, i % 3)
            produce(m, .348, h+.028, (i+1) % 3)


def cooler(m):
    def temperature():
        image = Image.new("RGB", (192, 96), INK)
        text(ImageDraw.Draw(image), 96, 48, "+4 °C", 61, ICE, "sans")
        return image

    m.solid("unit", (0, 0, 0), (1.56, .47, .648))
    m.box(ICE, (0, 0, 0), (1.56, .47, .648), .024)
    m.framed(IRON, (.541, -.245, .044), (.296, .047, .169), screen(temperature), (.251, .125))
    for x in (-.467, .085):
        m.disc(INK, (x, -.238, 0), .244, .028, "+y", 40 if m.fine else 24)
        if m.near:
            for i in range(6):
                a = tau*i/6
                m.oval(STEEL, (x+.136*cos(a), -.255, .136*sin(a)), (.087, .016, .045),
                       (0, -60*i+22, 0), 8)
            m.disc(TIN, (x, -.275, 0), .06, .038, "+y", 24 if m.fine else 16)
            for i in range(-3, 4):
                m.box(TIN, (x, -.28, .064*i), (2*(.244**2-(.064*i)**2)**.5, .012, .012))


def numbers():
    image = Image.new("RGB", (512, 72), CREAM)
    d = ImageDraw.Draw(image)
    for i in range(4):
        text(d, 64+i*128, 34, f"0{i+1}", 58, INK, "sans")
    return image


def lockers(m):
    """Vent slots, enamel number plates and brass padlocks on a raised steel base."""
    m.solid("locker", (0, 0, 1.014), (2.116, .567, 2.028))
    m.box(INK, (0, 0, 1.014), (2.116, .567, 2.028), .018)
    for i, tint in enumerate((PINE, MOSS, WINE, MOSS)):
        x = (i-1.5)*.518
        m.box(tint, (x, -.285, 1.067), (.499, .042, 1.87), .012)
        if m.near:
            m.box(BRASS, (x, -.316, 1.64), (.182, .026, .111))
            corners = [(0, 0), (1, 0), (1, 1), (0, 1)]
            frame = [(x+(a-.5)*.154, -.331, 1.64+(b-.5)*.086) for a, b in corners]
            uv = [((a+i)/4, 1-b) for a, b in corners]
            m.put(numbers, gw.mesh(frame, [(0, 1, 2), (0, 2, 3)], uv0=uv))
            for z in (.248, 1.786):
                for j in range(3):
                    m.box(INK, (x, -.313, z+.043*j), (.294, .018, .019))
            m.box(COFFEE, (x+.171, -.32, 1.14), (.081, .035, .202))
            m.rail(TIN, [(x+.17, -.345, 1.06), (x+.17, -.39, 1.06),
                         (x+.17, -.39, 1.21), (x+.17, -.345, 1.21)], .013, .02, sides=12 if m.fine else 8)
            if i != 2:
                m.box(GOLD, (x+.17, -.395, 1.046), (.07, .049, .072), .006)
                if m.fine:
                    m.disc(INK, (x+.17, -.421, 1.052), .009, .006, "+y", 12)
                    m.box(INK, (x+.17, -.421, 1.042), (.008, .005, .019))
