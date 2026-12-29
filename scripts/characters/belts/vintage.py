"""Secondhand counter pieces, unrolled in millimetres around both adult waist blocks."""

import numpy as np

from .pattern import CLASP, DARK, IVORY, MAIN, SHADE, oval


def chain(b, left, right, drop, links, gauge):
    """Interlock oval links along a sagging chain, alternating the plane of the wire."""
    t = np.linspace(0, 1, links + 1)
    ends = np.c_[left + (right - left) * t, -4 - 4 * drop * t * (1 - t)]
    a = np.linspace(0, 2 * np.pi, 13)
    for i, (start, end) in enumerate(zip(ends[:-1], ends[1:])):
        x, y = (start + end) / 2
        dx, dy = end - start
        length = np.hypot(dx, dy)
        tilt = 1.03 if i % 2 else -0.27
        along = (0.50 + 1.7 * gauge / length) * np.cos(a)
        radius = 3.2 * gauge * np.sin(a)
        across = radius * np.cos(tilt) / length
        path = np.c_[x + dx * along - dy * across, y + dy * along + dx * across, 11 + radius * np.sin(tilt)]
        with b.rigid():
            b.tube(CLASP, path, gauge, 5)


def button(b, x, radius, face):
    """Set a four-hole button in a rolled bezel, with two threads through opposite holes."""
    b.plate(oval(x, 0, 2 * radius, 2 * radius, 24), 14, 11)
    b.inlay(oval(x, 0, 1.63 * radius, 1.63 * radius, 24), 14.6, face)
    offset = 0.30 * radius
    for i in (-offset, offset):
        for j in (-offset, offset):
            b.inlay(oval(x + i, j, radius * 0.32, radius * 0.32, 8), 15.1, DARK)
        b.tube(CLASP, [[x - i, -offset, 15], [x, 0, 16], [x + i, offset, 15]], radius * 0.065)


def buttons(b):
    """Suspend two graduated chains from matching buttons on a narrow ribbon."""
    b.strap(18)
    for side in (-1, 1):
        with b.rigid():
            button(b, side * 136, 14, IVORY)
        for where in (39, 57, 97, 193, 265, 338):
            b.stud(side * where, 0, 2.4)
    with b.rigid():
        button(b, 0, 21, SHADE)
    chain(b, -136, 136, 27, 21, 1.45)
    chain(b, -136, 136, 52, 18, 1.85)


def dial(b, x, y):
    """Inlay twelve hour marks and set the hands permanently to ten past ten."""
    b.plate(oval(x, y, 50, 50, 40), 14, 10)
    b.inlay(oval(x, y, 43, 43, 40), 14.7, IVORY)
    b.wire(oval(x, y, 43.5, 43.5, 40), 15.2, 1.45)
    for hour in range(12):
        a = hour * np.pi / 6
        direction = np.array([np.sin(a), np.cos(a)])
        length = 5 if hour % 3 == 0 else 3
        mark = [x, y] + np.array([[19 - length], [19]]) * direction
        b.tape(np.c_[mark, [15.3, 15.3]], length * 0.52, DARK)
    for angle, length, width in ((-55, 12, 2.8), (60, 17, 1.8)):
        a = np.deg2rad(angle)
        hand = [x, y] + np.array([[-3], [length]]) * [-np.sin(a), np.cos(a)]
        b.tape(np.c_[hand, [16, 16]], width, DARK, crown=0.5)
    b.stud(x, y, 2.3, CLASP, 17.1, 12)


def watch(b):
    """Hook the watch bow into its keeper and return the fine chain to a stud by the buckle."""
    b.strap(26)
    b.prong(37, 29, radius=2.3)
    b.keeper(-49, 30)
    b.stud(-49, -4, 4, CLASP, 14, 12)
    b.keeper(84, 31, 16, MAIN)
    chain(b, -49, 78, 34, 15, 1.14)
    with b.rigid():
        b.wire(oval(84, -3, 16, 15), 12, 1.7)
        b.stud(84, -11, 4.2, CLASP, 15, 12)
        dial(b, 84, -36)


CUTS = (buttons, watch)
