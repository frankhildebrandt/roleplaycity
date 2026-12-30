"""Inspection shelter and recessed walk-in service pit. Local origin at the first stair."""

from PIL import Image, ImageDraw

from examples.glow import lamp

from paint import BLACK, BONE, GOLD, INK, IRON, MINT, ORANGE, RED, STEEL, TEAL, ZINC, typeface


def stripe():
    image = Image.new("RGB", (192, 90), BLACK)
    draw = ImageDraw.Draw(image)
    for x in (-48, 48, 144):
        draw.polygon([(x, 0), (x+48, 0), (x, 90), (x-48, 90)], GOLD)
    return image


def pit(m):
    """The steel lip keeps pedestrians on the deck until they reach the steps."""
    m.box(IRON, (0, 4.5, -1.503), (1.45, 9.02, .126))
    for side in (-1, 1):
        m.box(STEEL, (side*.802, 4.5, -.744), (.164, 9.04, 1.5))
        m.box(INK, (side*.813, 4.513, .068), (.206, 9.026, .136))
        m.solid(f"sill_{side}", (side*.813, 4.5, -.65), (.206, 9.024, 1.57))
        m.box(ZINC, (side*1.168, 4.518, .009), (.549, 9.07, .018))
        m.panel(stripe, (side*1.52, 4.5, .012), 9, .253, (-90, 0, 90), (17, 1))
        m.box(GOLD, (side*.804, 1.282, .956), (.062, 2.67, .062))
        for y in (.057, 1.302, 2.566):
            m.box(INK, (side*.804, y, .533), (.073, .082, .923))
        m.solid(f"riser_{side}", (side*.804, 1.282, .53), (.096, 2.67, .978))
        if m.near:
            for y in (3.4, 5.79, 8.18):
                m.box(IRON, (side*.699, y, -.537), (.067, 1.25, .237))
                m.box(lamp("#D4FFF1"), (side*.656, y, -.535), (.044, 1.18, .12))
                m.box(GOLD, (side*.691, y, -1.104), (.083, 2.172, .073))
    for i in range(7):
        h = (i+1)*-.18
        m.box(IRON, (0, .32*i+.16, (h-1.433)/2), (1.445, .32, h+1.433))
        if m.near:
            m.box(GOLD, (0, .32*i+.285, h-.011), (1.44, .071, .038))
    m.box(STEEL, (0, -.048, -.714), (1.44, .096, 1.428))
    m.box(STEEL, (0, 9.086, -.714), (1.456, .172, 1.428))
    m.solid("end", (0, 9.117, -.602), (2.92, .246, 1.819))
    m.box(INK, (0, 9.124, .148), (2.92, .236, .296))
    m.panel(stripe, (0, 8.995, .151), 2.92, .246, tiles=(6, 1))
    if m.fine:
        for i in range(24):
            m.box(ZINC, (0, 2.48+i*.269, -1.437), (1.118, .032, .017))
        for x in (-.622, .622):
            m.box(INK, (x, 5.686, -1.436), (.074, 6.464, .023))


def sign():
    image = Image.new("RGB", (720, 104), TEAL)
    typeface(image, "SCHRAUBERGRUBE", (348, 52), (556, 58), BONE, slant=13)
    draw = ImageDraw.Draw(image)
    draw.polygon([(652, 22), (701, 22), (701, 45), (691, 45), (691, 33), (663, 33),
                  (663, 45), (652, 45)], GOLD)
    draw.polygon([(670, 40), (682, 40), (682, 59), (696, 59), (676, 81), (657, 59), (670, 59)], GOLD)
    return image


def canopy(m):
    """Asymmetric cantilever above the steps, with separate steel back wall and tool pegboard."""
    m.solid("wall", (0, 11.07, 1.81), (9.94, .188, 3.62))
    m.box(TEAL, (0, 11.07, 1.81), (9.94, .188, 3.62))
    m.box(IRON, (0, 11.07, 3.83), (10.13, .334, .521))
    m.box(INK, (0, 4.018, 4.588), (10.71, 15.08, .257), turn=(-5, 0, 0))
    m.box(ORANGE, (0, -3.48, 5.237), (10.811, .186, .411))
    m.framed(INK, (0, -3.522, 4.721), (5.72, .169, .854), sign, (5.65, .799))
    for side in (-1, 1):
        x = side*4.74
        for i, y in enumerate((-2.91, 4.024, 10.858)):
            h = 4.515-y*.084+.354
            m.box(TEAL, (x, y, h/2), (.224, .269, h))
            m.box(IRON, (x, y, .431), (.471, .471, .862))
            m.solid(f"column_{side}_{i}", (x, y, h/2), (.401, .419, h))
            if m.near:
                for z in (.427, .708):
                    m.box(GOLD, (x, y, z), (.484, .48, .094))
                m.rail(STEEL, [(x, y, h-1.305), (x-side*1.059, y, h-.122)], .083, sides=6)
        m.box(ORANGE, (side*5.308, 4.034, 4.589), (.172, 15.107, .369), turn=(-5, 0, 0))
        m.box(STEEL, (side*2.293, 3.887, 4.352), (.144, 14.19, .23), turn=(-5, 0, 0))
        for y in (.5, 5.25, 9):
            h = 4.458-y*.087
            m.box(INK, (side*2.293, y, h), (.432, 1.918, .157), turn=(-5, 0, 0))
            m.box(lamp("#C6FFF3"), (side*2.293, y, h-.084), (.353, 1.796, .062), turn=(-5, 0, 0))
    if m.near:
        for y in (-2.91, 4.024, 10.858):
            m.box(TEAL, (0, y, 4.324-y*.087), (10.268, .172, .208))
        for i in range(19):
            m.box(STEEL, ((i-9)*.531, 10.953, 1.829), (.062, .096, 3.658))
    if m.fine:
        for i in range(-10, 11):
            m.box(IRON, (i*.471, 4.024, 4.724), (.053, 14.988, .047), turn=(-5, 0, 0))


def mat():
    """Recessed rubber ribs keep the tools from rolling across the tray."""
    image = Image.new("RGB", (128, 64), BLACK)
    draw = ImageDraw.Draw(image)
    for x in range(3, 128, 6):
        draw.line((x, 0, x, 63), "#3a3b3e", 2)
    return image


def cart(m):
    m.solid("cart", (0, 0, .472), (1.17, .694, .944))
    m.box(RED, (0, 0, .514), (1.181, .699, .769), .036)
    tray = m.box(BLACK, (0, 0, .918), (1.236, .747, .07), .021)
    if m.fine:
        m.top(tray, mat)
    for side in (-1, 1):
        for y in (-.248, .248):
            m.disc(INK, (side*.472, y, .105), .105, .083, "+x", 20 if m.fine else 10)
            if m.fine:
                m.disc(STEEL, (side*.472, y, .105), .062, .089, "+x", 18)
                m.disc(ZINC, (side*.472, y, .105), .026, .102, "+x", 6)
    if m.near:
        for i in range(5):
            z = .288+.129*i
            m.box("#8F2229", (0, -.354, z), (1.12, .031, .113))
            m.box(ZINC, (0, -.383, z+.025), (.954, .046, .032), .007)
        m.rail(STEEL, [(.492, -.25, .885), (.742, -.25, .94),
                       (.742, .25, .94), (.492, .25, .885)], .026, .038)
    if m.fine:
        for i in range(5):
            x = -.398+i*.19
            m.disc(ZINC, (x, -.092, .995), .021, .34, "+y", 8)
            m.disc(ORANGE if i%2 else MINT, (x, .143, .99), .041, .202, "+y", 16)
