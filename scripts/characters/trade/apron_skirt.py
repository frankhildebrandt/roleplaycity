"""Join the apron to the dress only along its rolled perimeter, leaving no hidden lap faces."""

import numpy as np

from dresses.bindings import shifted
from dresses.movement import settle
from dresses.shell import strip
from needlework import FACING
from underwear.panels import BAND, CLOTH, STITCH


def apron_row(skirt, row, front):
    """Raise the flap off the skirt and let the two corners curl slightly above the centre."""
    angle = skirt.angle[front]
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    cloth = row[front]
    t = (skirt.waist - cloth[:, 1]) / skirt.length
    ripple = np.cos(10 * angle + 1.2 * t)
    relief = 0.004 + t * (0.008 + 0.006 * ripple)
    raised = shifted(cloth, radial * relief[:, None])
    raised[:, 1] += 0.022 * t**4 * (np.sin(angle)**4 + 0.31 * ripple)
    return raised


def skirt_panels(shell, skirt, waist):
    """Turn the side and lower edges down onto the same weighted rings used by the seat shader."""
    front = np.arange(-12, 13)
    rear = np.arange(12, len(skirt.angle) - 11)
    drops = np.r_[np.linspace(0.026, skirt.length - 0.086, 16), skirt.length - 0.079]
    trim = np.where(abs(front[:-1] + 0.5) > 11, BAND, CLOTH)
    previous = flap = None
    for i, drop in enumerate(drops):
        row = skirt.ring(drop)
        settle(skirt.model, skirt.cut, row)
        ring = shell.add(row)
        panel = shell.add(apron_row(skirt, row, front))
        if i == 0:
            shell.sew(waist, ring[::-1])
            shell.band(ring[front], panel, BAND, False)
        else:
            shell.band(previous[rear], ring[rear], FACING, False)
            role = BAND if i == len(drops) - 1 else np.repeat(trim, 2)[:, None]
            shell.panel(strip(flap, panel, False), role)
            shell.outside.append(shell.faces[-1])
            for side in (0, -1):
                cloth = [flap[side], panel[side]]
                lining = [previous[front[side]], ring[front[side]]]
                a, b = (cloth, lining) if side == 0 else (lining, cloth)
                shell.band(a, b, STITCH, False)
        previous, flap = ring, panel
    shell.band(flap, previous[front], BAND, False)
    for hem in (0.040, 0.014, 0.008, 0):
        row = skirt.ring(skirt.length - hem)
        settle(skirt.model, skirt.cut, row)
        rim = shell.add(row)
        shell.band(previous, rim, STITCH if hem == 0.008 else FACING)
        previous = rim
    return previous
