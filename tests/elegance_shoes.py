"""Check Sielmond cuts on the millimetre last without the MakeHuman sources."""

from pathlib import Path
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts/characters"))

from footwear import ACCENT, MAIN, Shoe, elegance, extra, summer


def crosses(edges, triangles):
    """Intersect the three edges of each triangle with its candidate neighbour."""
    origin, b, c = triangles.transpose(1, 0, 2)
    u, v = b - origin, c - origin
    normal = np.cross(u, v)
    for i in range(3):
        start = edges[:, i] - origin
        step = edges[:, i - 1] - edges[:, i]
        det = (step * normal).sum(axis=1)
        length = np.where(abs(det) > 1e-10, det, np.inf)
        t = -(start * normal).sum(axis=1) / length
        cross = np.cross(step, start)
        x, y = (cross * v).sum(axis=1) / length, -(cross * u).sum(axis=1) / length
        if np.any(np.isfinite(length) & (t >= 0) & (t <= 1) & (x >= 0) & (y >= 0) & (x + y <= 1)):
            return True
    return False


class Panel:
    def __init__(self, points, faces):
        self.vertices = set(map(tuple, np.round(points, 6)))
        self.triangles = points[faces]
        self.low = self.triangles.min(axis=1)
        self.high = self.triangles.max(axis=1)

    def touches(self, other):
        """Recognise both coincident seam vertices and embedded clips or piping."""
        if not self.vertices.isdisjoint(other.vertices):
            return True
        overlap = np.minimum(self.high.max(axis=0), other.high.max(axis=0))
        if (overlap < np.maximum(self.low.min(axis=0), other.low.min(axis=0))).any():
            return False
        candidates = (self.low[:, None] <= other.high) & (other.low <= self.high[:, None])
        i, j = np.nonzero(candidates.all(axis=2))
        a, b = self.triangles[i], other.triangles[j]
        return crosses(a, b) or crosses(b, a)


def connected(shoe, cut):
    """Walk from the tread through all attached panels, including small hardware."""
    parts = {i: Panel(p, f) for i, (_, p, f) in enumerate(shoe.patches)}
    queue = [parts.pop(0)]
    while queue:
        panel = queue.pop()
        for i in list(parts):
            if panel.touches(parts[i]):
                queue.append(parts.pop(i))
    assert not parts, (cut, "detached parts", list(parts))


def silhouette(shoe):
    """Ignore colours and compare the side projections at one pixel per millimetre."""
    mask = Image.new("1", (330, 220))
    draw = ImageDraw.Draw(mask)
    for _, points, faces in shoe.patches:
        for triangle in points[faces][:, :, [2, 1]].tolist():
            draw.polygon([tuple(p) for p in triangle], fill=1)
    return np.asarray(mask)


def check():
    assert list(elegance.CUTS) == list(range(68, 83))
    outlines = {}
    for catalogue, cuts in ((summer, range(27, 32)), (extra, range(42, 48)), (elegance, elegance.CUTS)):
        for cut in cuts:
            shoe = Shoe()
            catalogue.build(shoe, cut)
            mask = silhouette(shoe)
            if catalogue is elegance:
                assert shoe.open and not shoe.shaft
                assert {MAIN, ACCENT} <= {role for role, _, _ in shoe.patches}
                points = np.vstack([p for _, p, _ in shoe.patches])
                floor = points[points[:, 1] == 0, 2]
                assert points[:, 1].min() == 0 and floor.min() < 80 and floor.max() > 180
                connected(shoe, cut)
                for other, previous in outlines.items():
                    difference = (mask ^ previous).sum() / (mask | previous).sum()
                    assert difference > 0.10, (cut, other, difference)
            outlines[cut] = mask
    print("PASS Sielmond | 15 open lasts, heel and ball support, attached trim and distinct outlines")


if __name__ == "__main__":
    check()
