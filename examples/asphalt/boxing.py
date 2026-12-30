"""A raised, roped ring with a starboard and port corner, a bell desk and heavy bags."""

from PIL import Image, ImageDraw

from fixtures import flight
from paint import BLACK, BLUE, BONE, BRASS, GOLD, INK, IRON, OAK, RED, STEEL, ZINC, distressed, typeface


def canvas():
    image = Image.new("RGB", (512, 512), "#285376")
    d = ImageDraw.Draw(image)
    for colour, points in ((RED, [(0, 0), (135, 0), (0, 135)]),
                           (BLUE, [(511, 511), (376, 511), (511, 376)])):
        d.polygon(points, colour)
    d.rectangle((19, 19, 492, 492), outline=BONE, width=4)
    for r, line in ((113, 4), (121, 2)):
        d.circle((256, 256), r, outline=BONE, width=line)
    for side in (-1, 1):
        for i in range(3):
            x, y = 256+side*(135+i*18), 243+i*15
            d.line((x, y, x+side*(86-26*i), y), BONE, 7)
    typeface(image, "04", (256, 237), (133, 112), BONE, slant=13, stroke=5)
    typeface(image, "GLEISHAKEN", (256, 318), (146, 18), GOLD, slant=4)
    return distressed(image, 1624)


def ropes(m):
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx*3.34, sy*3.34
            tone = BONE if sx == sy else (RED if sx < 0 else BLUE)
            m.box(IRON, (x, y, 1.08), (.165, .165, 2.16))
            m.box(tone, (x, y, 1.488), (.29, .29, 1.275), .045)
            if m.near:
                for z in (1, 1.926):
                    m.box(INK, (x, y, z), (.295, .295, .062))
        m.box(IRON, (sx*.92, -3.34, 1.32), (.113, .113, 1.28))
        m.box(BONE, (sx*.92, -3.34, 1.486), (.131, .131, 1.06), .023)
    for i, colour in enumerate((BLUE, BONE, BONE, RED)):
        if not m.near and i in (0, 2):
            continue
        z = 1.06+i*.285
        m.disc(colour, (0, 3.34, z), .041, 6.62, "+x", 8)
        for side in (-1, 1):
            m.disc(colour, (side*2.135, -3.34, z), .041, 2.41, "+x", 8)
            m.disc(colour, (side*3.34, 0, z), .041, 6.62, "+y", 8)
            if m.fine:
                for y in (-1.24, 1.24):
                    m.disc(INK, (side*3.34, y, z), .0475, .091, "+y", 8)
    for side in (-1, 1):
        m.solid(f"side_{side}", (side*3.34, 0, 1.01), (.14, 6.83, 2.02))
        m.solid(f"front_{side}", (side*2.14, -3.34, 1.01), (2.59, .14, 2.02))
        if m.near:
            for y in (-1.24, 1.24):
                m.box(INK, (side*3.34, y, 1.493), (.088, .067, .929))
    m.solid("back", (0, 3.34, 1.01), (6.82, .14, 2.02))


def ring(m):
    m.box(INK, (0, 0, .287), (7.14, 7.14, .574))
    mat = m.box(BLUE, (0, 0, .627), (7.2, 7.2, .106), .019)
    m.top(mat, canvas)
    for side in (-1, 1):
        m.box(RED if side < 0 else BLUE, (side*2.25, -3.571, .311), (2.64, .04, .451))
        m.solid(f"apron_{side}", (side*2.26, -3.547, .33), (2.68, .14, .66))
        m.solid(f"skirt_{side}", (side*3.54, 0, .33), (.12, 7.2, .66))
        m.solid(f"cheek_{side}", (side*.92, -4.08, .32), (.099, .96, .64))
        for i in range(3):
            height = .29+.17*i
            m.box(INK, (side*.92, -4.4+i*.32, height/2), (.099, .32, height))
        if m.near:
            m.box(BONE, (side*2.25, -3.599, .455), (2.64, .03, .043))
    m.solid("rear", (0, 3.54, .33), (7.2, .12, .66))
    flight(m, 0, -4.56, 1.8, 3, .32, .17, STEEL, GOLD)
    ropes(m)


def hide():
    """Double-stitched seams between the four leather panels."""
    image = Image.new("RGB", (256, 192), RED)
    d = ImageDraw.Draw(image)
    for x in range(32, 256, 64):
        d.line((x, 0, x, 191), "#7b2621", 2)
        for y in range(1, 192, 5):
            for u in (x-3, x+4):
                d.line((u, y, u, y+2), "#ee795d")
    return distressed(image, 330)


def bag(m):
    """Suspension point four metres above the concrete."""
    m.solid("bag", (0, 0, 1.393), (.42, .42, 1.49))
    sides = 36 if m.fine else 22
    m.lathe(hide if m.fine else RED, (0, 0, .655), [(0, 0), (.17, .01), (.234, .079), (.236, 1.36),
                                 (.213, 1.44), (.13, 1.48), (0, 1.48)], sides)
    m.disc(IRON, (0, 0, 3.471), .032, 1.692, sides=8)
    for sign in (-1, 1):
        m.rail(BLACK, [(.197*sign, 0, 2.013), (0, 0, 2.704)], .031, sides=6)
    if m.near:
        for z in (.794, 1.907):
            m.disc(BLACK, (0, 0, z), .24, .125, sides=sides)
        m.box(INK, (0, -.227, 1.598), (.164, .034, .224), .013)
        m.box(BONE, (0, -.251, 1.641), (.119, .015, .068))
    if m.fine:
        m.disc(BRASS, (0, 0, 2.707), .074, .089, sides=18)
        for z in (1.087, 1.122, 1.157):
            m.disc(BONE, (0, 0, z), .241, .019, sides=sides)


def score(m):
    """Mechanical brass gong, wooden striker and two red gloves on the timekeeper's desk."""
    m.solid("desk", (0, 0, .412), (2.24, .89, .824))
    m.box(OAK, (0, 0, .776), (2.24, .89, .096), .019)
    for x in (-.976, .976):
        for y in (-.319, .319):
            m.box(IRON, (x, y, .36), (.084, .087, .72))
    m.box(INK, (-.651, .119, 1.087), (.13, .093, .526))
    m.disc(BRASS, (-.651, .006, 1.163), .265, .158, "+y", 30)
    for x in (.466, .78):
        m.oval(RED, (x, -.082, .953), (.124, .161, .127), sides=12)
        m.box(RED, (x, .107, .907), (.206, .199, .162), .036)
    if m.near:
        m.disc(GOLD, (-.651, -.094, 1.163), .149, .045, "+y", 22)
        m.disc(IRON, (-.651, -.125, 1.163), .038, .046, "+y", 8)
        m.disc(OAK, (-.512, -.267, .858), .016, .51, "+x", 8)
        m.disc(BLACK, (-.78, -.267, .864), .044, .079, "+x", 8)
        m.box(BONE, (-.026, .011, .831), (.247, .346, .014))
        for x in (.466, .78):
            m.box(BONE, (x, .167, .909), (.21, .061, .165))
            m.oval(RED, (x+(.103 if x < .55 else -.103), .008, .93), (.044, .092, .071), sides=9)
    if m.fine:
        for i in range(7):
            m.box(STEEL, (-.031, -.102+i*.036, .84), (.173, .007, .004))
        m.disc(ZINC, (.123, .02, .846), .009, .171, "+y", 8)
