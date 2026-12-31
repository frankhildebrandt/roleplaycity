"""Fit the shipped GLBs with the actual C++ field, without a renderer or modelling inputs."""

from concurrent.futures import ThreadPoolExecutor
import ctypes
from itertools import product
import os
import re
import subprocess
import sys

import numpy as np

from wardrobe_assets import ASSETS, Library


ROOT = ASSETS.parents[1]
SHAPES = np.array(list(product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7))), dtype=np.float32)
NEUTRAL = len(SHAPES) // 2
COMMON = tuple(product((-1, 0, 1), (-1, 0, 1), np.linspace(0, 1, 5)))
OPPOSITE = tuple((c, b, n, v, -v, h, -h)
                 for c, b, n, v, h in product((-1, 1), (-1, 0, 1), (0, 1), (-1, 1), (-1, 1)))
SINGLE = tuple((0, 0, 0, *row) for row in np.vstack((np.eye(4), -np.eye(4))))
EXTENDED = tuple(product((-1, 0, 5/3), (1.25, 5/3), (0, 1))) + ((5/3, -1, 0), (5/3, -1, 1))
ASYMMETRIC = tuple((5/3, 5/3, n, v, -v, h, -h)
                   for n, v, h in product((0.5, 1), (-1, 1), (-1, 1)))
SETTINGS = COMMON + OPPOSITE + SINGLE + EXTENDED + ASYMMETRIC
# Necklines refine the mesh for every figure. Keep the outermost builds and add both ends of the fold slider.
CORNERS = SHAPES[np.isin(SHAPES, (-1, 0, 1)).all(axis=1)]
FOLDS = tuple((*row, fold) for row in OPPOSITE + ASYMMETRIC + tuple((*row, 0, 0, 0, 0) for row in COMMON + EXTENDED) for fold in (-1, 1))
# Every Corvane cut comes from the same fitting blocks. Both ends of each slider and all outer builds suffice.
LIGHT = SINGLE + EXTENDED + ASYMMETRIC
LIGHT_FOLDS = tuple((*row, fold) for row in LIGHT for row in (row + (0,) * (7 - len(row)),) for fold in (-1, 1))
WORN = {"tops": ("top", "topTrim"), "dresses": ("dress", "dressTrim"),
        "nightlife": ("dress", "dressTrim"), "bridal": ("dress", "dressTrim"),
        "swimwear": ("swim", "swimEdge", "swimTrim"), "underwear": ("bra", "torso")}
KLINT_TOPS = tuple("tops-klint-" + name for name in (
    "business", "evening", "club", "street", "daily", "sport", "work", "retro", "summer", "avantgarde"))
STREET = {223: "Biker", 224: "Lace", 225: "Race", 226: "Hood", 227: "Frill", 228: "College", 229: "Vinyl", 280: "Rib"}
KLINT_DRESSES = tuple(f"dresses-klint-{i}" for i in range(1, 11))
KLINT_BRAS = tuple(f"underwear-klint{i}" for i in range(1, 6))
KLINT_COATS = tuple(f"coats-klint-{i}" for i in range(146, 226, 8))
KLINT_SWIM = ("swimwear-klint-suits", "swimwear-klint-tops")
FAMILIES = ("", "layers-", "underwear-", "tops-", "coats-", "swimwear-", "costumes-", "dresses-",
            "duty-", "kcpd-", "bottoms-", "bottoms-extra-", "bottoms-night-", "coats-open-",
            "tops-mode-", "tops-night-", "tops-shift-", "coats-shift-", "bridal-", "nightlife-", "bottoms-yard-", "coveralls-",
            "bottoms-service-", "skirts-service-", "underwear-service-", "underwear-atelier-",
            "coats-atelier-", "coats-rider-", "coats-metro-", "coats-baltic-",
            "tops-trade-", "coats-trade-", "dresses-trade-", "coveralls-trade-",
            "tops-revier-", "coats-revier-", "dresses-revier-", "coveralls-revier-",
            "tops-hansekontor-", "tops-corsets-", "coats-nordsteg-", "coveralls-backbord-",
            "bottoms-kaje-", "skirts-kaje-", "swimwear-kaje-", "street-college-", "street-hearts-",
            "coveralls-street-")
CORVANE = tuple(sorted(path.stem.removesuffix("-male") for path in ASSETS.glob("corvane-*-male.glb")))
FAMILIES += tuple(pack + "-" for pack in KLINT_TOPS + KLINT_DRESSES + KLINT_BRAS + KLINT_COATS + KLINT_SWIM + CORVANE)


