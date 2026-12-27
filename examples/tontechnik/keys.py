"""Full 88-key stage piano on a folding stand with a sustain pedal."""

from math import sin

from PIL import Image, ImageDraw

from .finishes import BLACK, CORAL, CYAN, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL, WALNUT, label

RED = "#A33530"
KEY = .0235
SHARPS = [i for i in range(51) if i % 7 not in (1, 4)]


def keyboard_print():
    image = Image.new("RGB", (1040, 144), IVORY)
    draw = ImageDraw.Draw(image)
    for i in range(51):
        x = (i+1)*20
        draw.line((x, 0, x, 143), SLATE, 1)
        if i in SHARPS:
            draw.rectangle((x-6, 0, x+6, 85), RUBBER)
    return image


def controls():
    image = Image.new("RGB", (1300, 200), RED)
    d = ImageDraw.Draw(image)
    for i in range(8):
        x = 56+i*48
        d.rounded_rectangle((x-18, 30, x+18, 166), 5, BLACK)
        for v in range(44, 162, 12):
            d.line((x+7, v, x+14, v), SILVER, 2)
        d.line((x-4, 42, x-4, 154), RUBBER, 5)
    d.rounded_rectangle((456, 26, 787, 174), 12, RUBBER)
    d.rounded_rectangle((472, 40, 771, 160), 6, "#17445A")
    label(d, 621, 67, "08    /    GLASFLUSS", 26, CYAN)
    d.line([(x, 123+18*sin(x*.047)*sin(x*.104)) for x in range(485, 759)], MINT, 3)
    for i in range(8):
        x = 839+68*(i%4)
        y = 60+77*(i//4)
        d.arc((x-25, y-25, x+25, y+25), 135, 405, IVORY, 3)
        d.ellipse((x-6, y+25, x+6, y+37), GOLD if i%2 else MINT)
    label(d, 1184, 76, "88", 80)
    label(d, 1184, 144, "S T A G E", 24)
    return image


def stand(m):
    """Offset the two crossing tubes so the hinge runs through both."""
    for side in (-1, 1):
        x = side*.454
        m.disc(BLACK, (x, 0, .036), .032 if m.near else .036, .508, "+y", 32)
        m.disc(SLATE, (x, .003, .688), .026, .393, "+y", 16)
        m.rail(BLACK, [(x, side*.03, .036), (-x, side*.03, .688)], .029, sides=10)
        if m.near:
            for y in (-.244, .244):
                m.disc(RUBBER, (x, y, .036), .036, .056, "+y", 16)
    m.disc(SLATE, (0, 0, .36), .075, .132, "+y", 24)
    if m.near:
        m.disc(CORAL, (0, -.067, .36), .046, .016, "+y", 16)
        m.disc(SILVER, (0, -.076, .36), .02, .014, "+y", 12)
        m.box(RUBBER, (.074, -.084, .013), (.081, .173, .026), .01)
        m.box(STEEL, (.074, -.092, .04), (.053, .147, .021), .008, (6, 0, 0))
    if m.fine:
        m.rail(RUBBER, [(.074, -.016, .014), (.15, .137, .01), (.39, .114, .012),
                        (.447, .087, .035), (.092, .064, .299), (.065, .027, .353),
                        (.166, .148, .472), (.224, .198, .719)], .005, .012)


def keys(m):
    m.solid("keyboard", (0, 0, .44), (1.37, .48, .88))
    stand(m)
    m.box(BLACK, (0, 0, .757), (1.409, .474, .09), .015)
    m.box(RED, (0, .096, .813), (1.374, .278, .071), .009)
    for side in (-1, 1):
        m.box(WALNUT, (side*.691, -.001, .805), (.037, .464, .105), .009)
    panel = m.box(RED, (0, .094, .852), (1.30, .20, .009))
    m.top(panel, controls)
    m.box(SLATE, (-.619, -.137, .826), (.099, .176, .048), .005)
    for x in (-.641, -.597):
        m.disc(RUBBER, (x, -.141, .841), .038, .024, "+x", 16)
    if m.fine:
        for i in range(52):
            x = .044 + (i-25.5)*KEY
            m.box(IVORY, (x, -.139, .82), (KEY-.0014, .184, .036))
            if i in SHARPS:
                m.box(RUBBER, (x+KEY/2, -.101, .852), (.014, .108, .028))
        for i in range(8):
            m.box(SILVER, (-.598+.048*i, .047+.012*(i*5%8), .864), (.032, .018, .017))
            m.disc(BLACK, (.189+.068*(i%4), .134-.077*(i//4), .871), .017, .03, sides=10)
        for i in range(5):
            m.disc(STEEL, (-.41+.047*i, .235, .817), .013, .013, "+y", 10)
    else:
        bed = m.box(IVORY, (.044, -.139, .82), (52*KEY, .184, .036))
        m.top(bed, keyboard_print)
