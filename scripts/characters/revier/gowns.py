"""Waldtheater and Traupavillon. Both dresses hang freely over the shared underlayer."""

import numpy as np

from coats.notions import Panel
from complexion import fade
from dresses.bindings import finish
from dresses.bodice import Bodice
from dresses.cuts import Cut
from dresses.lining import hemline
from dresses.shell import Shell, unit
from dresses.skirt import Skirt
from gltf import normals
from needlework import FACING, piping
from tops.facings import ribbon
from trade.ties import bow
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from . import skirts


def sleeves(shell, model, edges):
    """Round two short gathered caps, preserving every shared point of the cuff and neck seams."""
    values = shell.rows[0]
    points = values[:, :3]
    x, y, z = points.T
    width, shoulder, _ = model.joints["upperarm_r"]
    outer = fade(width * 0.74, width * 1.17, abs(x))
    before = np.hypot(abs(x) - width * 1.18, y - shoulder + 0.042)
    puff = outer * np.exp(-(before / 0.078)**2)
    puff *= 0.036 + 0.004 * np.sin(78 * z + 11 * abs(x))
    puff[np.concatenate(edges)] = 0
    points += puff[:, None] * normals(points, shell.faces[0])


def petal(panel, start, end, width, role, lift):
    """Pin the two edges of a creased petal independently and turn a millimetre of cloth under."""
    axis = np.subtract(end, start)
    t = np.linspace(0, 1, 10)
    path = np.linspace(start, end, len(t))
    half = 1.1 + width * np.sin(t * np.pi)**0.87
    spread = half[:, None] * unit(axis[::-1] * [-1, 1])
    relief = 0.001 * (lift + np.sin(t * np.pi) * width * 0.21)
    a, b = [panel.surface.pin(panel.xy(path + side * spread), relief) for side in (-1, 1)]
    ribbon(panel.shell, a, b, 0.001, role, ridge=0.0021)


def vines(front, back, waist):
    """Train a climbing shoot across the bodice with serried leaves and a second crescent behind."""
    end = (front.shoulder - waist) * 1000
    t = np.linspace(0, 1, 38)
    stem = np.column_stack((-105 + 193 * t + 19 * np.sin(5.2 * t), 28 + (end - 17) * t))
    piping(front, stem, 6, BAND, 3.3)
    for i, index in enumerate(range(4, 36, 4)):
        start = stem[index]
        side = 1 if i % 2 == 0 else -1
        tip = start + [55 * side, 8 if side < 0 else -58]
        petal(front, start, tip, 15, BAND if side > 0 else FACING, 3)
        piping(front, [start, start + 0.84 * (tip - start)], 2.8, STITCH, 9.5)
    for side in (-1, 1):
        centre = np.array([0, end - 4])
        points = centre + np.column_stack((107 * side * t, -191 * t**1.25))
        piping(back, points, 4, BAND, 2.4)
        for i in (9, 18, 27):
            petal(back, points[i], points[i] - [side * 9, 62], 13, BAND, 3)


def vows(front, back, waist):
    """Fasten the back with tiny pearl studs and place a cloth blossom on the waist sash."""
    end = (front.shoulder - waist) * 1000
    for side in (-1, 1):
        piping(front, [(side * 102, 59), (side * 82, 161), (side * 58, end)], 3, STITCH, 2.2)
    piping(back, [(0, 103), (0, end)], 9, CLOTH, 2.1)
    for down in np.arange(112, end - 4, 18):
        snap(back, 0, down, 4.4, 3.4, BUTTON, 2.6)
    bow(back.surface, waist)
    centre = np.array([-72, end + 24])
    for i, angle in enumerate(np.linspace(0, 2 * np.pi, 7, endpoint=False)):
        direction = np.array([np.cos(angle), np.sin(angle)])
        petal(front, centre, centre + 38 * direction, 10, CLOTH, 10 + i % 2)
    snap(front, *centre, 9.5, 15, BUTTON, 3)


def bake(model):
    """Leave both hems free. Whole skin triangles move the short sleeve seam from 0.37/0.38 to 0.44."""
    bodice = Bodice(model)
    cap = 0.37 if model.gender == "male" else 0.38
    for index, cut, pattern, decoration in (
        (57, Cut("grove", "boat", cap, 0.430, 0.378, 16, 0.022, ease=0.010), skirts.grove, vines),
        (58, Cut("registry", "square", 0, 0.352, 0.334, 14, 0.013, ease=0.005), skirts.registry, vows),
    ):
        shell = Shell()
        waist, edges = bodice.sew(shell, cut, index)
        if cut.sleeve:
            sleeves(shell, model, edges)
        skirt = Skirt(model, cut, shell.rows[0][waist])
        hemline(shell, pattern(shell, skirt, waist))
        finish(model, shell, edges, cut)
        sash = [skirt.ring(depth, puff) for depth, puff in
                ((0.004, 0.005), (0.008, 0.007), (0.041, 0.008), (0.045, 0.006))]
        shell.facing(sash, [STITCH, FACING if cut.sleeve else BAND, STITCH], skirt.ring(0.022, 0.003))
        shoulder = model.joints["upperarm_r"][1]
        decoration(Panel(shell, shoulder), Panel(shell, shoulder, back=True), skirt.waist)
        shell.export(model, f"dress{index}", draped=True)
