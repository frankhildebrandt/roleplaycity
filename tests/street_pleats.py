"""Verify the laced and leather pleats on both rigs, with the shared dance shorts underneath."""

import numpy as np

from bottoms_fit import fitted
from cloth_edges import one_loop
from skirts_fit import folds, roles, waist_fits
from tattoo_layers import Part
from underwear_assets import border, shapes
from underwear_waist import section
from wardrobe_assets import Library, morph


def lacing(part, role, hip):
    """Keep the two eyelet columns and each diagonal crossing on the raised front panel."""
    x, y, z = (part.points - hip).T
    eyelets = role == 4
    assert z[eyelets].max() < -0.07 and abs(x[eyelets]).min() > 0.025
    crossing = (role == 2) & (abs(x) < 0.008)
    for row in range(4):
        height = 0.094 - 0.034 * row
        rings = eyelets & (abs(y - height) < 0.011)
        for side in (-1, 1):
            assert (rings & (x * side > 0)).sum() == 30
        if row:
            assert (crossing & (abs(y - height - 0.017) < 0.006)).any()


def hemline(part, role, index, hip, scale, support):
    """Trace both open rims, measure the crease spacing and keep the hem clear of the stockings."""
    edges = border(part, fitted=True)
    hem = {(a, b) for a, b in edges if a[1] < hip[1]}
    one_loop(edges - hem, minimum=60)
    one_loop(hem, minimum=96)
    rim = np.array([a[:3] for a, _ in hem])
    folds(rim, index)
    assert np.allclose(support, part.uv[0, 0] + rim[:, 1].mean() - 0.002, atol=1e-6)
    stocking = 0.750 if index == 49 else 0.722
    assert 0.015 < rim[:, 1].min() - stocking * scale < 0.044
    turn = part.points[part.faces[role[part.faces[:, 0]] == 7]]
    lengths = np.linalg.norm(np.roll(turn, 1, axis=1) - turn, axis=2)
    assert len(turn) == 2 * len(hem) and lengths.min(axis=1).max() < 0.005


def clearance(lib, name, hip, inner):
    """Keep the troughs of the pleats outside the leg and its shorts, including extreme fits."""
    for fit in ("backEase", "underShirt"):
        skirt = fitted(lib, name, fit)
        for build, fitness in ((0, 0), (-1, -1), (-1, 1), (1, -1), (1, 1)):
            outer = morph(skirt, hip, build, fitness)[skirt[1]]
            legs = np.vstack([morph(g, hip, build, fitness)[g[1]] for g in inner])
            for h in np.linspace(outer[:, :, 1].min() + 0.019, -0.025, 12):
                x, _, z = section(outer, h).T
                u, _, v = section(legs, h).T
                radius = np.interp(np.arctan2(u, v), np.arctan2(x, z), np.hypot(x, z), period=2 * np.pi)
                assert (radius > np.hypot(u, v) + 0.004).all(), (name, fit, build, fitness, h)


def check(body):
    base, lib, dress = map(Library, (body, "skirts-street-" + body, "dresses-" + body))
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    assert set(lib.meshes) == {"skirt49", "skirt50"}
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    inner = [dress.garment(n) for n in ("danceShorts", "dressLegs")]
    for index in (49, 50):
        name = f"skirt{index}"
        part = Part(lib, name)
        shapes(lib, name, part)
        assert part.texture == "fabrics.png" and np.isfinite(part.keys).all()
        assert np.allclose(part.uv, lib.bind[[18, 19], 13])
        role = roles(lib, name)
        assert not np.ptp(role[part.faces], axis=1).any()
        assert set(role) == ({0, 1, 2, 4, 7} if index == 49 else {0, 1, 7})
        if index == 49:
            lacing(part, role, hip)
        attrs = lib.meshes[name]["primitives"][0]["attributes"]
        support = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 1]
        hemline(part, role, index, hip, 1 if body == "male" else 0.903, support)
        waist_fits(lib, body, hip, name)
        clearance(lib, name, hip, inner)
    print(f"PASS {body} | 18 knife pleats, 12 leather pleats, 8 eyelets, open hems and 63 seated fits")


if __name__ == "__main__":
    check("male")
    check("female")
