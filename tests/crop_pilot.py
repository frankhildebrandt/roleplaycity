"""Render both pipelines in separate resource roots and measure the per-file ZIP download delta."""

import argparse
from io import BytesIO
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets/characters"
GAME = ROOT / "games/linden/character"
BUILD = ROOT / "build"
CLIENT = BUILD / ("roleplaycity.exe" if os.name == "nt" else "roleplaycity")


def archive(files, revision=None):
    buffer = BytesIO()
    with ZipFile(buffer, "w", compression=ZIP_DEFLATED) as output:
        for path in files:
            name = path.relative_to(ROOT).as_posix()
            if revision:
                content = subprocess.check_output(["git", "show", f"{revision}:{name}"], cwd=ROOT)
                output.writestr(name, content)
            else:
                output.write(path, name)
    return len(buffer.getvalue())


def sizes(before, revision):
    """Compare per-file compression, including the native delta when a matching baseline is available."""
    old = list(ASSETS.glob("corvane-crops-*.glb"))
    new = [*ASSETS.glob("block-*.bin"), *ASSETS.glob("notions-*.bin"), GAME / "corvane/patterns.lua"]
    assert len(old) == 10 and len(new) == 19
    original, pilot = archive(old), archive(new)
    print("ZIP bytes, GLBs / blocks + notions + patterns", original, pilot)
    if before:
        def compressed(path):
            with ZipFile(BytesIO(), "w", compression=ZIP_DEFLATED) as output:
                output.write(path, "roleplaycity")
                return output.getinfo("roleplaycity").compress_size

        native = compressed(CLIENT) - compressed(before)
        print("Client delta", native)
        if revision:
            paths = [GAME / (name + ".lua") for name in ("outfit", "tops", "wardrobe", "sheer", "skin_photos")]
            paths.extend([GAME.parent / "avatar.lua", ROOT / "engine/client/init.lua", ROOT / "engine/client/scene.lua"])
            names = [path.relative_to(ROOT).as_posix() for path in paths]
            pattern = (GAME / "corvane/patterns.lua").relative_to(ROOT).as_posix()
            existing = subprocess.check_output(
                ["git", "ls-tree", "-r", "--name-only", revision, "--", *names, pattern], cwd=ROOT, text=True
            ).splitlines()
            delta = archive(paths) - archive([ROOT / name for name in names if name in existing], revision)
            if pattern in existing:
                print("Other Lua delta", delta, "client + Lua delta", native + delta)
            else:
                print("Other Lua delta", delta, "net saving", original - pilot - native - delta)


def render(pilot, reels=False):
    """The executable resolves assets from its own location. A cwd override alone would test the wrong tree."""
    target = BUILD / "crops" / ("pilot" if pilot else "reference")
    target.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=BUILD) as folder:
        root = Path(folder)
        client = root / CLIENT.name
        shutil.copy2(CLIENT, client)
        for name in ("engine", "games", "shaders", "tests", "packages"):
            (root / name).symlink_to(ROOT / name, target_is_directory=True)
        for name in ("assets", "assets/characters"):
            (root / name).mkdir()
            for item in (ROOT / name).iterdir():
                if item == ASSETS or pilot and item.match("corvane-crops-*.glb"):
                    continue
                (root / name / item.name).symlink_to(item, target_is_directory=item.is_dir())
        assert bool(list((root / "assets/characters").glob("corvane-crops-*.glb"))) != pilot
        env = dict(os.environ, RPC_CROP_CACHE=str(root / "cache"))
        if pilot:
            env.pop("RPC_CROP_PILOT", None)
        else:
            env["RPC_CROP_PILOT"] = "0"

        def run(*args):
            subprocess.run([client, "check3d", *map(str, args)], cwd=root, env=env, check=True)

        if reels:
            for cut in range(270, 280):
                run("cloth", "reel", f"top={cut},bottom=60")
        else:
            for cut in range(270, 280):
                for mode in ("normal", "fit"):
                    run("cloth", cut, 60, mode)
            for body in (1, 2):
                run("corvane", "crops", "top", 270, 279, body, "0.35,3.5", "bottom=60",
                    "4.6,1.36" if body == 1 else "4.5,1.27")
        pictures = list((root / "build").glob("*.png"))
        assert len(pictures) == (20 if reels else 42)
        for picture in pictures:
            shutil.copy2(picture, target / picture.name)
    return target


def compare(reference, pilot, reels=False):
    import numpy as np
    from PIL import Image
    from scipy.ndimage import label

    for group in (("stofffilm",) if reels else ("stoff", "corvane")):
        pixels = different = strong = largest = 0
        for path in sorted(reference.glob(group + "-*.png")):
            a, b = (np.array(Image.open(file).convert("RGB"), dtype=np.int16) for file in (path, pilot / path.name))
            delta = abs(a - b).max(axis=2)
            pixels += delta.size
            different += int((delta > 0).sum())
            strong += int((delta > 10).sum())
            regions, _ = label(delta > 10, np.ones((3, 3)))
            largest = max(largest, np.bincount(regions.ravel())[1:].max(initial=0))
        print(group, "pixels / changed / above 10 / largest group", pixels, different, strong, largest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path, help="Unmodified client built with the same options")
    parser.add_argument("--revision", help="Git revision of the baseline client for measuring Lua changes")
    parser.add_argument("--reels", action="store_true")
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    sizes(args.before, args.revision)
    if args.render:
        compare(render(False), render(True))
    if args.reels:
        compare(render(False, True), render(True, True), True)
