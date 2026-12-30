"""Retain the cargo waist and fit targets without its fly, pockets or leg panels."""

import numpy as np

from bottoms.cuts import CUTS
from bottoms.pattern import Pattern
from bottoms.sewing import under_shirt
from bottoms.volume import drape
from complexion import fade
from dresses.shell import Shell, loops, packed
from underwear.block import Block
from underwear.panels import BAND, CLOTH, STITCH


class Waist:
    def __init__(self, model, *, rise=None):
        """Raise the upper seam in metres without moving the join to the skirt panels."""
        pattern = Pattern(Block(model))
        cargo = CUTS[14]
        if rise is not None:
            height = round(rise / pattern.scale)
            cargo = cargo._replace(rise=height, band=cargo.band + height - cargo.rise)
        piece = pattern.cut(cargo)
        drape(pattern, piece, cargo)
        ids, local = np.unique(piece.faces[piece.material == BAND], return_inverse=True)
        self.faces = local.reshape(-1, 3)
        v = piece.values
        self.rows = packed(v["outer"], {k: v[k] for k in model.deltas}, v["weights"])[ids]
        self.back = v["backEase"][ids]
        self.lower, self.upper = sorted(loops(self.faces), key=lambda r: self.rows[r, 1].mean())
        self.pattern = pattern
        self.hip = pattern.hip
        self.model = model

    def shell(self, style):
        """Turn the waist into the torso, leaving the centre open."""
        shell = Shell()
        shell.add(self.rows)
        shell.panel(self.faces, BAND if style in ("kilt", "tennis", "pleats", "swing") else CLOTH)
        shell.outside.append(self.faces)
        inside = self.rows[self.upper].copy()
        inside[:, [0, 2]] *= 0.88
        inside[:, 1] -= 0.006
        shell.band(shell.add(inside), self.upper, STITCH)
        return shell

    def export(self, shell, name):
        """Tuck the upper back under classic shirts while keeping the seated panel over the shorts."""
        points = np.vstack(shell.rows)[:, :3]
        back = np.zeros_like(points)
        back[:len(self.rows)] = self.back
        back[len(self.rows):len(self.rows) + len(self.upper)] = self.back[self.upper]
        tuck = under_shirt(points, self.faces, self.hip)
        back_panel = fade(0, 0.060, points[:, 2])
        height = points[:, 1] - self.hip
        tuck[:, 2] -= 0.016 * back_panel * fade(-0.027, 0.055, height)
        seat = back_panel * fade(0.048, 0.0, height)
        tuck[:, 2] *= 1 - seat
        tuck[:, 1:] += (seat * fade(-0.085, -0.026, height))[:, None] * [0.016, 0.010]
        shell.export(self.model, name, draped=True, backEase=back, underShirt=tuck)
