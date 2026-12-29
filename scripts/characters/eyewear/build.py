"""Bake the shared Lindenholm eyewear rig from the two shipped adult skeletons."""

import argparse
from itertools import chain
from pathlib import Path
import sys
from types import SimpleNamespace

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from eyewear import finishes
from eyewear.editions import editions
from eyewear.front import Front
from eyewear.profiles import CLEAR, SUN
from eyewear.salzgold import salzgold
from eyewear.shops import collection
from eyewear.temples import temples
from eyewear.territories import territories
from garments import Library
from gltf import Wardrobe, normals
from salon.skull import Skull
from source import OUTPUT

TEXTURE = "eyewear-finishes.png"


def fitted(points, spread):
    """Blend each temple's spread into the shared six-millimetre adjustment at the hinge."""
    x, y, z = points.T
    side = np.sign(x)
    front = np.clip((z-76)/64, 0, 1)
    ear = np.clip((132-z)/72, 0, 1)
    pad = np.clip((164-z)/5, 0, 1) * np.clip((16-abs(x))/6, 0, 1)
    nasal = np.clip((54-abs(x))/32, 0, 1)
    reach = (.24 + .76*nasal) * front
    width = np.clip((abs(x)-19)/56, 0, 1)
    rest = np.column_stack((x, 1700+y-18.5*ear, -z))
    zero = np.zeros_like(y)
    delta = {
        "eyewearShort": np.column_stack((-.015*x, -112-.04*y, 7+4*front-1.6*pad)),
        "eyewearInset": np.column_stack((-2.5*side*width, zero, 6.4*front+5*pad-6*ear)),
        "eyewearWide": np.column_stack((side*width*(spread+(6-spread)*front), zero, zero)),
        "eyewearReach": np.column_stack((zero, zero, -6*reach)),
        "eyewearEar": np.column_stack((zero, 20*ear, zero)),
    }
    return rest / 1000, {name: change / 1000 for name, change in delta.items()}


def emit(rig, joints, name, part, spread):
    points, faces, uv = part.pair()
    positions, targets = fitted(points, spread)
    weights = np.zeros((len(points), len(joints)))
    weights[:, list(joints).index("head")] = 1
    faces = faces[:, ::-1]
    mesh = SimpleNamespace(uv=uv, triangles=np.stack((faces, faces), -1), normals=normals(positions, faces))
    rig.part(name, mesh, positions, weights, TEXTURE, targets=targets)


def pack(rig):
    """Share the head influence and the 0..n-1 indices of full-length morphs as prefixes."""
    doc = rig.document
    sizes = []

    def share(views):
        longest = max(views, key=lambda view: view["byteLength"])
        start = longest["byteOffset"]
        for view in views:
            offset, length = view["byteOffset"], view["byteLength"]
            assert rig.binary[offset:offset+length] == rig.binary[start:start+length]
            sizes.append((view, length))
            view["byteOffset"], view["byteLength"] = start, longest["byteLength"]

    for key in ("JOINTS_0", "WEIGHTS_0"):
        indices = [m["primitives"][0]["attributes"][key] for m in doc["meshes"]]
        share([doc["bufferViews"][doc["accessors"][i]["bufferView"]] for i in indices])
    share([doc["bufferViews"][a["sparse"]["indices"]["bufferView"]] for a in doc["accessors"]
           if "sparse" in a and a["sparse"]["count"] == a["count"]])
    compact(rig)
    for view, length in sizes:
        view["byteLength"] = length


def bake(directory):
    joints = Skull.skeleton(Library(OUTPUT / "male.glb"))
    assert list(joints) == list(Skull.skeleton(Library(OUTPUT / "female.glb")))
    rig = Wardrobe(joints)
    rig.document["asset"]["copyright"] = "RoleplayCity, rig CC0 MakeHuman"
    directory.mkdir(parents=True, exist_ok=True)
    finishes.bake(directory / TEXTURE)
    original = (Front(index, cut) for index, cut in enumerate(CLEAR + SUN, 2))
    for front in chain(original, editions(), collection(), territories(), salzgold()):
        index = front.number
        front.build()
        temples(front)
        emit(rig, joints, f"eyewearFrame{index}", front.frame, front.temple_spread)
        emit(rig, joints, f"eyewearLens{index}", front.lens, front.temple_spread)
    pack(rig)
    path = directory / "eyewear-catalog.glb"
    rig.save(path)
    print(f"{path}  {len(rig.document['meshes'])} parts, {path.stat().st_size/2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    bake(parser.parse_args().output)
