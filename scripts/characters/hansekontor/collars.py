"""Stand, roll and fall of the collar, measured on the actual neck seam of each rig."""

import numpy as np

from coats.collars import neckline
from complexion import fade
from dresses.bindings import shifted
from dresses.shell import unit
from needlework import FACING
from tops.collars import stand
from underwear.panels import BAND, CLOTH, STITCH


def upright(front, height, role=BAND, *, rolled=False):
    """Raise a continuous band while allowing for the slope from the nape to the throat."""
    shell = front.shell
    edge, angle = neckline(shell, 40)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    shoulder = fade(0.026, 0.102, edge[:, 1] - front.shoulder)
    rise = height * 0.001 * (1 - 0.71 * shoulder)
    crest = shifted(edge, -(0.003 + 0.009 * np.sin(angle)**2)[:, None] * radial)
    crest[:, 1] += rise
    base = shifted(edge, 0.009 * radial + [0, -0.006, 0])
    lip = shifted(crest, 0.002 * radial + [0, -0.002, 0])
    inside = shifted(0.55 * crest + 0.45 * base, -0.003 * radial)
    if rolled:
        turn = shifted(lip, 0.007 * radial + [0, -0.004, 0])
        fold = shifted(0.76 * base + 0.24 * turn, 0.010 * radial)
        shell.facing([crest, lip, turn, fold, base], [STITCH, role, role, FACING], inside)
    else:
        turn = 0.90 * base + 0.10 * lip
        shell.facing([crest, lip, turn, base], [STITCH, role, STITCH], inside)


def leaf(front, back, stop, length, spread, *, rise=24, round_tip=0, role=CLOTH):
    """Turn the two leaves down from one curved stand and lay their ends against the chest."""
    edge = stand(front.shell, front.shoulder - 0.001 * stop)[::2]
    x, y, z = edge[:, :3].T
    radial = unit(np.column_stack((x, np.zeros_like(x), z + 0.023)))
    shoulder = fade(0.028, 0.098, y - front.shoulder)
    crest = shifted(edge, (0.004 - 0.008 * shoulder)[:, None] * radial)
    crest[:, 1] += 0.001 * rise * (1 - 0.64 * shoulder)
    roll = shifted(crest, 0.006 * radial + [0, -0.003, 0])

    tip = shifted(edge, (0.024 + 0.008 * shoulder)[:, None] * radial)
    tip[:, 1] -= 0.034 - 0.019 * shoulder
    reach = np.minimum(np.arange(len(edge)), np.arange(len(edge))[::-1])
    point = np.clip(1 - reach / 7, 0, 1)
    shoulder_edge = tip[np.where(x > 0, 7, -8), :2]
    tips = np.column_stack((0.001 * spread * np.sign(x), np.full(len(x), front.shoulder - 0.001 * length)))
    tip[reach < 7, :2] = (shoulder_edge + point[:, None] * (tips - shoulder_edge))[reach < 7]
    if round_tip:
        radius = 0.001 * round_tip
        arc = np.minimum(reach / 2, 1) * np.pi * 0.5
        rounded = tips + radius * np.column_stack((np.sign(x) * (1 - np.cos(arc)), 1 - np.sin(arc)))
        toward = np.clip((reach - 2) / 5, 0, 1)
        rounded[:, 0] += (shoulder_edge[:, 0] - rounded[:, 0]) * (2 * toward - toward**2)
        rounded[:, 1] += (shoulder_edge[:, 1] - rounded[:, 1]) * toward**2
        tip[reach < 7, :2] = rounded[reach < 7]
    for panel, weight in ((front, fade(-0.049, -0.081, z)), (back, fade(0.028, 0.055, z))):
        selected = weight > 0
        pinned = panel.surface.pin(tip[selected, :2], 0.006)
        tip[selected] += weight[selected, None] * (pinned - tip[selected])
    bow = shifted(0.56 * roll + 0.44 * tip, 0.004 * radial)
    lining = shifted(0.53 * edge + 0.47 * tip, -0.003 * radial)
    front.shell.facing([crest, roll, bow, 0.068 * bow + 0.932 * tip, tip],
                       [BAND, role, role, STITCH], lining, closed=False)
    return tip[[0, -1]]
