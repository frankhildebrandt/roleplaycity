"""Verify the atelier collection in both shipped libraries: closed skin, free trim and the shaped openings."""

import numpy as np

from briefs_assets import elastics
from dresses.shell import loops
from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border
from underwear_cuts import covers
from wardrobe_assets import Library

BRAS, BRIEFS = range(103, 113), range(123, 133)
TRIMS = {f"braTrim{i}" for i in (103, 104, 105, 106, 109, 110, 112)}
TRIMS |= {f"briefsTrim{i}" for i in (123, 124, 125, 126, 127, 129, 131)}


def steady(name, part):
    """No visible triangle of the cloth or the skin may turn over on any figure."""
    def normals(points):
        a, b, c = points[part.faces].transpose(1, 0, 2).astype(float)
        return np.cross(b - a, c - a)

    rest = normals(part.points)
    visible = np.linalg.norm(rest, axis=1) > 1e-6
    for build, fitness in SHAPES:
        fit = part.points + abs(build) * part.offsets[int(build > 0)]
        fit += abs(fitness) * part.offsets[2 + int(fitness > 0)]
        assert (np.sum(rest * normals(fit), axis=1) > 0)[visible].all(), (name, build, fitness)


def loose(library, name, cloth):
    """Loose trim hangs beside its garment, swings at the free edge and keeps its seam on the cloth."""
    trim = Part(library, name)
    attrs = library.meshes[name]["primitives"][0]["attributes"]
    fall = library.read(attrs["_DRAPE"]).reshape(-1, 3)
    pinned = (fall == fall[0]).all()
    assert pinned == (name == "braTrim112") or name in ("braTrim112", "briefsTrim127")
    distance = np.sqrt(((trim.points[:, None, ::] - cloth.points[None, ::4]) ** 2).sum(axis=2)).min(axis=1)
    assert distance.min() < 0.012 and distance.max() < 0.13, (name, distance.max())
    assert np.isfinite(trim.points).all() and np.isfinite(trim.keys).all()


def openings(parts, shoulder, hip):
    """The laced front, the open back, the heart and the two unequal legs must read in the outline."""
    def bra(index, x, y, back=False):
        return covers(parts[f"bra{index}"], x / 1000, shoulder + y / 1000, back=back)

    def briefs(index, x, y, back=False):
        return covers(parts[f"briefs{index}"], x / 1000, hip + y / 1000, back=back)

    slit = [bra(108, 0, y) for y in range(-240, -100, 2)]
    assert any(slit) and not all(slit) and bra(108, 40, -150) and bra(108, 0, -150, back=True)
    assert bra(111, 0, -60) and not bra(111, 0, -60, back=True)
    assert bra(107, 0, -40) and not bra(107, 60, -40)
    assert briefs(130, 0, 0, back=True) and not briefs(130, 0, 56, back=True) and briefs(130, 0, 56)
    assert briefs(132, 110, -100) and not briefs(132, -110, -100)
    for index in BRIEFS:
        assert all(briefs(index, x, y, back) for x in (-25, 0, 25) for y in (-60, -20) for back in (False, True)), index


def check(body):
    base, layers = Library("underwear-" + body), Library("layers-" + body)
    library = Library("underwear-atelier-" + body)
    assert library.joints == base.joints and np.array_equal(library.bind, base.bind)
    names = {slot + str(i) for slot in ("bra", "torso") for i in BRAS}
    names |= {slot + str(i) for slot in ("briefs", "waist", "legs") for i in BRIEFS}
    assert set(library.meshes) == names | TRIMS
    parts = {name: Part(library, name) for name in names}
    hip = -library.bind[library.joints.index("pelvis"), 13]
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    arms, waist = Part(base, "arms"), Part(base, "waist")
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    whole = border(*(Part(base, slot + "5") for slot in ("briefs", "waist", "legs")))
    upper = border(Part(base, "bra2"), Part(base, "torso2"), arms)
    assert len(upper) == 140 and len(whole) == 98 and len(border(waist)) > 0
    for name, part in parts.items():
        steady(name, part)
    for i in BRAS:
        assert border(parts[f"bra{i}"], parts[f"torso{i}"], arms) == upper, i
    for i in BRIEFS:
        cloth, skin, legs = (parts[f"{slot}{i}"] for slot in ("briefs", "waist", "legs"))
        assert whole <= border(cloth, skin, legs) and not joined(skin, legs), i
        if i != 123:
            assert border(cloth, skin, legs) == whole, i
            keys, weld = np.unique(cloth.keys, axis=0, return_inverse=True)
            faces, count = elastics(weld[cloth.faces], len(keys))
            assert count == len(list(loops(faces))) >= 3, i
        assert all(joined(legs, foot) == 42 for foot in feet), i
    for name in TRIMS:
        loose(library, name, parts[name.replace("Trim", "")])
    openings(parts, shoulder, hip)
    print(f"PASS {body} | {len(names)} fitted parts on 63 shapes and {len(TRIMS)} loose trims")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
