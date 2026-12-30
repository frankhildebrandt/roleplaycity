"""Measure the pyjamas and robes of both rigs with the same checks as the other separates."""

from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tests"), str(ROOT / "scripts/characters")]

import bottoms_legs
import coat_motion
import coats_fit
import top_openings
import tops_fit
from atelier_assets import steady
from bottoms.sewing import fold_thickness
from corvane.lounge_bottoms import BOTTOMS
from corvane.lounge_robes import ROBES
from corvane.lounge_tops import SHIRTS
from corvane_assets import PACKS, SIZE, VERTICES, neckline, outline, rows, snapped
from separates_fit import front
from tattoo_layers import Part, joined
from top_openings import check_join
from wardrobe_assets import ASSETS, Library

ONE_SHOULDER, FREE_SLEEVES = {246}, {235, 238, 242}
ALIKE, LACE, TEXEL = 0.94, 3, 2**-32


def adapt():
    """Teach the shared checks the fabric, the open shoulder and the sleeves of these cuts."""
    bottoms_legs.thickness = lambda name: fold_thickness(BOTTOMS[int(name.removeprefix("bottom"))].cut.style)
    tops_fit.SHOULDERLESS |= ONE_SHOULDER
    top_openings.OPEN_SLEEVES |= {cut for cut, shirt in SHIRTS.items() if shirt.flare} | FREE_SLEEVES
    coats_fit.SLEEVES.update({cut: 0 if robe.armhole else robe.cut.sleeve for cut, robe in ROBES.items()})


class Rig:
    """Load the neighbouring skin once and round it like the compact packs."""

    def __init__(self, body):
        self.body, self.base = body, Library(body)
        joints, bind = self.base.joints, self.base.bind
        layers = Library("layers-" + body)
        self.head = snapped(Part(self.base, "skin"))
        self.feet = [snapped(Part(layers, name)) for name in ("ankles", "feet")]
        self.arm = np.array([-bind[joints.index(name + "_r"), 12:15] for name in ("upperarm", "lowerarm", "hand")])
        self.pelvis = -bind[joints.index("pelvis"), 12:15].astype(float)
        self.shoulder = self.arm[0, 1]


def load(lib, name):
    """Accept opaque cloth in one material per triangle, or plain skin with distinct texture areas."""
    part, attrs = Part(lib, name), lib.meshes[name]["primitives"][0]["attributes"]
    normals = lib.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1, atol=1e-3) and np.isfinite(part.keys).all()
    role, across = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert not np.ptp(role[part.faces], axis=1).any() and not across.any(), name
    part.roles = role[part.faces[:, 0]]
    if name.startswith(("topTrim", "bottomLegs")):
        a, b, c = part.corners().astype(float).transpose(1, 0, 2)
        area = (b - a)[:, 0] * (c - a)[:, 1] - (c - a)[:, 0] * (b - a)[:, 1]
        assert not role.any() and part.texture.startswith("layers-") and (area < TEXEL).all(), (name, area.max())
    else:
        assert LACE not in role and {0, 1} <= set(role) and part.texture == "fabrics.png", (name, set(role))
    steady(name, part)
    return part


def fits(lib, name, part):
    """Attach the two waist fits that the hem tracing welds together."""
    targets = lib.garment(name)[2]
    part.fits = [targets.get(key, np.zeros_like(part.points)) for key in ("underShirt", "backEase", "underPoint")]
    return part


def top(rig, lib, row):
    """Close the shirt around the chest, the sleeves and the bare neck on every body shape."""
    cloth, trim = (load(lib, f"{prefix}{row.cut}") for prefix in ("top", "topTrim"))
    check_join(lib, cloth, trim, rig.head, row.cut)
    tops_fit.coverage(cloth, trim, rig.shoulder, rig.pelvis[1], row.cut)
    tops_fit.openings(cloth, row.cut)
    neckline(row, cloth, rig.shoulder)
    return cloth, trim


def bottom(rig, lib, row):
    """Follow both turned hems and the bare legs that continue behind them."""
    name = f"bottom{row.cut}"
    cloth = fits(lib, name, load(lib, name))
    if not BOTTOMS[row.cut].cut.cropped:
        bottoms_legs.lining(lib, name, cloth)
        return cloth, None
    legs = fits(lib, f"bottomLegs{row.cut}", load(lib, f"bottomLegs{row.cut}"))
    bottoms_legs.lining(lib, name, cloth, legs)
    assert all(joined(legs, foot) == 42 for foot in rig.feet), row.cut
    return cloth, legs


def coat(rig, lib, row):
    """Keep the front open, both sleeves at their drafted length and every ply moving as one."""
    name = f"openCoat{row.cut}"
    cloth = load(lib, name)
    front(name, cloth, rig.pelvis[1], rig.shoulder)
    coats_fit.openings(cloth, rig.arm, row.cut)
    coat_motion.travel(lib, name)
    return cloth, None


def different(outlines):
    """Reject two cuts of one slot that cover nearly the same cells with the same materials."""
    closest = (0, None, None)
    for a, first in outlines.items():
        for b, second in outlines.items():
            if a < b:
                closest = max(closest, (len(first & second) / len(first | second), a, b))
    assert closest[0] < ALIKE, closest
    return closest


def check(body, faults):
    """Collect every fault, so one broken cut does not hide the others."""
    rig, listed, counts, cells = Rig(body), list(rows("lounge")), [], {}
    measure = {"top": top, "bottom": bottom, "coat": coat}
    for pack in range(1, PACKS + 1):
        name = f"corvane-lounge-{pack}-{body}"
        assert (ASSETS / f"{name}.glb").stat().st_size <= SIZE, name
        lib = Library(name)
        assert lib.joints == rig.base.joints and np.array_equal(lib.bind, rig.base.bind)
        for row in (row for row in listed if row.pack == pack):
            try:
                cloth, skin = measure[row.slot](rig, lib, row)
            except AssertionError as fault:
                trace = fault.__traceback__
                while trace.tb_next:
                    trace = trace.tb_next
                faults.append(f"{body} {row.slot} {row.cut}: {trace.tb_frame.f_code.co_name}:{trace.tb_lineno} {fault}")
                continue
            counts.append(len(cloth.points) + (len(skin.points) if skin else 0))
            assert counts[-1] <= VERTICES, (row.cut, counts[-1])
            cells.setdefault(row.slot, {})[row.cut] = outline(cloth)
    for slot, outlines in cells.items():
        print(f"{body} {slot}: {len(outlines)} cuts, closest pair {different(outlines)}")
    print(f"{body}: {min(counts)} to {max(counts)} vertices")


if __name__ == "__main__":
    adapt()
    assert len(SHIRTS) == len(BOTTOMS) == 2 * len(ROBES) == 20
    problems = []
    for rig_name in ("male", "female"):
        check(rig_name, problems)
    sys.exit("\n".join(problems) or print("PASS lounge | 50 cuts on both rigs"))
