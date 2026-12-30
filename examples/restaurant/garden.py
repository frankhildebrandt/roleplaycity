"""Planters and low-poly sea lavender for the windowsill and the table."""

from math import cos, sin, tau

import greenware as gw

from colour import CEDAR, COCOA, CREAM, GOLD, JADE, KELP, LEAF, LIME, MINT, NAVY, SALT, SEA


def kasten(m):
    m.box(NAVY, (0, 0, 0.246), (2.03, 0.512, 0.396), 0.038)
    m.box(COCOA, (0, 0, 0.457), (1.97, 0.442, 0.064))
    m.box(SEA, (0, 0, 0.421), (2.1, 0.56, 0.088), 0.021)
    if m.near:
        for x in (-0.797, 0.797):
            m.box(CEDAR, (x, 0, 0.052), (0.155, 0.464, 0.104))
        for x in (-0.957, 0, 0.957):
            m.box(GOLD, (x, -0.257, 0.224), (0.032, 0.027, 0.326))
        for i in range(-7, 8):
            m.box(SEA, (i * 0.127 + 0.063, -0.264, 0.224), (0.08, 0.02, 0.26), 0.009)
    m.solid("box", (0, 0, 0.236), (2.08, 0.55, 0.472))


def leaf(m, angle, reach, h, width, colour):
    c, s = cos(angle), sin(angle)
    points = [(0, 0, 0), (0.48, -1, 0.91), (1, 0, 1), (0.48, 1, 0.91), (0.46, 0, 1.09)]
    vertices = [(c * u * reach - s * v * width, s * u * reach + c * v * width, z * h)
                for u, v, z in points]
    faces = [(4, i, (i + 1) % 4) for i in range(4)]
    faces += [(0, 2, 1), (0, 3, 2)]
    m.put(colour, gw.mesh(vertices, faces, crease_deg=0))


def strandflieder(m):
    if not m.near:
        m.oval(LEAF, (0, 0, 0.18), (0.249, 0.213, 0.216))
        return
    for i in range(26 if m.fine else 11):
        a = i * tau * 0.382
        leaf(m, a, 0.171 + 0.098 * sin(i * 1.78), 0.19 + 0.083 * cos(i * 1.9),
             0.049, (KELP, LEAF, LIME, JADE)[i % 4])
    for i in range(8 if m.fine else 4):
        x, y = 0.149 * cos(i * 2.44), 0.133 * sin(i * 2.44)
        z = 0.365 + 0.087 * cos(i * 5.3)
        colour = ("#9276D3", "#639CDC", CREAM, "#7270BC")[i % 4]
        if m.fine:
            m.rail(KELP, [(0, 0, 0.07), (x, y, z)], 0.006, sides=5)
        m.oval(colour, (x, y, z), (0.045, 0.045, 0.075), sides=8 if m.fine else 6)
        if m.fine:
            m.oval(SALT if i % 4 == 2 else "#B8AAFD", (x, y, z + 0.064),
                   (0.031, 0.031, 0.036), sides=5)


def vase(m):
    n = 24 if m.fine else 14
    profile = [(0.049, 0), (0.066, 0.029), (0.058, 0.097), (0.032, 0.118), (0.031, 0.152)]
    if m.fine:
        profile = [(0.049, 0), (0.06, 0.01), (0.066, 0.029), (0.065, 0.058),
                   (0.058, 0.091), (0.037, 0.113), (0.031, 0.126), (0.031, 0.152)]
    m.lathe(SEA, (0, 0, 0), profile, sides=n)
    if m.near:
        m.disc(GOLD, (0, 0, 0.15), 0.034, 0.012, sides=n)
        m.disc(MINT, (0, 0, 0.064), 0.066, 0.01, sides=n)
