"""An apron with a raised bib, separate folded front panel and crossed ties over a jersey dress."""

import numpy as np

from coats.notions import Panel
from dresses.bindings import finish
from dresses.bodice import Bodice
from dresses.cuts import Cut
from dresses.lining import hemline
from dresses.shell import Shell
from dresses.skirt import Skirt
from needlework import FACING, applique, piping
from underwear.panels import BAND, CLOTH, STITCH

from . import ties
from .apron_skirt import skirt_panels
from .trim import gull, snap


def bib(front, waist):
    """Bind the top edge between the rivets and curve the bib out to the waistband."""
    end = 1000 * (front.shoulder - waist) + 22
    t = np.linspace(-1, 1, 23)
    half = 93 + 34 * ((t + 1) / 2)**1.8
    right = np.column_stack((half, np.linspace(88, end, len(t))))
    left = right * [-1, 1]
    applique(front, left, right, CLOTH, 3.2, 25)
    for edge in (left, right):
        piping(front, edge, 3.2, BAND, 4.7)
    piping(front, [left[0], right[0]], 10, BAND, 4.8)
    piping(front, [(-91, 98), (91, 98)], 1.8, STITCH, 4.8)
    gull(Panel(front.shell, front.shoulder), 0, 170, 0.54)


def pouch(panel, waist):
    """Follow the pleats under a wide till pocket with a reinforced divider for an order pad."""
    y = (panel.shoulder - waist) * 1000 + 92
    depth = np.linspace(0, 148, 17)
    edge = np.column_stack((112 - np.maximum(0, depth - 130), y + depth))
    left = edge * [-1, 1]
    applique(panel, left, edge, CLOTH, 3.4, 25)
    piping(panel, [*left, *edge[::-1]], 2.4, STITCH, 5)
    piping(panel, [(-37, y), (-37, y + 147)], 3.2, BAND, 5.2)
    piping(panel, [left[0], edge[0]], 11, BAND, 6)
    for x in (-105, -37, 105):
        snap(panel, x, y, 3.4, 6.6, depth=1.2)


def belt(shell, skirt):
    """Fold a wide waist tie around the top of both hanging panels."""
    turns = [skirt.ring(depth, puff) for depth, puff in
             ((0.008, 0.007), (0.012, 0.009), (0.044, 0.009), (0.048, 0.007))]
    shell.facing(turns, [STITCH, BAND, STITCH], skirt.ring(0.028, 0.004))


def bake(model):
    """Drape the apron and underdress together with the existing hip and knee pivots."""
    cut = Cut("apron", "round", 0.53, 0.466, 0.284, 12, 0.011, ease=0.010)
    shell = Shell()
    bodice = Bodice(model)
    waist, edges = bodice.sew(shell, cut, 56)
    skirt = Skirt(model, cut, shell.rows[0][waist])
    shell.trim = [np.full_like(triangles, FACING) for triangles in shell.faces]
    hemline(shell, skirt_panels(shell, skirt, waist))
    finish(model, shell, edges, cut)
    height = model.joints["upperarm_r"][1]
    front, back = (Panel(shell, height, rear) for rear in (False, True))
    bib(front, skirt.waist)
    belt(shell, skirt)
    ties.braces(front, back, skirt.waist)
    ties.bow(back.surface, skirt.waist)
    pouch(front, skirt.waist)
    shell.export(model, "dress56", draped=True)
