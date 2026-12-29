"""One skirt with a scalloped overskirt and one with pressed pleats and hem tucks."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.movement import settle
from dresses.shell import strip
from needlework import FACING
from underwear.panels import BAND, CLOTH, STITCH


def radial(skirt):
    """Use the same polar order for every ring, including the lip of the folded overdress."""
    return np.column_stack((np.sin(skirt.angle), np.zeros_like(skirt.angle), -np.cos(skirt.angle)))


def stage_row(skirt, drop):
    """Lift the front of the skirt and let the train sweep down behind the knees."""
    t = drop / skirt.length
    row = skirt.ring(drop)
    row[:, 1] += (0.031 * np.cos(skirt.angle) - 0.015 * np.cos(10 * skirt.angle)) * t**2
    settle(skirt.model, skirt.cut, row)
    return row


def grove(shell, skirt, waist):
    """Turn ten pointed leaves back onto the lower skirt, sharing their weights at the seam."""
    lengths = np.linspace(0.018, skirt.length, 28)
    rows = np.array([stage_row(skirt, drop) for drop in lengths])
    angle, normal = skirt.angle, radial(skirt)
    tip = (0.425 + 0.092 * np.cos(angle * 10) - 0.076 * np.cos(angle)) * skirt.length
    tip += 0.021 * np.sin(angle * 3)
    widths = np.arange(len(angle))
    stripes = np.repeat(np.where((widths % 8) // 4 == 0, CLOTH, FACING), 2)[:, None]

    def at(depth):
        """Interpolate shape offsets and skin weights with the same fraction as the surface."""
        segment = np.searchsorted(lengths, depth, side="right").clip(1, len(lengths) - 1)
        f = ((depth - lengths[segment - 1]) / (lengths[segment] - lengths[segment - 1]))[:, None]
        return (1 - f) * rows[segment - 1, widths] + f * rows[segment, widths]

    previous = shell.add(rows[0])
    shell.sew(waist, previous[::-1])
    for t in np.linspace(0.1, 1, 10):
        row = at(0.018 + t * (tip - 0.030))
        lift = 0.004 + t * (0.009 + 0.005 * np.cos(10 * angle))
        edge = shell.add(shifted(row, lift[:, None] * normal))
        shell.panel(strip(previous, edge), stripes)
        previous = edge
    for height, out, role in ((0, 0.014, BAND), (-0.002, 0.012, STITCH), (-0.009, 0, FACING)):
        edge = shell.add(shifted(at(tip + height), out * normal))
        shell.band(previous, edge, role)
        previous = edge
    for t in np.linspace(0.05, 1, 20):
        row = at((tip - 0.009) * (1 - t) + (skirt.length - 0.021) * t)
        edge = shell.add(row)
        shell.band(previous, edge, CLOTH)
        previous = edge
    for height, role in ((0.016, BAND), (0.008, CLOTH), (0, STITCH)):
        edge = shell.add(stage_row(skirt, skirt.length - height))
        shell.band(previous, edge, role)
        previous = edge
    return previous


def registry(shell, skirt, waist):
    """Hang a calf-length A-line from the waist and press two narrow pin tucks above the hem."""
    hem = skirt.length
    bands = [(drop, 0, CLOTH) for drop in np.linspace(0.018, hem - 0.088, 22)]
    for bottom in (0.064, 0.041):
        bands.extend(((hem - bottom - 0.006, 0, CLOTH), (hem - bottom, 0.004, CLOTH),
                      (hem - bottom + 0.002, 0, STITCH)))
    bands.extend(((hem - 0.012, 0, CLOTH), (hem - 0.009, 0, BAND), (hem, 0, CLOTH)))
    radial_axis = radial(skirt)
    pleat = np.cos(7 * skirt.angle)
    previous = None
    for drop, lift, trim in bands:
        row = skirt.ring(drop, lift)
        amount = 0.006 * fade(0.050, 0.295, drop) * np.tanh(3.2 * pleat)
        row[:, :3] += amount[:, None] * radial_axis
        settle(skirt.model, skirt.cut, row)
        edge = shell.add(row)
        if previous is None:
            shell.sew(waist, edge[::-1])
        else:
            shell.band(previous, edge, trim)
        previous = edge
    return previous
