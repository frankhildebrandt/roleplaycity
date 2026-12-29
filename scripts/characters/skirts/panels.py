"""Cut the free edge and the short turnbacks on a continuous, weighted dress block."""

import numpy as np

from complexion import fade
from dresses.lining import hemline
from dresses.shell import loops, strip
from underwear.panels import BAND, CLOTH, LACE, STITCH

from .fall import Fall
from .profiles import flounce


LACQUER = 8

# For each vent, give the start of the split, the column at its tip and the half-gap in columns.
VENTS = {"sheath": (0.68, 24, 0.85), "buttons": (0.70, 0, 1.05), "slit": (0.35, 5, 1.62),
         "counter": (0.69, 24, 0.72)}

# Distances from the free edge in mm, and the surface between here and the next seam.
HEMS = {
    "club": [(19, BAND), (11, STITCH), (6, BAND)],
    "kilt": [(12, BAND)],
    "zip": [(8, STITCH)],
    "wrap": [(14, BAND), (4, STITCH)],
    "denim": [(21, STITCH), (17, CLOTH), (7, STITCH), (3, CLOTH)],
    "circle": [(33, BAND), (16, CLOTH), (8, BAND)],
    "lace": [(68, STITCH), (62, LACE)],
    "cargo": [(25, BAND), (6, STITCH)],
    "tennis": [(43, BAND), (32, CLOTH), (20, BAND), (14, CLOTH)],
    "tulip": [(12, BAND)],
    "pleats": [(22, BAND), (7, STITCH)],
    "fan": [(54, BAND), (16, CLOTH), (9, STITCH)],
    "chiffon": [(31, LACE)],
    "heart": [(14, STITCH)],
    "evening": [(64, LACE)],
    "tiered": [(104, BAND), (95, CLOTH), (72, BAND), (59, LACE)],
    "points": [(55, BAND), (24, CLOTH), (15, BAND)],
    "swing": [(103, BAND), (85, STITCH), (80, CLOTH), (43, BAND), (34, CLOTH), (12, STITCH), (8, CLOTH)],
    "counter": [(23, STITCH), (20, CLOTH), (8, STITCH), (5, CLOTH)],
    "voltage": [(33, BAND), (26, CLOTH), (10, STITCH), (6, BAND)],
}


def split(row, column, gap):
    """Open one seam, easing both edges into the next six pleat columns."""
    n = len(row)
    t = np.arange(n + 1)
    angle = t + column + gap * (fade(6, 0, t) - fade(n - 6, n, t))
    i = np.floor(angle).astype(int)
    return row[i % n] + (row[(i + 1) % n] - row[i % n]) * (angle - i)[:, None]


def sew(shell, a, b, style, t, trim, opened):
    """Run the border around a slit and insert contrasting wedges into the godet seams."""
    if opened and trim == CLOTH:
        roles = np.zeros(len(b) - 1, int)
        roles[[0, -1]] = BAND
    elif style == "heart" and t > 0.62 and trim == CLOTH:
        roles = np.isin(np.arange(len(b)) % 6, (2, 3)).astype(int)
    else:
        shell.band(a, b, trim, closed=not opened)
        return
    shell.panel(strip(a, b, closed=not opened), np.repeat(roles, 2)[:, None])


def seams(cut, length, flounces):
    """Subdivide the moving cloth while keeping plackets, insets and narrow trims exact."""
    marks = {length: CLOTH}
    for distance, role in HEMS.get(cut.style, [(7, STITCH)]):
        marks[length - distance * 0.001] = role
    if cut.style == "heart":
        marks[0.62 * length] = CLOTH
    if cut.style == "tulip":
        marks.update(dict.fromkeys(np.arange(0.068, 0.20, 0.012), CLOTH))
    if cut.style in VENTS:
        marks[VENTS[cut.style][0] * length] = CLOTH
    marks.update(dict.fromkeys(flounces, CLOTH))
    if cut.style == "tiered":
        for tier in (0.34, 0.66):
            marks[tier * length] = BAND
            marks[tier * length + 0.012] = CLOTH
    start, trim = 0.056, CLOTH
    yield start, trim
    for stop, role in sorted(marks.items()):
        steps = 1 if trim else max(1, round((stop - start) / 0.037))
        for drop in np.linspace(start, stop, steps + 1)[1:]:
            yield drop, trim
        start, trim = stop, role


def panels(waist, cut):
    """Bridge the irregular cargo seam to even rows, then turn the entire open edge inward."""
    shell = waist.shell(cut.style)
    block = waist.rows[waist.lower].copy()
    block[:, 1] = waist.hip + 0.030
    skirt = Fall(waist.model, cut, block)
    tip, column, gap = VENTS.get(cut.style, (1, 0, 0))
    flounces = {skirt.length * 0.39: 0, skirt.length * 0.69: np.pi} if cut.style == "chiffon" else {}
    previous = None
    for drop, trim in seams(cut, skirt.length, flounces):
        t = drop / skirt.length
        row = skirt.ring(drop)
        if drop in flounces:
            previous = flounce(skirt, shell, previous, row, flounces[drop])
        opened = t > tip + 1e-8
        if opened:
            row = split(row, column, gap * (t - tip) / (1 - tip))
            if len(previous) < len(row):
                previous = np.roll(previous, -column)
                previous = np.append(previous, previous[0])
        ids = shell.add(row)
        if previous is None:
            shell.sew(waist.lower, ids[::-1])
        else:
            sew(shell, previous, ids, cut.style, t, trim, opened)
        previous = ids
    values = np.vstack(shell.rows)
    hem = min(loops(np.vstack(shell.faces)), key=lambda ring: values[ring, 1].min())
    hemline(shell, hem[::-1])
    if cut.style == "zip":
        shell.trim = [np.where(roles == CLOTH, LACQUER, roles) for roles in shell.trim]
    return shell
