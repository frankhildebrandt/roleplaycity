"""Measure the 16 Revierwechsel lower garments and shoes on the two shipped rigs."""

import numpy as np

from bottoms_fit import material, waist
from bottoms_legs import lining
from bottoms_night_fit import coverage
from costumes_fit import layouts, poses
from footwear_clearance import covered
from footwear_fit import check_pack, read
from footwear_pose import PACKS
from separates_fit import BOTTOM, TOP, combine
from skirts_fit import check as skirt
from stockings_fit import shape
from swimwear_fit import panels
from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border, shapes
from wardrobe_assets import ASSETS, Library
from workwear_fit import clearances, width


def trousers(body, base, layers, lib):
    """Distinguish the actual shin widths and weld all four shape targets along both leg openings."""
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    trim = Library("tops-" + body).garment("topTrim5")
    cuts = range(65, 71)
    parts = {name: Part(lib, name) for name in lib.meshes}
    assert set(parts) == {f"bottom{cut}" for cut in cuts} | {"overShorts9", "overShortsLegs9"}
    for name, part in parts.items():
        material(lib, name, part, body)
        shapes(lib, name, part)
        if name != "overShortsLegs9":
            assert {"backEase", "underShirt"} <= lib.garment(name)[2].keys()
            coverage(lib, name, hip, trim)
        if name.startswith("bottom"):
            assert not border(part, fitted=True)
    shorts, legs = parts["overShorts9"], parts["overShortsLegs9"]
    lining(lib, "overShorts9", shorts)
    assert len(border(shorts, legs, fitted=True)) == 40
    assert all(joined(legs, Part(layers, name)) == 42 for name in ("ankles", "feet"))
    clearances(body, lib, hip, (9,))
    waist(body, hip, base, lib, cuts)
    widths = [width([parts[f"bottom{cut}"]], 0.235) for cut in (68, 70, 66, 67, 65, 69)]
    assert np.min(np.diff(widths)) > 0.007, widths


def neoprene(body, layers, lib):
    """Check the exact released swim waist, the new seat and both matching skin edges."""
    previous = Library("separates-" + body)
    assert set(lib.meshes) == {prefix + "21" for prefix in BOTTOM}
    lower = [Part(lib, key + "21") for key in BOTTOM]
    for key, part in zip(BOTTOM, lower, strict=True):
        name = key + "21"
        shapes(lib, name, part)
        part.check_shapes()
        if "Trim" in name or "Legs" in name:
            part.check_atlas()
    upper = [Part(previous, key + "15") for key in TOP]
    assert joined(lower[-1], Part(layers, "feet")) == 42
    assert border(*lower) == border(*(Part(previous, key + "15") for key in BOTTOM))
    assert len(border(*lower, fitted=True)) == 98
    shoulder, hip = [-lib.bind[lib.joints.index(name), 13] for name in ("upperarm_r", "pelvis")]
    panels(combine(upper[:2]), combine(lower[:2]), shoulder, hip)
    mixed = combine(upper + lower)
    poses(lib, mixed.keys.astype(float), mixed.faces)


def ankles(body, boots, cloth):
    """Leave every tucked shaft, including its buckles and sock, inside all six hems."""
    origin = -boots.bind[boots.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    shoes = []
    for name in boots.meshes:
        data, faces, offsets = read(boots, name)
        shoes.append((data["POSITION"], faces, offsets))
    trousers = [cloth.garment(f"bottom{i}") for i in range(65, 71)]
    for build, fitness in SHAPES:
        def ankle(item):
            points = shape(item, build, fitness) + item[2].get("tucked", 0)
            faces = item[1]
            y = points[faces, 1]
            use = (points[faces[:, 0], 0] > 0) & (y.min(axis=1) < 0.2) & (y.max(axis=1) > 0.075)
            return points[faces[use]] - origin

        inside = np.vstack([ankle(part) for part in shoes])
        for i, garment in enumerate(trousers, 65):
            outer = ankle(garment)
            heights = np.arange(outer[:, :, 1].min() + 0.004, 0.199, 0.007)
            covered(outer, inside, heights, (body, i, build, fitness))


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    cloth, surf, boots = [Library(f"{pack}-kaje-{body}") for pack in ("bottoms", "swimwear", "footwear")]
    for lib in (cloth, surf, boots):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
    trousers(body, base, layers, cloth)
    neoprene(body, layers, surf)
    skirt(body, "skirts-kaje", (24,))
    seen, seams = check_pack(boots, PACKS["footwear-kaje"], base, layers, body)
    assert len(seen) == seams == 7
    ankles(body, boots, cloth)
    print(f"PASS {body} | 16 cuts, {len(SHAPES)} shapes, folded hems, seated lap, heel contacts and 42 shaft fits")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
    files = list(ASSETS.glob("*-kaje-*.glb"))
    assert len(files) == 8
    print(f"Eight libraries, {sum(f.stat().st_size for f in files) / 2**20:.2f} MiB")
