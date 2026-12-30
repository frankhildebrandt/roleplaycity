"""Check the real contact layer underneath every open jacket and the free Western trim."""

import ctypes
from tempfile import TemporaryDirectory

import numpy as np

from bottoms_fit import seated
from coat_clearance import bridge, surface
from wardrobe_assets import ASSETS, Library


def jackets(body):
    for path in [ASSETS / f"separates-{body}.glb", *sorted(ASSETS.glob(f"coats-*-{body}.glb"))]:
        rig = Library(path.stem)
        for name in rig.meshes:
            if name.startswith(("openCoat", "jacket")):
                yield rig, name


def depth(triangles, shoulder, inside):
    """Sample contact along the yoke, cup and free placket, in millimetres."""
    result = []
    for x in (.065, .075, .090, .105, -.065, -.075, -.090, -.105):
        strip = triangles[(triangles[:, :, 0].min(axis=1) < x) & (triangles[:, :, 0].max(axis=1) > x)]
        for down in range(75, 186, 15):
            offset = 0 if inside else -.400
            distance = surface(strip, (x, shoulder - down * .001, offset), -3 if inside else 3)
            result.append((distance if inside else 400 - distance) if np.isfinite(distance) else np.nan)
    return np.array(result)


def clearances(fit, body, garments):
    """Measure the shipped contact surface for a collection or the entire wardrobe."""
    base = Library(f"underwear-{body}")
    number = 1 if body == "male" else 2
    shoulder = -base.bind[base.joints.index("upperarm_r"), 13]
    bra, seams, _ = base.garment("bra12")
    for rig, name in garments:
        pts, idx, _ = rig.garment(name)
        western = name == "openCoat32"
        if western:
            attrs = rig.meshes[name]["primitives"][0]["attributes"]
            strips = rig.read(attrs["_FRINGE"])
            assert len(np.unique(strips[:, 0])) == 31
        for bust in (-1, 0, 1, 5 / 3):
            before, after, inner = np.empty_like(pts), pts.copy(), bra.copy()
            fit(number, bust, inner, inner.size, seams, seams.size, after, after.size,
                idx, idx.size, before, strips.ctypes.data if western else None, False)
            assert np.isfinite(after).all()
            target = depth(inner[seams], shoulder, False)
            target[target < 55] = np.nan
            old = depth(before[idx], shoulder, True) - target
            new = depth(after[idx], shoulder, True) - target
            select = np.isfinite(old) & np.isfinite(new)
            assert select.any(), (name, body, bust)
            previous, fitted = old[select], new[select]
            gap = np.min(fitted)
            assert gap > 1, (name, body, bust, gap)
            if western:
                assert np.median(fitted) < np.median(previous) - 6, (body, bust)
                assert np.median(fitted) < 21 and gap > 6, (body, bust)
                for strand in np.unique(strips[:, 0]):
                    if not strand:
                        continue
                    mask = strips[:, 0] == strand
                    drop = np.ptp(after[mask, 1])
                    tips = mask & (after[:, 1] < np.max(after[mask, 1]) - drop * .9)
                    z = np.sign(strand) * after[:, 2] - strips[:, 1]
                    assert drop > .040 and np.min(z[tips]) > np.max(z[mask]) - .013
            yield name, bust, np.median(previous), np.median(fitted), gap


def crop(fit, body):
    """Keep the one-shoulder top clear of both the striped bikini and the open blazer."""
    pieces, tops = Library("separates-" + body), Library("tops-" + body)
    shoulder = -tops.bind[tops.joints.index("upperarm_r"), 13]
    cloth, edges, _ = pieces.garment("jacket3")
    number = 1 if body == "male" else 2

    def layer(lib, name, bust, shirt=False):
        points, seams, morphs = lib.garment(name)
        fitted, coat = points.copy(), cloth.copy()
        if not shirt:
            fitted += morphs["underShirt"] + morphs.get("backEase", 0)
        fit(number, bust, fitted, fitted.size, seams, seams.size, coat, coat.size, edges, edges.size,
            np.empty_like(coat), None, shirt)
        return depth(fitted[seams], shoulder, False), depth(coat[edges], shoulder, True)

    for bust in (-1, 0, 1, 5 / 3):
        top, jacket = layer(tops, "top7", bust, True)
        bikini = np.fmax(*(layer(pieces, name, bust)[0] for name in ("swimTop5", "swimTopEdge5")))
        both = (top > 55) & (bikini > 55)
        assert both.sum() > 15 and (top[both] - bikini[both]).min() > 1, (body, bust)
        assert np.nanmin((jacket - top)[top > 55]) > 1, (body, bust)


