"""Measure Priel & Paspel's openings, cuffs and hemlines on the two shipped adult rigs."""

from pathlib import Path
import sys

import numpy as np

from coats_fit import material
from separates_fit import front
from tattoo_layers import Part
from underwear_assets import border
from wardrobe_assets import ASSETS, Library
from coats.atelier import OPEN
from dresses.shell import loops


def lapels(edge, shoulder, profile):
    """Intersect the actual cut edges with two horizontal planes, allowing for the turned lining."""
    a, b = edge, np.roll(edge, 1, axis=0)
    for down in (100, 155):
        y = shoulder - 0.001 * down
        cross = (a[:, 1] <= y) != (b[:, 1] <= y)
        left, right = a[cross], b[cross]
        section = left + (right - left) * ((y - left[:, 1:2]) / (right[:, 1:2] - left[:, 1:2]))
        width = np.interp(down, [0, 100, 220, 340, 500], profile)
        x = np.sort(section[section[:, 2] < -0.05, 0])
        assert len(x) == 2 and np.allclose(x * 1000, [-width, width], atol=4)


def cuffs(keys, rims, arm, sleeve):
    """Measure each cuff along its humerus or forearm, independent of the turned-up binding."""
    centers = np.array([keys[rim, :3].mean(axis=0) for rim in rims])
    assert centers[0, 0] * centers[1, 0] < 0
    centers[:, 0] = abs(centers[:, 0])
    segment = int(sleeve > 1)
    span = arm[segment + 1] - arm[segment]
    length = segment + (centers - arm[segment]) @ span / (span @ span)
    assert np.allclose(length, sleeve, atol=0.01)


def check(directory, body):
    base, library = Library(body), Library(directory / f"coats-atelier-{body}")
    assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
    assert set(library.meshes) == {f"openCoat{i}" for i in range(54, 67)}
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    shoulder, hip = arm[0, 1], -base.bind[base.joints.index("pelvis"), 13]
    silhouettes = set()
    for i, (cut, profile) in OPEN.items():
        name = f"openCoat{i}"
        part = Part(library, name)
        assert part.texture == "fabrics.png" and part.keys[:, 7:11].min() >= 0
        material(library, name, part, i, shoulder)
        part.check_shapes()
        front(name, part, hip, shoulder)
        border(part)
        keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
        edge, left, right = sorted(loops(weld[part.faces]), key=len, reverse=True)
        lapels(keys[edge, :3], shoulder, profile)
        cuffs(keys, (left, right), arm, cut.sleeve)
        silhouettes.add((cut.sleeve, round(1000 * (hip - keys[edge, 1].min()))))
    assert len(silhouettes) == 13
    print(f"PASS {body} | 13 jacket silhouettes, 63 shapes, open lapels, cuffs and fabric masks")


if __name__ == "__main__":
    assets = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ASSETS
    for rig in ("male", "female"):
        check(assets, rig)
