"""A wire trolley for returned hand baskets and a separate, hollow basket."""

from PIL import Image, ImageDraw

from finishes import perforations
from lettering import sailboat, text, waves
from model import BLUE, BRASS, CREAM, GOLD, INK, METAL, NAVY, RED, SEA


def basket(m):
    m.paint("drain", perforations(RED, 23, 16))
    m.box("drain", (0, 0, .013), (.437, .305, .026))
    for side in (-1, 1):
        m.box(RED, (0, side * .148, .048), (.442, .018, .067))
        m.box(RED, (side * .211, 0, .048), (.019, .302, .067))
        m.box(RED, (0, side * .161, .209), (.474, .026, .058))
        m.box(RED, (side * .224, 0, .209), (.026, .326, .058))
        m.box(CREAM, (0, side * .161, .222), (.475, .028, .009), "detail")
        for i in range(-6, 7):
            m.box(RED, (i * .035, side * .155, .131), (.013, .013, .143), "fine",
                  turn=(-side * 5, 0, 0))
        for i in range(-4, 5):
            m.box(RED, (side * .218, i * .035, .131), (.012, .015, .141), "fine",
                  turn=(0, side * 5, 0))
        m.tube(NAVY, [(-.239, side * .097, .207), (-.238, side * .031, .415),
                      (.238, side * .031, .415), (.239, side * .097, .207)], .012, "detail", bend=.036, sides=8)
        m.disc(BLUE, (0, side * .031, .415), .017, .252, "fine", "x", 14)
        for x in (-.245, .245):
            m.disc(GOLD, (x, side * .097, .207), .017, .013, "fine", "x", 12)
    m.box(RED, (0, 0, .13), (.437, .302, .116), "plain")


def stand(m):
    m.box(NAVY, (0, 0, .078), (.591, .469, .048))
    m.eased(SEA, (0, 0, .531), (.616, .482, .058), .014)
    for x in (-.249, .249):
        for y in (-.186, .186):
            m.disc(METAL, (x, y, .273), .018, .522, "fine", sides=16)
            m.disc(METAL, (x, y, .273), .018, .522, "plain", sides=6)
            m.disc(INK, (x, y, .027), .031, .054, "detail")
        m.tube(BRASS, [(x, -.207, .53), (x, -.207, .654), (x, .207, .654), (x, .207, .53)],
               .014, "fine", bend=.042)
    m.paint("mesh", perforations(BLUE, 20, 16))
    m.box("mesh", (0, .189, .295), (.531, .035, .414), "detail")
    for y in (-.194, .194):
        m.disc(METAL, (0, y, .269), .014, .489, "fine", "x")
    m.solid("staender", (0, 0, .329), (.607, .475, .658))


def carrier(m):
    kraft = "#DEAC6A"
    image = Image.new("RGB", (300, 330), kraft)
    d = ImageDraw.Draw(image)
    sailboat(d, 150, 191, 83, NAVY, RED, SEA)
    waves(d, 32, 219, 236, BLUE, 6, 8)
    text(d, 150, 273, "KORN & KOJE", 38, NAVY, "serif", 291)
    text(d, 150, 318, "L I N D E N H O L M", 20, NAVY)
    m.paint("druck", image)
    m.box(kraft, (0, 0, .005), (.262, .157, .01))
    for side in (-1, 1):
        m.box(kraft, (0, side * .076, .165), (.266, .006, .33))
        m.box("#CA9251", (side * .13, 0, .164), (.006, .146, .326))
        m.print("druck", (0, side * .08, .166), .222, .244, "detail", (0, 0, 180 if side > 0 else 0))
        m.tube(NAVY, [(-.068, side * .068, .286), (-.068, side * .068, .434),
                      (.068, side * .068, .434), (.068, side * .068, .286)], .007, "detail", bend=.047, sides=8)
        for x in (-.068, .068):
            m.disc(BRASS, (x, side * .079, .303), .01, .005, "fine", "y")
            m.disc(NAVY, (x, side * .081, .303), .005, .003, "fine", "y", 8)
        m.box("#B27C43", (side * .133, 0, .163), (.002, .004, .318), "fine")
