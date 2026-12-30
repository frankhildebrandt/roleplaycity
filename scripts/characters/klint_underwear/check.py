"""Verify the shipped packs on both rigs, including skin joins and morphs, without source models."""

from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))

from tattoo_layers import Part
from underwear_assets import border, shapes
from underwear_legs import lower
from wardrobe_assets import ASSETS, Library

LOOSE = (42, 43, 48, 52, 54, 58, 61, 69, 71, 89, 92, 108, 116)
FACED = {f"briefs{index}" for index in LOOSE}


def outline(piece):
    """Compare the actual cut edges regardless of colour, pattern, vertex order or interior seams."""
    return frozenset(tuple(point[:3]) for point, _ in border(piece))


def check(body):
    """Match the original waist and shoulder loops by position, skeleton, weights and morph deltas."""
    base = Library(f"underwear-{body}")
    arms = Part(base, "arms")
    top = border(Part(base, "bra2"), Part(base, "torso2"), arms)
    bottom = border(*(Part(base, f"{key}5") for key in ("briefs", "waist", "legs")))
    silhouettes = set()
    for prefix in ("", "shifts-", "service-", "backbord-", "briefs-"):
        library = Library(f"underwear-{prefix}{body}")
        for key in library.meshes:
            if key.startswith(("bra", "briefs")):
                silhouettes.add(outline(Part(library, key)))

    for group in range(1, 6):
        path = f"underwear-klint{group}-{body}"
        assert (ASSETS / f"{path}.glb").stat().st_size < 80 * 2**20
        library = Library(path)
        assert base.joints == library.joints and np.array_equal(base.bind, library.bind)
        assert len(library.meshes) == 75
        parts = {}
        for name in library.meshes:
            parts[name] = part = Part(library, name)
            if name.startswith(("bra", "briefs")):
                assert part.texture == "fabrics.png"
                contour = outline(part)
                assert contour and contour not in silhouettes, name
                silhouettes.add(contour)
                attrs = library.meshes[name]["primitives"][0]["attributes"]
                roles = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
                allowed = {0, 1, 2, 3, 4, 12, 13} | ({6} if name in FACED else set())
                assert {0, 2} <= set(roles) <= allowed, name
                assert not np.ptp(roles[part.faces], axis=1).any()
            else:
                part.check_atlas()
            lower_calf = body == "female" and name in ("legs62", "legs66", "legs86")
            shapes(library, name, part, ("fitness-decr",) if lower_calf else ())
        for i in range((group - 1) * 15, group * 15):
            upper = parts[f"bra{i+28}"], parts[f"torso{i+28}"], arms
            assert border(*upper) == top and lower(library, parts, i + 42, i + 42 in LOOSE) == bottom, i
        print(f"PASS {path}", flush=True)


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
