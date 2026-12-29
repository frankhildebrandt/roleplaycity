"""Check the two coats-baltic packages in assets/characters or a supplied bake directory."""

import argparse
from pathlib import Path

import numpy as np

from coats_fit import material
from separates_fit import front
from tattoo_layers import Part
from underwear_assets import border
from wardrobe_assets import ASSETS, Library
from coats.baltic import FINISH, OPEN, OPTIONS
from dresses.shell import loops


IDS = range(92, 104)
SLEEVES = {95: 1.32, 99: -1, 101: 0.82, 102: 0.68}
SHORT = {94, 97, 99, 101}


def openings(part, arm, index, sleeves=SLEEVES):
    """Measure the two sleeve ends independently of the continuous front and hem."""
    border(part)
    keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
    edge, left, right = sorted(loops(weld[part.faces]), key=len, reverse=True)
    cuffs = np.array([keys[ring, :3].mean(axis=0) for ring in (left, right)])
    assert cuffs[0, 0] * cuffs[1, 0] < 0
    cuffs[:, 0] = abs(cuffs[:, 0])
    length = max(0, sleeves.get(index, 1.86))
    segment = int(length > 1)
    axis = arm[segment + 1] - arm[segment]
    along = segment + (cuffs - arm[segment]) @ axis / (axis @ axis)
    assert np.allclose(along, length, atol=0.05), (index, along)
    return keys[edge, :3]


def influence(part, bones):
    """Sum only the weights for the selected joints, regardless of their position in the palette."""
    return (part.keys[:, 7:11] * np.isin(part.keys[:, 3:7], bones)).sum(axis=1)


def sleeve_radius(part, arm, bones):
    """Sample halfway down the upper arm, excluding nearby torso cloth by joint weight."""
    points = part.points.copy()
    points[:, 0] = abs(points[:, 0])
    axis = arm[1] - arm[0]
    delta = points - arm[0]
    along = delta @ axis / (axis @ axis)
    samples = (abs(along - 0.56) < 0.08) & (influence(part, bones) > 0.9)
    return np.linalg.norm(delta[samples] - along[samples, None] * axis, axis=1).max(initial=0)


def lap(part, joints, hip):
    """Keep the two long front panels moving with their own thigh above seated trousers."""
    x, y, z = part.points.T
    for sign, bone in ((-1, "thigh_l"), (1, "thigh_r")):
        panel = (z < -0.12) & (y < hip - 0.032) & (x * sign > 0.05) & (x * sign < 0.15)
        assert panel.any() and influence(part, joints.index(bone))[panel].min() > 0.8


def fishtail(edge):
    """Keep both points below the central notch and well below the front of the parka."""
    x, y, z = edge.T
    notch = y[(z > 0) & (abs(x) < 0.035)].min()
    front_hem = y[z < -0.060].min()
    for side in (-1, 1):
        tail = y[(z > 0) & (x * side > 0.035) & (x * side < 0.115)].min()
        assert tail + 0.035 < notch and tail + 0.080 < front_hem


def check(body, directory):
    base = Library(body)
    library = Library(directory / f"coats-baltic-{body}")
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {f"openCoat{i}" for i in IDS}
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    bones = [i for i, name in enumerate(base.joints) if name.startswith(("upperarm", "lowerarm"))]
    shoulder, hip = arm[0, 1], -base.bind[base.joints.index("pelvis"), 13]
    waists, hems = {}, {}
    for i in IDS:
        name = f"openCoat{i}"
        part = Part(library, name)
        assert part.texture == "fabrics.png" and part.keys[:, 7:11].min() >= 0
        material(library, name, part, i, shoulder)
        part.check_shapes()
        front(name, part, hip, shoulder)
        radius = sleeve_radius(part, arm, bones)
        assert (radius == 0 if i == 99 else 0.045 < radius < 0.080), (body, i, radius)
        x, y, _ = part.points.T
        waists[i] = np.ptp(x[(abs(x) < 0.235) & (abs(shoulder - y - 0.285) < 0.016)])
        edge = openings(part, arm, i)
        hems[i] = hip - edge[:, 1].min()
        if i in (93, 96, 98, 100):
            lap(part, base.joints, hip)
        if i == 96:
            fishtail(edge)
    assert {i for i in IDS if hems[i] < -0.045} == SHORT
    assert len({round(value, 3) for value in hems.values()}) == len(IDS)
    assert 0.017 < waists[96] - max(waists[i] for i in (92, 93, 98, 99)) < 0.030
    print(f"PASS {body} | 12 Baltic jackets, 63 shapes, open fronts, sleeve radii, lap and split tails")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, nargs="?", default=ASSETS)
    args = parser.parse_args()
    assert set(OPEN) == set(IDS) and len(FINISH) == len(IDS)
    assert {i for i in IDS if "armhole" in OPTIONS.get(i, {})} == {99}
    assert all(len(profile) == 5 for _, profile in OPEN.values())
    assert {cut.style for cut, _ in OPEN.values()} == set(FINISH)
    assert all(style.startswith("baltic_") for style in FINISH)
    for body in ("male", "female"):
        check(body, args.directory.resolve())
