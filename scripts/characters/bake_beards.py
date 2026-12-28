"""Bake the beards of the barber. They use the strand atlas of the salon."""

from barber import long, moustaches, trimmed
from barber.face import Face
from barber.trim import Barber
from packs import bake, entries

SHAPED = moustaches.STYLES | trimmed.STYLES | long.STYLES


def design(face, name, number):
    """Trim one beard."""
    g = Barber(face, seed=7000 + number)
    SHAPED[name](g)
    return g.bake()


def main():
    bake("beards", entries("beard_catalog.lua"), Face, design)


if __name__ == "__main__":
    main()
