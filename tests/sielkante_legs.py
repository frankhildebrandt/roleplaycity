"""Compare actual leg sections against the released wardrobe and check the shoe interfaces."""

import numpy as np

from footwear_clearance import covered
from footwear_fit import read
from stockings_fit import shape
from tattoo_layers import Part
from underwear_assets import SHAPES
from underwear_waist import closed, outside, section
from wardrobe_assets import Library, morph
from workwear_fit import width


def profile(cloth, hip, scale):
    """Measure thigh, knee, calf and ankle across a fixed leg block, plus the lowest hem point."""
    spans = [width([cloth], hip - scale * d) for d in (320, 474, 620, 794)]
    return np.array([*spans, cloth.points[:, 1].min()])


def released(body, hip, scale, profiles):
    """Reject the same leg in a new fabric, including cuts from earlier catalogues."""
    for pack in ("bottoms", "bottoms-extra", "bottoms-night", "bottoms-yard", "bottoms-kaje"):
        lib = Library(f"{pack}-{body}")
        for name in lib.meshes:
            if not name.removeprefix("bottom").isdigit():
                continue
            cloth = Part(lib, name)
            if cloth.points[:, 1].min() > hip - scale * 798:
                continue
            old = profile(cloth, hip, scale)
            for i, current in profiles.items():
                assert abs(current - old).max() > 0.005, (body, name, i)


def jersey(body, lib, hip, cuts):
    """Keep the half-tucked waistband outside the leggings and below the running shirt."""
    def tucked(item):
        points, faces, offsets = item
        waist = (offsets["underShirt"] + offsets["backEase"]) / 2
        return points + waist, faces, offsets

    leggings = Library("bottoms-" + body)
    inner = [tucked(leggings.garment(f"bottom{i}")) for i in (5, 6, 7)]
    shorts = {i: tucked(lib.garment(f"overShorts{i}")) for i in cuts}
    shirt = Library("tops-" + body).garment("top18")
    low, high = (-0.040, 0, 0.035, 0.055), (0.063, 0.073, 0.083, 0.093)
    for build, fitness in SHAPES:
        def radii(item, heights):
            triangles = morph(item, hip, build, fitness)[item[1]]
            return np.array([outside(section(triangles, h)) for h in heights])

        lining = np.maximum.reduce([radii(item, low) for item in inner])
        outer = radii(shirt, high)
        for i, garment in shorts.items():
            case = body, i, build, fitness
            assert (radii(garment, low) - lining).min() > 0.001, case
            assert (outer - radii(garment, high)).min() > 0.001, case


def slanted(cloth, inside, height, case):
    """A tiny copy of the shoe marks the rays where a raised front leaves the shoe exposed."""
    shoe = section(inside, height)
    hem = outside(np.vstack((section(cloth, height), 0.01 * shoe)))
    radius = outside(shoe)
    bare = np.isclose(hem, 0.01 * radius)
    assert (hem[~bare] >= radius[~bare] - 1e-6).all(), (case, height)


def ankles(body, lib, cuts):
    """Test boots, socks and shins along the slanted hem and up to the complete leg."""
    base, boots = Library("footwear-" + body), Library("footwear-kaje-" + body)
    origin = -base.bind[base.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    shoes = [base.garment("shoe" + name) for name in ("Ankles", "AnklesSock", "Shins", "ShinsSock", "13", "18")]
    for name in boots.meshes:
        data, faces, offsets = read(boots, name)
        shoes.append((data["POSITION"], faces, offsets))
    trousers = {i: lib.garment(f"bottom{i}") for i in cuts}
    for build, fitness in SHAPES:
        def shin(item):
            points = shape(item, build, fitness) + item[2].get("tucked", 0)
            faces = item[1]
            y = points[faces, 1]
            use = (points[faces[:, 0], 0] > 0) & (y.min(axis=1) < 0.20) & (y.max(axis=1) > 0.075)
            return points[faces[use]] - origin

        inside = np.vstack([shin(item) for item in shoes])
        for i, garment in trousers.items():
            cloth = shin(garment)
            case = body, i, build, fitness
            low = cloth[:, :, 1].min()
            heights = np.arange(low + 0.004, 0.199, 0.007)
            while len(heights) and not closed(cloth, heights[0]):
                slanted(cloth, inside, heights[0], case)
                heights = heights[1:]
            assert len(heights) and heights[0] - low <= 0.026, case
            covered(cloth, inside, heights, case)
