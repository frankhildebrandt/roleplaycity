"""The tools every nightgown is trimmed with after its panels are sewn."""

import numpy as np

from complexion import fade
from underwear import ties
from underwear.flounces import Trim
from underwear.panels import BAND, STITCH

from .nightgowns_pattern import NAPE
from .nightgowns_trims import NightPanel, collar, frill, roll


def soft(a, b, radius=9):
    """Smaller of two distances with a rounded corner."""
    return -radius * np.logaddexp(-a / radius, -b / radius)


class Work:
    """A gown on the table: its shell, its bodice and the panels to pin trims on."""

    def __init__(self, block, shell, piece, necks, arms, hem):
        self.block, self.shoulder = block, block.shoulder
        self.shell, self.piece, self.necks, self.arms = shell, piece, necks, arms
        self.hem = 1000 * (block.shoulder - hem)
        self.v = piece.values
        self.side = abs(self.v["x"])
        self.ahead = 1 - self.v["back"]

    def panels(self):
        """Return the front and the back to pin flat trims on."""
        return NightPanel(self.shell, self.shoulder), NightPanel(self.shell, self.shoulder, back=True)

    def layer(self, distance, lift=0.004, role=BAND, **more):
        """Raise a second layer where the distance is positive."""
        collar(self.shell, self.piece, distance, lift, role, **more)

    def frill(self, rings, length, folds, depth, **more):
        """Gather a strip into each of the given edges."""
        for ring in rings:
            frill(self.shell, self.piece, ring, length, folds, depth, **more)

    def roll(self, height, girth, **more):
        """Turn a tube of cloth over the neckline."""
        roll(self.shell, self.piece, self.necks[0], height, girth, **more)

    def nape(self):
        """Tie both ends of the halter into a bow with loose ribbons."""
        self.v["y"] = -self.v["drop"]
        trim = Trim(self.piece, self.block)
        ties.bow(trim, height=NAPE, scale=1.25)
        rows = [np.vstack(trim.data[key]) for key in self.block.model.deltas]
        ids = self.shell.add(np.column_stack((np.vstack(trim.points), *rows, np.vstack(trim.data["weights"]))))
        self.shell.panel(ids[np.vstack(trim.faces)], np.concatenate(trim.roles)[:, None])

    def points_collar(self, width=44, point=30, gap=5, spread=30, role=BAND):
        """A shirt collar with two points on either side of the closure."""
        reach = width + point * np.exp(-((self.side - spread - 26) / 24)**2) * self.ahead
        cut = self.side - gap - 0.50 * np.maximum(0, self.v["neck"] - 4) * self.ahead + 200 * self.v["back"]
        self.layer(soft(reach - self.v["neck"], cut, 3), rolled(0.012, 0.005, width), role)

    def round_collar(self, width, gap=4, role=BAND, **more):
        """Two flat collar halves with rounded ends."""
        cut = self.side - gap + 400 * self.v["back"]
        self.layer(soft(width - self.v["neck"], cut, 13), rolled(0.013, 0.010, width), role, **more)

    def yoke(self, front, back=None, role=BAND, lift=0.004, dip=0.0, **more):
        """A second layer over the shoulders that ends in a straight or pointed seam."""
        level = front + dip * np.maximum(0, 1 - self.side / 110)
        level = level * self.ahead + (front if back is None else back) * self.v["back"]
        self.layer(np.minimum(level - self.v["drop"], 205 - self.side), lift, role, **more)


def rolled(top, low, width):
    """Lift a collar at its fold and let the outer edge rest on the cloth."""
    return lambda v: low + (top - low) * fade(0.55 * width, 0, v["neck"])


def buttons(panel, x, top, bottom, step, radius=6, lift=10):
    """Set buttons at even steps."""
    for y in np.arange(top, bottom, step):
        panel.stud(x, y, radius, lift)


def stand(panel, x, top, bottom, step=62, width=26, role=BAND):
    """A button stand with a stitched edge on either side."""
    panel.tape([(x, top), (x, bottom)], width, role, 5)
    for side in (-1, 1):
        panel.tape([(x + side * width / 2, top), (x + side * width / 2, bottom)], 3, STITCH, 7)
    buttons(panel, x, top + 20, bottom - 10, step)