def lower_back(fit, body):
    """Keep the dipped hems and the peplum lining outside the V-shirt on both sides of the spine."""
    tops, coats = Library("tops-" + body), Library("coats-atelier-" + body)
    hip = -tops.bind[tops.joints.index("pelvis"), 13]
    points, seams, _ = tops.garment("top20")
    for cut, across, height in ((56, 0.010, 0.163), (61, 0.070, 0.115), (63, 0.040, 0.060)):
        jacket, edges, _ = coats.garment(f"openCoat{cut}")
        inner, outer = points.copy(), jacket.copy()
        fit(1 if body == "male" else 2, 0, inner, inner.size, seams, seams.size,
            outer, outer.size, edges, edges.size, np.empty_like(outer), None, True)
        for side in (-1, 1):
            origin = (side * across, hip + height, -0.015)
            gap = surface(outer[edges], origin, 3) - surface(inner[seams], origin, 3)
            assert np.isfinite(gap) and gap > 1, (body, cut, side, gap)


def lap(fit, body):
    """Cover the V-shirt with every front that hangs below the hip, seen from ahead of the seated wearer."""
    tops = Library("tops-" + body)
    hip = -tops.bind[tops.joints.index("pelvis"), 13]
    points, seams, _ = tops.garment("top20")
    checked = 0
    for rig, name in jackets(body):
        cloth, edges, _ = rig.garment(name)
        inner, outer = points.copy(), cloth.copy()
        fit(1 if body == "male" else 2, 0, inner, inner.size, seams, seams.size,
            outer, outer.size, edges, edges.size, np.empty_like(outer), None, True)
        shirt = seated(tops, "top20", (inner, seams, {}))[0][seams]
        jacket = seated(rig, name, (outer, edges, {}))[0][edges]
        for x in (-0.130, -0.115, 0.115, 0.130):
            if not np.isfinite(surface(outer[edges], (x, hip - 0.030, -0.020), -3)):
                continue
            for height in (0.045, 0.060, 0.075):
                origin = (x, hip + height, -0.600)
                gap = surface(shirt, origin, 3) - surface(jacket, origin, 3)
                assert np.isfinite(gap) and gap > 1, (body, name, x, height, gap)
                checked += 1
    assert checked > 900, checked


def back_pockets(body):
    """Measure from behind so the raised pocket flap is hit before the seat of the trousers."""
    pieces = Library("separates-" + body)
    hip = -pieces.bind[pieces.joints.index("pelvis"), 13]
    points, edges, _ = pieces.garment("jacket3")
    for pack, cut, across in (("night", 55, -0.120), ("yard", 63, 0.115)):
        trousers = Library(f"bottoms-{pack}-{body}")
        legs, seams, morphs = trousers.garment(f"bottom{cut}")
        origin = (across, hip - 0.060, 0.280)
        pocket = surface((legs + morphs["backEase"])[seams], origin, -3)
        gap = pocket - surface(points[edges], origin, -3)
        assert np.isfinite(gap) and gap > 1, (body, cut, gap)


def check(fit, body):
    lower_back(fit, body)
    back_pockets(body)
    lap(fit, body)
    crop(fit, body)
    results = [row[2:] for row in clearances(fit, body, jackets(body))]
    assert len(results) >= 460
    before, after = np.median(results, axis=0)[:2]
    print(f"PASS {body} | {len(results)} fits, median {before:.2f} to {after:.2f} mm, "
          f"smallest gap {min(row[2] for row in results):.2f} mm")


def front_fit(output):
    fit = bridge(output).frontFit
    data = np.ctypeslib.ndpointer(np.float32, flags="C_CONTIGUOUS")
    faces = np.ctypeslib.ndpointer(np.uint16, flags="C_CONTIGUOUS")
    count = ctypes.c_int
    fit.argtypes = [count, ctypes.c_float, data, count, faces, count, data, count, faces, count,
                    data, ctypes.c_void_p, ctypes.c_bool]
    fit.restype = None
    return fit


if __name__ == "__main__":
    with TemporaryDirectory() as output:
        fit = front_fit(output)
        for sex in ("male", "female"):
            check(fit, sex)