def build():
    """Keep the test bridge and compiler output outside tracked files."""
    directory = ROOT / "build-next-torso"
    directory.mkdir(exist_ok=True)
    path = directory / "libtorso.so"
    subprocess.run([os.environ.get("CXX", "c++"), "-std=c++20", "-O3", "-shared", "-fPIC", "-Inative",
                    "tests/torso_shape.cpp", "-o", path], check=True, cwd=ROOT)
    library = ctypes.CDLL(str(path))
    data = np.ctypeslib.ndpointer(np.float32, flags="C_CONTIGUOUS")
    faces = np.ctypeslib.ndpointer(np.uint16, flags="C_CONTIGUOUS")
    library.fitPoints.argtypes = [ctypes.c_int, data, ctypes.c_int, ctypes.c_int, data, data, faces, ctypes.c_int]
    library.openSeams.argtypes = [ctypes.c_int, data, ctypes.c_int, faces, ctypes.c_int]
    library.openSeams.restype = ctypes.c_double
    return library.fitPoints, library.openSeams


class Mesh:
    """Apply the GLB targets in file order, as in SkinMesh."""

    def __init__(self, library, name, extra=None, shapes=SHAPES):
        mesh = library.meshes[name]
        part, = mesh["primitives"]
        attrs = part["attributes"]
        self.library, self.attrs = library, attrs
        self.faces = library.read(part["indices"]).reshape(-1, 3)
        self.points, self.normals = [
            np.tile(library.read(attrs[key]).reshape(-1, 3), (len(shapes), 1, 1)) for key in ("POSITION", "NORMAL")
        ]
        for key, target in zip(mesh.get("extras", {}).get("targetNames", []), part.get("targets", []), strict=True):
            if key == extra:
                weights = 1
            elif key in ("build-decr", "build-incr", "fitness-decr", "fitness-incr"):
                axis = shapes[:, int(key.startswith("fitness"))]
                weights = np.maximum(0, axis if key.endswith("incr") else -axis)[:, None, None]
            else:
                continue
            for field, data in (("POSITION", self.points), ("NORMAL", self.normals)):
                if field in target:
                    data += weights * library.read(target[field]).reshape(-1, 3)

    def crop(self, shoulder):
        """Retain whole triangles even if only one corner touches the torso in one morph."""
        x, y, _ = self.points.transpose(2, 0, 1)
        region = ((abs(x) < 0.22) & (y > shoulder - 0.30) & (y < shoulder)).any(axis=0)
        faces = self.faces[region[self.faces].any(axis=1)]
        used, indices = np.unique(faces, return_inverse=True)
        self.faces = indices.reshape(-1, 3).astype(np.uint16)
        self.points, self.normals = self.points[:, used], self.normals[:, used]

    def seam(self, uv):
        """Only weld corners with identical joint indices and weights, including across UV islands."""
        fields = ["POSITION", "JOINTS_0", "WEIGHTS_0"]
        if uv:
            fields.append("TEXCOORD_0")
        rows = [self.library.read(self.attrs[k]).reshape(self.points.shape[1], -1) for k in fields]
        return {tuple(key): i for i, key in enumerate(np.column_stack(rows))}

    def fitted(self, fit, body, settings, name, fixed=False, taut=0):
        points, normals = self.points.copy(), self.normals.copy()
        count = 0 if fixed else len(self.faces)
        controls = np.zeros(10, np.float32)
        controls[:len(settings)] = settings
        controls[9] = taut
        issue = fit(body, controls, len(points), points[0].size, points, normals, self.faces, count)
        assert issue == -1, (name, settings, "normal" if issue == -2 else f"shape {issue}")
        if fixed or settings == (0, 0, 0):
            assert np.array_equal(points.view("u4"), self.points.view("u4"))
            assert np.array_equal(normals.view("u4"), self.normals.view("u4"))
        return points


