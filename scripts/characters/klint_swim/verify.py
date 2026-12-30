"""Measure shipped Klint swimwear without the modelling inputs or a graphics context."""

from itertools import product
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))

from costumes_fit import layouts, poses
from separates_fit import BOTTOM, TOP, combine, heights
from swimwear_fit import panels, swim_border
from tattoo_layers import Part, joined
from underwear_assets import border
from wardrobe_assets import ASSETS, Library

SHORTS = (30, 35, 36, 37, 40, 45, 49, 50, 51, 52, 53, 65, 66, 67, 69)


def load(body, base, group, prefixes, indices):
    """Check all morphs, then compare actual coverage independently of prints and applied hardware."""
    pack = f"swimwear-klint-{group}-{body}"
    assert (ASSETS / f"{pack}.glb").stat().st_size < 80_000_000
    rig = Library(pack)
    assert base.joints == rig.joints and np.array_equal(base.bind, rig.bind)
    assert set(rig.meshes) == {prefix + str(i) for prefix in prefixes for i in indices}
    layouts(rig)
    shapes = set()
    for i in indices:
        parts = [Part(rig, prefix + str(i)) for prefix in prefixes]
        for j, part in enumerate(parts):
            assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
            assert part.texture == ("fabrics.png" if j < 2 else f"layers-{body}11.jpg")
            if j >= 2:
                part.check_atlas()
            part.check_shapes()
        # The skin bordering the cut follows its actual neckline, straps, hem and cuffs.
        points = np.vstack([part.points for part in parts[2:]])
        signature = np.unique(np.rint(points * 1000).astype(np.int16), axis=0).tobytes()
        assert signature not in shapes, (body, group, i)
        shapes.add(signature)
        yield parts


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    hip = -base.bind[base.joints.index("pelvis"), 13]
    shoulder = -base.bind[base.joints.index("upperarm_r"), 13]
    skin, feet = Part(base, "skin"), Part(layers, "feet")
    outer = border(Part(layers, "sportSkin"), Part(layers, "sport"))
    suits = ("swim", "swimEdge", "swimTrim", "swimLegs")
    for parts in load(body, base, "suits", suits, range(24, 44)):
        assert border(*parts) == outer
        panels(*parts[:2], shoulder, hip)
        full = combine(parts)
        poses(base, full.keys.astype(float), full.faces)

    tops = load(body, base, "tops", TOP, range(115, 155))
    bottoms = load(body, base, "bottoms", BOTTOM, range(30, 70))
    hems, waists = [], []
    pack = Library(f"swimwear-klint-bottoms-{body}")
    for index, (upper, lower) in enumerate(zip(tops, bottoms, strict=True), 30):
        assert joined(upper[2], skin) == 85 and joined(lower[3], feet) == 42
        panels(combine(upper[:2]), combine(lower[:2]), shoulder, hip)
        pair = combine(upper + lower)
        poses(base, pair.keys.astype(float), pair.faces)
        hems.append(border(*upper))
        waists.append(swim_border(pack, "swimBottom", index, lower, SHORTS))
    for (i, upper), (j, lower) in product(enumerate(hems, 15), enumerate(waists, 24)):
        assert outer <= upper | lower
        hem, waist = upper - outer, lower - outer
        assert len(waist) == 58
        if hem != {(b, a) for a, b in waist}:
            overlap = heights(waist).min(axis=0) - heights(hem).max(axis=0)
            assert overlap.min() > 0.005, (body, i, j, overlap.min())
    print(f"PASS Klint {body} | 100 swim cuts, 63 shapes, seated poses and 1600 waist joins")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
