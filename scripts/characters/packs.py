"""Bake drawn hair into small glTF libraries, which the game loads one by one."""

from concurrent.futures import ProcessPoolExecutor
from functools import partial
from itertools import product
import re

import numpy as np

from gltf import Wardrobe
from source import OUTPUT, ROOT

# The Lua catalogues count in the same way.
SIZE = 20


def entries(catalogue):
    """Return the saved id and the mesh name of every entry of a Lua catalogue that is drawn here."""
    text = (ROOT / "games/linden/character" / catalogue).read_text(encoding="utf-8")
    names = re.findall(r'\{"[^"]+", \d+, \d+(?:, (?:"([a-z]+)"|nil))?(?:, \d)?\}', text)
    drawn = [(i, name) for i, name in enumerate(names, 1) if name]
    if len({name for _, name in drawn}) != len(drawn):
        raise ValueError(f"Every entry of {catalogue} needs its own mesh name")
    return drawn


def coarse(values, bits):
    """Round to fractions of a power of two. Nobody sees the difference, but the download packs much better."""
    return np.round(np.asarray(values) * 2 ** bits) / 2 ** bits


def compact(hair):
    """Keep positions to a sixtieth of a millimetre and directions to a tenth of a degree."""
    mesh = hair.mesh
    mesh.normals, mesh.uv, mesh.secondary = coarse(mesh.normals, 9), coarse(mesh.uv, 14), coarse(mesh.secondary, 12)
    hair.positions, hair.flow = coarse(hair.positions, 16), coarse(hair.flow, 9)
    hair.targets = {name: coarse(delta, 16) for name, delta in hair.targets.items()}
    return hair


def library(prefix, drawn, model, design, body, start):
    """Bake one library. Every process measures the body itself, so all of them can run at once."""
    head = model(body)
    pack = Wardrobe(head.joints)
    pack.document["asset"]["copyright"] = "RoleplayCity, rig CC0 MakeHuman"
    for number, name in drawn[start:start + SIZE]:
        hair = compact(design(head, name, number))
        pack.part(name, hair.mesh, hair.positions, hair.weights, "strands.png", targets=hair.targets, colors=hair.flow)
    path = OUTPUT / f"{prefix}-{body}-{1 + start // SIZE}.glb"
    pack.save(path)
    return path


def bake(prefix, drawn, model, design):
    """Bake all entries for both bodies. The model measures a body and the design draws one entry on it."""
    jobs = product(("male", "female"), range(0, len(drawn), SIZE))
    with ProcessPoolExecutor() as pool:
        for path in pool.map(partial(library, prefix, drawn, model, design), *zip(*jobs)):
            print(path.name, path.stat().st_size, flush=True)
