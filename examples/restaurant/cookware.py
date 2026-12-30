"""Countertop equipment, a rack and enamel cookware."""

import greenware as gw

from colour import (CEDAR, CHILLI, COCOA, CORAL, CREAM, GOLD, ICE, INK, IRON, OAK,
                    SLATE, STEEL, TIN)
from surfaces import oak


def topf(m):
    n = 32 if m.fine else 24
    m.lathe(CHILLI, (0, 0, 0), [(0.126, 0), (0.161, 0.026), (0.168, 0.18),
                                (0.155, 0.188), (0.152, 0.026)], sides=n)
    if m.near:
        m.lathe(CREAM, (0, 0, 0), [(0.168, 0.169), (0.169, 0.195), (0.153, 0.195), (0.153, 0.169)], sides=n)
        for side in (-1, 1):
            m.rail(IRON, [(side * 0.153, -0.064, 0.139), (side * 0.232, -0.064, 0.166),
                          (side * 0.232, 0.064, 0.166), (side * 0.153, 0.064, 0.139)], 0.014, 0.03)
        if m.fine:
            m.disc(CORAL, (0, 0, 0.079), 0.166, 0.009, sides=n)
            m.disc(IRON, (0, 0, 0.018), 0.152, 0.018, sides=n)


def deckel(m):
    n = 32 if m.fine else 24
    m.lathe(CHILLI, (0, 0, 0), [(0.171, 0), (0.174, 0.012), (0.151, 0.029), (0.077, 0.048), (0.021, 0.051)],
            sides=n)
    if m.near:
        m.disc(GOLD, (0, 0, 0.049), 0.036, 0.019, sides=14)
        m.oval(IRON, (0, 0, 0.072), (0.042, 0.042, 0.025), sides=18 if m.fine else 12)
        if m.fine:
            m.disc(CREAM, (0, 0, 0.011), 0.176, 0.01, sides=n)


def pfanne(m):
    n = 36 if m.fine else 24
    m.lathe(IRON, (0, 0, 0), [(0.123, 0), (0.186, 0.057), (0.187, 0.072), (0.177, 0.072),
                               (0.121, 0.012)], sides=n)
    m.box(SLATE, (0.232, 0, 0.086), (0.177, 0.041, 0.023), turn=(0, -13, 0))
    if m.near:
        m.box(CEDAR, (0.36, 0, 0.114), (0.221, 0.059, 0.046), 0.018, (0, -13, 0))
        m.lathe(STEEL, (0, 0, 0), [(0.187, 0.062), (0.188, 0.073), (0.179, 0.073), (0.179, 0.062)], sides=n)
        if m.fine:
            m.disc(GOLD, (0.421, 0, 0.151), 0.01, 0.008, sides=10)


def brett(m):
    board = m.box(CEDAR, (0, 0, 0.021), (0.585, 0.379, 0.042), 0.013)
    if m.near:
        m.top(board, oak)
        m.box(OAK, (0.331, 0, 0.021), (0.177, 0.096, 0.039), 0.016)
        if m.fine:
            m.disc(COCOA, (0.378, 0, 0.042), 0.017, 0.004, sides=20)


def kochmesser(m):
    m.box(IRON, (0.118, 0, 0.015), (0.163, 0.039, 0.03), 0.011)
    outline = [(-0.236, 0.022), (-0.178, -0.016), (-0.124, -0.036), (0.039, -0.04), (0.039, 0.022)]
    m.put(TIN, gw.loft([outline], 0.007, at=(0, 0, 0.011)))
    if m.near:
        m.box(STEEL, (0.042, 0, 0.015), (0.021, 0.042, 0.031), 0.006)
        if m.fine:
            for x in (0.073, 0.119, 0.166):
                m.disc(ICE, (x, 0, 0.03), 0.006, 0.004, sides=12)


def bord(m):
    shelf = m.box(OAK, (0, 0, 0.308), (2.12, 0.39, 0.061), 0.009)
    if m.near:
        m.top(shelf, oak)
        for x in (-0.789, 0.789):
            m.box(INK, (x, 0.165, 0.143), (0.065, 0.049, 0.286))
            m.box(INK, (x, 0.003, 0.26), (0.065, 0.326, 0.045))
            m.rail(GOLD, [(x, -0.133, 0.258), (x, 0.156, 0.044)], 0.018)
        if m.fine:
            m.disc(GOLD, (0, -0.173, 0.412), 0.012, 2.094, "+x", 10)
            for x in (-1.023, 0, 1.023):
                m.disc(GOLD, (x, -0.173, 0.368), 0.013, 0.091, sides=8)
    m.solid("shelf", (0, 0, 0.308), (2.12, 0.39, 0.061))
