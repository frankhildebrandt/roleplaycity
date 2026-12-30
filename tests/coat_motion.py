"""Verify the travel of hems, lining and free jacket fronts on the shipped meshes."""

from collections import defaultdict

import numpy as np

from tattoo_layers import Part
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops


def lower_edge(part, opened):
    """Follow the actual inner edge after welding material boundaries and trim."""
    keys, first, weld = np.unique(part.keys, axis=0, return_index=True, return_inverse=True)
    rims = list(loops(weld[part.faces]))
    if opened:
        return first[max(rims, key=len)]
    central = [ring for ring in rims if abs(keys[ring, 0].mean()) < 0.24]
    return first[min(central, key=lambda ring: keys[ring, 1].mean())]


def travel(lib, name):
    """Check that the folded plies move as one and the neck cannot follow the hem."""
    part = Part(lib, name)
    opened = name.startswith("openCoat")
    edge = lower_edge(part, opened)
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    rgb = lib.read(attrs["_DRAPE"])
    moving = edge[rgb[edge, 1] > 0]
    assert len(moving) >= 16 and (rgb[moving][:, [0, 2]] == 128).all(), name
    shoulder = -lib.bind[lib.joints.index("upperarm_r"), 13]
    x, y, z = part.points[moving].T
    hem = part.points[edge, 1].min()
    assert y.max() < shoulder - 0.16 and y.min() < hem + 0.04, name
    if opened:
        front = (z < -0.065) & (y > hem + 0.010)
        assert all((front & (sign * x > 0)).any() for sign in (-1, 1)), name
    plies = defaultdict(set)
    for i in np.flatnonzero(rgb[:, 1]):
        plies[part.keys[i, 3:].tobytes(), rgb[i].tobytes()].add(part.points[i].tobytes())
    for i in moving:
        matches = plies[part.keys[i, 3:].tobytes(), rgb[i].tobytes()]
        assert len(matches) >= (2 if opened else 3), (name, i)
    return rgb[moving, 1].max() * 0.25


def check(body):
    """Compare the available drop of cropped, padded, long and lightweight cuts."""
    peaks = {}
    for path in sorted(ASSETS.glob(f"coats*-{body}.glb")):
        lib = Library(path.stem)
        for name in lib.meshes:
            if not name.startswith("coatTrim"):
                peaks[name] = travel(lib, name)
    assert peaks["openCoat60"] < peaks["openCoat51"] < peaks["openCoat50"] < peaks["openCoat31"]
    assert peaks["coat9"] < peaks["coat13"] and max(peaks.values()) <= 30.25
    print(f"PASS {body} | {len(peaks)} jacket hems, matching facings and free fronts")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
