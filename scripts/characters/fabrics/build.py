"""Pack 64 repeating fabrics, four trim masks and 24 placed prints without shared mip texels."""

import argparse
from functools import lru_cache
from math import cos, tau
from pathlib import Path

from PIL import Image, ImageChops

import club
import coast
import dock
import embroidery
import flowers
import garden
import goth
import graphic
import lace
import night
import swatches
import tailoring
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
BOTANICAL = (flowers.meadow, flowers.vines) + garden.DESIGNS
NEW = (embroidery.DESIGNS + tailoring.DESIGNS + garden.DESIGNS + coast.DESIGNS
       + wildlife.DESIGNS + graphic.DESIGNS)


def layout(draw):
    """Keep 256 px for foliage, animal markings and lace. The rest need 128 px."""
    if draw in DETAIL:
        row, col = divmod(DETAIL.index(draw), 4)
        return draw, 1152+col*256, 128+row*256, 256
    row, col = divmod(SIMPLE.index(draw), 16)
    return draw, 64+col*128, 1088+row*128, 128


MOTIFS = tuple((draw, 128+256*(i%8), 1408+256*(i//8), 256)
               for i, draw in enumerate(dock.DESIGNS + club.DESIGNS + night.DESIGNS))
TILES = ORIGINAL[:16] + tuple(map(layout, NEW)) + ORIGINAL[16:]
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
    result = Image.new("RGB", (2048, 2048))
    for draw, x, y, side in TILES:
        tile = draw().padded(side, draw in HALF_REPEAT)
        if draw not in BOTANICAL + (weaves.shell,):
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
