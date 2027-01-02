"""Bake the eight 3:2 prints and the enamel sheet into the client assets."""
from PIL import Image

import emblems
from press import ASSETS
from market import bakery, coffee, gelato, salon
from harbour import catch, optics, surf, velo

RUN = (salon, coffee, gelato, bakery, optics, velo, surf, catch)


def main():
    emblems.bake()
    sheet = Image.new("RGB", (3840, 1280))
    for i, plate in enumerate(RUN):
        sheet.paste(plate().paper(637+i), (i%4*960, i//4*640))
    reduced = sheet.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    reduced.save(ASSETS / "posters.png", optimize=True)


if __name__ == "__main__":
    main()
