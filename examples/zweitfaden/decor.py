"""Printed fabric scraps framed as a small gallery and donated stock awaiting sorting."""

from functools import cache
from PIL import Image, ImageDraw

from identity import text
from materials import CORAL, DENIM, FIR, GOLD, HONEY, INK, IVORY, JADE, MINT, OAK, PAPER, SAND, WALNUT, WINE
from textiles import cloth


@cache
def sampler(cut, colour, ground):
    """Reuse the actual garment print in a stitched frame sized for a fabric remnant."""
    art = Image.new("RGB", (240, 304), IVORY)
    d = ImageDraw.Draw(art)
    d.rounded_rectangle((14, 14, 226, 290), 12, ground)
    d.ellipse((35, 40, 205, 210), PAPER)
    d.line((120, 45, 98, 56, 120, 66, 142, 56, 120, 45), INK, 3)
    d.arc((113, 32, 127, 46), -177, 82, INK, 3)
    mask = Image.new("L", (240, 304))
    outline = [(120, 58), (140, 50), (198, 78), (192, 111), (162, 98), (154, 134)]
    if cut == "kleider":
        outline.extend([(191, 226), (153, 235), (120, 238)])
    else:
        outline[3:5] = [(194, 192), (173, 192), (166, 100)]
        outline.extend([(165, 208), (120, 210)])
    ImageDraw.Draw(mask).polygon(outline+[(240-x, y) for x, y in outline[::-1]], 255)
    print_ = cloth(cut, colour).crop((78, 0, 306, 256)).resize((156, 186))
    art.paste(print_, (42, 51), mask.crop((42, 51, 198, 237)))
    for i in range(30, 210, 9):
        d.line((i, 264, i+4, 264), IVORY, 2)
    return art


def gallery(m):
    """Three small oak frames hang by brass nails, on a single texture atlas."""
    for i, colours in enumerate((("jeans", DENIM, MINT), ("kleider", WINE, GOLD), ("strick", GOLD, JADE))):
        x = (i-1)*.86
        h = .46 + .12*(i % 2)
        m.framed(WALNUT, (x, -.032, h), (.716, .064, .92), sampler(*colours), (.661, .857), .008)
        if m.near:
            m.rail(INK, [(x-.236, -.024, h+.432), (x, -.029, h+.607),
                         (x+.236, -.024, h+.432)], .006, sides=5)
        if m.fine:
            m.disc(GOLD, (x, -.027, h+.607), .018, .017, "+y", 16)
            for s in (-1, 1):
                m.box(HONEY, (x+s*.339, -.065, h), (.013, .011, .876), .003)
                m.box(HONEY, (x, -.065, h+s*.444), (.689, .011, .012), .003)


def donations(m, labels=("MÄNTEL", "JEANS", "SPENDEN")):
    """Two taped boxes under a half-packed donation, with folded knitwear peeking out."""
    m.solid("cartons", (0, 0, .48), (1.22, .72, .96))
    for (x, z, yaw), label in zip(((-.303, 0, 3), (.303, 0, -4), (.12, .377, 9)), labels):
        with m.frame((x, 0, z), yaw):
            m.box(HONEY if z else SAND, (0, 0, .188), (.576, .555, .376), .009)
            if not m.near:
                continue
            if z:
                m.box(WALNUT, (0, 0, .379), (.56, .533, .011))
                for i, paint in enumerate((WINE, JADE, PAPER, CORAL)):
                    m.box(paint, (0, 0, .384+.052*i), (.435, .356, .053), .014, (0, 0, i*4-7))
                for s in (-1, 1):
                    m.box(HONEY, (s*.324, 0, .444), (.012, .54, .165), turn=(0, s*27, 0))
            else:
                m.box(OAK, (0, 0, .377), (.104, .555, .005))
                m.box(OAK, (0, -.278, .319), (.104, .006, .116))
            if m.fine:
                art = Image.new("RGB", (192, 64), IVORY)
                d = ImageDraw.Draw(art)
                text(d, 96, 27, label, 31, INK)
                d.line((17, 52, 175, 52), CORAL, 4)
                m.panel(art, (0, -.28, .171), .338, .114)
