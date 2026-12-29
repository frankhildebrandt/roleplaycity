"""Verify the shipped Faltensteg cuts independently of the modelling files and the game window."""

import argparse
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from baltic_coats_fit import openings, sleeve_radius
from costumes_fit import envelope, layouts, poses, read
from drape_fit import attribute, falls, hangs
from separates_fit import front
from tattoo_layers import Part, at_origin, joined
from tops_mode_fit import clasp
from tops_night_fit import coverage
from torso_fit import CORNERS, Mesh, build, garments
from underwear_assets import border, shapes
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops


PACKS = ("tops-trade-", "coats-trade-", "coveralls-trade-", "dresses-trade-")


def fabric(lib, name):
    """Treat embroidery and piping as geometry with a constant role across each triangle."""
    part = Part(lib, name)
    assert part.texture == "fabrics.png" and np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.faces.max() < len(part.points) < 65536 and part.keys[:, 7:11].min() >= 0
    assert np.allclose(np.linalg.norm(attribute(lib, name, "NORMAL", 3), axis=1), 1)
    role, across = attribute(lib, name, "TEXCOORD_1", 2).T
    assert {0, 1, 2} <= set(role) <= {0, 1, 2, 4, 6, 7}
    assert not np.ptp(role[part.faces], axis=1).any() and not across.any()
    shapes(lib, name, part)
    return part


def covered(lib, head, rig, slot, cut):
    """Join the neck and both arms exactly, leaving only the head and the lower opening."""
    cloth = fabric(lib, f"{slot}{cut}")
    skin = f"{slot}Trim{cut}"
    trim = Part(lib, skin)
    assert trim.texture == f"layers-{rig}11.jpg" and joined(head, trim) == 85
    trim.check_atlas()
    shapes(lib, skin, trim)
    ends = {a for a, _ in border(cloth, trim)}
    assert len(ends & set(map(tuple, head.keys))) == 82
    _, weld = np.unique(cloth.keys, axis=0, return_inverse=True)
    assert len(list(loops(weld[cloth.faces]))) == 4
    return cloth, trim


def shirts(lib, head, rig, shoulder, hip):
    """Check the shirt hems on every build and keep both independent undershirt fits."""
    assert len(lib.meshes) == 8
    for cut in (11, 12):
        covered(lib, head, rig, "vest", cut)
        assert {"underShirt", "backEase"} <= lib.garment(f"vest{cut}")[2].keys()
    bow = clasp(Library("underwear-" + rig).garment("bra4"), shoulder)
    for cut in (63, 64):
        covered(lib, head, rig, "top", cut)
        coverage(lib, cut, shoulder, hip)
        assert (clasp(lib.garment(f"top{cut}"), shoulder) + 0.001 < bow).all()


def buttons(cloth, shoulder):
    """Find the paired front and back hubs of the twelve-sided snaps below the collar."""
    count = np.bincount(cloth.faces.ravel(), minlength=len(cloth.points))
    x, y, z = cloth.points.T
    hubs = cloth.points[(count == 12) & (z < -0.05) & (y < shoulder - 0.035)]
    xy, pairs = np.unique(hubs[:, :2], axis=0, return_counts=True)
    return xy[pairs == 2]


def jackets(lib, head, rig, arm, hip):
    """Measure the lateral placket, two matching chef's rows, open waistcoat and sleeve lengths."""
    shoulder = arm[0, 1]
    assert len(lib.meshes) == 5
    coats = [covered(lib, head, rig, "coat", i)[0] for i in (111, 112)]
    side = buttons(coats[0], shoulder)
    assert len(side) == 7 and side[:, 0].max() < -0.04 and np.ptp(side[:, 1]) > 0.46
    assert coats[0].points[:, 1].min() + 0.065 < coats[1].points[:, 1].min()
    chef = buttons(coats[1], shoulder)
    rows = chef[abs(chef[:, 0]) < 0.08].reshape(2, 5, 2)
    assert np.allclose(rows[0] * [-1, 1], rows[1, ::-1])
    vest = fabric(lib, "openCoat113")
    front("openCoat113", vest, hip, shoulder)
    assert len(buttons(vest, shoulder)) == 5
    assert openings(vest, arm, 113, {113: -1})[:, 1].min() > hip
    bones = [i for i, name in enumerate(lib.joints) if name.startswith(("upperarm", "lowerarm"))]
    assert sleeve_radius(vest, arm, bones) == 0
    assert all(0.04 < sleeve_radius(part, arm, bones) < 0.09 for part in coats)