def section(points, faces, height):
    """Measure a closed horizontal ring, excluding the disconnected arm sections."""
    triangles = points[faces].astype(float)
    above = triangles[:, :, 1] > height
    crossing = above != np.roll(above, 1, axis=1)
    a, b = triangles[crossing], np.roll(triangles, 1, axis=1)[crossing]
    t = (height - a[:, 1]) / (b[:, 1] - a[:, 1])
    segments = (a + t[:, None] * (b - a)).reshape(-1, 2, 3)
    ring = segments[(abs(segments[:, :, 0]) < 0.205).all(axis=1)]
    _, counts = np.unique(ring.reshape(-1, 3).round(7), axis=0, return_counts=True)
    assert len(ring) > 30 and (counts == 2).all()
    length = np.linalg.norm(ring[:, 1] - ring[:, 0], axis=1).sum()
    return 100 * np.array([length, np.ptp(ring[:, :, 0]), -ring[:, :, 2].min(), ring[:, :, 2].max()])


def measurements(fit, body, rig, shoulder, form, top):
    """Check all seven sizes on each axis and all five lift levels at every build and fitness."""
    def measure(chest, bust):
        points = form.fitted(fit, body, (chest, bust, 0), "torso17")
        if not chest:
            assert np.array_equal(points[:, :, :2], form.points[:, :, :2])
            back = form.points[:, :, 2] >= 0
            assert np.array_equal(points[back], form.points[back])
        return [section(p, form.faces, shoulder - 0.135) for p in points]

    steps = np.r_[np.linspace(-1, 1, 7), 4/3, 5/3]
    chest = np.array([measure(value, 0) for value in steps])
    bust = np.array([measure(0, value) for value in steps])
    assert (np.diff(chest, axis=0) > 0).all()
    assert (np.diff(bust[:, :, 2], axis=0) > 0).all()
    assert not np.ptp(bust[:, :, [1, 3]], axis=0).any()
    assert (chest[-1, :, 0] - chest[0, :, 0] > 12).all()
    assert (bust[-1, :, 2] - bust[0, :, 2] > 2.0).all()
    lifts = []
    for level in np.linspace(0, 1, 5):
        points = top.fitted(fit, body, (0, 0, level), "top20")
        inward = abs(top.points[:, :, 0]) - abs(points[:, :, 0])
        up = points[:, :, 1] - top.points[:, :, 1]
        assert inward.min() >= 0 and up.min() >= 0
        lifts.append([up.max(axis=1), inward.max(axis=1)])
    lifts = np.array(lifts) * 100
    assert (np.diff(lifts, axis=0) > 0).all()
    assert (lifts[-1, 0] > 1.2).all() and (lifts[-1, 1] > 0.6).all()
    assert (bust[-1, :, 2] - bust[6, :, 2] > 0.5).all()
    circumference = chest[[0, 3, 6, 8], NEUTRAL, 0].round(2)
    projection = (bust[[0, 3, 6, 8], NEUTRAL, 2] - bust[3, NEUTRAL, 2]).round(2)
    print(f"PASS {rig} (cm) | chest {circumference}, front delta {projection}, "
          f"shirt lift {lifts[-1, 0, NEUTRAL]:.2f}, inward {lifts[-1, 1, NEUTRAL]:.2f}")


def independent(fit, body, rig, part, name):
    """Test each anatomical side in isolation on a V-neck and a sweetheart neckline."""
    x = part.points[:, :, 0]
    extremes = []
    for channel in range(4):
        fixed = x >= 0 if channel % 2 == 0 else x <= 0
        axis = 2 if channel < 2 else 1
        ranges = []
        for value in np.linspace(-1, 1, 5):
            settings = [0] * 7
            settings[3 + channel] = value
            points = part.fitted(fit, body, tuple(settings), name)
            assert np.array_equal(points[fixed], part.points[fixed])
            change = (points - part.points)[:, :, axis] * (-1 if axis == 2 else 1)
            assert (change * value >= 0).all()
            ranges.append(100 * abs(change).max(axis=1) * np.sign(value))
        assert (np.diff(ranges, axis=0) > 0).all()
        extremes.append(ranges[-1][NEUTRAL])
    print(f"PASS {rig} {name} | individual depth and lift L/R (cm) {np.round(extremes, 2)}")


