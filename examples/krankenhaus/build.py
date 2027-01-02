"""Generate all clinic sources, or just the asset IDs passed on the command line."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

import english
import greenery
import prints
import signs
import surfaces

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.import_asset import import_asset


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", help="IDs with or without the krankenhaus_ prefix")
    parser.add_argument("--blender", default=os.environ.get("BLENDER", "blender"))
    parser.add_argument("--work", type=Path, default=ROOT / "build/krankenhaus")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--blends", type=Path, help="Also copy packed editor sources into this directory")
    args = parser.parse_args()
    blender = Path(shutil.which(args.blender) or args.blender).resolve(strict=True)
    work = args.work.resolve()
    textures = work / "textures"
    textures.mkdir(parents=True, exist_ok=True)
    for recipe in (surfaces, signs, prints, english, greenery):
        recipe.generate(textures)
    cache = work / "cache"
    cache.mkdir(exist_ok=True)
    subprocess.run([blender, "--background", "--factory-startup", "--threads", "4",
                    "--python-exit-code", "1", "--python", str(HERE / "export.py"), "--",
                    str(work), *args.models], cwd=work, check=True,
                   env=dict(os.environ, XDG_CACHE_HOME=str(cache), BLENDER_USER_RESOURCES=str(cache),
                            TMPDIR=str(cache), PYTHONDONTWRITEBYTECODE="1"))
    for name in (work / "models.txt").read_text().splitlines():
        asset = import_asset(work / f"{name}.glb", name, args.output)
        counts = [lod["triangles"] for lod in asset.levels]
        assert len(counts) == 3 and counts[0] > counts[1] > counts[2] > 0, (name, counts)
        assert asset.textures, name
        if args.blends:
            args.blends.mkdir(parents=True, exist_ok=True)
            shutil.copy2(work / f"{name}.blend", args.blends)
        print(f"{name:36} {len(asset.model)/1024:7.1f} KiB   {str(counts):20} "
              f"{len(asset.colliders)} COL   {asset.textures} PNG")


if __name__ == "__main__":
    main()
