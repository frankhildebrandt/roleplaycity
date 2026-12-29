"""Check both baked KAITAKT libraries, optionally in a temporary characters directory."""

import argparse
from pathlib import Path

import numpy as np

from coats_fit import material
from separates_fit import front
from tattoo_layers import Part
from underwear_assets import border
from wardrobe_assets import ASSETS, Library
from coats.metro import FINISH, OPEN, OPTIONS
from dresses.shell import loops
from underwear.panels import BAND


def openings(part, arm, cut, profile):
    """Measure the two cuff rings and the centre opening on the actual turned edges."""
    border(part)
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    edge, left, right = sorted(loops(weld[part.faces]), key=len, reverse=True)
    cuffs = np.array([keys[ring, :3].mean(axis=0) for ring in (left, right)])
    assert cuffs[0, 0] * cuffs[1, 0] < 0
    cuffs[:, 0] = abs(cuffs[:, 0])
    segment = int(cut.sleeve > 1)
    span = arm[segment + 1] - arm[segment]
    along = segment + (cuffs - arm[segment]) @ span / (span @ span)
    assert np.allclose(along, cut.sleeve, atol=0.025), (cut.style, along)
    x, y, z = keys[edge, :3].T * 1000
    down = 1000 * arm[0, 1] - y
    chest = (z < -50) & (down > 80) & (down < 195)
    width = np.interp(down[chest], [0, 100, 220, 340, 500], profile)
    assert x[chest].min() < 0 < x[chest].max()
    assert np.allclose(abs(x[chest]), width, atol=7), cut.style
    return x, y, z


def upper_arm(part, arm, role, index):
    """Measure the sleeve at the biceps, excluding the torso and turned cuffs."""
    axis = arm[1] - arm[0]
    offset = part.points - arm[0]
    along = offset @ axis / (axis @ axis)
    radius = np.linalg.norm(offset - np.outer(along, axis), axis=1)
    middle = (along > 0.46) & (along < 0.75) & (radius < 0.13)
    if index in (80, 91):
        assert (role[middle] == BAND).mean() > 0.85
    return np.median(radius[middle])


def silhouette(edges, waist, sleeves):
    """Keep regular skatewear between the racing cuts and the loose coach jacket."""
    assert waist[79] < waist[80] < waist[91] < waist[86]
    fitted = max(waist[i] for i in (79, 82, 89))
    assert 0.016 < waist[91] - fitted < 0.030
    assert 0.036 < waist[86] - fitted < 0.050
    assert max(sleeves[79], sleeves[89]) + 0.004 < sleeves[91] < sleeves[86]
    assert {i for i, (_, y, _) in edges.items() if y.min() > 50} == {81, 85, 90}
    x, y, z = edges[89]
    assert y[z < -55].min() - y[(z > 0) & (abs(x) < 70)].min() > 75
    x, y, z = edges[90]
    assert y[(z < -55) & (x < 0)].min() - y[(z < -55) & (x > 0)].min() > 35


def check(directory, body):
    base = Library(body)
    library = Library(str(directory / f"coats-metro-{body}"))
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {f"openCoat{i}" for i in OPEN}
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    shoulder, hip = arm[0, 1], -base.bind[base.joints.index("pelvis"), 13]
    edges, waist, sleeves = {}, {}, {}
    for i, (cut, profile) in OPEN.items():
        name = f"openCoat{i}"
        part = Part(library, name)
        assert part.texture == "fabrics.png" and part.keys[:, 7:11].min() >= 0
        role = material(library, name, part, i, shoulder)
        part.check_shapes()
        front(name, part, hip, shoulder)
        x, y, z = openings(part, arm, cut, profile)
        edges[i] = x, y - 1000 * hip, z
        if i in (79, 80, 82, 86, 89, 91):
            sleeves[i] = upper_arm(part, arm, role, i)
            x, y, _ = part.points.T
            waist[i] = np.ptp(x[(abs(x) < 0.225) & (abs(shoulder - y - 0.289) < 0.014)])
    silhouette(edges, waist, sleeves)
    print(f"PASS {body} | 13 KAITAKT jackets, 63 shapes, open edges, sleeve lengths, waists and hems")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, default=ASSETS)
    directory = parser.parse_args().directory.resolve()
    assert set(OPEN) == set(range(79, 92)) and OPTIONS.keys() <= OPEN.keys()
    assert {cut.style for cut, _ in OPEN.values()} == FINISH.keys() and len(FINISH) == len(OPEN)
    assert all(style.startswith("metro_") for style in FINISH)
    for rig in ("male", "female"):
        check(directory, rig)
