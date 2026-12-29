"""Dockfalte work suits. Keep each tool on the moving panel which carries it."""

import numpy as np

from bottoms.hardware import Mount
from costumes.fabric import ACCENT, BAND, PEARL, PRINT, STITCH
from workshop.trim import panel

from .trim import buckle, stamp, stand, stripe, welt


def welder(shell, pattern, block):
    """Protect the fastening under an offset fly and close both chests with pointed flaps."""
    stand(shell, block.shoulder, 0.094, BAND)
    with panel(shell, pattern) as front:
        top = block.shoulder + 0.015
        stripe(front, (0, top), (0.014, block.hip), 0.043, BAND)
        stripe(front, (0.020, top), (0.034, block.hip), 0.004, STITCH, 0.004)
        for sign in (-1, 1):
            at = np.array([sign * 0.093, top - 0.197])
            front.pad(at, 0.086, 0.105, 0.008, PRINT, point=0.009)
            front.pad(at + [0, 0.041], 0.090, 0.037, 0.012, ACCENT, point=0.014)
            front.button(at[0], at[1] + 0.022, 0.005, 0.014)
            welt(front, [sign * 0.107, block.waist - 0.077], sign * 0.043, 0.065)
    with panel(shell, pattern, 180) as back:
        stamp(back, [0, block.shoulder - 0.170], 0.120)
    with panel(shell, pattern, -49) as side:
        at = side.leg(-1, 203)
        side.pad(at, 0.077, 0.194, 0.005, BAND, follow=-1)
        stripe(side, at + [-0.037, 0.091], at + [0.037, 0.091], 0.013, ACCENT, 0.008)


def carpenter(shell, pattern, block):
    """Eight pearl buttons close the waistcoat above twin trouser zips and a folding rule."""
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            for height in np.linspace(block.waist + 0.028, block.shoulder - 0.145, 4):
                front.button(sign * 0.048, height, 0.008, 0.003)
            welt(front, (sign * 0.096, block.waist + 0.068), -sign * 0.012, 0.060)
            fly = np.linspace([sign * 0.065, block.waist - 0.064], [sign * 0.049, block.hip - 0.075], 14)
            front.zipper(fly)
        stripe(front, [0, block.shoulder - 0.136], [0, block.waist - 0.018], 0.005, STITCH)
    with panel(shell, pattern, 180) as back:
        stripe(back, [-0.097, block.waist + 0.037], [0.097, block.waist + 0.037], 0.024, BAND)
        buckle(back, 0, block.waist + 0.037, 0.034, 0.032)
    with panel(shell, pattern, 51) as side:
        at = side.leg(1, 212)
        side.pad(at, 0.077, 0.201, 0.014, BAND, point=0.010, follow=1)
        joint = Mount(side, at + [0, 0.10], 0.009)
        for i in range(-2, 3):
            joint.bar((9*i, -27, 0), (9*i + 5, 82 - 4 * (i % 2), 0), 4, ACCENT, depth=3)
        stripe(side, at + [-0.036, 0.086], at + [0.036, 0.086], 0.014, STITCH, 0.017)


def chef(shell, pattern, block):
    """Pipe the double-breasted bib and knot the apron strings over one hip."""
    stand(shell, block.shoulder, 0.083, PRINT, 0.25)
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            for height in np.linspace(block.shoulder - 0.057, block.waist + 0.048, 5):
                x = sign * (0.056 + 0.077 * (height - block.waist))
                front.button(x, height, 0.0075)
        t = np.linspace(0, 1, 37)
        y = np.linspace(block.shoulder + 0.014, block.waist + 0.019, len(t))
        fold = np.column_stack((0.122 - 0.047 * t - 0.108 * (1 - t)**13, y))
        front.tape(fold, 0.006, ACCENT)
        x, y = 0.094, block.waist
        for sign in (-1, 1):
            end = (x + 0.034 * sign, y - 0.150 + 0.020 * sign)
            stripe(front, (x + sign * 0.005, y), end, 0.021, ACCENT, 0.005 + 0.0007 * sign)
        front.pad((x, y), 0.034, 0.036, 0.008, BAND)
    with panel(shell, pattern, -39) as side:
        at = side.leg(-1, 21)
        stripe(side, at + [0.010, 0.113], at + [-0.017, -0.084], 0.073, PRINT, 0.008)
        for offset in (-0.047, -0.059):
            stripe(side, at + [-0.046, offset], at + [0.020, offset - 0.009], 0.004, ACCENT, 0.010)
    with panel(shell, pattern, 180) as back:
        stamp(back, [0, block.shoulder - 0.077], 0.056)


def rescue(shell, pattern, block):
    """Secure the radio on the shoulder and stow the shears with their two loops exposed."""
    stand(shell, block.shoulder, 0.087, BAND, 0.45)
    with panel(shell, pattern) as front:
        front.zipper(np.linspace([0, block.shoulder + 0.011], [0, block.hip - 0.041], 43))
        pocket = np.array([-0.089, block.shoulder - 0.198])
        front.pad(pocket, 0.079, 0.095, 0.010, BAND, point=0.008)
        stripe(front, pocket + [0.024, 0.11], pocket + [0.024, 0.034], 0.009, BAND, 0.007)
        for h in (0.018, 0.005, -0.008):
            stripe(front, pocket + [-0.025, h], pocket + [0.025, h], 0.005, STITCH, 0.013)
        stamp(front, [0.086, block.shoulder - 0.194], 0.082)
    with panel(shell, pattern, 180) as back:
        stamp(back, [0, block.shoulder - 0.222], 0.123)
    with panel(shell, pattern, 47) as side:
        at = side.leg(1, 213)
        side.pad(at, 0.124, 0.143, 0.010, BAND, point=0.008, follow=1)
        for sign in (-1, 1):
            hinge = at + [0, 0.054]
            grip = at + [sign * 0.022, 0.101]
            stripe(side, hinge, grip, 0.007, PEARL, 0.006)
            Mount(side, grip, 0.008).ring([0, 1], 16, 11, 3)
        stripe(side, at + [-0.058, 0.062], at + [0.058, 0.062], 0.020, ACCENT, 0.012)
    with panel(shell, pattern, -47) as side:
        side.pocket(side.leg(-1, 207), 0.127, 0.143, 0.012)


def waders(shell, pattern, block):
    """Cross the braces at the back and clamp them to the high bib above a handwarmer."""
    shoulder = block.shoulder
    with panel(shell, pattern) as front:
        for sign in (-1, 1):
            x = sign * 0.095
            buckle(front, x, shoulder - 0.128, 0.045, 0.036, 0.007)
        centre = np.array([0, shoulder - 0.237])
        front.pad(centre, 0.206, 0.104, 0.011, PRINT, point=0.013)
        front.zipper(np.linspace(centre + [-0.082, 0.024], centre + [0.082, 0.024], 16), 0.014)
        stamp(front, centre + [0.051, -0.014], 0.041, ACCENT, 0.014)
    with panel(shell, pattern, 180) as back:
        back.pad((0, shoulder - 0.116), 0.057, 0.057, 0.007, PRINT, point=0.012)
