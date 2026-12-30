"""Galley units on a 1.20 m grid. Work surfaces finish at 92 cm."""

import greenware as gw

from colour import (CHILLI, CORAL, CREAM, GOLD, ICE, INK, IRON, JADE, NAVY,
                    SEA, SLATE, STEEL, TIN)


def chassis(m, height=0.92, colour=STEEL):
    m.box(IRON, (0, 0, 0.068), (1.104, 0.718, 0.136))
    m.box(colour, (0, 0, (height + 0.063) / 2), (1.19, 0.802, height - 0.143), 0.017)
    m.solid("unit", (0, -0.015, height / 2), (1.196, 0.91, height))


def counter(m, finish=TIN):
    m.box(finish, (0, 0, 0.89), (1.2, 0.88, 0.06), 0.012)
    if m.near:
        m.box(finish, (0, 0.405, 0.963), (1.194, 0.065, 0.092), 0.012)


def handle(m, x, z, width, finish=GOLD):
    m.box(finish, (x, -0.517, z), (width, 0.045, 0.041), 0.012)
    if m.fine:
        for sign in (-1, 1):
            m.box(finish, (x + sign * (width / 2 - 0.034), -0.473, z), (0.032, 0.088, 0.031), 0.006)


def arbeitstisch(m):
    chassis(m, colour=INK)
    counter(m, CREAM)
    if m.near:
        for z in (0.247, 0.497, 0.747):
            m.box(SEA, (0, -0.43, z), (1.132, 0.068, 0.225), 0.017)
            handle(m, 0, z + 0.021, 0.39)
            if m.fine:
                m.box(JADE, (0, -0.465, z - 0.078), (0.987, 0.011, 0.008))


def spuele(m):
    chassis(m, colour=SLATE)
    m.box(IRON, (0, 0, 0.854), (1.164, 0.819, 0.015))
    for x in (-0.394, 0.394):
        m.box(TIN, (x, 0, 0.89), (0.412, 0.88, 0.06), 0.012)
    if not m.near:
        return
    for y in (-0.393, 0.393):
        m.box(STEEL, (0, y, 0.89), (0.376, 0.094, 0.06))
    for x in (-0.286, 0.286):
        m.box(STEEL, (x, -0.426, 0.48), (0.551, 0.075, 0.706), 0.017)
        handle(m, x, 0.744, 0.256, ICE)
    m.disc(IRON, (0, 0.38, 0.945), 0.069, 0.084)
    m.rail(ICE, [(0, 0.38, 0.945), (0, 0.38, 1.35), (0, 0.022, 1.35), (0, 0.022, 1.208)],
           0.027, 0.097, sides=14 if m.fine else 8)
    if m.fine:
        m.disc(STEEL, (0, 0.022, 1.207), 0.039, 0.077)
        m.disc(TIN, (0, 0.01, 0.865), 0.057, 0.013)
        m.disc(IRON, (0, 0.01, 0.873), 0.036, 0.01, sides=12)
        for side in (-1, 1):
            m.disc(SLATE, (side * 0.127, 0.38, 0.97), 0.03, 0.107, sides=12)
            m.disc(CHILLI if side < 0 else NAVY, (side * 0.127, 0.38, 1.028), 0.027, 0.014, sides=12)
            for i in range(6):
                m.box(STEEL, (side * (0.244 + i * 0.056), 0, 0.926), (0.022, 0.64, 0.014), 0.005)


def controls(m, z):
    m.box(IRON, (0, -0.441, z), (1.145, 0.074, 0.146), 0.013)
    for i in range(5):
        x = (i - 2) * 0.196
        m.disc(GOLD if i == 0 else ICE, (x, -0.494, z), 0.045, 0.056, "+y", 20 if m.fine else 12)
        if m.fine:
            m.box(IRON, (x, -0.526, z + 0.018), (0.009, 0.009, 0.034))
    m.disc(CORAL, (0.519, -0.481, z), 0.016, 0.015, "+y", 10)


