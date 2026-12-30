"""Measure the evening cuts independently of the old libraries and the in-game picker."""

import numpy as np

from bottoms_fit import fitted, material, waist
from bottoms_legs import hems, lining
from tattoo_layers import Part, joined
from tops_relief import depths
from underwear_assets import SHAPES, shapes
from underwear_waist import closed, outside, section
from wardrobe_assets import ASSETS, Library, morph


CUTS = range(51, 61)
SHORTS = (51, 52, 59)


def belt(tops, part, hip):
    """Keep the V-band visible on a bare waist, under fitted tops and in contact with the ring."""
    shirts = [Part(tops, f"top{i}") for i in (20, 22)]
    for sign in (-1, 1):
        for x, y in ((0.090, 0.027), (0.105, 0.040), (0.113, 0.047)):
            at = [sign * x, hip + y]
            hits = depths(part, at)
            tape, cloth, backing = sorted(hits[hits < -0.05])
            assert 0.0007 < cloth - tape < 0.0025 and cloth < backing
            assert all(tape - depths(shirt, at).min() > 0.002 for shirt in shirts)
        hits = depths(part, [sign * 0.017, hip - 0.032])
        outer, tape, cloth, backing, inner = sorted(hits[hits < -0.05])
        assert outer < tape < cloth < backing < inner and inner - outer < 0.009


def flounces(lib, part):
    """Keep the triangulation and motion of both layers identical across all six flounces."""
    attrs = lib.meshes["bottom60"]["primitives"][0]["attributes"]
    role = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
    travel = lib.read(attrs["_DRAPE"]).reshape(-1, 3)
    key = np.column_stack((part.points[:, 1], part.keys[:, 3:], travel))
    _, same = np.unique(key, axis=0, return_inverse=True)
    inside = role[part.faces[:, 0]] == 6
    front = {tuple(same[face]): face for face in part.faces[~inside]}
    pairs = [(face, front[k]) for face in part.faces[inside, ::-1] if (k := tuple(same[face])) in front]
    back, outer = np.array(pairs).transpose(1, 0, 2)
    gap = np.linalg.norm(part.points[back] - part.points[outer], axis=2)
    pleats = back[np.isclose(gap, 0.002, atol=1e-6).all(axis=1)]
    assert len(pleats) == 6 * 6 * 48 * 2
    assert travel[pleats, 1].min() == 0 and travel[pleats, 1].max() > 40


def silhouettes(body, hip, lib):
    """Distinguish the actual rises, leg widths and each of the three overlapping flounces."""
    knee = -lib.bind[lib.joints.index("calf_r"), 13]
    previous = Library("bottoms-extra-" + body)
    items = {i: lib.garment(f"bottom{i}") for i in CUTS}

    def width(index, depth):
        points, faces, _ = items[index]
        ring = section(points[faces], hip + (knee - hip) * depth / 440)
        return np.ptp(ring[ring[:, 0] > 0, 0])

    def rise(index):
        return items[index][0][:, 1].max() - hip

    def top_of_hem(library, name):
        cloth = Part(library, name)
        _, _, rim, _ = hems(library, name, cloth)
        return cloth.points[rim, 1].max()

    hem = [top_of_hem(lib, f"bottom{i}") for i in SHORTS]
    assert hem[0] > top_of_hem(previous, "bottom39") + 0.040
    assert hem[0] > hem[1] > hem[2] and rise(52) > rise(51) + 0.035
    assert width(59, 135) > width(51, 135) + 0.030
    assert width(53, 855) > width(53, 477) + 0.035
    assert width(54, 772) + 0.030 < width(57, 772) and rise(58) > rise(57) + 0.010
    assert width(55, 422) > width(55, 855) + 0.095 and rise(55) < 0.055
    assert width(56, 855) > width(56, 422) + 0.035
    for end, between in ((620, 676), (738, 772), (855, 772)):
        assert width(60, end) > width(60, between) + 0.025


def coverage(lib, name, hip, trim):
    """Keep the hip covered under the cutouts and allow room for the waist to twist."""
    item = fitted(lib, name, "backEase")
    level = min(0.052, item[0][:, 1].max() - hip[1] - 0.014)
    for build, fitness in SHAPES:
        cloth = morph(item, hip, build, fitness)[item[1]]
        cloth = cloth[cloth[:, :, 1].max(axis=1) > -0.096]
        skin = morph(trim, hip, build, fitness)[trim[1]]
        margin = outside(section(cloth, level)) - outside(section(skin, level))
        assert margin.min() > 0.004, (name, build, fitness, "waist")
        for height in (-0.034, -0.052, -0.068, -0.085, -0.096):
            assert closed(cloth, height), (name, build, fitness, height)


def check(body):
    base, layers, lib = map(Library, (body, "layers-" + body, "bottoms-night-" + body))
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == {f"bottom{i}" for i in CUTS} | {f"bottomLegs{i}" for i in SHORTS}
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    shirts = Library("tops-" + body)
    trim = shirts.garment("topTrim5")
    for i in CUTS:
        name = f"bottom{i}"
        cloth = Part(lib, name)
        material(lib, name, cloth, body)
        shapes(lib, name, cloth)
        coverage(lib, name, hip, trim)
        tuck, back = cloth.fits[:2]
        assert tuck[:, 1].max() > 0.020 and not back[:, :2].any()
        assert 0.005 < back[:, 2].max() <= 0.023001 and back.min() >= 0
        assert not back[cloth.points[:, 1] < hip[1] - 0.03].any()
        if i == 60:
            belt(shirts, cloth, hip[1])
            flounces(lib, cloth)
        if i not in SHORTS:
            lining(lib, name, cloth)
            continue
        name = f"bottomLegs{i}"
        legs = Part(lib, name)
        material(lib, name, legs, body)
        legs.check_shapes()
        assert legs.points[:, 1].max() < hip[1] - 0.14
        assert not {"underShirt", "backEase", "underPoint"} & lib.garment(name)[2].keys()
        lining(lib, f"bottom{i}", cloth, legs)
        assert all(joined(legs, foot) == 42 for foot in feet)
    silhouettes(body, hip[1], lib)
    tops = waist(body, hip, base, lib, CUTS)
    print(f"PASS bottoms-night-{body} | 10 cuts, 63 shapes, coverage, hems, "
          f"9 shirts, {tops} tops, bra and seat")


if __name__ == "__main__":
    bodies = ("male", "female")
    assert sum((ASSETS / f"bottoms-night-{body}.glb").stat().st_size for body in bodies) <= 14 * 2**20
    for body in bodies:
        check(body)
