"""Glanceable symbols on two-colour enamel, printed on both sides of each pylon."""

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import ALU, ASH, CREAM, DARK, GOLD, INK, PETROL, STEEL, brand, text


def directory(title, symbol):
    image = Image.new("RGB", (432, 756), PETROL)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 432, 148), fill=DARK)
    brand(image, 38, 34, 356)
    d.rectangle((0, 559, 432, 756), fill=GOLD)
    text(d, (216, 657), title, 71, DARK, 388, compact=True)
    if symbol == "P":
        d.rounded_rectangle((70, 202, 362, 502), radius=27, fill="#246FA0", outline=CREAM, width=12)
        text(d, (216, 351), "P", 294, CREAM)
    elif symbol == "Lkw":
        d.rectangle((39, 238, 256, 397), fill=CREAM)
        d.polygon([(270, 284), (350, 284), (399, 350), (399, 410), (270, 410)], fill=GOLD)
        d.polygon([(292, 301), (341, 301), (376, 348), (292, 348)], fill=DARK)
        d.rectangle((39, 409, 398, 428), fill=CREAM)
        for x in (100, 177, 337):
            d.ellipse((x-36, 393, x+36, 465), fill=INK)
            d.ellipse((x-16, 413, x+16, 445), fill=CREAM)
    elif symbol == "Stopp":
        d.ellipse((69, 201, 363, 495), fill="#D93D32", outline=CREAM, width=12)
        d.rectangle((116, 324, 316, 372), fill=CREAM)
    else:
        arrow = [(-31, 145), (-31, -15), (-106, 60), (-150, 16), (0, -135),
                 (150, 16), (106, 60), (31, -15), (31, 145)]
        if symbol == "rechts":
            arrow = [(-v, u) for u, v in arrow]
        d.polygon([(216+x, 350+y) for x, y in arrow], fill=CREAM)
    return image


def entry():
    return directory("EINFAHRT", "P")


def exit_right():
    return directory("AUSFAHRT", "rechts")


def one_way():
    return directory("AUSFAHRT", "Stopp")


def straight():
    return directory("AUSFAHRT", "gerade")


def freight():
    return directory("ANLIEFERUNG", "Lkw")


def pylon(m, front, back):
    m.box(STEEL, (0, 0, .113), (1.69, .799, .226), .039)
    m.box(ASH, (0, 0, .592), (1.178, .331, .756))
    m.box(DARK, (0, 0, 2.364), (1.684, .286, 2.868), .024)
    m.panel(front, (0, -.171, 2.364), 1.57, 2.7475)
    m.panel(back, (0, .171, 2.364), 1.57, 2.7475, (0, 0, 180))
    m.solid("fuss", (0, 0, .117), (1.69, .799, .234))
    m.solid("mast", (0, 0, .587), (1.246, .42, .706))
    m.solid("tafel", (0, 0, 2.37), (1.69, .36, 2.86))
    if m.near:
        m.box(INK, (0, 0, .255), (1.456, .608, .093), .012)
        m.box(GOLD, (0, 0, 3.809), (1.712, .44, .093), .018)
        for s in (-1, 1):
            m.box(PETROL, (s*.59, 0, .606), (.108, .421, .696))
            m.box(PETROL, (s*.825, 0, 2.358), (.072, .377, 2.84), .014)
    if m.fine:
        for i in range(-5, 6):
            m.box(DARK, (i*.097, 0, .608), (.021, .347, .62))
        for s in (-1, 1):
            m.box(CREAM, (0, s*.188, 3.745), (1.54, .039, .042))
            m.box(GOLD, (0, s*.157, .947), (1.583, .057, .059))
            for x in (-.666, .666):
                m.disc(ALU, (x, s*.266, .318), .022, .035, sides=6)


def einfahrt(m):
    pylon(m, entry, exit_right)


def ausfahrt(m):
    pylon(m, one_way, straight)


def anlieferung(m):
    pylon(m, freight, straight)
