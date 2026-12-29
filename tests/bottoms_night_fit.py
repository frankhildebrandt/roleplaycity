"""Measure the evening cuts independently of the old libraries and the in-game picker."""

import numpy as np

from bottoms_fit import fitted, material, waist
from bottoms_legs import lining
from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border, shapes
from underwear_waist import closed, outside, section
from wardrobe_assets import ASSETS, Library, morph


CUTS = range(51, 61)
SHORTS = (51, 52, 59)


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

    hem = [lib.garment(f"bottomLegs{i}")[0][:, 1].max() for i in SHORTS]
    assert hem[0] > previous.garment("bottomLegs39")[0][:, 1].max() + 0.040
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
    trim = Library("tops-" + body).garment("topTrim5")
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
        if i not in SHORTS:
            assert not border(cloth, fitted=True)
            continue
        lining(lib, name, cloth)
        name = f"bottomLegs{i}"
        legs = Part(lib, name)
        material(lib, name, legs, body)
        legs.check_shapes()
        assert legs.points[:, 1].max() < hip[1] - 0.14
        assert not {"underShirt", "backEase", "underPoint"} & lib.garment(name)[2].keys()
        legs.fits = [np.zeros_like(legs.points)] * len(cloth.fits)
        assert len(border(cloth, legs, fitted=True)) == 40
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
