"""Check the transitions between the new separates and the original wardrobe at every body size."""

import numpy as np

from briefs_assets import CUTS
from underwear_assets import BRIEFS, SHAPES, SHIFT_BRIEFS, WAISTS
from wardrobe_assets import Library, morph


def section(triangles, height):
    """Keep both ends of each edge in a horizontal section through the pelvis."""
    above = triangles[:, :, 1] > height
    cross = above != np.roll(above, 1, axis=1)
    a, b = triangles[cross], np.roll(triangles, 1, axis=1)[cross]
    t = (height - a[:, 1]) / (b[:, 1] - a[:, 1])
    return a + t[:, None] * (b - a)


def closed(triangles, height):
    """Merge the angular spans of a cross section, including the wrap at the back seam."""
    points = section(triangles, height)
    start, end = np.arctan2(points[:, 0], points[:, 2]).reshape(-1, 2).T
    turn = 2 * np.pi
    span = (end - start + np.pi) % turn - np.pi
    low = (start + np.minimum(span, 0)) % turn
    order = np.argsort(low)
    high = np.maximum.accumulate((low + abs(span))[order])
    covered = np.maximum(high, high[-1] - turn)
    return (np.append(low[order[1:]], low[order[0]] + turn) <= covered + 1e-6).all()


def outside(points):
    """Measure the outermost surface on each ray, even where pocket folds overlap."""
    angles = np.deg2rad(np.arange(0, 360, 2))
    axis = np.column_stack((np.cos(angles), np.sin(angles)))
    a, b = points[:, [0, 2]].reshape(-1, 2, 2).transpose(1, 0, 2)
    u, v = axis @ a.T, axis @ b.T
    i, j = np.where((u >= 0) != (v >= 0))
    t = u[i, j] / (u[i, j] - v[i, j])
    x, z = (a[j] + t[:, None] * (b[j] - a[j])).T
    result = np.zeros(len(angles))
    np.maximum.at(result, i, x * axis[i, 1] - z * axis[i, 0])
    assert result.min() > 0
    return result


def overlap(bridge, cloth, case):
    """The trousers cover the lower edge and the abdomen clears the pocket tips above the belt."""
    widths = []
    for level in range(19, 46, 2):
        skin, pants = (section(part, level / 1000) for part in (bridge, cloth))
        if level == 21:
            assert (outside(skin) + 0.003 < outside(pants)).all(), (case, "lower edge")
        if level in (39, 45):
            assert (outside(pants) + 0.001 < outside(skin)).all(), (case, "pocket")
        x = np.concatenate((skin[:, 0], pants[:, 0]))
        widths.append((-x.min(), x.max()))
    step = np.diff(widths, axis=0).max()
    limit = 0.001 if case == ("female", "trousers2", -1, 1) else 0.004
    assert step < limit, (case, "side overhang", step)


def check(body):
    base, layers, library = map(Library, (body, "layers-" + body, "underwear-" + body))
    hip = -base.bind[base.joints.index("pelvis"), 12:15].astype(float)
    shirts = {f"upper{i}": base.garment(f"upper{i}") for i in range(1, 10)}
    trousers = {f"trousers{i}": base.garment(f"trousers{i}") for i in range(1, 8)}
    trousers["shorts"] = layers.garment("shorts")
    waists = {name: library.garment(name) for name in set(WAISTS)}
    packs = ((library, BRIEFS), (Library("underwear-shifts-" + body), SHIFT_BRIEFS),
             (Library("underwear-briefs-" + body), CUTS), (Library("underwear-service-" + body), (33,)),
             (Library("underwear-backbord-" + body), range(34, 42)),
             (Library("underwear-atelier-" + body), range(123, 133)))
    cuts = {i: [pack.garment(name + str(i)) for name in ("briefs", "legs", "waist")]
            for pack, ids in packs for i in ids}
    if body == "female":
        for i in (19, 39, 40):
            calf, _, offsets = cuts[i][1]
            offsets.setdefault("fitness-decr", np.zeros_like(calf))
    lower = np.linspace(-0.025, 0.125, 31)
    upper = np.linspace(0.115, 0.190, 16)

    for build, fitness in SHAPES:
        def band(item, fit=None):
            _, faces, targets = item
            points = morph(item, hip, build, fitness) + targets.get(fit, 0)
            if fit == "underPoint":
                points += targets.get("backEase", 0)
            triangles = points[faces]
            y = triangles[:, :, 1]
            return triangles[(y.min(axis=1) < upper[-1]) & (y.max(axis=1) > lower[0])]

        def seal(name, triangles, levels):
            for height in levels:
                assert closed(triangles, height), (body, name, build, fitness, height)

        fitted = {name: band(item, "backEase") for name, item in waists.items()}
        for (name, item), waist in zip(trousers.items(), WAISTS, strict=True):
            bridge, cloth = fitted[waist], band(item)
            seal(name, np.vstack((bridge, cloth)), lower)
            overlap(bridge, cloth, (body, name, build, fitness))
        for name, item in shirts.items():
            seal(name, band(item), upper)
        for i, pieces in cuts.items():
            fits = ("underShirt", "backEase", "underPoint") if i in CUTS or i >= 33 else ("underShirt", "backEase")
            for fit in fits:
                seal((i, fit), np.vstack([band(item, fit) for item in pieces]), lower)
    print(f"PASS {body} | 63 shapes, 9 original tops, 8 trousers/shorts, {len(cuts)} briefs with all waist fits")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
