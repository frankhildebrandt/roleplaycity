"""Check the new silhouettes, folded hems and skin transitions on the shipped rigs."""

import numpy as np

from cloth_edges import one_loop
from tattoo_layers import at_origin
from underwear_assets import SHAPES, border
from underwear_waist import section
from wardrobe_assets import Library, morph
from layers_mesh import boundary


def fasteners(part, role, count):
    """Measure each low-leg fastener along its own axis relative to the cloth below."""
    fabric = part.points[part.faces[role[part.faces[:, 0]] == 0]]
    buttons = part.keys[(role == 4) & (part.points[:, 1] < part.points[:, 1].max() - 0.30)]
    anchors, groups = np.unique(buttons[:, 3:], axis=0, return_inverse=True)
    assert len(anchors) == count
    for group in range(count):
        points = buttons[groups == group, :3]
        centre = points.mean(axis=0)
        _, _, axes = np.linalg.svd(points - centre, full_matrices=False)
        hit, weights = at_origin((fabric - centre) @ axes[:2].T)
        depth = (((fabric[hit] - centre) @ axes[2]) * weights).sum(axis=1)
        height = (points - centre) @ axes[2] - depth[np.abs(depth).argmin()]
        assert height.min() < 0 < height.max() and 0.003 < np.abs(height).max() < 0.005


def silhouettes(body, hip, lib):
    """Measure actual leg sections so a pocket or different dye cannot stand in for a new fit."""
    knee = -lib.bind[lib.joints.index("calf_r"), 13]
    original = Library("bottoms-" + body)

    def widths(index):
        source = original if index == 12 else lib
        points, faces, _ = source.garment(f"bottom{index}")
        spans = []
        for depth in (260, 460, 807):
            ring = section(points[faces], hip + (knee - hip) * depth / 440)
            spans.append(np.ptp(ring[ring[:, 0] > 0, 0]))
        return np.array(spans)

    mom, straight, slim, boot, flare = map(widths, range(25, 30))
    barrel = widths(46)
    assert mom[0] > straight[0] and mom[2] < straight[2]
    assert np.ptp(straight) < 0.020 and slim[2] < straight[2] - 0.055
    assert boot[1] < straight[1] and boot[2] > straight[2] + 0.008
    assert flare[2] > boot[2] + 0.045 and barrel[1] > barrel[2] + 0.090
    assert widths(34)[1] > widths(32)[1] + 0.050
    assert (widths(50)[1:] > widths(12)[1:] + 0.020).all()
    wide, baggy = lib.garment("bottom50"), original.garment("bottom12")
    for build, fitness in SHAPES:
        hem = morph(wide, 0, build, fitness)[:, 1].min()
        assert 0.020 < hem < morph(baggy, 0, build, fitness)[:, 1].min() - 0.030


def covered(cloth, ring, centre):
    """Intersect the fabric at the height and angle of every lining or skin vertex."""
    heights = cloth[:, :, 1]
    at = ring[:, 1, None]
    point, triangle = np.nonzero((at >= heights.min(axis=1)) & (at <= heights.max(axis=1)))
    x, _, z = (ring[point] - centre).T
    offset = cloth[triangle] - ring[point, None]
    ray = np.stack((z[:, None] * offset[:, :, 0] - x[:, None] * offset[:, :, 2], offset[:, :, 1]), axis=2)
    hit, weights = at_origin(ray)
    depths = np.sum((offset[:, :, 0] * x[:, None] + offset[:, :, 2] * z[:, None])[hit] * weights, axis=1)
    return len(np.unique(point[hit][depths > 0])) == len(ring)


def thickness(name):
    """Check the fabric-dependent doubled thickness of the binding in metres."""
    light = {32, 33, 34, 38, 41, 56, 60, 67, 71, 72, 73, 74, 76, 92, 95, 100, 105, 106, 110, 113,
             127, 130, 136, 144, 147, 150, 157, 160, 163, 164, 165}
    heavy = {35, 36, 39, 42, 48, 51, 53, 57, 64, 65, 68, 69, 115, 119, 120, 145, 146, 156, 158, 161}
    cut = int(name[6:]) if name.startswith("bottom") else 0
    if cut in light or name in ("overShorts7", "overShorts8", "overShorts9",
                                "overShorts10", "overShorts13", "overShorts14"):
        return 0.0015
    return 0.003 if cut in heavy or name == "overShorts4" else 0.002


