"""Measure the 80 shipped Klint cuts on each adult rig without a graphics context."""

import argparse
from tempfile import TemporaryDirectory

import numpy as np

from baltic_coats_fit import openings
from coat_front_fit import clearances, front_fit
from coats_fit import TARGETS
from costumes_fit import layouts
from separates_fit import front
from tattoo_layers import Part
from underwear_assets import shapes
from wardrobe_assets import Library
from klint_outer.patterns import RACKS


def check(body, fit):
    """Compare actual shell measurements, excluding the colour and applied hardware."""
    base = Library(body)
    arm = -base.bind[[base.joints.index(j + "_r") for j in ("upperarm", "lowerarm", "hand")], 12:15]
    hip = -base.bind[base.joints.index("pelvis"), 13]
    cuts, signatures = set(), set()
    gaps = []
    for first, rack in RACKS.items():
        lib = Library(f"coats-klint-{first}-{body}")
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        assert set(lib.meshes) == {f"openCoat{i}" for i in range(first, first + 8)}
        layouts(lib)
        if fit:
            samples = clearances(fit, body, ((lib, name) for name in lib.meshes))
            gaps.extend(row[4] for row in samples)
        for index, design in enumerate(rack, first):
            name = f"openCoat{index}"
            assert set(lib.meshes[name]["extras"]["targetNames"]) == TARGETS
            part = Part(lib, name)
            assert part.texture == "fabrics.png" and np.isfinite(part.keys).all()
            assert part.faces.max() < len(part.points) < 65536
            front(name, part, hip, arm[0, 1])
            sleeve = -1 if design.armhole else design.cut.sleeve
            edge = openings(part, arm, index, {index: sleeve})
            front_hem = edge[(edge[:, 2] < -0.07) & (abs(edge[:, 0]) < 0.15)]
            measures = [sleeve, edge[:, 1].min(), front_hem[:, 1].min(), edge[:, 2].min(), edge[:, 2].max()]
            signatures.add(tuple(np.round(measures, 3)))
            cuts.add(index)
            shapes(lib, name, part)
    assert cuts == set(range(146, 226)) and len(signatures) == 80
    if fit:
        assert len(gaps) == 320 and min(gaps) > 5
        print(f"PASS Klint {body} | 320 fitted fronts, minimum gap {min(gaps):.2f} mm")
    print(f"PASS Klint {body} | 80 distinct shells, open fronts, cuffs and 63 body shapes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--front", action="store_true", help="Compile and measure the native fitting layer")
    args = parser.parse_args()
    with TemporaryDirectory() as output:
        fitting = front_fit(output) if args.front else None
        for rig in ("male", "female"):
            check(rig, fitting)
