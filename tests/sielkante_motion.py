"""Apply the engine's Kaje pose stream to both Sielkante libraries."""

from pathlib import Path
import sys

from kaje_motion import flex, motions
from wardrobe_assets import Library


def shoe(name):
    """Use bare feet in water and the engine's actual sole heights for land outfits."""
    if name.startswith("swimBottom"):
        return 1
    if name.startswith("overShorts"):
        return 160
    cut = int(name.removeprefix("bottom"))
    if 85 <= cut <= 90:
        return 159 if cut in (85, 86, 90) else 158
    return 161 if cut in (77, 78, 79, 80, 93) else 164


def check(game):
    """Exercise waist fits separately, retaining the exact leg weights below the short hems."""
    bones, poses = motions(game)
    checks = 0
    for i, body in enumerate(("male", "female"), 1):
        for family in ("bottoms", "swimwear"):
            lib = Library(f"{family}-sielkante-{body}")
            for name in lib.meshes:
                rows = poses[(poses[:, 0] == i) & (poses[:, 1] == shoe(name)), 2:]
                assert len(rows) >= 377
                frames = rows.reshape(len(rows), -1, 3)
                for target in (None,) if "Legs" in name else ("backEase", "underShirt"):
                    flex(lib, name, bones, frames, target)
                    checks += len(rows)
            print(f"PASS {body} {family} | {len(lib.meshes)} meshes")
    print(f"PASS sielkante | {checks} skinned mesh poses, both rigs, both waistband fits")


if __name__ == "__main__":
    check(Path(sys.argv[1]).resolve())
