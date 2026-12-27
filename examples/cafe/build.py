"""Rebuild one café asset or the complete set from the repository root."""

import argparse
import json
import subprocess
import sys
from pathlib import Path

import greenware
from rezepte import BY_ID

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def green(name, work):
    greenware.build(str(HERE / "cafe.gw.py"), params={"objekt": name}, out=str(work / name), pictures=False)
    directory = work / name / "cafe"
    doc = json.loads((directory / "cafe.gw.json").read_bytes())
    return [directory / level["file"] for level in doc["levels"]], doc["gameplay"].get("collision", [])


def marmor(name, work):
    directory = work / name
    directory.mkdir(exist_ok=True)
    target = directory / f"{name}.glb"
    command = [
        "marmor",
        "eval",
        "--strict",
        "--scene",
        "--json",
        "--out",
        str(target),
        str(HERE / f"{name}.marmor"),
    ]
    with (directory / "report.json").open("w") as report:
        subprocess.run(command, check=True, stdout=report)
    return [target], []


def main():
    sys.path.insert(0, str(ROOT / "scripts"))
    from backen import assemble
    from objects.import_asset import import_asset

    builders = dict.fromkeys(BY_ID, green)
    builders.update({file.stem: marmor for file in HERE.glob("*.marmor")})
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", help="Asset IDs, defaults to all café assets")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    parser.add_argument("--work", type=Path, default=ROOT / "build/cafe")
    args = parser.parse_args()
    unknown = set(args.models) - builders.keys()
    if unknown:
        parser.error("Unknown assets: " + ", ".join(sorted(unknown)))
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.models or sorted(builders):
        files, boxes = builders[name](name, args.work)
        source = args.work / f"{name}.glb"
        source.write_bytes(assemble(files, boxes))
        asset = import_asset(source, name, args.output)
        triangles = " / ".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:20} {len(asset.model) / 1024:7.1f} KiB   {triangles}", flush=True)


if __name__ == "__main__":
    main()
