"""Motorsport, stage, express deliveries, wrestling and the skate park."""

import numpy as np

from coats.collars import hood, neckline
from costumes.fabric import ACCENT, BAND, PEARL, PRINT, STITCH
from workshop.trim import panel

from .trim import buckle, stamp, stand, stripe, welt


def racing(shell, pattern, block):
    """Run the closure out to the hip, leaving room for a padded belt and shoulder tabs."""
    stand(shell, block.shoulder, 0.084, ACCENT)
    with panel(shell, pattern) as front:
        top, bottom = block.shoulder + 0.016, block.waist + 0.026
        t = np.linspace(0, 1, 33)
        front.zipper(np.column_stack((0.082 * t**1.8, top + (bottom - top) * t)))
        for sign in (-1, 1):
            start = [sign * 0.086, block.shoulder + 0.025]
            end = [sign * 0.154, block.shoulder - 0.015]
            stripe(front, start, end, 0.037, ACCENT, 0.005)
            front.button(sign * 0.103, block.shoulder + 0.012, 0.0056, 0.007)
        end = [-0.047, block.waist]
        stripe(front, [0.096, block.waist], end, 0.038, ACCENT, 0.004)
        front.button(*end, 0.007, 0.006)
        stamp(front, [-0.073, block.shoulder - 0.121], 0.070)
    with panel(shell, pattern, 180) as back:
        for i in range(4):
            h = block.waist + 0.040 + i * 0.016
            stripe(back, [-0.074, h], [0.074, h], 0.007, BAND)
        stamp(back, [0, block.shoulder - 0.117], 0.093)


def stage(shell, pattern, block):
    """Turn out a pair of tall pointed revers, with a fan of rays at the back."""
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            t = np.linspace(0, 1, 19)
            y = block.shoulder + 0.026 - 0.213 * t
            inner = np.column_stack((sign * (0.078 - 0.076 * t), y))
            width = np.interp(t, [0, 0.24, 0.33, 0.38, 1], [0.024, 0.078, 0.033, 0.068, 0.004])
            outer = inner + np.column_stack((sign * width, 0.009 * np.sin(t * np.pi)))
            front.patch(inner, outer, ACCENT, 0.005, 6)
            front.patch(outer - [sign * 0.004, 0], outer, PEARL, 0.006, 2)
        for i in range(3):
            front.button(0, block.shoulder - 0.198 - 0.041 * i, 0.007)
        buckle(front, 0.0, block.waist + 0.022, 0.090, 0.060)
    with panel(shell, pattern, 180) as back:
        for index in range(-3, 4):
            tip = [index * 0.043, block.shoulder - 0.044 - index**2 * 0.012]
            root = [index * 0.014, block.waist + 0.064]
            stripe(back, root, tip, 0.013, ACCENT)
            back.button(*tip, 0.0065)


def courier(shell, pattern, block):
    """Strap a zipped document wallet across the chest of a short-legged courier suit."""
    shoulder = block.shoulder
    with panel(shell, pattern) as front:
        pocket = np.array([0, shoulder - 0.177])
        front.pad(pocket, 0.234, 0.123, 0.018, ACCENT, edge=BAND, point=0.015)
        front.zipper(np.linspace(pocket + [-0.083, 0.019], pocket + [0.090, 0.038], 14), 0.022)
        stamp(front, pocket + [0.060, -0.024], 0.045, BAND, 0.023)
        for sign in (-1, 1):
            welt(front, [sign * 0.101, block.hip + 0.023], sign * 0.068)
    with panel(shell, pattern, 180) as back:
        stamp(back, [0.071, shoulder - 0.102], 0.069)
    with panel(shell, pattern, -44) as side:
        side.pad(side.leg(-1, 186), 0.079, 0.112, 0.007, STITCH, follow=-1)


def wrestling(shell, pattern, block):
    """Keep hard fasteners off the mat and the centre of the singlet unencumbered."""
    with panel(shell, pattern) as front:
        stamp(front, [0, block.shoulder - 0.146], 0.071)
    with panel(shell, pattern, 180) as back:
        stamp(back, [0, block.shoulder - 0.175], 0.108)


def skater(shell, pattern, block):
    """Collapse the hood behind the neck and round off both openings of the muff pocket."""
    neck, angle = neckline(shell, 36)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    hood(shell, neck, radial, block.shoulder, "down")
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            eye = [sign * 0.054, block.shoulder - 0.044]
            tip = [sign * 0.021, block.shoulder - 0.187 + sign * 0.023]
            front.button(*eye, 0.0065)
            stripe(front, eye, tip, 0.006, ACCENT, 0.006)
            stripe(front, tip, np.add(tip, [0, -0.014]), 0.007, PEARL, 0.006)
        t = np.linspace(0, 1, 16)
        reach = 0.078 + 0.057 * np.sin(t * np.pi * 0.57)**2
        y = block.waist + 0.089 - 0.144 * t
        left, right = [np.column_stack((sign * reach, y)) for sign in (-1, 1)]
        front.patch(left, right, BAND, 0.006, 15)
        for edge in (left, right):
            front.tape(edge[2:-3], 0.012, ACCENT, 0.008)
        stamp(front, [0, block.waist + 0.014], 0.083, ACCENT, 0.008)
    with panel(shell, pattern, 180) as back:
        back.pad(back.leg(-1, 91), 0.116, 0.113, 0.005, BAND, point=0.016)
    for sign in (-1, 1):
        with panel(shell, pattern, sign * 54) as side:
            at = side.leg(sign, 197)
            side.pad(at, 0.126, 0.125, 0.010, BAND, follow=sign)
            stripe(side, at + [-0.053, 0.048], at + [0.053, 0.040], 0.011, ACCENT, 0.011)
