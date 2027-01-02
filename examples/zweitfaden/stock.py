"""The sliding cabinet carries all of its contents and has one continuous solid back."""

from PIL import Image, ImageDraw

from identity import text
from textiles import swatch
from materials import CLOTH, COAL, CORAL, FIR, GOLD, HONEY, INK, IVORY, JADE, MINT, OAK, PAPER, SAND, WALNUT, WINE


def carton(m, x, z, label, colour):
    m.box(colour, (x, 0, z+.155), (.456, .365, .31), .01)
    m.box(SAND, (x, 0, z+.309), (.477, .383, .049), .006)
    if m.fine:
        art = Image.new("RGB", (160, 48), IVORY)
        text(ImageDraw.Draw(art), 80, 24, label, 25, INK)
        m.panel(art, (x, -.184, z+.121), .263, .087)
        m.box(WALNUT, (x, -.184, z+.224), (.119, .006, .029), .002)


LABELS = ("WOLLE", "GARNE", "RESTE", "BÄNDER", "LEINEN", "KNÖPFE", "MUSTER", "FUTTER", "ZIPPER")


def shelf(m, labels=LABELS):
    """Leave no sightline through the shelf, even at floor level or above the top carton."""
    m.solid("cabinet", (0, 0, 1.17), (1.71, .46, 2.34))
    m.box(WALNUT, (0, .211, 1.17), (1.71, .038, 2.34))
    for side in (-1, 1):
        m.box(FIR, (side*.818, -.019, 1.17), (.074, .422, 2.34))
        if m.near:
            m.box(GOLD, (side*.818, -.236, 1.165), (.02, .014, .372))
            m.box(INK, (side*.705, .231, 1.139), (.068, .014, .362))
            m.box(GOLD, (side*.705, .248, 1.139), (.024, .023, .294))
    m.box(FIR, (0, -.018, .056), (1.568, .42, .112))
    for row in range(6):
        z = .111+row*.438
        m.box(HONEY, (0, -.018, z), (1.572, .424, .056))
        if row == 5:
            break
        if not m.near:
            m.box(MINT if row % 2 else OAK, (0, -.015, z+.174), (1.45, .377, .273))
        else:
            for i, x in enumerate((-.512, 0, .512)):
                if row % 2 == 0:
                    k = row//2*3+i
                    carton(m, x, z+.028, labels[k], (OAK, JADE, WINE, FIR)[k % 4])
                else:
                    for j in range(3+(i+row) % 2):
                        m.box(CLOTH[(i*3+j+row) % 10], (x, 0, z+.069+j*.082),
                              (.43, .334, .081), .009, (0, 0, (i-j)*3))


def machine(m):
    """A treadle-era sewing machine on its oak base, ready for a repair."""
    m.slab(WALNUT, (0, 0, .035), (.672, .351, .07), .047)
    m.slab(INK, (0, 0, .077), (.564, .261, .031), .043)
    m.box(COAL, (.193, 0, .25), (.119, .147, .34), .029)
    m.box(COAL, (-.009, 0, .391), (.492, .121, .122), .036)
    m.box(COAL, (-.205, 0, .313), (.103, .126, .163), .033)
    m.disc(COAL, (.284, 0, .36), .126, .045, "+x", 32 if m.fine else 20)
    if not m.near:
        return
    m.disc(GOLD, (-.207, 0, .178), .008, .131, sides=8)
    m.box(PAPER, (-.209, -.018, .11), (.106, .105, .011))
    m.box(GOLD, (-.016, -.062, .36), (.326, .013, .011))
    m.disc(GOLD, (.309, 0, .36), .089, .01, "+x", 18)
    m.disc(INK, (.317, 0, .36), .063, .011, "+x", 18)
    m.disc(GOLD, (.328, -.034, .36), .017, .035, "+x", 8)
    m.disc(CORAL, (.087, 0, .502), .037, .103, sides=10)
    if m.fine:
        m.rail(PAPER, [(.087, 0, .542), (-.183, -.017, .464), (-.229, -.062, .337),
                       (-.207, -.044, .24), (-.207, 0, .105)], .002, sides=5)
        for i in range(-2, 3):
            m.disc(GOLD, (i*.045, -.064, .409), .016 if i == 0 else .009, .008, "+y", 8)
        with m.frame((-.166, -.037, .102), -7):
            scrap = m.box(IVORY, (0, 0, 0), (.259, .239, .011), .004)
            m.top(scrap, swatch("jeans", JADE))
        m.box(GOLD, (-.207, -.034, .119), (.034, .068, .007), .003)
        for z in (.454, .553):
            m.disc(HONEY, (.087, 0, z), .043, .009, sides=16)
        m.disc(GOLD, (.087, 0, .561), .012, .018, sides=12)


def leather():
    """Sun-faded leather with two rows of saddle stitching."""
    image = Image.new("RGB", (192, 96), OAK)
    d = ImageDraw.Draw(image)
    for i in range(420):
        x, y = (i*37) % 192, (i*i+17*i) % 97
        d.line((x, y, x+2, y), "#b77447" if i%2 else "#9e5e3a")
    d.rounded_rectangle((2, 2, 189, 93), 6, outline=WALNUT, width=2)
    for x in range(8, 185, 5):
        for y in (6, 89):
            d.line((x, y, x+2, y), SAND)
    return image


def trunk(m):
    """A leather steamer trunk with two worn straps and corner plates."""
    m.solid("trunk", (0, 0, .255), (1.14, .63, .51))
    m.box(WALNUT, (0, 0, .19), (1.116, .611, .38), .032)
    lid = m.box(OAK, (0, 0, .445), (1.129, .619, .13), .021)
    if m.fine:
        m.top(lid, leather())
    if not m.near:
        return
    for side in (-1, 1):
        x = side*.361
        m.box(INK, (x, 0, .259), (.075, .632, .51), .009)
        m.box(GOLD, (x, -.321, .358), (.091, .028, .097), .011)
        m.box(WINE, (x, -.338, .358), (.058, .009, .062), .004)
        if m.fine:
            for z in (.114, .271, .456):
                m.disc(GOLD, (x, -.316, z), .009, .011, "+y", 10)
        for y in (-.299, .299):
            for z in (.047, .467):
                m.box(GOLD, (side*.523, y, z), (.106, .041, .082), .012)
    if m.fine:
        m.rail(INK, [(-.112, -.312, .304), (-.098, -.381, .305), (.098, -.381, .305),
                     (.112, -.312, .304)], .015, .032)
        for x in (-.122, .122):
            m.disc(GOLD, (x, -.312, .304), .037, .037, "+y", 12)
        m.box(IVORY, (.206, -.309, .167), (.125, .007, .111), turn=(0, -14, 0))
        m.disc(CORAL, (.206, -.316, .167), .038, .009, "+y", 14)