def oven_door(m, z, finish):
    m.box(finish, (0, -0.433, z), (1.121, 0.076, 0.541), 0.024)
    m.box(IRON, (0, -0.48, z - 0.04), (0.897, 0.026, 0.337), 0.012)
    handle(m, 0, z + 0.176, 0.948, TIN)
    if m.fine:
        m.box(SLATE, (0, -0.498, z - 0.04), (0.815, 0.013, 0.256))
        for dy in (-0.094, 0, 0.094):
            m.box(STEEL, (0, -0.508, z - 0.044 + dy), (0.748, 0.01, 0.012))


def herd(m):
    chassis(m, colour=CHILLI)
    counter(m, IRON)
    if not m.near:
        return
    oven_door(m, 0.421, CHILLI)
    controls(m, 0.783)
    for x in (-0.285, 0.285):
        for y in (-0.202, 0.202):
            m.disc(SLATE, (x, y, 0.929), 0.172, 0.018, sides=32 if m.fine else 20)
            m.disc(IRON, (x, y, 0.94), 0.121, 0.019, sides=24 if m.fine else 16)
            if m.fine:
                for angle in (0, 90):
                    m.box(STEEL, (x, y, 0.952), (0.357, 0.019, 0.018), turn=(0, 0, angle))


def ofen(m):
    chassis(m, 1.968, SLATE)
    m.box(TIN, (0, 0, 1.938), (1.198, 0.853, 0.06), 0.018)
    if m.near:
        for h in (0.583, 1.412):
            oven_door(m, h, TIN)
            controls(m, h + 0.359)
        if m.fine:
            for i in range(4):
                m.box(IRON, (0, -0.407, 0.151 + 0.032 * i), (0.888, 0.019, 0.017))


def kuehlschrank(m):
    chassis(m, 2.286)
    m.box(SLATE, (0, 0, 2.245), (1.199, 0.851, 0.082), 0.018)
    if not m.near:
        return
    for side in (-1, 1):
        m.box(TIN, (side * 0.293, -0.452, 0.966), (0.561, 0.11, 1.662), 0.033)
        m.box(IRON, (side * 0.072, -0.54, 1.047), (0.035, 0.066, 0.686), 0.014)
        if m.fine:
            for z in (0.73, 1.364):
                m.box(ICE, (side * 0.072, -0.538, z), (0.045, 0.079, 0.064), 0.018)
    m.box(IRON, (0, -0.425, 1.993), (1.098, 0.066, 0.309), 0.013)
    m.box(JADE, (0.355, -0.462, 1.993), (0.255, 0.012, 0.094))
    for i in range(5):
        m.box(STEEL, (-0.141, -0.463, 1.885 + 0.052 * i), (0.693, 0.012, 0.019))


def spuelmaschine(m):
    chassis(m, colour=SLATE)
    counter(m)
    if m.near:
        m.box(TIN, (0, -0.434, 0.406), (1.129, 0.077, 0.557), 0.029)
        m.box(IRON, (0, -0.414, 0.769), (1.141, 0.074, 0.136))
        m.box(JADE, (-0.316, -0.459, 0.768), (0.184, 0.018, 0.059))
        handle(m, 0, 0.593, 0.692, STEEL)
        if m.fine:
            for i in range(4):
                m.disc(CORAL if i == 3 else ICE, (0.149 + i * 0.098, -0.462, 0.769), 0.024, 0.031, "+y", 18)


def abzug(m):
    m.box(IRON, (0, 0, 0.083), (2.454, 1.119, 0.166), 0.03)
    m.put(STEEL, gw.loft([(2.401, 1.076), (1.43, 0.73)], 0.435, at=(0, 0, 0.16)))
    m.box(SLATE, (0, 0, 1.237), (1.351, 0.682, 1.408))
    if m.near:
        m.box(TIN, (0, -0.553, 0.121), (2.404, 0.068, 0.104), 0.013)
        for x in (-0.723, 0, 0.723):
            m.box(CREAM, (x, -0.418, 0.006), (0.547, 0.08, 0.026))
        if m.fine:
            for i in range(-10, 11):
                m.box(SLATE, (i * 0.101, 0.06, 0.002), (0.046, 0.693, 0.023), 0.009)
            for x in (0.871, 0.97, 1.069):
                m.disc(CHILLI, (x, -0.594, 0.123), 0.022, 0.031, "+y", 16)
    m.solid("hood", (0, 0, 0.262), (2.44, 1.106, 0.524))
