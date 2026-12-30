"""Checkout furniture and appliances. Each appliance stands on the counter independently."""

from math import cos, radians, sin

from PIL import Image, ImageDraw

from finishes import grain
from lettering import emblem, text
from model import BEECH, BLUE, BRASS, CREAM, FOAM, GOLD, INK, METAL, NAVY, OAK, RED, SEA, WHITE, WOOD


def counter(m):
    m.box(NAVY, (0, 0, .065), (2.076, .772, .13))
    m.box(SEA, (0, 0, .479), (2.148, .795, .752))
    m.box(BLUE, (0, -.393, .475), (2.073, .034, .581), "detail")
    for x in (-.638, 0, .638):
        m.box(NAVY, (x, -.418, .473), (.604, .038, .516), "detail")
        m.box(SEA, (x, -.436, .473), (.54, .017, .461), "fine")
        m.box(BLUE, (x, .399, .475), (.616, .019, .595), "detail")
        m.box(BRASS, (x, .413, .693), (.192, .031, .031), "fine", edge=.006)
    m.box(BRASS, (0, -.419, .148), (2.156, .031, .028), "detail")
    m.box(BRASS, (0, -.42, .801), (2.156, .037, .033), "detail")
    m.paint("boot", emblem())
    m.disc(BRASS, (0, -.46, .469), .214, .045, "detail", "y", 24)
    m.print("boot", (0, -.485, .469), .4, .4, "detail", circle=True)
    m.box(OAK, (0, 0, .869), (2.22, .88, .072), edge=.019)
    m.paint("beech", grain(BEECH))
    m.box("beech", (.619, 0, .915), (.963, .861, .03))
    m.box(INK, (-.47, 0, .914), (1.189, .714, .032))
    for z in (-.387, .387):
        m.box(METAL, (-.47, z, .919), (1.234, .06, .048), "detail")
    for x in (-1.077, .126):
        m.disc(METAL, (x, 0, .913), .022, .734, "fine", "y", 18)
        m.disc(METAL, (x, 0, .913), .022, .734, "mid", "y", 8)
    m.box(NAVY, (-.716, 0, .93), (.009, .711, .002), "fine")
    m.box(BLUE, (.267, 0, .93), (.201, .412, .008), "detail")
    m.box(RED, (.267, 0, .936), (.014, .356, .006), "fine")
    m.solid("tresen", (0, 0, .465), (2.22, .895, .93))


def register(m):
    image = Image.new("RGB", (432, 254), NAVY)
    d = ImageDraw.Draw(image)
    text(d, 216, 39, "K O R N   &   K O J E", 28, GOLD)
    d.line((27, 74, 405, 74), SEA, 4)
    text(d, 216, 140, "7,47 €", 96, WHITE, "serif")
    text(d, 216, 222, "Vielen Dank!", 33, FOAM, "italic")
    m.paint("preis", image)
    receipt = Image.new("RGB", (432, 254), CREAM)
    d = ImageDraw.Draw(receipt)
    for i, (name, amount) in enumerate((("Müsli", "3,49"), ("Tee", "2,49"), ("Milch", "1,49"))):
        text(d, 99, 35 + 53 * i, name, 34, NAVY)
        text(d, 351, 35 + 53 * i, amount, 34, NAVY)
    d.rectangle((0, 174, 432, 254), SEA)
    text(d, 218, 214, "Summe    7,47 €", 43, WHITE)
    m.paint("bon", receipt)
    m.box(INK, (0, 0, .044), (.41, .371, .088), edge=.017)
    m.box(METAL, (0, .187, .043), (.356, .023, .049), "detail")
    m.box(INK, (0, .197, .044), (.235, .017, .019), "fine")
    m.disc(BLUE, (0, 0, .161), .049, .197)
    m.disc(BRASS, (0, 0, .164), .051, .027, "detail")
    m.box(INK, (0, 0, .361), (.437, .101, .278), edge=.015)
    m.print("preis", (0, -.052, .361), .385, .226)
    m.print("bon", (0, .052, .361), .385, .226, "detail", (0, 0, 180))
    m.box(SEA, (0, 0, .24), (.386, .104, .012), "fine")
    m.box(INK, (0, .107, .101), (.254, .119, .034), "detail")
    for row in range(3):
        for i in range(7):
            colour = (SEA if row else RED) if i == 6 else CREAM
            m.box(colour, ((i - 3) * .034, .07 + row * .036, .122), (.028, .028, .014), "fine")


def reader(m):
    image = Image.new("RGB", (228, 142), BLUE)
    draw = ImageDraw.Draw(image)
    text(draw, 114, 39, "7,47 €", 46, WHITE)
    text(draw, 114, 99, "Karte bitte", 28, FOAM)
    draw.rounded_rectangle((3, 3, 224, 138), 9, outline=SEA, width=3)
    m.paint("karte", image)
    m.box(NAVY, (0, 0, .019), (.125, .146, .038), edge=.009)
    angle = radians(28)

    def above(x, y, z):
        return x, y * cos(angle) - z * sin(angle), .081 + y * sin(angle) + z * cos(angle)

    m.box(INK, (0, 0, .081), (.138, .232, .052), edge=.011, turn=(28, 0, 0))
    m.print("karte", above(0, .057, .028), .115, .079, "detail", (-62, 0, 0))
    m.box(INK, above(0, -.116, .003), (.098, .006, .018), "fine", turn=(28, 0, 0))
    m.box(METAL, above(0, -.12, .003), (.084, .003, .005), "fine", turn=(28, 0, 0))
    for i, colour in enumerate((RED, GOLD, SEA)):
        for j in range(4):
            m.box(colour if j == 0 else METAL, above((i - 1) * .035, -.089 + j * .026, .029),
                  (.029, .019, .009), "fine", turn=(28, 0, 0))


def stool(m):
    m.lathe(NAVY, (0, 0, 0), [(.257, 0), (.255, .035), (.092, .081), (.049, .109),
                                (.049, .35), (.159, .385)], sides=12)
    m.disc(BRASS, (0, 0, .135), .058, .026, "detail")
    m.disc(OAK, (0, 0, .393), .255, .056)
    m.lathe(RED, (0, 0, 0), [(.233, .416), (.248, .435), (.239, .467), (.161, .474)],
            "detail", sides=20)
    m.disc(RED, (0, 0, .445), .242, .058, "far", sides=8)
    for x in (-.148, .148):
        m.tube(BRASS, [(x, .144, .379), (x, .233, .493), (x, .238, .743)], .016, "detail", bend=.049)
    m.box(WOOD, (0, .249, .747), (.48, .052, .144), "detail", edge=.022)
    m.box(RED, (0, .207, .744), (.419, .053, .101), "fine", edge=.021)
    m.solid("hocker", (0, .012, .409), (.503, .525, .818))