def seams(fit, body, rig, base, shoulder):
    """Track fixed body joins and the moving collar. Shirt 20 hangs free at both arms and waist."""
    underwear, tops = Library("underwear-" + rig), Library("tops-" + rig)
    parts = {key: Mesh(underwear, key) for key in ("torso17", "arms", "waist")}
    parts.update(skin=Mesh(base, "skin"), top20=Mesh(tops, "top20"), trim=Mesh(tops, "topTrim20"))
    pairs = []
    for a, b, count in (("torso17", "arms", 58), ("torso17", "waist", 59), ("skin", "trim", 85),
                        ("top20", "trim", 114 if body == 1 else 132)):
        left, right = parts[a].seam(a != "top20"), parts[b].seam(a != "top20")
        common = left.keys() & right.keys()
        assert len(common) == count
        if a == "top20":
            assert all(abs(p[0]) < 0.09 and p[1] > shoulder - 0.05 for p in common)
        pairs.append((a, [left[k] for k in common], b, [right[k] for k in common]))
    for setting in SETTINGS:
        fitted = {key: part.fitted(fit, body, setting, key, key in ("arms", "waist", "skin"))
                  for key, part in parts.items()}
        for a, i, b, j in pairs:
            assert np.array_equal(fitted[a][:, i], fitted[b][:, j]), (rig, a, b, setting)
            if a == "top20" and setting == (1, 1, 1):
                assert not np.array_equal(fitted[a][:, i], parts[a].points[:, i])
    measurements(fit, body, rig, shoulder, parts["torso17"], parts["top20"])
    independent(fit, body, rig, parts["top20"], "top20")
    independent(fit, body, rig, Mesh(Library("dresses-" + rig), "dress21"), "dress21")


def garments(fit, body, rig, shoulder, pool, families=FAMILIES):
    """Check all cuts, linings, trims and uniform accessories against their morphed input."""
    def check(job):
        library, name, extra, light = job
        part = Mesh(library, name, extra, CORNERS if light else SHAPES)
        part.crop(shoulder)
        if len(part.faces):
            for setting in LIGHT if light else SETTINGS:
                part.fitted(fit, body, setting, (rig, name, extra))
        return len(part.faces) > 0

    jobs = []
    for family in families:
        library = Library(family + rig)
        for name, mesh in library.meshes.items():
            if not family and not name.startswith(("male_", "upper", "trim", "trousers", "denim")):
                continue
            if name.startswith(("braTrim", "briefsTrim")):
                continue
            targets = mesh.get("extras", {}).get("targetNames", [])
            jobs += [(library, name, extra, family.startswith("corvane"))
                     for extra in [None] + [key for key in targets if key in ("backEase", "underShirt")]]
    checked = sum(pool.map(check, jobs))
    print(f"PASS {rig} | {checked} mesh fits, {len(SHAPES)} shapes, {len(SETTINGS)} settings, winding and normals")


def openings(module, field="openings"):
    """Read the necklines of a garment module. Cups follow each side and count as one metre."""
    source = (ROOT / f"games/linden/character/{module}.lua").read_text(encoding="utf-8")
    table = re.search(rf"\.{field} = {{(.*?)}}", source, re.S)[1]
    return {int(cut): 1 if depth == "cups" else float(depth)
            for cut, depth in re.findall(r"\[(\d+)] = (?:Torso\.)?([\w.]+)", table)}


