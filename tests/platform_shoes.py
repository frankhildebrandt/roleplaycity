"""Exercise the platform patterns directly, without modelling data or generated packages."""

from pathlib import Path
import sys

import numpy as np

from tattoo_layers import at_origin
from underwear_waist import section

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts/characters"))
from footwear import ACCENT, MAIN, SOLE, Shoe, platforms


def silhouette(triangles):
    """Project the lower 60 mm from the side so colour and upper trim cannot distinguish a sole."""
    run = np.arange(300)
    rows = []
    for height in range(0, 61, 5):
        segments = section(triangles, height)[:, 2].reshape(-1, 2)
        lo, hi = np.sort(segments, axis=1).T
        rows.append(((lo[:, None] <= run) & (hi[:, None] >= run)).any(axis=0))
    return np.array(rows)


def apertures(profiles):
    """Look through the ring, the lancet, the wedge, the twin heel and all four flex slots."""
    for cut, height, gaps, solid in (
        (84, 35, [29, 43, 57], [13, 73]),
        (87, 30, [35, 44, 53], [22, 66]),
        (89, 20, [65, 87, 109], [33, 134]),
        (91, 25, [40, 46, 52], [23, 70]),
        (95, 20, [56, 109, 158, 208], [30, 82, 133, 178, 232]),
    ):
        row = profiles[cut][height // 5]
        assert not row[gaps].any() and row[solid].all(), cut
    for cut, center in ((84, 43), (87, 44), (89, 87)):
        assert profiles[cut][[1, 12], center].all(), cut


def attachment(shoe, cut):
    """Ray-test the lower edge of the boot shell or each strap against the actual bevelled bed."""
    sole, anchors = [], []
    for _, points, faces in shoe.patches:
        height = points[:, 1] - shoe.bed(points[:, 2])
        if height.max() < 2:
            sole.append(points[faces])
        elif height.min() < 0:
            edge = points[height < 0]
            anchors.extend(edge)
            if not shoe.open:
                anchors.extend((edge + np.roll(edge, 1, axis=0)) / 2)
                break
    assert anchors, cut
    triangles = np.vstack(sole)
    for point in anchors:
        hits, weights = at_origin(triangles[:, :, ::2] - point[::2])
        levels = (triangles[hits, :, 1] * weights).sum(axis=1)
        assert len(levels) and point[1] <= levels.max(), (cut, point)


def check():
    assert set(platforms.CUTS) == set(range(83, 98))
    profiles = {}
    for cut in platforms.CUTS:
        shoe = Shoe()
        platforms.build(shoe, cut)
        assert shoe.open == (cut in {89, 90, 91, 92, 94, 95, 97}), cut
        assert shoe.shaft == (cut not in {89, 92, 94, 95}), cut
        assert {MAIN, ACCENT, SOLE} <= {role for role, _, _ in shoe.patches}, cut
        triangles = np.vstack([points[faces] for _, points, faces in shoe.patches])
        a, b, c = triangles.transpose(1, 0, 2)
        assert (np.linalg.norm(np.cross(b - a, c - a), axis=1) > 1e-8).all(), cut
        assert triangles[:, :, 1].min() == 0, cut
        ground = triangles[triangles[:, :, 1] == 0]
        for area in (ground[:, 2] < 80, ground[:, 2] > 155):
            assert area.any() and np.ptp(ground[area, 0]) > 25, cut
        profiles[cut] = silhouette(triangles)
        attachment(shoe, cut)
    assert len({p[:, ::5].tobytes() for p in profiles.values()}) == len(profiles)
    apertures(profiles)
    print(f"PASS {len(profiles)} platform soles, ground contacts, attachments and transverse openings")


if __name__ == "__main__":
    check()
