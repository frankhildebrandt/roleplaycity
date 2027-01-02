"""Check one or more Corvane series in both rigs: corvane_assets.py bras soft. Without a name it checks every series."""

import re
import sys
from types import SimpleNamespace

import numpy as np

from atelier_assets import steady
from quantize import corners, shares, shorts
from tattoo_layers import Part, at_origin, joined
from top_openings import check_join
from torso_fit import closing
from underwear_assets import WAISTS, border
from underwear_cuts import covers
from wardrobe_assets import ASSETS, Library

REGISTRY = ASSETS.parents[1] / "games/linden/character/corvane"
ROW = re.compile(r'^\s*\{(\d+), "([^"]+)", "([^"]+)", "([^"]+)"(.*)\},$', re.M)
SEWN = {"bra": ("bra", "torso"), "briefs": ("briefs", "waist", "legs"),
        "dress": ("dress", "dressTrim"), "top": ("top", "topTrim")}
ONE_PIECE = ("bodies", "corsages")
PACKS, VERTICES, SIZE, ALIKE = 5, 11000, 9 * 2**20, 0.94


def rows(series):
    """Read the cuts of every slot from the registry, spread over the packs as the builder does."""
    source = (REGISTRY / f"{series}.lua").read_text(encoding="utf-8")
    slots = re.split(r"^    (\w+) = \{$", source, flags=re.M)[1:]
    for slot, block in zip(slots[::2], slots[1::2]):
        found = ROW.findall(block)
        cuts = [int(row[0]) for row in found]
        assert cuts == list(range(cuts[0], cuts[0] + len(cuts))) and len(cuts) >= PACKS, (series, slot)
        for i, (cut, name, _, _, rest) in enumerate(found):
            opening = re.search(r'opening = ([\d.]+|"cups")', rest)
            yield SimpleNamespace(slot=slot, cut=int(cut), name=name, pack=1 + i * PACKS // len(found),
                                  opening=opening and opening[1])


def snapped(part):
    """Round a shared part like the compact libraries, so that common seams still match exactly."""
    joints, weights = part.keys[:, 3:7], part.keys[:, 7:11]
    offsets = [(shorts(data) / 32767).astype("<f4") for data in part.offsets]
    part.keys = np.column_stack((part.points, joints, (shares(weights) / 65535).astype("<f4"), *offsets))
    part.uv = (corners(part.uv) / 65535).astype("<f4")
    return part


def outline(cloth):
    """List the 8 mm cells and materials that a cut covers on its front and back."""
    triangles = cloth.points[cloth.faces]
    mixes = np.array([[1, 1, 1], [4, 1, 1], [1, 4, 1], [1, 1, 4]]) / [[3], [6], [6], [6]]
    points = np.einsum("mc,fcd->fmd", mixes, triangles).reshape(-1, 3)
    cells = np.floor(points[:, :2] / 0.008).astype(int)
    keys = np.column_stack((cells, points[:, 2] > -0.02, np.repeat(cloth.roles, 4)))
    return set(map(tuple, keys))


def neckline(row, cloth, shoulder):
    """A front that closes more than 60 mm below the shoulder needs its depth in metres or "cups"."""
    depth = closing(SimpleNamespace(points=cloth.points[None], faces=cloth.faces), shoulder)
    if row.opening == '"cups"':
        return
    if depth <= 0.06:
        assert row.opening is None, f"{row.cut} {row.name}: remove the opening, the front closes at {depth:.3f} m"
    else:
        fits = row.opening is not None and abs(float(row.opening) - depth) < 0.005
        assert fits, f"{row.cut} {row.name}: opening = {depth:.3f} or \"cups\""


class Shared:
    """Load the skin around a cut once per rig."""

    def __init__(self, body):
        base, layers = Library("underwear-" + body), Library("layers-" + body)
        self.body, self.joints, self.bind = body, base.joints, base.bind
        parts = {name: snapped(Part(base, name)) for name in ("arms", "bra2", "torso2", "briefs5", "waist5", "legs5")}
        self.arms = parts["arms"]
        self.feet = [snapped(Part(layers, name)) for name in ("feet", "ankles")]
        self.upper = border(parts["bra2"], parts["torso2"], self.arms)
        self.lower = border(*(parts[name] for name in ("briefs5", "waist5", "legs5")))
        self.whole = border(*parts.values())
        self.head = snapped(Part(Library(body), "skin"))
        self.shoulder = -self.bind[self.joints.index("upperarm_r"), 13]


def seams(row, parts, shared, one_piece):
    """Cloth and skin close every hole up to the neck, the wrists and the ankles."""
    pieces = [part for part in parts if part is not None]
    if one_piece:
        assert border(*pieces, shared.arms) == shared.whole, row.cut
    elif row.slot == "bra":
        assert border(*pieces, shared.arms) == shared.upper, row.cut
    elif row.slot == "briefs":
        assert shared.lower <= border(*pieces), row.cut
    if one_piece or row.slot == "briefs":
        assert all(joined(parts[-1], foot) == 42 for foot in shared.feet), row.cut


def load(library, name):
    if name not in library.meshes:
        return None
    part = Part(library, name)
    detail = library.read(library.meshes[name]["primitives"][0]["attributes"]["TEXCOORD_1"]).reshape(-1, 2)
    part.roles = detail[part.faces[:, 0], 0]
    return part


