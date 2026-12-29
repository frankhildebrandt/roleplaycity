"""Check the new silhouettes, folded hems and skin transitions on the shipped rigs."""

import numpy as np

from tattoo_layers import at_origin
from underwear_assets import SHAPES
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


def covered(cloth, point, centre):
    """Intersect the fabric along the radius from the leg centre to a lining vertex."""
    x, _, z = point - centre
    offset = cloth - point
    ray = np.stack((z * offset[:, :, 0] - x * offset[:, :, 2], offset[:, :, 1]), axis=2)
    hit, weights = at_origin(ray)
    depths = ((offset[hit] @ [x, 0, z]) * weights).sum(axis=1)
    return len(depths) and depths[np.abs(depths).argmin()] > 0


def lining(lib, name, part):
    """Peel back the facing from the exposed skin and check it stays inside the outer fabric."""
    _, ids, weld = np.unique(part.keys, axis=0, return_index=True, return_inverse=True)
    faces = weld[part.faces]
    edge = np.unique(boundary(faces))
    rings = []
    for _ in range(3):
        touch = np.isin(faces, edge).any(axis=1)
        edge = np.setdiff1d(faces[touch], edge)
        rings.append(edge)
        faces = faces[~touch]
    item = lib.garment(name)
    for build, fitness in SHAPES:
        points = morph(item, 0, build, fitness)[ids]
        facing, lip, rim = (points[ring] for ring in rings)
        thickness = np.linalg.norm(lip[:, None, :] - rim, axis=2)
        cut = int(name.removeprefix("bottom").removeprefix("overShorts"))
        light = {32, 33, 34, 38, 41, 56, 60}
        heavy = {35, 36, 39, 42, 48, 51, 53, 57, 64}
        thin = cut in light or name in ("overShorts7", "overShorts8", "overShorts9",
                                        "overShorts10", "overShorts13", "overShorts14")
        expected = 0.0015 if thin else 0.003 if cut in heavy or name == "overShorts4" else 0.002
        assert (np.abs(thickness - expected).min(axis=1) < 1e-6).all(), name
        cloth = points[faces]
        cloth = cloth[cloth[:, :, 1].min(axis=1) <= facing[:, 1].max()]
        for side in (-1, 1):
            leg = facing[facing[:, 0] * side > 0]
            assert len(leg), name
            centre = leg.mean(axis=0)
            for point in leg:
                assert covered(cloth, point, centre), (name, build, fitness, side, point)
