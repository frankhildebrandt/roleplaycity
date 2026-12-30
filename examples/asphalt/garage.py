"""Photo wall, marked staging circle and parking bays. The slot is open through the pavement."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

from examples.glow import lamp

from fixtures import quad, slab
from paint import BLACK, BONE, GOLD, INK, MINT, PINK, STEEL, TEAL, ZINC, concrete, tarmac, typeface
from skyline import skyline


def bay_numbers():
    image = Image.new("RGB", (640, 72), "#484E52")
    for i in range(3):
        typeface(image, "0"+str(i+1), (107+213*i, 36), (61, 43), BONE, slant=7)
    return image


def lot(m):
    slab(m, tarmac, -18, 5, 0, 26, 4.5)
    slab(m, tarmac, 5, 18, 0, 6, 4.5)
    slab(m, tarmac, 5, 18, 22, 26, 4.5)
    slab(m, concrete, 5, 9.28, 6, 22)
    slab(m, concrete, 10.72, 18, 6, 22)
    slab(m, concrete, 9.28, 10.72, 6, 10)
    slab(m, concrete, 9.28, 10.72, 19, 22)
    for i in range(4):
        m.box(BONE, (-16.5+3.45*i, 11.6, .003), (.114, 7.12, .006))
    m.box(BONE, (-11.325, 15.18, .004), (10.45, .11, .008))
    if m.near:
        m.panel(bay_numbers, (-11.325, 7.265, .009), 10.33, 1.162, (-90, 0, 0))
        for i in range(3):
            x = -14.775+3.45*i
            m.box(INK, (x, 14.51, .074), (1.83, .23, .148))
            m.solid(f"wheel_{i}", (x, 14.51, .074), (1.83, .23, .148))
            for side in (-1, 1):
                m.box(GOLD, (x+side*.574, 14.51, .078), (.29, .241, .16))
    n = (64, 36, 20)[m.lod]
    for colour, r in ((MINT, 4.33), (BONE, 4.6)):
        def vertex(i, radius):
            a = 2*pi*i/n
            return cos(a)*radius, 16.9+sin(a)*radius, .012
        for i in range(n):
            quad(m, colour, [vertex(i, r), vertex(i+1, r), vertex(i+1, r-.116), vertex(i, r-.116)])
    if m.fine:
        for i in range(12):
            for side in (-1, 1):
                m.box(BONE, (side*1.51, 1+i*.851, .004), (.104, .431, .008))
        for side in (-1, 1):
            m.box(MINT, (side*3.955, 16.91, .01), (.135, 1.221, .015))
            m.box(BONE, (side*3.755, 16.91, .013), (.457, .116, .015))


def backdrop(m):
    m.solid("back", (0, 0, 2.44), (12.52, .43, 4.88))
    m.framed(INK, (0, 0, 2.445), (12.52, .43, 4.87), skyline, (12.251, 4.764))
    for side in (-1, 1):
        m.box(TEAL, (side*6.28, 0, 2.65), (.267, .557, 4.9), .025)
        m.box(lamp(MINT if side < 0 else PINK), (side*6.241, -.3, 2.61), (.125, .072, 4.71))
        m.box(STEEL, (side*6.28, 0, .343), (.52, .65, .686), .028)
        m.solid(f"base_{side}", (side*6.28, 0, .32), (.52, .65, .64))
    m.box(INK, (0, 0, 4.965), (12.95, .627, .213))
    if m.near:
        for x in (-5.76, 0, 5.76):
            m.solid(f"foot_{x}", (x, 1.041, 1.74), (.208, 1.715, 3.48))
            m.rail(STEEL, [(x, .131, 3.57), (x, 1.818, .104)], .092, sides=14 if m.fine else 6)
            m.box(TEAL, (x, 1.06, .081), (.242, 1.755, .162), .014)
        for x in (-3.82, 0, 3.82):
            m.box(INK, (x, -.643, 5.064), (.117, 1.38, .091))
            m.box(BLACK, (x, -1.329, 4.988), (1.089, .347, .181))
            m.box(lamp("#FFD8CF"), (x, -1.319, 4.892), (.953, .266, .071), .017)
    if m.fine:
        for side in (-1, 1):
            for z in (.121, .544):
                m.disc(ZINC, (side*6.28, -.339, z), .062, .046, "+y", 16)


def tread():
    """Stagger tread blocks on either shoulder of the salvaged tyres."""
    image = Image.new("RGB", (512, 96), BLACK)
    draw = ImageDraw.Draw(image)
    for x in range(-16, 512, 16):
        for y in (17, 51):
            draw.polygon(((x, y), (x+12, y), (x+19, y+27), (x+7, y+27)), "#343943")
            draw.line((x+1, y+2, x+8, y+26), "#484953", 2)
    return image


def seat(m):
    """Two salvaged tyres and a padded disc, facing toward the photographer."""
    m.solid("stack", (0, 0, .235), (.69, .69, .47))
    sides = 40 if m.fine else 20
    for h in (.011, .207):
        m.lathe(tread if m.fine else BLACK, (0, 0, h), [(.205, 0), (.319, 0), (.359, .035), (.359, .157),
                                                        (.319, .191), (.205, .191)], sides)
    m.disc(TEAL, (0, 0, .432), .321, .076, sides=sides)
    if m.near:
        m.disc(MINT, (0, 0, .417), .326, .013, sides=sides)
