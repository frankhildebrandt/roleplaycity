"""Check the real contact layer underneath every open jacket and the free Western trim."""

import ctypes
from tempfile import TemporaryDirectory

import numpy as np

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
                idx, idx.size, before, strips.ctypes.data if western else None)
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


def check(fit, body):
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
                    data, ctypes.c_void_p]
    fit.restype = None
    return fit


if __name__ == "__main__":
    with TemporaryDirectory() as output:
        fit = front_fit(output)
        for sex in ("male", "female"):
            check(fit, sex)