def suit(lib, head, rig):
    """Weld both dyes and the original skin into a single suit before bending the knees."""
    roles = set()
    parts = []
    assert len(lib.meshes) == 3
    for name in ("costume24", "costumeAccent24", "costumeTrim24"):
        part = read(lib, name, roles)
        shapes(lib, name, part)
        parts.append(part)
    assert roles == {0, 1, 2, 4}
    assert parts[2].texture == f"layers-{rig}11.jpg" and joined(parts[2], head) == 85
    assert len(border(*parts)) == 82
    points, faces, rim = envelope(parts)
    assert len(rim) == 82 and 0.06 < points[faces, 1].min() < 0.14
    poses(lib, points.astype(float), faces)


def layers(triangles, point):
    """Trace a front-to-back ray through a folded seam and retain the winding at each hit."""
    mask, weights = at_origin(triangles[:, :, :2] - point)
    hits = triangles[mask]
    depth = np.sum(weights * hits[:, :, 2], axis=1)
    order = np.argsort(depth)
    a, b, c = hits[order].transpose(1, 0, 2)
    return depth[order], np.sign(np.cross(b - a, c - a)[:, 2])


def seams(triangles, roles, hip, shoulder):
    """Probe the pocket over the pleats, the single lap panel and both crossed shoulder straps."""
    front = triangles[(roles == 0) & (triangles[:, :, 2].max(axis=1) < 0)]
    for x in (-0.098, -0.082, -0.063, -0.022, 0.015, 0.089, 0.103):
        for drop in (-0.043, -0.027, 0.013, 0.055):
            depth, facing = layers(front, [x, hip - drop])
            assert np.array_equal(facing, [-1, 1, -1]) and np.diff(depth).min() > 0.00075
        assert len(layers(front, [x, hip - 0.229])[0]) == 1
    back = triangles[(roles == 1) & (triangles[:, :, 2].min(axis=1) > 0)]
    depth, facing = layers(back, [0.0012, shoulder - 0.205])
    assert np.array_equal(facing, [-1, 1, -1, 1]) and depth[2] - depth[1] > 0.0015


def apron(lib, head, rig, shoulder):
    """Keep the padded bib, ties and folded panel on the same hip and knee pivots as the skirt."""
    assert len(lib.meshes) == 2
    dress, skin = covered(lib, head, rig, "dress", 56)
    hip, knee = [-lib.bind[lib.joints.index(j + "_r"), 13] for j in ("thigh", "calf")]
    assert np.allclose(dress.uv, [-hip, -knee])
    role = attribute(lib, "dress56", "TEXCOORD_1", 2)[:, 0]
    for points in Mesh(lib, "dress56", shapes=CORNERS).points:
        seams(points[dress.faces], role[dress.faces[:, 0]], hip, shoulder)
    y = dress.points[:, 1]
    hem = y[role == 7].max()
    assert 0.055 < y[role == 0].min() - hem < 0.11
    lower = Library("dresses-" + rig)
    shorts, legs = [Part(lower, name) for name in ("danceShorts", "dressLegs")]
    triangles = dress.points[dress.faces]
    hangs(triangles, np.vstack([p.points[p.faces] for p in (shorts, legs)]), hem, hip, rig)
    falls(triangles, hem, rig)
    points, faces, _ = envelope((dress, skin))
    poses(lib, np.vstack((points, shorts.keys)), np.vstack((faces, shorts.faces + len(points))))


def check(body, rig, fit):
    """Load each family once and cap parallelism for smaller development machines."""
    base = Library(rig)
    arm = np.array([-base.bind[base.joints.index(j + "_r"), 12:15] for j in ("upperarm", "lowerarm", "hand")])
    hip = -base.bind[base.joints.index("pelvis"), 13]
    head = Part(base, "skin")
    tops, coats, overall, dress = [Library(pack + rig) for pack in PACKS]
    for lib in (tops, coats, overall, dress):
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
    shirts(tops, head, rig, arm[0, 1], hip)
    jackets(coats, head, rig, arm, hip)
    suit(overall, head, rig)
    apron(dress, head, rig, arm[0, 1])
    if fit:
        with ThreadPoolExecutor(max_workers=2) as pool:
            garments(fit, body, rig, arm[0, 1], pool, PACKS)
    print(f"PASS Faltensteg {rig} | nine cuts, 63 shapes, snaps, skin, clearance, seated poses and drape")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--torso", action="store_true", help="Compile and run the native fit tests")
    native = build()[0] if parser.parse_args().torso else None
    bodies = ("male", "female")
    assert sum((ASSETS / f"{pack}{rig}.glb").stat().st_size for pack in PACKS for rig in bodies) < 18 * 2**20
    for number, name in enumerate(bodies, start=1):
        check(number, name, native)