def covered_skin(skin, name):
    """Keep the painted centres and their surroundings off every exposed skin triangle, even after posing."""
    triangles = skin.uv[skin.faces]
    for centre in ((0.43735, 0.30107), (0.32398, 0.30086)):
        relative = triangles - centre
        assert not at_origin(relative)[0].any(), (name, centre)
        edges = np.roll(relative, 1, axis=1) - relative
        length2 = np.sum(edges**2, axis=2)
        fraction = -np.sum(relative * edges, axis=2) / np.maximum(length2, 1e-16)
        nearest = relative + edges * np.clip(fraction, 0, 1)[:, :, None]
        assert np.min(np.linalg.norm(nearest, axis=2)) > 6 / 2048, (name, centre)


def underboob(row, cloth, shoulder):
    """Test the opening between the bands or below the hem, on the actual front panel."""
    sides = (-0.075, 0.075)
    for x in sides:
        assert covers(cloth, x, shoulder - 0.105), row.cut
    if row.cut in (259, 393, 399):
        band = 0.150 if row.cut == 259 else 0.188
        assert not covers(cloth, 0, shoulder - 0.163), row.cut
        assert covers(cloth, 0, shoulder - band), row.cut
        return
    gap = 0.150 if row.cut == 397 else 0.163
    band = {253: 0.230, 258: 0.198, 269: 0.198, 390: 0.189, 391: 0.230,
            395: 0.198, 397: 0.163, 400: 0.198}.get(row.cut)
    for x in sides:
        assert not covers(cloth, x, shoulder - gap), row.cut
        if band:
            assert covers(cloth, x, shoulder - band), row.cut


def check(series, body, shared):
    """Return the outline of every cut in one series."""
    if series == "crops":
        from corvane_crops import CROPS, MESH, adapt
        adapt()
    libraries, outlines, used = {}, {}, {}
    for row in rows(series):
        if row.slot not in SEWN:
            continue
        name = f"corvane-{series}-{row.pack}-{body}"
        if name not in libraries:
            assert (ASSETS / f"{name}.glb").stat().st_size < SIZE, name
            libraries[name], used[name] = Library(name), set()
        library = libraries[name]
        assert library.joints == shared.joints and np.array_equal(library.bind, shared.bind)
        one_piece = row.slot == "bra" and series in ONE_PIECE
        kinds = SEWN["bra"] + SEWN["briefs"] if one_piece else SEWN[row.slot]
        parts = [load(library, f"{kind}{row.cut}") for kind in kinds]
        missing = [kind for kind, part in zip(kinds, parts) if part is None]
        assert not missing or one_piece and missing == ["waist"], (row.cut, missing)
        trims = [f"{kind}Trim{row.cut}" for kind in ("bra", "briefs") if f"{kind}Trim{row.cut}" in library.meshes]
        used[name] |= set(trims) | {f"{kind}{row.cut}" for kind in kinds if kind not in missing}
        for kind, part in zip(kinds, parts):
            if part is not None:
                steady(f"{kind}{row.cut}", part)
        count = sum(len(part.points) for part in parts if part is not None)
        assert count + sum(len(load(library, trim).points) for trim in trims) < VERTICES, (row.cut, count)
        if series in ("underboob", "cutouts"):
            underboob(row, parts[0], shared.shoulder)
            if body == "female":
                for kind in kinds:
                    mesh = library.meshes[kind + str(row.cut)]
                    assert {"bustSmall", "bustLarge", "bustFull", "bustLift"} <= set(mesh["extras"]["targetNames"]), row.cut
                covered_skin(parts[1], kinds[1] + str(row.cut))
        if series == "crops" and row.cut == MESH:
            lining = f"topCups{row.cut}"
            steady(lining, load(library, lining))
            used[name].add(lining)
        if row.slot == "top":
            check_join(library, *parts, shared.head, row.cut)
            short = series != "crops" or CROPS[row.cut].cut.drop < 400
            for waist in (set(WAISTS) if short else ()):
                variant = f"topTrim{row.cut}_{waist}"
                trim = load(library, variant)
                check_join(library, parts[0], trim, shared.head, row.cut)
                if body == "female" and series in ("underboob", "cutouts"):
                    covered_skin(trim, variant)
                used[name].add(variant)
        elif row.slot == "dress":
            assert joined(shared.head, parts[1]) in (0, 85)
        else:
            try:
                seams(row, parts, shared, one_piece)
            except AssertionError as error:
                raise AssertionError(f"{body} {row.cut} {row.name}: open or doubled seam") from error
        if row.slot != "briefs":
            neckline(row, parts[0], shared.shoulder)
        cells = set().union(*(outline(part) for kind, part in zip(kinds, parts)
                              if kind in ("bra", "briefs", "dress", "top")), *(outline(load(library, trim)) for trim in trims))
        for cut, other in outlines.items():
            alike = len(cells & other) / len(cells | other)
            assert alike < ALIKE, f"{row.cut} {row.name} repeats {' '.join(map(str, cut))}: {alike:.2f}"
        outlines[row.slot, row.cut] = cells
    for name, library in libraries.items():
        assert set(library.meshes) == used[name], (name, set(library.meshes) ^ used[name])
    return outlines


if __name__ == "__main__":
    names = sys.argv[1:] or sorted(path.stem for path in REGISTRY.glob("*.lua") if path.stem != "lounge")
    for rig in ("male", "female"):
        common = Shared(rig)
        for title in names:
            print(f"PASS {rig} {title} | {len(check(title, rig, common))} distinct cuts", flush=True)
