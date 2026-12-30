"""Verify the shipped separates, including the actual moving hems and the open jacket fronts."""

from itertools import product
from types import SimpleNamespace

import numpy as np

from bottoms_legs import lining
from costumes_fit import layouts, poses
from swimwear_fit import panels, swim_border
from tattoo_layers import Part, joined
from top_openings import check_join
from underwear_assets import SHAPES, border, shapes
from wardrobe_assets import Library


PAIRS = (5, 6, 7, 8, 9, 10, 12, 13, 14, 15, 18, 19, 20)
TOP = ("swimTop", "swimTopEdge", "swimTopTrim")
BOTTOM = ("swimBottom", "swimBottomEdge", "swimBottomTrim", "swimBottomLegs")


def combine(parts):
    """Keep actual joint weights and body morphs on every part, including overlapping hems."""
    starts = np.cumsum([0] + [len(p.keys) for p in parts[:-1]])
    faces = np.vstack([offset + p.faces for offset, p in zip(starts, parts, strict=True)])
    return SimpleNamespace(keys=np.vstack([p.keys for p in parts]), faces=faces)


def front(name, part, hip, shoulder):
    """A shirt embedded in a jacket would occupy the centre of its open front."""
    for build, fitness in product((-1, 0, 1), repeat=2):
        points = part.points + abs(build) * part.offsets[int(build > 0)]
        points += abs(fitness) * part.offsets[2 + int(fitness > 0)]
        triangles = points[part.faces]
        lo, hi = triangles.min(axis=1), triangles.max(axis=1)
        middle = (lo[:, 0] < 0.027) & (hi[:, 0] > -0.027)
        middle &= (lo[:, 1] < shoulder - 0.083) & (hi[:, 1] > hip + 0.055)
        assert not (middle & (hi[:, 2] < -0.05)).any(), (name, build, fitness)


def outerwear(rig, name, part, shoulder):
    """Keep the collar fixed and release the lower edges of jackets, vests and bibs."""
    attrs = rig.meshes[name]["primitives"][0]["attributes"]
    drape = rig.read(attrs["_DRAPE"]).reshape(-1, 3)
    x, y, z = part.points.T
    moving = drape[:, 1] > 0
    collar = (abs(x) < 0.11) & (abs(z + 0.03) < 0.11) & (y > shoulder - 0.05)
    assert not moving[collar].any() and moving[y < y.min() + 0.04].any(), name
    if name in ("openCoat8", "openCoat11", "openCoat13"):
        assert moving[x > 0.255].any() and moving[x < -0.255].any(), name
    if name == "openCoat20":
        # A lining must share its outer pleat's bones, morphs and motion even across UV splits.
        assert not border(part)
        plies = np.unique(np.column_stack((part.keys, drape)), axis=0)
        _, counts = np.unique(plies[:, 3:], axis=0, return_counts=True)
        assert (counts == 2).all() and (drape[y < y.min() + 0.04, 1] >= 55).all()


def heights(edges):
    """Return one row per waist vertex and one column per build and fitness combination."""
    keys = np.vstack([a for a, _ in edges])
    weights = np.maximum(0, [(-b, b, -f, f) for b, f in SHAPES])
    return keys[:, 1:2] + keys[:, 12::3] @ weights.T


def joins(tops, bottoms, exterior):
    """A fitted join must weld with identical weights. A hanging shirt must overlap every bottom."""
    for top, bottom in product(PAIRS, repeat=2):
        upper, lower = tops[top], bottoms[bottom]
        assert (upper | lower) & exterior == exterior
        hem, waist = upper - exterior, lower - exterior
        assert len(waist) == 58
        if top in (10, 14, 15):
            overlap = heights(waist).min(axis=0) - heights(hem).max(axis=0)
            assert overlap.min() > 0.005, (top, bottom, overlap.min())
        else:
            assert hem == {(b, a) for a, b in waist}, (top, bottom)


def check(body):
    base, layers, rig = map(Library, (body, "layers-" + body, "separates-" + body))
    assert base.joints == rig.joints and np.array_equal(base.bind, rig.bind)
    assert len(rig.meshes) == 150
    layouts(rig)
    hip = -rig.bind[rig.joints.index("pelvis"), 13]
    shoulder = -rig.bind[rig.joints.index("upperarm_r"), 13]
    parts = {name: Part(rig, name) for name in rig.meshes}
    for name, part in parts.items():
        assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all(), name
        assert part.keys[:, 7:11].min() >= 0
        skin = any(k in name for k in ("Trim", "Legs", "Waist"))
        assert part.texture == (f"layers-{body}11.jpg" if skin else "fabrics.png")
        if skin:
            part.check_atlas()
        part.check_shapes()
        if name.startswith(("jacket", "openCoat")):
            outerwear(rig, name, part, shoulder)
            if name not in ("openCoat14", "openCoat20", "openCoat22"):
                front(name, part, hip, shoulder)

    skin, feet = Part(base, "skin"), Part(layers, "feet")
    check_join(rig, parts["top26"], parts["topTrim26"], skin, 26)
    expected = border(Part(layers, "sportSkin"), Part(layers, "sport"))
    tops, bottoms = {}, {}
    for i, cut in enumerate(PAIRS):
        upper = [parts[k + str(cut)] for k in TOP]
        lower = [parts[k + str(cut)] for k in BOTTOM]
        assert joined(upper[2], skin) == 85 and joined(lower[3], feet) == 42
        assert not ((abs(lower[3].points[:, 0]) < 0.047) & (lower[3].points[:, 1] > hip - 0.095)).any()
        tops[cut], bottoms[cut] = border(*upper), swim_border(rig, "swimBottom", cut, lower)
        panels(combine(upper[:2]), combine(lower[:2]), shoulder, hip)
        other = PAIRS[(i + 1) % len(PAIRS)]
        mixed = combine(upper + [parts[k + str(other)] for k in BOTTOM])
        poses(rig, mixed.keys.astype(float), mixed.faces)
    joins(tops, bottoms, expected)
    briefs = Library("underwear-" + body)
    waistline = border(*(Part(briefs, k + "6") for k in ("legs", "briefs", "waist")))
    for cut in (22, 23):
        legs = parts[f"tightsLegs{cut}"]
        assert joined(legs, feet) == 42
        assert not ((abs(legs.points[:, 0]) < 0.047) & (legs.points[:, 1] > hip - 0.095)).any()
        assert border(legs, parts[f"tights{cut}"], parts[f"tightsWaist{cut}"]) == waistline
    for cut in range(2, 8):
        assert joined(parts[f"vestTrim{cut}"], skin) == 85
    for cut in (4, 17):
        name = f"shorts{cut}"
        legs = parts[f"shortsLegs{cut}"]
        shapes(rig, name, parts[name])
        lining(rig, name, parts[name], legs)
        assert joined(legs, feet) == 42
    for cut in (2, 3, 4):
        assert joined(parts[f"swimTopTrim{cut}"], skin) == 85
    print(f"PASS {body} | 150 parts, 63 shapes, open fronts, opaque panels, 169 swim joins and seated hems")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
