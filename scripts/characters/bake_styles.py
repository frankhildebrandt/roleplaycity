"""Bake the salon catalogue into small, independently loaded skinned glTF libraries."""

import re

import numpy as np

from gltf import Wardrobe
from salon.barber import barber
from salon.braids import braided
from salon.curls import curled
from salon.fit import Head
from salon.loose import CUTS, loose
from salon.mesh import Groom
from salon.texture import atlas
from salon.updos import tied
from source import OUTPUT, ROOT

PACK_SIZE = 20


def catalogue():
    text = (ROOT / "games/linden/character/hair_catalog.lua").read_text(encoding="utf-8")
    keys = re.findall(r'\{"[^"]+", \d+, \d+, "([a-z]+)"\}', text)
    if len(keys) != 60 or len(set(keys)) != len(keys):
        raise ValueError("Check hairstyle IDs and unique mesh names")
    return keys


def design(style, sequence):
    g = Groom(seed=2000 + sequence)
    if style in {"curlyfade", "puff", "puffs", "afro", "spiral", "curls"}:
        curled(g, style)
    elif style in {"crown", "rows", "twists", "box", "braidbob", "twinbraids", "sidebraid"}:
        braided(g, style)
    elif style in {"highpony", "lowpony", "ponies", "bubble", "bantu", "highbun", "halfbun",
                   "chignon", "messybun", "topknot", "buns", "roll"}:
        tied(g, style)
    elif style in CUTS:
        loose(g, style)
    else:
        barber(g, style)
    return g.bake()


def pack_styles(head, body, section, styles):
    pack = Wardrobe(head.joints)
    pack.document["asset"]["copyright"] = "RoleplayCity, rig CC0 MakeHuman"
    for name, (mesh, points, flow) in styles.items():
        positions, offsets = head.project(points)
        assert np.isfinite(positions).all() and np.isfinite(flow).all()
        pack.part(name, mesh, positions, head.weights(points), "strands.png",
                  targets=offsets, colors=flow*.5+.5)
    path = OUTPUT / f"styles-{body}-{section}.glb"
    pack.save(path)
    print(path.name, path.stat().st_size, flush=True)


def main():
    atlas(OUTPUT / "strands.png")
    heads = {body: Head(body) for body in ("male", "female")}
    names = catalogue()
    for start in range(0, len(names), PACK_SIZE):
        styles = {}
        for i, name in enumerate(names[start:start + PACK_SIZE], start + 12):
            styles[name] = design(name, i)
            print(i, name, len(styles[name][1]), flush=True)
        for body, head in heads.items():
            pack_styles(head, body, 1 + start // PACK_SIZE, styles)


if __name__ == "__main__":
    main()