def closing(part, shoulder):
    """Find where the cloth closes over the breastbone, in metres below the shoulder."""
    triangles = part.points[len(part.points) // 2][part.faces]
    left = triangles[:, :, 0] < 0
    crossing = left != np.roll(left, 1, axis=1)
    a, b = triangles[crossing], np.roll(triangles, 1, axis=1)[crossing]
    points = a + a[:, :1] / (a[:, :1] - b[:, :1]) * (b - a)
    return shoulder - points[points[:, 2] < -0.03, 1].max()


def neckline_seam(cloth, skin, shoulder):
    """Raised ornaments, hoods and crossed straps can sit above the opening. Use the actual skin join."""
    neutral = len(cloth.points) // 2
    shared = set(map(tuple, cloth.points[neutral])) & set(map(tuple, skin.points[neutral]))
    x, y, z = np.asarray(list(shared)).T
    return shoulder - y[(abs(x) < 0.005) & (z < -0.03) & (y > shoulder - 0.30)].min()


def corvane(slot):
    """Read the necklines of the Corvane series, whose libraries hold every slot of a set."""
    found = {}
    for path in (ROOT / "games/linden/character/corvane").glob("*.lua"):
        block = re.search(rf"^    {slot} = {{\n(.*?)^    }},", path.read_text(encoding="utf-8"), re.M | re.S)
        for cut, depth in re.findall(r'^\s*\{(\d+),.*opening = ([\d.]+|"cups")', block[1] if block else "", re.M):
            found[int(cut)] = 1 if depth == '"cups"' else float(depth)
    return found


def necklines(fit, seams, body, rig, shoulder, pool, only=()):
    """List every low neckline at its real depth, then fit and refine its cloth and skin without a gap."""
    def check(job):
        library, family, cut, opening = job
        if family == "underwear" and cut == 17:
            assert opening == 1
            torso = Mesh(library, "torso17", shapes=CORNERS)
            torso.crop(shoulder)
            for setting in FOLDS:
                torso.fitted(fit, body, (*setting, opening), (rig, family, cut))
            return 1
        names = WORN[family]
        if family == "swimwear" and cut >= 115:
            names = ("swimTop", "swimTopEdge", "swimTopTrim")
        label = f"Street{STREET[cut]}" if family == "tops" and cut in STREET else cut
        parts = [Mesh(library, f"{name}{label}", shapes=CORNERS) for name in names]
        depth = closing(parts[0], shoulder)
        if not opening:
            assert depth <= 0.06, (rig, family, cut, depth)
            return 0
        if depth < 0 or family == "bridal" and abs(opening - depth) >= 0.005:
            depth = neckline_seam(*parts, shoulder)
        assert opening == 1 or abs(opening - depth) < 0.005, (rig, family, cut, depth)
        for part in parts:
            part.crop(shoulder)
        starts = np.cumsum([0] + [part.points.shape[1] for part in parts[:-1]])
        faces = np.concatenate([part.faces + start for part, start in zip(parts, starts)]).astype(np.uint16)
        for points in np.concatenate([part.points for part in parts], axis=1).copy():
            assert 0 <= seams(body, points, points.size, faces, len(faces)) < 1e-6, (rig, family, cut)
        for part in parts:
            for setting in LIGHT_FOLDS if library.name.startswith("corvane") else FOLDS:
                part.fitted(fit, body, (*setting, opening), (rig, family, cut),
                            taut=taut.get(cut, 0) if family == "tops" and part is parts[0] else 0)
        return 1

    taut = openings("tops", "taut")
    packs = {"tops": ("tops", "tops-mode", "tops-night", "tops-shift", "tops-trade", "tops-revier", "tops-hansekontor",
                      "tops-corsets", "street-tops", "street-college", "street-hearts", *KLINT_TOPS),
             "dresses": ("dresses", "dresses-trade", "dresses-revier", *KLINT_DRESSES),
             "underwear": ("underwear", "underwear-service", "underwear-atelier", *KLINT_BRAS),
             "swimwear": ("swimwear", *KLINT_SWIM)}
    sewn = ("tops", "dresses", "underwear")
    for family in sewn:
        packs[family] = only or (*packs[family], *CORVANE)
    jobs = []
    for family, (cloth, *_) in WORN.items():
        if only and family not in sewn:
            continue
        depths, seen = openings(family) | (corvane(cloth) if family in sewn else {}), set()
        for pack in packs.get(family, (family,)):
            library = Library(f"{pack}-{rig}")
            piece = "swimTop" if pack == "swimwear-klint-tops" else cloth
            cuts = {int(name[len(piece):]) for name in library.meshes if re.fullmatch(piece + r"\d+", name)}
            if family == "underwear" and "torso17" in library.meshes:
                cuts.add(17)
            if family == "tops":
                cuts |= {cut for cut, name in STREET.items() if f"topStreet{name}" in library.meshes}
            assert seen.isdisjoint(cuts), (pack, seen & cuts)
            seen.update(cuts)
            jobs.extend((library, family, cut, depths.get(cut, 0)) for cut in sorted(cuts))
        assert only or depths.keys() <= seen, (family, depths.keys() - seen)
    print(f"PASS {rig} | {sum(pool.map(check, jobs))} necklines of {len(jobs)} cuts, {len(CORNERS)} shapes, "
          f"{len(FOLDS)} settings, refined seams")


if __name__ == "__main__":
    # Pack names such as corvane-bras-1 limit the run to those libraries.
    fit, refine = build()
    only = tuple(sys.argv[1:])
    with ThreadPoolExecutor(max_workers=8) as pool:
        for body, rig in enumerate(("male", "female"), start=1):
            base = Library(rig)
            shoulder = -base.bind[base.joints.index("upperarm_r"), 13]
            if not only:
                seams(fit, body, rig, base, shoulder)
            necklines(fit, refine, body, rig, shoulder, pool, only)
            garments(fit, body, rig, shoulder, pool, tuple(pack + "-" for pack in only) or FAMILIES)
