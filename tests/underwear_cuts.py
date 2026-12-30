"""Probe the finished cloth silhouettes on both sides of each rig, independent of colour or print."""

import numpy as np

from tattoo_layers import at_origin


def covers(part, x, height, *, back=False):
    """Project the front or back panel onto a point in the bind pose."""
    faces = part.points[part.faces]
    depth = faces[:, :, 2].mean(axis=1)
    visible = depth > 0 if back else depth < -0.05
    hits, _ = at_origin(faces[visible, :, :2] - [x, height])
    return hits.any()


def bras(parts, shoulder):
    """Distinguish a backless clasp, either X, a V halter, a single strap and a bounded keyhole."""
    _, y, z = parts["bra18"].points.T
    assert z.max() < -0.080 and y.max() < shoulder - 0.040
    assert y.max() > parts["bra14"].points[:, 1].max() + 0.015
    for name, back, depth in (("bra19", False, 0.036), ("bra20", True, 0.062)):
        middle = shoulder - depth
        assert covers(parts[name], 0, middle, back=back)
        for offset in (-0.030, 0.030):
            assert not covers(parts[name], 0, middle + offset, back=back)
            for side in (-1, 1):
                x = side * (0.035 if back else 0.052)
                assert covers(parts[name], x, middle + offset, back=back)
    assert not covers(parts["bra21"], 0, shoulder - 0.085)
    assert covers(parts["bra21"], 0, shoulder + 0.030, back=True)
    assert not covers(parts["bra21"], 0, shoulder - 0.100, back=True)
    assert covers(parts["bra22"], 0.110, shoulder)
    assert not covers(parts["bra22"], -0.110, shoulder)
    assert [covers(parts["bra23"], 0, shoulder - d) for d in (0.014, 0.055, 0.106)] == [True, False, True]


def briefs(parts, hip):
    """The string has narrower wings and a rear bridge. All five cuts retain an opaque centre."""
    for index in range(14, 19):
        cloth = parts[f"briefs{index}"]
        for back in (False, True):
            for x in (-0.040, 0, 0.040):
                for h in (-0.068, 0, 0.018):
                    assert covers(cloth, x, hip + h, back=back), (index, back, x, h)
    for index, width in ((14, 0.034), (15, 0.0175)):
        x, y, _ = parts[f"briefs{index}"].points.T
        band = y[abs(x) > abs(x).max() - 0.006]
        assert abs(np.ptp(band) - width) < 0.003
    for side in (-1, 1):
        assert covers(parts["briefs14"], side * 0.094, hip, back=True)
        assert not covers(parts["briefs15"], side * 0.094, hip, back=True)
        assert not covers(parts["briefs15"], side * 0.046, hip + 0.045, back=True)
        assert covers(parts["briefs16"], side * 0.120, hip, back=True)
        bands = [covers(parts["briefs17"], side * 0.110, hip + h) for h in (0.055, 0.073, 0.092)]
        assert bands == [True, False, True]
    assert covers(parts["briefs15"], 0, hip + 0.045, back=True)
    assert covers(parts["briefs18"], 0, hip + 0.110)


def shifts(parts, shoulder, hip):
    """Distinguish four necklines and hem lengths while keeping the centre panels solid."""
    for index, brief in ((24, 19), (25, 20), (26, 21), (27, 33)):
        shirt = parts[f"bra{index}"]
        pants = parts[f"briefs{brief}"]
        for x in (-0.065, 0, 0.065):
            for h in (0.105, 0.145, 0.180):
                assert covers(shirt, x, shoulder - h), (index, x, h)
            for h in (-0.064, 0, 0.042):
                for back in (False, True):
                    assert covers(pants, x, hip + h, back=back), (index, x, h, back)
    for index, depth in ((24, 0.044), (25, 0.072), (26, 0.014), (27, 0.047)):
        shirt = parts[f"bra{index}"]
        assert not covers(shirt, 0, shoulder - depth + 0.010)
        assert covers(shirt, 0, shoulder - depth - 0.010)
    thermal, rib, sprint = [parts[f"briefs{i}"].points[:, 1].min() for i in (19, 20, 21)]
    work = parts["briefs33"].points[:, 1].min()
    assert thermal + 0.160 < sprint < rib - 0.075
    assert thermal + 0.160 < work < sprint - 0.014
