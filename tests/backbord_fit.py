"""Verify the shipped Backbord libraries without the modelling inputs or a GPU."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import re

import numpy as np

from costumes_fit import coverall, envelope, layouts, poses, read
from drape_fit import attribute
from revier_fit import cuffs
from tattoo_layers import Part, joined
from torso_fit import build, garments
from underwear_assets import border, material, shapes
from underwear_legs import lower
from wardrobe_assets import ASSETS, Library


PACKS = ("coveralls-backbord-", "underwear-backbord-", "stockings-backbord-")
RIGS = ("male", "female")


def coveralls(lib, head, feet, arm):
    """Check sleeve lengths, short suit skin joins and the open ankles of the long suits."""
    sleeves = (1.885, 1.18, 1.34, 1.81, 1.925, 1.60, 0.61, 0.845, 0, 0)
    assert len(lib.meshes) == 32
    for cut, sleeve in enumerate(sleeves, start=26):
        short = cut in (32, 34)
        tags = ("", "Accent", "Trim", "Legs") if short else ("", "Accent", "Trim")
        roles, parts = set(), []
        for tag in tags:
            name = f"costume{tag}{cut}"
            part = read(lib, name, roles)
            shapes(lib, name, part)
            parts.append(part)
        assert roles == ({0, 1} if cut == 34 else {0, 1, 2, 4})
        assert joined(parts[2], head) == 85
        if short:
            assert joined(parts[3], feet) == 42
        if sleeve:
            cuffs(parts[:2], arm, sleeve)
        if short:
            points, faces, rim = envelope(parts)
            assert len(rim) == len(border(*parts)) == 122
            assert (rim[:, 1] < 0.22).sum() == 40
        else:
            points, faces = coverall(parts)
        hem = min(part.points[:, 1].min() for part in parts[:2])
        lower, upper = (0.55, 0.78) if short else (0.06, 0.15)
        assert lower < hem < upper
        poses(lib, points.astype(float), faces)


def fabric(lib, name, roles, omitted=()):
    """Large prints may change the dye, never the material within an individual triangle."""
    part = Part(lib, name)
    assert part.texture == "fabrics.png" and np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.keys[:, 7:11].min() >= 0
    assert np.allclose(np.linalg.norm(attribute(lib, name, "NORMAL", 3), axis=1), 1)
    role, across = attribute(lib, name, "TEXCOORD_1", 2).T
    assert set(role) == roles and not across.any(), name
    assert not np.ptp(role[part.faces], axis=1).any()
    shapes(lib, name, part, omitted)
    return part, role


def briefs(lib, rig, feet):
    """Match the original waist and both ankles, and leave both boxers open around the bare thigh."""
    assert len(lib.meshes) == 24
    original = Library("underwear-" + rig)
    base = []
    for name in ("briefs5", "waist5", "legs5"):
        part = Part(original, name)
        shapes(original, name, part)
        base.append(part)
    edges, outline = border(*base, fitted=True), border(*base)
    hems = []
    panels = {34: {0, 1, 2, 4, 6}, 38: {0, 1, 2, 6, 13}, 40: {1, 2, 4, 9}}
    for cut in range(34, 42):
        cloth, _ = fabric(lib, f"briefs{cut}", panels.get(cut, {0, 1, 2, 13}))
        waist, legs = [Part(lib, f"{key}{cut}") for key in ("waist", "legs")]
        for key, part in (("waist", waist), ("legs", legs)):
            name = f"{key}{cut}"
            omitted = ("fitness-decr",) if key == "legs" and rig == "female" and cut in (39, 40) else ()
            material(lib, name, part, rig)
            shapes(lib, name, part, omitted)
        parts = {f"briefs{cut}": cloth, f"waist{cut}": waist, f"legs{cut}": legs}
        if cut in (34, 38):
            assert lower(lib, parts, cut, True) == outline
        else:
            assert border(cloth, waist, legs, fitted=True) == edges
        assert joined(legs, feet) == 42
        hems.append(cloth.points[:, 1].min())
    assert min(np.diff(sorted(hems))) > 0.020


def height_range(part, scale):
    """Linear morphs reach the extreme trim heights at the corners of the shape grid."""
    heights = [(part.points + build + fitness)[:, 1] * scale
               for build in (0, *part.offsets[:2]) for fitness in (0, *part.offsets[2:])]
    return np.min(heights), np.max(heights)


def stockings(lib, rig):
    """Measure all eight reliefs and check that both pointed flashes stay on the outer calf."""
    panels = ({0, 1, 2, 13}, {1, 2, 9}, {0, 1, 2}, {0, 1, 2},
              {0, 2, 13}, {0, 1, 2}, {0, 1, 2, 10, 13}, {0, 1, 2, 13})
    source = (ASSETS.parents[1] / "games/linden/character/stockings.lua").read_text()
    bounds = re.findall(r"\[(\d+)\] = \{(\d+), (\d+)\}", source)
    ranges = {int(cut): (int(low), int(high)) for cut, low, high in bounds}
    scale = 1000 / (0.903 if rig == "female" else 1)
    assert len(lib.meshes) == len(panels)
    for cut, roles in enumerate(panels, start=28):
        omitted = ("fitness-decr",) if rig == "female" and cut in (28, 29, 32, 33, 34) else ()
        part, role = fabric(lib, f"stockingBand{cut}", roles, omitted)
        assert border(part)
        x, y, z = part.points.T * scale
        low, high = ranges[cut]
        start, end = height_range(part, scale)
        assert low <= start <= low + 6 and high - 4 <= end <= high, (cut, start, end)
        assert abs(x).min() > 60 and not np.ptp(np.sign(x[part.faces]), axis=1).any()
        if cut == 34:
            for side in (-1, 1):
                front, back = [(side * x > 193) & (role == r) for r in (10, 13)]
                assert y[front].min() + 15 < y[back].min() and z[front].mean() < z[back].mean()
        if cut == 35:
            assert z.max() < 0


def check(body, rig, fit):
    base = Library(rig)
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    feet = Part(Library("layers-" + rig), "feet")
    suits, liners, socks = [Library(pack + rig) for pack in PACKS]
    for lib in (suits, liners, socks):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
    coveralls(suits, Part(base, "skin"), feet, arm)
    briefs(liners, rig, feet)
    stockings(socks, rig)
    if fit:
        with ThreadPoolExecutor(max_workers=2) as pool:
            garments(fit, body, rig, arm[0, 1], pool, PACKS[:1])
    print(f"PASS Backbord {rig} | 26 cuts, 63 shapes, cuffs, seated seams, shirt fits and knitted relief")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Compile and run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    assert sum((ASSETS / f"{pack}{rig}.glb").stat().st_size for pack in PACKS for rig in RIGS) < 28 * 2**20
    for number, name in enumerate(RIGS, start=1):
        check(number, name, native)
