"""Fit checks specific to the halters, loose blouses and print shirts."""

from itertools import product

import numpy as np

from tattoo_layers import at_origin
from underwear_assets import SHAPES
from underwear_waist import section
from wardrobe_assets import Library, morph


def clasp(garment, shoulder):
    """Measure the front along both ends of the bralette bow on every body shape."""
    probes = [(x, y) for x in (-0.021, -0.016, 0.016, 0.021) for y in (-0.120, -0.125)]
    result = []
    for build, fitness in SHAPES:
        faces = morph(garment, [0, shoulder, 0], build, fitness)[garment[1]]
        x, y, z = faces.transpose(2, 0, 1)
        near = (x.min(axis=1) < 0.025) & (x.max(axis=1) > -0.025) & (z.min(axis=1) < -0.06)
        band = faces[near & (y.min(axis=1) < -0.119) & (y.max(axis=1) > -0.126)]
        for point in probes:
            hit, weights = at_origin(band[:, :, :2] - point)
            result.append((band[hit, :, 2] * weights).sum(axis=1).min())
    return np.array(result)


def halters(lib, shoulder):
    """Compare the centre front and back depths independently of the shape of the straps."""
    front = {}
    for cut in (27, 28, 29, 30):
        x, y, z = lib.garment(f"topTrim{cut}")[0].T
        mid = (abs(x) < 0.009) & (y > shoulder - 0.175)
        front[cut] = shoulder - y[mid & (z < -0.060)].min()
        assert 0.10 < shoulder - y[mid & (z > 0.010)].min() < 0.135
    assert front[27] < -0.04 and front[28] > 0.12
    assert 0.06 < front[30] < front[29] < 0.09


def print_area(lib, body, cut, cloth):
    """Keep the shader's entire print square on plain cloth, clear of bindings and bows."""
    middle, width = (1.270, 0.236) if body == "male" else (1.172, 0.214)
    if cut == 42:
        middle, width = (1.317 if body == "male" else 1.218), 0.126
    attrs = lib.meshes[f"top{cut}"]["primitives"][0]["attributes"]
    role = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
    points, faces, _ = cloth
    faces = faces[(points[faces, 2] < -0.02).any(axis=1)]
    triangles = points[faces]
    for x, y in product(np.linspace(-width / 2, width / 2, 11), repeat=2):
        hit, weights = at_origin(triangles[:, :, :2] - [x, y + middle])
        depth = (triangles[hit, :, 2] * weights).sum(axis=1)
        assert depth.min() < -0.02 and role[faces[hit][depth.argmin(), 0]] == 0, (body, cut, x, y)


def fashion(lib, body, shoulder, cuts):
    """Check actual silhouettes and clearance around raised fasteners of the layer beneath."""
    halters(lib, shoulder)
    bow = clasp(Library("underwear-" + body).garment("bra4"), shoulder)
    width = {}
    for cut in cuts:
        cloth = lib.garment(f"top{cut}")
        assert (clasp(cloth, shoulder) + 0.001 < bow).all(), (body, cut, "bow")
        points, faces, _ = cloth
        x, y, _ = points.T
        if cut == 32:
            assert y.max() < shoulder and x.max() > 0.31
        if cut == 34:
            assert x.min() < -0.44 and x.max() < 0.20
        if cut == 37:
            assert 0.30 < shoulder - y.min() < 0.33
        if cut in (35, 36, 42):
            print_area(lib, body, cut, cloth)
        if cut in (31, 35, 36, 40, 41):
            waist = section(points[faces], shoulder - 0.295)
            width[cut] = abs(waist[abs(waist[:, 0]) < 0.220, 0]).max()
    assert min(width[31], width[36], width[41]) > max(width[35], width[40]) + 0.020
