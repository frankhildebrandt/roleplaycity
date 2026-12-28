"""Pack 128 repeating fabrics, four trim masks and 32 placed prints without shared mip texels."""

import argparse
from functools import lru_cache
from math import cos, tau
from pathlib import Path

from PIL import Image, ImageChops

import batik
import broderie
import club
import coast
import crochet
import denim
import dock
import embroidery
import flora
import flowers
import garden
import goth
import graphic
import island
import lace
import loom
import night
import street
import stripes
import swatches
import tailoring
import traders
import weaves
import wildlife


OUTPUT = Path(__file__).resolve().parents[3] / "assets/characters/fabrics.png"
ORIGINAL = (
    (weaves.plain, 64, 64, 128),
    (weaves.pinstripe, 192, 64, 128),
    (weaves.herringbone, 64, 192, 128),
    (weaves.chalk, 192, 192, 128),
    (weaves.racing, 896, 128, 256),
    (weaves.sailor, 320, 64, 128),
    (weaves.dots, 448, 64, 128),
    (weaves.gingham, 320, 192, 128),
    (weaves.tartan, 128, 384, 256),
    (flowers.meadow, 384, 384, 256),
    (flowers.vines, 640, 384, 256),
    (lace.allover, 768, 768, 512),
    (goth.web, 128, 640, 256),
    (goth.bats, 384, 640, 256),
    (goth.lancets, 128, 896, 256),
    (goth.moons, 384, 896, 256),
    (weaves.band, 448, 192, 128),
    (weaves.stitches, 576, 64, 128),
    (lace.border, 896, 384, 256),
    (weaves.shell, 704, 64, 128),
)
DETAIL = embroidery.DESIGNS + garden.DESIGNS + wildlife.DESIGNS
SIMPLE = tailoring.DESIGNS + coast.DESIGNS + graphic.DESIGNS
LEGACY = (embroidery.DESIGNS + tailoring.DESIGNS + garden.DESIGNS + coast.DESIGNS
          + wildlife.DESIGNS + graphic.DESIGNS)


def legacy_slot(draw):
    """Keep 256 px for foliage, animal markings and lace. The rest need 128 px."""
    if draw in DETAIL:
        row, col = divmod(DETAIL.index(draw), 4)
        return draw, 1152+col*256, 128+row*256, 256
    row, col = divmod(SIMPLE.index(draw), 16)
    return draw, 64+col*128, 1088+row*128, 128


def row(designs, top, side=256):
    """Keep every square aligned with the texel it occupies in its last independent mip."""
    columns = 2048//side
    return tuple((draw, (i%columns)*side + side//2, top + (i//columns)*side + side//2, side)
                 for i, draw in enumerate(designs))


MOTIFS = row(dock.DESIGNS + club.DESIGNS + night.DESIGNS + traders.DESIGNS + island.DESIGNS, 1280)
TILES = (ORIGINAL[:16] + tuple(map(legacy_slot, LEGACY))
         + row(crochet.DESIGNS + denim.DESIGNS, 2304)
         + row(loom.DESIGNS, 3840, 128)
         + row(broderie.DESIGNS + flora.DESIGNS, 2816)
         + row(stripes.DESIGNS, 3968, 128)
         + row(batik.DESIGNS + street.DESIGNS, 3328)
         + ORIGINAL[16:])
HALF_REPEAT = (weaves.pinstripe, weaves.herringbone, weaves.chalk, weaves.sailor, weaves.dots, weaves.gingham)


@lru_cache(maxsize=3)
def threads(side):
    """Interlock warp and weft without a separate noise texture or a shader loop."""
    repeat = side*3//4
    step = tau/repeat
    relief = Image.new("L", (side, side))
    relief.putdata([round(128 + 9*cos(tau*(5*x+3*y)/16) + 6*cos(tau*(3*y-x)/8)
                          + 1.6*cos(step*(3*x+4*y)) + 1.4*cos(step*(2*x-3*y)))
                    for y in range(side) for x in range(side)])
    return relief


def atlas():
    """Keep the original thread density on short repeats and save the largest square for lace."""
    result = Image.new("RGB", (2048, 4096))
    for pattern, (draw, x, y, side) in enumerate(TILES, 1):
        tile = draw().padded(side, draw in HALF_REPEAT)
        if pattern not in swatches.FLOWERS and draw != weaves.shell:
            r, g, b = tile.split()
            tile = Image.merge("RGB", (r, g, ImageChops.add(b, threads(side), offset=-128)))
        result.paste(tile, (x - side//2, y - side//2))
    for draw, x, y, side in MOTIFS:
        result.paste(draw().padded(side), (x - side//2, y - side//2))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    texture = atlas()
    texture.save(args.output, optimize=True)
    swatches.samples(texture, TILES, MOTIFS).save(args.output.with_name("swatches.png"), optimize=True)
