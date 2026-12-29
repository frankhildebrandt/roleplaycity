"""Measure jacket clearance against the shipped adult fitting layers, in millimetres."""

import argparse
import ctypes
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import numpy as np

from tattoo_layers import at_origin
from wardrobe_assets import ASSETS, Library


def bridge(directory):
    """Load the game's shape fields without a graphics context or the modelling inputs."""
    path = Path(directory) / "coat-fit.so"
    subprocess.run([os.environ.get("CXX", "c++"), "-std=c++20", "-O2", "-shared", "-fPIC", "-Inative",
                    "tests/shirt_fit.cpp", "-o", path], check=True, cwd=ASSETS.parents[1])
    return ctypes.CDLL(str(path))


def build(directory):
    fit = bridge(directory).broadFit
    data = np.ctypeslib.ndpointer(np.float32, flags="C_CONTIGUOUS")
    fit.argtypes, fit.restype = [ctypes.c_int, data, ctypes.c_int], None
    return fit


def surface(triangles, origin, axis):
    """Use the nearest positive hit so a lining, pocket or sleeve cannot hide a tight spot."""
    direction = abs(axis) - 1
    near = triangles - origin
    projected = near[:, :, [i for i in range(3) if i != direction]]
    pick = ((projected.min(axis=1) <= 0) & (projected.max(axis=1) >= 0)).all(axis=1)
    hits, bary = at_origin(projected[pick])
    depth = np.sum(near[pick][hits, :, direction] * bary, axis=1) * np.sign(axis)
    return 1000 * depth[depth > 0].min(initial=np.inf)


def probes(rig):
    """Measure from the shoulder and elbow pivots, then the side seam just above the belt."""
    width, shoulder, z = -rig.bind[rig.joints.index("upperarm_r"), 12:15]
    elbow = -rig.bind[rig.joints.index("lowerarm_r"), 12:15]
    hip = -rig.bind[rig.joints.index("pelvis"), 13]
    arm = 0.44 * np.array([width, shoulder, z]) + 0.56 * elbow
    return {
        "shoulder": ((width - .015, shoulder, z), 2),
        "chest": ((.103, shoulder - .145, z), -3),
        "back": ((.050, shoulder - .142, z), 3),
        "arm": (arm, -3),
        "waist": ((0, shoulder - .285, z), 1),
        "front": ((.092, shoulder - .295, z), -3),
        "hip": ((0, hip + .025, z), 1),
    }


def measure(body, directory, broad=None):
    underwear = Library("underwear-" + body)
    rays = probes(underwear)
    origins = np.array([p for p, _ in rays.values()], dtype=np.float32)
    number = 1 if body == "male" else 2
    if broad:
        broad(number, origins, len(origins))

    def pose(library, name):
        points, faces, offsets = library.garment(name)
        if broad:
            points = points + offsets["build-incr"] + (2 / 3) * offsets["fitness-incr"]
            broad(number, points, len(points))
        return points[faces]

    def distances(faces):
        return np.array([surface(faces, origin, axis)
                         for origin, (_, axis) in zip(origins, rays.values(), strict=True)])

    base = ("torso3", "bra3", "arms", "waist5", "briefs5", "legs5")
    reference = distances(np.vstack([pose(underwear, name) for name in base]))
    assert np.isfinite(reference).all()
    print(f"{body + (' broad' if broad else ''):15s}" + "".join(f"{key:>10s}" for key in rays))
    result = {}
    for family in ("separates", "coats", "coats-open"):
        library = Library(str(directory / (family + "-" + body)))
        for name in library.meshes:
            if not name.startswith(("openCoat", "jacket")) and name not in ("coat4", "coat10", "coat17", "coat18"):
                continue
            gaps = distances(pose(library, name)) - reference
            result[name] = dict(zip(rays, gaps, strict=True))
            print(f"{name:15s}" + "".join(f"{mm:10.1f}" if mm < 150 else "        --" for mm in gaps))
    assert len(result) == 55
    return result


def check(gaps, broad):
    """Keep clearance bounded except where the pleated cape bridges the arms and chest."""
    limits = {"shoulder": 38, "chest": 52, "back": 48, "arm": 50, "waist": 58, "front": 73, "hip": 43}
    for name, row in gaps.items():
        if name == "openCoat20":
            assert 70 < row["chest"] < 100, row
            continue
        assert np.isfinite(row["chest"]), name
        for region, mm in row.items():
            if np.isfinite(mm):
                assert 3 < mm < limits[region], (name, region, mm)
    for name in ("jacket3", "openCoat5", "openCoat16", "openCoat19", "openCoat24", "openCoat25",
                 "openCoat30", "openCoat36"):
        row = gaps[name]
        assert 10 < row["shoulder"] < 23 and 6 < row["arm"] < (25 if broad else 15), (name, row)
        assert 10 < row["chest"] < 30 and 7 < row["back"] < 25, (name, row)
        assert 10 < row["waist"] < 25 and 14 < row["front"] < 39, (name, row)
    for name in ("jacket3", "jacket4", "openCoat5", "openCoat16", "openCoat19", "coat4", "coat10"):
        assert 10 < gaps[name]["hip"] < 30, (name, gaps[name])
    for name in ("openCoat6", "openCoat53"):
        row = gaps[name]
        assert 28 < row["shoulder"] < 41 and 40 < row["waist"] < 59, (name, row)
        assert row["arm"] > gaps["jacket3"]["arm"] + 6, (name, row)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path, help="Also print values for the same six GLBs before a rebuild")
    args = parser.parse_args()
    with TemporaryDirectory() as output:
        fit = build(output)
        for model in ("male", "female"):
            for shape in (None, fit):
                if args.before:
                    print("Before")
                    measure(model, args.before.resolve(), shape)
                    print("After")
                check(measure(model, ASSETS, shape), shape is not None)
    print("PASS 55 jackets on both adult rigs, standard and broad")
