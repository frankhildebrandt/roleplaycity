"""Wedding skirts cut along the weighted, open dress panels."""

import numpy as np

from complexion import fade
from dresses.movement import settle
from dresses.shell import strip
from dresses.skirt import Skirt

from .hems import bias, courses


class Gown(Skirt):
    def panel(self, drop):
        """Shape the flare below the hand line, keeping the fitted hip and knee weights."""
        row = self.ring(drop)
        settle(self.model, self.cut, row)
        x, y, z = row[:, :3].T
        a, cut = self.angle, self.cut
        depth = drop - self.waist + self.hip
        t = fade(0.095, self.hip * (1 - cut.hem), depth)
        rear = fade(0.12, -0.96, np.cos(a))
        if cut.hem < 0.30:
            y -= (0.054 + 0.024 * rear) * t
        if cut.style == "dawn":
            x -= 0.036 * np.sin(a) * np.sin(t * np.pi)
        elif cut.style == "swan":
            z += 0.174 * rear * t**1.5
        elif cut.style == "siren":
            flare = fade(0.54, 1.0, t)
            x -= np.sin(a) * 0.179 * (t - flare) * (1.0 + 0.14 * np.cos(10 * a))
            z += 0.171 * rear * flare
        elif cut.style in ("garden", "cloud", "pearl"):
            fullness = {"garden": 0.093, "cloud": 0.142, "pearl": 0.049}[cut.style]
            x += np.sin(a) * fullness * np.sin(t * np.pi * 0.90)
            z += rear * 0.09 * t
        elif cut.style == "plume":
            z += rear * 0.283 * t**1.3
        elif cut.style == "midnight":
            z -= 0.024 * fade(0.068, 0.150, depth) * fade(-0.061, -0.147, z)
        elif cut.style == "shards":
            x += np.sin(a) * (0.105 * np.sin(2.4 * t) + 0.058 * np.cos(10 * a) * t)
        elif cut.style == "storm":
            x -= 0.136 * t * np.sin(t * np.pi * 1.55)
        elif cut.style == "lily":
            x += 0.155 * np.sin(a) * np.sin(t * np.pi)
        elif cut.style == "eclipse":
            x += 0.121 * np.sin(a) * t**3
            z += 0.218 * rear * t**2
        elif cut.style == "ruff":
            x -= 0.066 * np.sin(a) * np.sin(t * np.pi)
            z += 0.229 * rear * t**3
        elif cut.style == "wings":
            x += 0.094 * np.sin(a) * np.cos(4 * a) * t
            z += 0.186 * rear * t
        self.ease(row)
        return row

    def ease(self, row):
        """Round the side panels over the outer thigh, then release the back over the raised heel."""
        x, y, z = row[:, :3].T
        drop = self.hip - y
        male = self.model.gender == "male"
        leg = (0.244 if male else 0.226) + 0.024 * fade(0.28, 0.54, drop)
        side = np.sin(self.angle)
        room = fade(-0.039, 0.193, drop) * fade(0.78, 0.60, drop)
        x += np.sign(side) * np.maximum(0, leg * abs(side)**0.86 - abs(x)) * room
        reach = fade(0.127, 0.295, drop) * fade(0.63, 0.43, drop)
        z += 0.086 * reach * fade(0.012, 0.184, z)

    def finish(self, row, t):
        """Flatten the side folds under the swinging fingers and taper the contrasting inserts."""
        x, y, z = row[:, :3].T
        drop = self.hip - y
        male = self.model.gender == "male"
        palm = fade(0.022, 0.122, drop) * (fade(0.39, 0.209, drop) if male else fade(0.32, 0.134, drop))
        side = fade(-0.143, -0.016, z) * fade(0.238, 0.124, z)
        x -= np.sign(x) * np.maximum(0, abs(x) - 0.187) * side * palm * (0.89 if male else 0.72)
        if self.cut.style in ("siren", "plume"):
            pinch = 0.478 * fade(0.48, 0.60, t) * fade(0.98, 0.60, t)
            dart = pinch * (row[3::5] - row[2::5])
            row[2::5] += dart
            row[3::5] -= dart

    def sew(self, shell, waist):
        """Sample curved and slanted hems along the fitted surface instead of lifting a flat ring."""
        a, style = self.angle, self.cut.style
        spans = round(self.length / 0.023)
        grid = np.stack([self.panel(d) for d in np.linspace(0, self.length, spans + 1)])
        take = bias(style, a)
        scallops = {"garden": (6, 0.066), "pearl": (4, 0.092), "cloud": (8, 0.041),
                    "confetti": (6, 0.016), "blossom": (5, 0.064)}
        columns = np.arange(len(a))
        previous = None
        for drop, trim, puff in courses(style, self.length):
            t = drop / self.length
            along = drop - take * max(0, (t - 0.29) / 0.71)
            if style in scallops:
                count, rise = scallops[style]
                along -= rise * np.sin(count * a / 2)**2 * fade(0.21, 0.52, t)
            if style == "storm":
                along -= 0.088 * np.sin(a - 5 * t) * fade(0.18, 0.5, t) * fade(1, 0.69, t)
            position = along * spans / self.length
            i = np.minimum(position.astype(int), spans - 1)
            w = (position - i)[:, None]
            row = (1 - w) * grid[i, columns] + w * grid[i + 1, columns]
            row[:, 0] += puff * np.sin(a)
            row[:, 2] -= puff * np.cos(a)
            self.finish(row, t)
            ids = shell.add(row)
            if previous is None:
                shell.sew(waist, ids[::-1])
            elif style in ("siren", "plume") and drop > 0.60 * self.length and trim == 0:
                wedge = columns % 5 == 2
                shell.panel(strip(previous, ids), np.repeat(wedge.astype(int), 2)[:, None])
            else:
                shell.band(previous, ids, trim)
            previous = ids
        return previous
