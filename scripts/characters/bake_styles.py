"""Bake the hairstyles of the salon."""

from packs import bake, entries
from salon import blowout, braids, crests, crops, curls, updos
from salon.loose import loose
from salon.mesh import Groom
from salon.skull import Skull
from salon.texture import atlas
from source import OUTPUT

SHAPED = blowout.STYLES | braids.STYLES | crops.STYLES | crests.STYLES | curls.STYLES | updos.STYLES


def design(skull, name, number):
    """Cut one hairstyle. All that are not shaped in a special way hang loose."""
    g = Groom(skull, seed=2000 + number)
    if name in SHAPED:
        SHAPED[name](g)
    else:
        loose(g, name)
    return g.bake()


def main():
    atlas(OUTPUT / "strands.png")
    bake("styles", entries("hair_catalog.lua"), Skull, design)


if __name__ == "__main__":
    main()
