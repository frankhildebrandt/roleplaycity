"""Bake belt libraries from the shipped character, trouser and waist meshes."""

import argparse
from pathlib import Path
import sys
from types import SimpleNamespace

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from belts import atelier, hakenort, hardware, leather, quarter, vintage, webbing
from belts.pattern import Belt
from belts.waist import Clothing, MORPHS, Waist, share_morphs
from bottoms.sewing import under_shirt
from dresses.pack import compact
from gltf import Wardrobe, normals
from kaizeug import belts as kaizeug
from kaizeug.waists import fittings
from source import OUTPUT

CUTS = (
    leather.bridle, leather.fine, leather.double_pin, leather.western, leather.braid, leather.roller,
    hardware.grommets, hardware.studs, hardware.twins, hardware.chain,
    webbing.canvas, webbing.sprint, webbing.service, webbing.utility, webbing.running,
    atelier.sash, atelier.cords, atelier.deco, atelier.lace, atelier.moon,
)


def mount(pattern, local, rows, adjustments):
    """Keep the dimensions of each link and dial and follow the lower strap edge as the legs bend."""
    if not pattern.hardware:
        return
    bounds = np.cumsum([0] + [len(patch) for _, patch, _ in pattern.patches])
    arc = pattern.edges[0]
    strap = rows[len(arc):2 * len(arc), 15:]
    for first, last, recess in pattern.hardware:
        span = slice(bounds[first], bounds[last])
        points = rows[span, :3]
        center = points.mean(axis=0)
        offset = (local[span] - local[span].mean(axis=0)) / 1000
        u, _, vt = np.linalg.svd(offset.T @ (points - center))
        rotation = u @ vt
        points[:] = center + offset @ rotation
        x = local[span, 0].mean()
        i = arc.searchsorted(x)
        t = (x - arc[i - 1]) / (arc[i] - arc[i - 1])
        rows[span, 15:] = strap[i - 1] + t * (strap[i] - strap[i - 1])
        for values in (rows[:, 3:15], *adjustments.values()):
            values[span] = values[span].mean(axis=0)
        if recess:
            for key in ("underTop", "underShirt", "stowTools"):
                if key in adjustments:
                    adjustments[key][span] -= rotation[2] * (recess / 1000)


def export(library, name, pattern, local, rows, adjustments):
    """Use one opaque draw per belt, with separate strap and buckle dyes on surface 18."""
    if name in ("belt32", "beltClassic32"):
        adjustments["stowTools"] = np.zeros_like(local)
    mount(pattern, local, rows, adjustments)
    faces, roles = [], []
    start = 0
    for role, patch, indices in pattern.patches:
        faces.append(start + indices[:, ::-1])
        roles.append(np.full(len(patch), role))
        start += len(patch)
    faces = np.vstack(faces)
    points, weights = rows[:, :3], rows[:, 15:]
    deltas = {key: rows[:, i * 3:i * 3 + 3] for i, key in enumerate(MORPHS, 1)}
    deltas.update(adjustments)
    mesh = SimpleNamespace(triangles=np.stack((faces, faces), axis=2), normals=normals(points, faces),
                           uv=local[:, :2] / 1000, secondary=np.c_[np.concatenate(roles), np.zeros(start)])
    library.part(name, mesh, points, weights, "fabrics.png", targets=deltas, visible=False)
    library.document["materials"][-1]["alphaMode"] = "OPAQUE"


PACKS = {
    "belts": (2, CUTS), "belts-quarter": (22, quarter.CUTS),
    "belts-vintage": (27, vintage.CUTS), "belts-hakenort": (29, hakenort.CUTS),
    "belts-kaizeug": (31, kaizeug.CUTS),
}


def bake(body, output, prefix="belts"):
    """Keep the original waist library independently reproducible."""
    first, cuts = PACKS[prefix]
    base = Clothing(body)
    skin = Clothing("underwear-" + body)
    hip = base.joints["pelvis"][1][1]
    library = Wardrobe(base.joints)
    library.document["asset"]["copyright"] = "RoleplayCity, rig and waist measurements CC0 MakeHuman"
    classic = {name: Waist(hip, base.cloth("trousers" + str(cut)), skin.cloth(name))
               for name, cut in (("waistDenim", 2), ("waistJeans", 1), ("waistSuit", 3), ("waistWork", 7))}
    share_morphs(classic)
    bottoms = Clothing("bottoms-" + body)
    block = bottoms.cloth("bottom7")
    cargo = bottoms.cloth("bottom14")
    hem = cargo.reshape(-1, cargo.shape[-1])[cargo[:, :, 1].argmax(), :3]
    modern = Waist(hip, cargo, block)
    baggy = Waist(hip, bottoms.cloth("bottom12"), block)
    cycle = Waist(hip, block)
    modern.ease_fasteners(cycle)
    baggy.ease_fasteners(cycle)
    waists = fittings(body, hip, block, cycle) if prefix == "belts-kaizeug" else {}
    for number, design in enumerate(cuts, first):
        pattern = Belt()
        design(pattern)
        local = np.vstack([patch[1] for patch in pattern.patches])
        rows = modern.fit(local, 36, pattern.edges)
        low = baggy.fit(local, 23, pattern.edges)[:, :3]
        raised = cycle.fit(local, 49, pattern.edges)[:, :3]
        if prefix != "belts" and body == "male":
            raised += 0.0007 * cycle.radial(local[:, 0])
        tuck = under_shirt(np.vstack((hem, rows[:, :3])), [0], hip)[1:]
        adjustments = {
            "lowRise": low - rows[:, :3], "highRise": raised - rows[:, :3], "underShirt": tuck,
            "underTop": modern.under_top(local),
        }
        for key, (waist, rise) in waists.items():
            adjustments[key] = waist.fit(local, rise, pattern.edges)[:, :3] - rows[:, :3]
        export(library, f"belt{number}", pattern, local, rows, adjustments)
        rows = classic["waistDenim"].fit(local, 19, pattern.edges)
        widths = {name: waist.fit(local, 19, pattern.edges)[:, :3] - rows[:, :3]
                  for name, waist in classic.items() if name != "waistDenim"}
        widths["underTop"] = classic["waistDenim"].under_top(local, classic=True)
        export(library, f"beltClassic{number}", pattern, local, rows, widths)
        print(f"{body} {number:2}  {design.__name__:16} {len(local):4} vertices")
    compact(library)
    path = output / f"{prefix}-{body}.glb"
    library.save(path)
    print(f"{path}  {len(cuts)} cuts, {path.stat().st_size / 2**20:.2f} MiB")
    return path.stat().st_size


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    pack = parser.add_mutually_exclusive_group()
    pack.add_argument("--quarter", dest="pack", action="store_const", const="belts-quarter",
                      help="Bake only the separate library for cuts 22–26.")
    pack.add_argument("--vintage", dest="pack", action="store_const", const="belts-vintage",
                      help="Bake the button chains and pocket watch, cuts 27–28.")
    pack.add_argument("--hakenort", dest="pack", action="store_const", const="belts-hakenort",
                      help="Bake the radio and climbing belts, cuts 29–30.")
    pack.add_argument("--kaizeug", dest="pack", action="store_const", const="belts-kaizeug",
                      help="Bake the cummerbund and barber's holster, cuts 31–32.")
    parser.set_defaults(pack="belts")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    total = sum(bake(body, args.output, args.pack) for body in ("male", "female"))
    assert total < 8 * 2**20, total
