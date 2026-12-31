"""Rebuild all Kuttermond models or only the specified kneipe_* IDs."""

import argparse
import json
import os
from pathlib import Path
import subprocess
import sys

from bar_finish import BAR, coated
from model import Model
from patina import opener_finish
from recipes import RECIPES
from surfaces import Atlas

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def prepare(work, name):
    models = [Model(i) for i in range(3)]
    for model in models:
        RECIPES[name](model)
    if name in BAR:
        atlas, finish = coated(models)
        finish.save(work / f"{name}_orm.png")
    else:
        atlas = Atlas(models)
    atlas.image.save(work / f"{name}.png")
    if name == "kneipe_flaschenoeffner":
        opener_finish(atlas).save(work / f"{name}_orm.png")
    source = {"lod": [m.mesh(atlas) for m in models], "boxes": models[0].boxes}
    (work / f"{name}.json").write_text(json.dumps(source, separators=(",", ":"), allow_nan=False))


def main():
    sys.path.insert(0, str(ROOT / "scripts"))
    from objects.import_asset import import_asset

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", help="e.g. kneipe_barhocker")
    parser.add_argument("--blender", default=os.environ.get("BLENDER", "blender"))
    parser.add_argument("--work", type=Path, default=ROOT / "build/kneipe")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    names = args.models or list(RECIPES)
    for name in names:
        if name not in RECIPES:
            parser.error(f"Unknown model: {name}")
    work = args.work.resolve()
    raw = work / "raw"
    env = os.environ.copy()
    for key, path in (("XDG_CACHE_HOME", "cache"), ("TMPDIR", "tmp"), ("BLENDER_USER_CONFIG", "config")):
        (work / path).mkdir(parents=True, exist_ok=True)
        env[key] = str(work / path)
    raw.mkdir(exist_ok=True)
    for name in names:
        prepare(raw, name)
    subprocess.run([args.blender, "--background", "--factory-startup", "--threads", "3",
                    "--python-exit-code", "1", "--python", str(HERE / "export.py"), "--",
                    str(raw), *names], env=env, check=True)
    for name in names:
        asset = import_asset(raw / f"{name}.glb", name, args.output)
        counts = " / ".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:28} {len(asset.model)/1024:7.1f} KiB   {counts}")


if __name__ == "__main__":
    main()
