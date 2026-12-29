"""Construction details common to several courtyards."""

import greenware as gw
from PIL import Image, ImageDraw

from examples.cladding import open_box
from examples.glow import lamp

from paint import BLACK, BONE, GOLD, INK, IRON, STEEL, ZINC, distressed, typeface


def quad(m, paint, points):
    m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)]))


def slab(m, paint, x1, x2, y1, y2, tile=5, z=0):
    """UV origin along the road, facing into the venue."""
    w, d = x2-x1, y2-y1
    m.panel(paint, ((x1+x2)/2, (y1+y2)/2, z), w, d, (-90, 0, 0), (w/tile, d/tile))


def wall(m, name, paint, at, size, side=False, tiles=(4, 3)):
    """Keep the texture on both exposed sides and share a single full-size collider."""
    x, y, z = at
    w, d, h = size
    m.solid(name, at, size)
    m.put(IRON, open_box(size, *(("-x", "+x") if side else ("-y", "+y")), at=at))
    for sign in (-1, 1):
        center = (x+sign*w/2, y, z) if side else (x, y+sign*d/2, z)
        length = d if side else w
        angle = sign*90 if side else (180 if sign > 0 else 0)
        m.panel(paint, center, length, h, (0, 0, angle), (length/tiles[0], h/tiles[1]))


def flight(m, x, y, width, count, run, rise, colour, edge):
    """Flat treads with a contrasting leading edge. Collision uses the same dimensions in Lua."""
    for i in range(count):
        length, height = (i+.5)*run, (i+1)*rise
        m.box(colour, (x, y+length, height/2), (width, run, height))
        if m.near:
            m.box(edge, (x, y+i*run+.022, height-.009), (width+.006, .055, .029))


def notice(title, sub, paint, width):
    def image():
        board = Image.new("RGB", (880, 192), paint)
        draw = ImageDraw.Draw(board)
        draw.rectangle((7, 7, 872, 184), outline=BONE, width=3)
        for side in (-1, 1):
            for i in range(3):
                x = 440+side*(331+i*23)
                draw.polygon([(x-12, 49), (x, 49), (x+21, 107), (x+9, 107)], GOLD)
        typeface(board, title, (440, 77), (570, 87), BONE, slant=17, stroke=5)
        typeface(board, sub, (440, 151), (512, 24), BONE, stroke=2)
        return distressed(board, 841)

    def build(m):
        h = width*.22
        m.framed(INK, (0, 0, 0), (width, .132, h), image, (width-.07, h-.062), .018)
        if m.near:
            m.box(IRON, (0, -.024, h/2+.033), (width+.12, .255, .066))
        if m.fine:
            for x in (-width/2+.09, width/2-.09):
                for z in (-h/2+.085, h/2-.085):
                    m.disc(ZINC, (x, -.082, z), .025, .04, "+y", 8)

    return build


def floodlight(m):
    """A pair of inclined LED banks on a tapered court mast."""
    m.solid("mast", (0, 0, 3.41), (.28, .28, 6.82))
    m.box(IRON, (0, 0, .14), (.44, .44, .28), .02)
    m.lathe(STEEL, (0, 0, .22), [(.152, 0), (.151, .91), (.104, 1.01), (.08, 6.56)], 12)
    m.box(IRON, (0, 0, 6.77), (1.83, .16, .15))
    for side in (-1, 1):
        x = side*.49
        m.box(BLACK, (x, -.203, 6.82), (.792, .203, .605), turn=(33, 0, 0))
        m.box(lamp("#FFEFCA"), (x, -.298, 6.758), (.69, .041, .508), turn=(33, 0, 0))
        if m.near:
            m.box(ZINC, (x, -.323, 6.74), (.699, .022, .025), turn=(33, 0, 0))
        if m.fine:
            for i in (-1, 0, 1):
                m.box(IRON, (x+i*.172, -.326, 6.737), (.014, .017, .51), turn=(33, 0, 0))
    if m.near:
        m.box(INK, (0, -.114, .724), (.179, .114, .348), .012)
        m.box(GOLD, (0, -.175, .75), (.117, .012, .062))
