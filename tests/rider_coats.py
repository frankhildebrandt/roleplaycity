"""Check the KAIKERBE packs, including their shaped hems, zipped fronts and sleeve lengths."""

import argparse
from pathlib import Path

import numpy as np

from coats_fit import material
from separates_fit import front
from tattoo_layers import Part
from underwear_assets import border
from wardrobe_assets import ASSETS, Library

from coats.rider import FINISH, OPEN, OPTIONS
from dresses.shell import loops
from underwear.panels import BUTTON


IDS = range(67, 79)
SLEEVES = {69: 1.32, 70: 0, 71: 0.68, 74: 0.82, 75: 1.32, 76: 0}


def outline(part, arm, index):
    """Only the long front-to-hem edge and a left/right pair of openings may be unsewn."""
    border(part)
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    rim, left, right = sorted(loops(weld[part.faces]), key=len, reverse=True)
    length = SLEEVES.get(index, 1.86)
    segment = int(length > 1)
    target = arm[segment] + (length - segment) * (arm[segment + 1] - arm[segment])
    assert keys[left, 0].mean() * keys[right, 0].mean() < 0
    for edge in (left, right):
        centre = keys[edge, :3].mean(axis=0)
        centre[0] = abs(centre[0])
        assert np.linalg.norm(centre - target) < (0.025 if length else 0.035), index
        assert (np.ptp(keys[edge, 1]) > 0.12) == (length == 0), index
    return keys[rim, :3]


def tailoring(edge, shoulder, index):
    """Measure the asymmetry on the actual cut edge, independent of raised hardware."""
    x, y, z = edge.T
    slope = y[x > 0.08].min() - y[x < -0.08].min()
    tail = y[z < -0.08].min() - y[z > 0.025].min()
    if index == 69:
        assert slope > 0.015 and tail > 0.01
    if index == 70:
        assert tail < -0.02
    if index in (74, 77):
        assert tail > 0.035
    if index == 78:
        chest = (abs(shoulder - y - 0.10) < 0.033) & (z < -0.06)
        bias = x[chest & (x > 0)].min() + x[chest & (x < 0)].max()
        assert slope > 0.065 and bias > 0.012, (slope, bias)


def diagonal_zip(points, role, shoulder, index):
    """Follow the metal teeth down opposite sides of the two asymmetric jackets."""
    x, y, z = points.T
    side, start = (-x, 0.160) if index == 67 else (x, 0.075)
    metal = (role == BUTTON) & (z < -0.076) & (side > 0.040) & (side < 0.170)
    track = []
    for level in start + 0.020 * np.arange(8):
        teeth = side[metal & (abs(shoulder - y - level) < 0.010)]
        assert len(teeth) >= 8, (index, level)
        track.append(teeth.mean())
    assert (np.diff(track) < 0).all() and track[0] - track[-1] > 0.030, index


def check(body, folder):
    base = Library(body)
    rig = Library(folder / f"coats-rider-{body}")
    assert base.joints == rig.joints and np.array_equal(base.bind, rig.bind)
    assert set(rig.meshes) == {f"openCoat{i}" for i in IDS}
    arm = np.array([-rig.bind[rig.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    shoulder, hip = arm[0, 1], -rig.bind[rig.joints.index("pelvis"), 13]
    waists, silhouettes = {}, set()
    for i in IDS:
        name = f"openCoat{i}"
        part = Part(rig, name)
        assert part.texture == "fabrics.png" and part.keys[:, 7:11].min() >= 0
        role = material(rig, name, part, i, shoulder)
        if i in (67, 78):
            diagonal_zip(part.points, role, shoulder, i)
        part.check_shapes()
        front(name, part, hip, shoulder)
        edge = outline(part, arm, i)
        tailoring(edge, shoulder, i)
        silhouettes.add(tuple(np.round([edge[:, 1].min(), *np.ptp(part.points, axis=0)], 3)))
        if i not in (69, 74):
            x, y, _ = part.points.T
            waists[i] = np.ptp(x[(abs(x) < 0.23) & (abs(shoulder - y - 0.285) < 0.016)])
    assert len(silhouettes) == len(IDS)
    fitted = max(waists[i] for i in (67, 68, 70, 71, 75, 77, 78))
    assert fitted < min(waists[72], waists[76]) and 0.015 < waists[73] - fitted < 0.030
    print(f"PASS {body} | 12 open riders, 63 shapes, 2 vests, graded waists and shaped hems")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--assets", type=Path, default=ASSETS, help="Directory holding the two rider packs")
    folder = parser.parse_args().assets.resolve()
    assert set(OPEN) == set(IDS) and len(FINISH) == len(IDS)
    assert {cut.style for cut, _ in OPEN.values()} == set(FINISH)
    assert all(style.startswith("rider_") for style in FINISH)
    assert {i for i, options in OPTIONS.items() if "armhole" in options} == {70, 76}
    for body in ("male", "female"):
        check(body, folder)