def hems(lib, name, part):
    """Follow the facing from the free edge to the stitch and the original cloth."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    role = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[part.faces[:, 0], 0]
    return folded(name, part.keys, part.faces, role)


def folded(name, keys, triangles, role):
    """Trace the turned leg edges independently of any attached top or second fabric colour."""
    _, ids, weld = np.unique(keys, axis=0, return_index=True, return_inverse=True)
    faces = weld[triangles]
    inside = faces[role == 6]
    edge = np.intersect1d(boundary(faces), inside)
    facing = inside[np.isin(inside, edge).any(axis=1)]
    while True:
        follow = inside[np.isin(inside, facing).any(axis=1)]
        if len(follow) == len(facing):
            break
        facing = follow
    lip = np.setdiff1d(boundary(facing), edge)
    stitch = np.isin(faces, lip).any(axis=1) & (role == 2)
    rim = np.setdiff1d(faces[stitch], lip)
    assert len(edge) and len(lip) == len(rim) == stitch.sum() // 2, name
    return ids[edge], ids[lip], ids[rim], ids[faces[~stitch & (role != 6)]]


def lining(lib, name, part, legs=None):
    """Require a full-width open return on both legs, with separate hidden skin on shorts."""
    openings = border(part, fitted=True)
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    travel = lib.read(attrs["_DRAPE"]) if "_DRAPE" in attrs else None
    return check_fold(name, part.keys, hems(lib, name, part), openings, travel, legs)


def free_legs(name, keys, trace, outline, travel, legs):
    """Check both hollow hems and the thighs behind them, then return the fitted seams that remain."""
    returns = set(map(tuple, keys[trace[0]]))
    openings = {(a, b) for a, b in outline if a in returns}
    check_fold(name, keys, trace, openings, travel, legs)
    underlap = {(a, b) for a, b in border(legs) if a[1] > 0.22}
    assert underlap <= outline, name
    return outline - openings - underlap


def level(ring):
    """Average the height along the length of a rim, so dense vertices on a scallop do not count twice."""
    x, _, z = (ring - (ring.max(axis=0) + ring.min(axis=0)) / 2).T
    ring = ring[np.argsort(np.arctan2(x, z))]
    span = np.linalg.norm(np.roll(ring, -1, axis=0) - np.roll(ring, 1, axis=0), axis=1)
    return np.average(ring[:, 1], weights=span)


def check_fold(name, keys, trace, openings, travel, legs):
    """Match both plies under movement and probe skin coverage on every build and fitness setting."""
    edge, lip, rim, fabric = trace
    assert len(openings) == len(edge), name
    width = np.linalg.norm(keys[lip, None, :3] - keys[rim, :3], axis=2)
    motion = keys[:, 3:] if travel is None else np.column_stack((keys[:, 3:], travel))
    same = (motion[lip, None] == motion[rim]).all(axis=2)
    assert (same & (abs(width - thickness(name)) < 1e-6)).any(axis=1).all(), name
    if legs:
        outline = border(legs)
        upper = {(a, b) for a, b in outline if a[1] > 0.22}
        assert len(outline - upper) == 40
    for side in (-1, 1):
        one_loop({(a, b) for a, b in openings if a[0] * side > 0})
        cuff = edge[keys[edge, 0] * side > 0]
        hem = rim[keys[rim, 0] * side > 0]
        side_faces = fabric[keys[fabric[:, 0], 0] * side > 0]
        if legs:
            overlap = {(a, b) for a, b in upper if a[0] * side > 0}
            one_loop(overlap)
            ring = np.array([a for a, _ in overlap])
        for build, fitness in SHAPES:
            weights = np.maximum(0, [-build, build, -fitness, fitness])
            points = keys[:, :3] + weights @ keys[:, 11:].reshape(-1, 4, 3)
            facing, bottom = points[cuff], points[hem]
            assert level(facing) > level(bottom) + 0.004, name
            assert (np.ptp(facing[:, [0, 2]], axis=0) > 0.80 * np.ptp(bottom[:, [0, 2]], axis=0)).all()
            cloth = points[side_faces]
            centre = (bottom.max(axis=0) + bottom.min(axis=0)) / 2
            assert covered(cloth, facing, centre), (name, build, fitness, side)
            if legs:
                skin = ring[:, :3] + weights @ ring[:, 11:].reshape(-1, 4, 3)
                assert level(skin) > level(bottom) + 0.030, name
                assert covered(cloth, skin, skin.mean(axis=0)), (name, build, fitness, side, "skin")
    return keys[rim, 1].max()
