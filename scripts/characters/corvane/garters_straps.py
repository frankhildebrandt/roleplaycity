"""Hang suspender straps from a belt and clip them to the stockings."""

import numpy as np

from complexion import fade
from corvane.garters_layers import Layers, tube
from underwear.flounces import unit
from underwear.panels import BAND

# Distance of the upright axis through each thigh from the middle, in metres.
AXIS = 0.088
# Upper edge of a stocking above the floor in metres, the height of each rig and the way down to the middle of a clip.
# The game ends the stockings of these sets at the same edge.
STOCKING, SCALE, CLASP = 0.747, {"male": 1, "female": 0.903}, 0.011
# Metres between the skin and the middle of a clip.
CLIP = 0.0018
# Half-width and height of a rounded strap, in parts of its width and in millimetres.
SECTION = np.array([(-0.50, -0.6), (-0.38, 0.7), (0.38, 0.7), (0.50, -0.6)])


def hull(height, reach):
    """Pull a strap taut, so that it bridges every hollow between its highest points."""
    kept = []
    for point in zip(height, reach):
        while len(kept) > 1:
            (ax, ay), (bx, by) = kept[-2:]
            if (by - ay) * (point[0] - ax) > (point[1] - ay) * (bx - ax):
                break
            kept.pop()
        kept.append(point)
    return np.interp(height, *np.array(kept).T)


class Belt(Layers):
    """Follow the thigh from the lower edge of a belt to the edge of a stocking."""

    def frame(self, spine, outward):
        """Return the directions along, across and off a strap."""
        along = unit(np.gradient(spine, axis=0))
        off = unit(outward - np.sum(outward * along, axis=1)[:, None] * along)
        return along, np.cross(along, off), off

    def around(self, height, hand, angles):
        """Hit the surface at several angles around one thigh, from the inside of the front to that of the back."""
        return [self.spot(height, hand * AXIS, -0.025, angle) for angle in angles]

    def start(self, belt, hand, turn):
        """Find the lower edge of a belt at a turn around the body, as height and angle around the leg."""
        angles = np.arange(-64, 245, 4)
        for height in range(-70, 130, 3):
            hits = [hit[2] for hit in self.around(height, hand, angles)]
            miss = [abs(values["turn"] - turn) + 200 * (hand * values["x"] < 0) for values in hits]
            row = np.argmin(miss)
            if all(field(hits[row]) > 0 for field in belt):
                return height + 8, angles[row]
        raise ValueError(f"no belt at {turn}")

    def drop(self, hand, angle, heights):
        """Let a strap fall straight in front and behind. At the side it stays in one plane through the thigh."""
        if 45 < angle < 135:
            return [hit for height in heights for hit in self.around(height, hand, [angle])]
        angles = np.arange(-64, 91, 4) if angle < 90 else np.arange(90, 245, 4)
        start = abs(self.around(heights[-1], hand, [angle])[0][2]["x"])
        path = np.linspace(np.clip(start + 20, 88, 128), start, len(heights))
        hits = []
        for height, beside in zip(heights, path):
            sides = [hand * hit[2]["x"] for hit in self.around(height, hand, angles)]
            order = np.argsort(sides)
            hits += self.around(height, hand, [np.interp(beside, np.array(sides)[order], angles[order])])
        return hits

    def suspender(self, hand, angle, top, *, width=11, role=BAND, slider=0.3):
        """Run a strap from below the belt to the thigh, 1 cm off the skin, and rest its clip on the stocking."""
        bottom = 1000 * (STOCKING * SCALE[self.block.model.gender] - CLASP - self.origin)
        heights = np.linspace(bottom, top, 13)
        axis = hand * AXIS
        hits = self.drop(hand, angle, heights)
        gap = 0.0004 + 0.0086 * fade(top - 6, top - 55, heights) * fade(bottom, bottom + 48, heights)
        gap[0] = CLIP
        reach = hull(heights, np.array([hit[0] for hit in hits]) + gap)
        outward = np.array([hit[1] for hit in hits])
        spine = np.column_stack((np.full(13, axis), self.origin + 0.001 * heights, np.full(13, -0.025)))
        spine += reach[:, None] * outward
        along, across, off = self.frame(spine, outward)
        rounded = SECTION * [0.001 * width, 0.001]
        points = spine[:, None] + rounded[:, 0, None] * across[:, None] + rounded[:, 1, None] * off[:, None]
        data = {key: np.array([hit[2][key] for hit in hits]) for key in self.data}
        self.lay(points.reshape(-1, 3), tube(13, 4), role, {key: np.repeat(rows, 4, axis=0) for key, rows in data.items()})
        metal = [(0, (width + 7, 19))]
        if slider:
            metal.append((round(12 * (1 - slider)), (width + 6, 9)))
        for row, size in metal:
            root = {key: rows[row] for key, rows in data.items()}
            axes = np.array([across[row], along[row], off[row]])
            self.metal(spine[row], axes, root, size, knob=row == 0)
