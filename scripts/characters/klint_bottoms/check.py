"""Measure the shipped Klint meshes and exercise their two waist fits without a window."""

from pathlib import Path
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tests"), str(ROOT / "scripts/characters")]

from bottoms_fit import material, waist
from bottoms_legs import lining
from klint_bottoms.patterns import CUTS
from sielkante_fit import distinct
from sielkante_legs import profile, released
from skirts_fit import roles, waist_fits
from tattoo_layers import Part, joined
from underwear_assets import border, shapes
from wardrobe_assets import Library


def load(base, name, meshes):
    """Match the original joint order and inverse bind matrices exactly."""
    lib = Library(name)
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == meshes, name
    return lib


def shorts(lib, body, index, cloth, feet):
    """Require hollow hems over a bare thigh that reaches behind them on every body shape."""
    name = f"bottomLegs{index}"
    legs = Part(lib, name)
    material(lib, name, legs, body)
    legs.check_shapes()
    legs.fits = [np.zeros_like(legs.points)] * len(cloth.fits)
    lining(lib, f"bottom{index}", cloth, legs)
    assert all(joined(legs, foot) == 42 for foot in feet), index
    return np.percentile(legs.points[:, 1], [70, 90, 99, 100])


def trousers(body, base, hip):
    """Compare the actual leg sections, independently of colour and fabric coordinates."""
    layers = Library("layers-" + body)
    feet = [Part(layers, name) for name in ("ankles", "feet")]
    scale = (hip[1] + base.bind[base.joints.index("calf_r"), 13]) / 440
    long, short = {}, {}
    for pack, start in enumerate(range(97, 173, 19), 1):
        ids = range(start, start + 19)
        meshes = {f"bottom{i}" for i in ids} | {f"bottomLegs{i}" for i in ids if CUTS[i].cropped}
        lib = load(base, f"bottoms-klint-{pack}-{body}", meshes)
        for i in ids:
            name = f"bottom{i}"
            cloth = Part(lib, name)
            material(lib, name, cloth, body)
            shapes(lib, name, cloth)
            if CUTS[i].cropped:
                short[i] = shorts(lib, body, i, cloth, feet)
            else:
                lining(lib, name, cloth)
                long[i] = profile(cloth, hip[1], scale)
        waist(body, hip, base, lib, ids)
    distinct(long, 0.008)
    distinct(short, 0.001)
    released(body, hip[1], scale, long)


def skirts(body, base, hip):
    """Keep the hem open below the opaque shorts and verify both shader pivots."""
    ids = range(25, 49)
    lib = load(base, f"skirts-klint-{body}", {f"skirt{i}" for i in ids})
    pivots = [base.bind[base.joints.index(joint), 13] for joint in ("thigh_r", "calf_r")]
    hems = {}
    for i in ids:
        name = f"skirt{i}"
        cloth = Part(lib, name)
        shapes(lib, name, cloth)
        assert np.allclose(cloth.uv, pivots) and cloth.texture == "fabrics.png"
        assert not np.ptp(roles(lib, name)[cloth.faces], axis=1).any()
        rim = np.array(list(border(cloth, fitted=True)))[:, :, :3]
        assert np.array_equal(rim[:, 0, 1] > hip[1], rim[:, 1, 1] > hip[1])
        hem = rim[rim[:, 0, 1] < hip[1], 0]
        assert len(hem) >= 48 and len(rim) - len(hem) >= 60
        assert 0.07 < hem[:, 1].min() and hem[:, 1].max() < hip[1] - 0.175
        hems[i] = np.percentile(hem, [0, 50, 100], axis=0)
    distinct(hems, 0.008)
    waist_fits(lib, body, hip, "skirt25")


if __name__ == "__main__":
    for body in ("male", "female"):
        base = Library(body)
        hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
        skirts(body, base, hip)
        trousers(body, base, hip)
        print(f"PASS Klint {body} | 76 trousers and shorts, 24 skirts, 63 body shapes", flush=True)
