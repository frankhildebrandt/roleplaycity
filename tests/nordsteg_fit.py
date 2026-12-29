"""Measure the shipped Nordsteg jackets without opening a window or loading modelling inputs."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from tempfile import TemporaryDirectory

import numpy as np

from baltic_coats_fit import influence, lap, openings, sleeve_radius
from coat_front_fit import clearances, front_fit
from coats_fit import TARGETS
from costumes_fit import layouts
from drape_fit import attribute
from separates_fit import front
from shift_fit import width
from tattoo_layers import Part
from torso_fit import build, garments
from underwear_assets import shapes
from underwear_waist import section
from wardrobe_assets import ASSETS, Library


PACK = "coats-nordsteg-"
RIGS = ("male", "female")
CUTS = range(120, 146)
SLEEVES = {120: 1.32, 124: 0.82, 128: 0.68, 133: 1.32, 137: 1.32}


def cloth(lib, cut):
    """Keep skin weights, fibres, thread and hardware together in a single draw per jacket."""
    name = f"openCoat{cut}"
    mesh = lib.meshes[name]
    assert set(mesh["extras"]["targetNames"]) == TARGETS
    part = Part(lib, name)
    assert part.texture == "fabrics.png" and np.isfinite(part.keys).all()
    assert part.faces.max() < len(part.points) < 65536 and part.keys[:, 7:11].min() >= 0
    uv = lib.doc["accessors"][mesh["primitives"][0]["attributes"]["TEXCOORD_0"]]
    assert uv["componentType"] == 5123 and uv["normalized"]
    x, y, z = part.points.T
    grain = np.column_stack((0.5 + 0.065 * np.arctan2(x, -z - 0.035), 1 - 0.5 * y))
    assert np.allclose(part.uv / 65535, grain, rtol=0, atol=1 / 65535)
    assert np.allclose(np.linalg.norm(attribute(lib, name, "NORMAL", 3), axis=1), 1)
    role, across = attribute(lib, name, "TEXCOORD_1", 2).T
    assert {0, 1, 2, 4} <= set(role) <= {0, 1, 2, 4, 6, 12}
    assert (12 in role) == (cut == 133)
    assert not np.ptp(role[part.faces], axis=1).any() and not across.any()
    shapes(lib, name, part)
    return part


def lips(part, height):
    """Locate both edges of an open front from an actual cross-section, excluding the lining."""
    x, _, z = section(part.points[part.faces], height).T
    return np.array([min(s * x[(x * s > 0) & (z < -0.07)]) for s in (-1, 1)])


def tails(edge):
    """Both tails reach below the fork, well behind the short front of the evening coat."""
    x, y, z = edge.T
    notch = y[(z > 0) & (abs(x) < 0.026)].min()
    front = y[z < -0.08].min()
    for side in (-1, 1):
        tip = y[(z > 0) & (x * side > 0.055) & (x * side < 0.135)].min()
        assert tip + 0.08 < notch and tip + 0.24 < front


def quarters(part, joints, edge, hip, cut):
    """Keep the pocket above a raised knee on the torso, with the longer hem riding the thigh."""
    x, y, z = part.points.T
    front_hem = edge[edge[:, 2] < -0.07]
    if cut in (128, 133):
        left, right = (front_hem[abs(front_hem[:, 0] - side * 0.12) < 0.018, 1].min() for side in (-1, 1))
        assert left - right > (0.05 if cut == 128 else 0.03), cut
    if front_hem[:, 1].min() < hip:
        belt = (z < -0.106) & (abs(x) < 0.14) & (y > hip + 0.045) & (y < hip + 0.090)
        legs = influence(part, [joints.index("thigh_l"), joints.index("thigh_r")])
        assert legs[belt].max() < 0.30, cut
    if cut in (129, 132, 140, 141, 142):
        lap(part, joints, hip)
    if cut == 139:
        tails(edge)


def cuts(base, lib, wrist):
    """Distinguish the cuts by waist, sleeves, hem and opening, independently of decoration."""
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    bones = [i for i, name in enumerate(base.joints) if name.startswith(("upperarm", "lowerarm"))]
    hip, shoulder = -base.bind[base.joints.index("pelvis"), 13], arm[0, 1]
    fits = set()
    for i in CUTS:
        part = cloth(lib, i)
        front(f"openCoat{i}", part, hip, shoulder)
        edge = openings(part, arm, i, SLEEVES)
        radius = sleeve_radius(part, arm, bones)
        assert 0.045 < radius < 0.081, (i, radius)
        chest, waist = (lips(part, shoulder - h) for h in (0.067, 0.284))
        if i in (127, 133):
            assert chest[1] - chest[0] > 0.016 and waist[0] - waist[1] > 0.006, (i, chest, waist)
        quarters(part, lib.joints, edge, hip, i)
        if i in (141, 142):
            x, y, z = edge.T
            lap_end = hip - y[(z < -0.110) & (abs(x) < 0.180)].min()
            assert 0.19 < lap_end < wrist and hip - y[z > 0.06].min() > 0.25
        measures = [width(part, shoulder), radius, hip - edge[:, 1].min(), *chest, *waist]
        fits.add(tuple(np.round(measures, 3)))
    assert len(fits) == len(CUTS)
    return shoulder


def contact(rig, lib, fit):
    """Probe the real fitted lining over a range of bust volumes, including both extremes."""
    rows = list(clearances(fit, rig, ((lib, name) for name in lib.meshes)))
    assert len(rows) == 4 * len(CUTS)
    for name, bust, _, median, gap in rows:
        assert gap > 5 and median < (20 if rig == "male" else 22), (rig, name, bust, median, gap)
    print(f"PASS {rig} | {len(rows)} fitted fronts, median {np.median([r[3] for r in rows]):.2f} mm, "
          f"minimum {min(r[4] for r in rows):.2f} mm")


def check(native):
    size = sum((ASSETS / f"{PACK}{rig}.glb").stat().st_size for rig in RIGS)
    assert size < 43 * 2**20, size
    torso = build()[0] if native else None
    with TemporaryDirectory() as output:
        fit = front_fit(output) if native else None
        for body, rig in enumerate(RIGS, 1):
            base, lib = Library(rig), Library(PACK + rig)
            assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
            assert len(lib.doc["meshes"]) == len(CUTS) and set(lib.meshes) == {f"openCoat{i}" for i in CUTS}
            assert all(len(lib.doc[k]) == 1 for k in ("skins", "images", "materials", "textures"))
            layouts(lib)
            shoulder = cuts(base, lib, 0.255 if rig == "male" else 0.207)
            if native:
                contact(rig, lib, fit)
                with ThreadPoolExecutor(max_workers=2) as pool:
                    garments(torso, body, rig, shoulder, pool, (PACK,))
            print(f"PASS {rig} | 26 distinct jackets, 63 shapes, turned edges, cuffs, lap and tails")
    print(f"PASS Nordsteg | {size / 2**20:.2f} MiB across both rigs")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Compile and run the native fit tests")
    check(parser.parse_args().torso)
