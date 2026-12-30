"""Modular staff kitchen. Appliances and dishes can be placed independently."""

from math import cos, pi, sin

import greenware as gw

from examples.finish import Finish

METAL = {
    "brushed": Finish(.37, .88), "steel": Finish(.29, .92),
    "silver": Finish(.19, .97), "chrome": Finish(.09, 1),
}


def kuechenblock(m):
    m.finishes = METAL
    m.solid("base", (0, 0, .458), (1.2, .68, .916))
    m.box("spruce", (0, .014, .463), (1.192, .612, .848), .024)
    m.box("veneer", (0, 0, .882), (1.2, .68, .068), .014)
    if m.lod == 2:
        return
    m.box("slate", (0, .019, .064), (1.153, .579, .128))
    for x in (-.296, .296):
        m.box("enamel", (x, -.311, .375), (.566, .038, .489), .009)
        m.box("enamel", (x, -.311, .726), (.566, .038, .186), .009)
        if not m.lod:
            for z in (.558, .726):
                m.pipe("silver", [(x-.102, -.324, z), (x-.102, -.358, z),
                                  (x+.102, -.358, z), (x+.102, -.324, z)], .009, .013, sides=10)
            m.box("carbon", (x, -.315, .344), (.503, .036, .342), .014)
            m.box("enamel", (x, -.323, .344), (.487, .024, .326), .005)
        else:
            m.box("silver", (x, -.344, .726), (.223, .036, .022))


def mixer(m):
    """Swan-neck tap with a pivoting base, side lever and aerator."""
    steps = (16, 8, 4)[m.lod]
    path = [(0, 0, .107)]
    for i in range(steps+1):
        a = i*pi/steps
        path.append((0, .116*(cos(a)-1), .322+.116*sin(a)))
    path.append((0, -.232, .28))
    m.pipe("silver", path, .014, sides=(16, 8, 5)[m.lod])
    if m.lod == 2:
        return
    m.lathe("steel", (0, 0, 0), [(.04, .11), (.04, .12), (.029, .126),
                                 (.029, .231), (.022, .242), (.017, .242)], 24)
    m.disc("silver", (0, -.232, .282), .02, .041, sides=24)
    m.disc("steel", (.031, 0, .184), .024, .061, "+x", 20)
    m.pipe("silver", [(.049, 0, .184), (.076, 0, .184), (.076, -.023, .269)],
           .008, .012, sides=12 if not m.lod else 6)
    if not m.lod:
        m.disc("coal", (0, -.232, .261), .015, .003)
        m.disc("silver", (0, 0, .223), .03, .009, sides=28)
        for y, paint in ((-.008, "blue"), (.008, "red")):
            m.disc(paint, (.062, y, .197), .003, .003, "+x", 10)


def drain(m):
    m.disc("steel", (0, 0, .015), .048, .006, sides=32)
    m.disc("coal", (0, 0, .018), .037, .002, sides=28)
    if not m.lod:
        for i in range(12):
            with m.frame((0, 0, 0), 30*i):
                m.box("silver", (0, .026, .0195), (.006, .026, .002))
        m.disc("steel", (0, 0, .021), .016, .007, sides=24)


def spuele(m):
    """This standalone fixture sits on an uncut worktop, so the bowl rises above it."""
    m.finishes = {**METAL, "brushed": Finish(.52, .9), "steel": Finish(.45, .92)}
    with m.frame((-.18, .222, 0)):
        mixer(m)
    if m.lod == 2:
        m.box("brushed", (0, 0, .056), (1.05, .574, .112))
        return
    segments = 1 if m.lod else 3
    m.box("coal", (0, 0, .005), (1.027, .552, .01), .004)
    body = gw.bevel(gw.box(1.05, .574, .104), .014, segments=segments, at=(0, 0, .06))
    basin = gw.bevel(gw.box(.585, .421, .21), .044, segments=segments, at=(-.18, -.037, .119))
    m.part("brushed", gw.cut(body, basin))
    with m.frame((-.18, .012, 0)):
        drain(m)
    if not m.lod:
        for i in range(7):
            m.box("steel", (.309, -.218+i*.072, .114), (.349, .023, .009), .004, segments=2)


def brewer(m):
    """Chrome controls with two indexed knobs, a backlit cup symbol and a steam wand."""
    m.box("carbon", (0, -.244, .389), (.413, .022, .124), .009)
    m.box("ink", (0, -.256, .389), (.21, .009, .08), .004)
    knob = [(.022, -.287), (.029, -.286), (.032, -.284),
            (.034, -.281), (.034, -.266)]
    for x in (-.16, .16):
        m.disc("steel", (x, -.257, .389), .041, .018, "+y", 32)
        m.disc("coal", (x, -.266, .389), .037, .007, "+y", 32)
        m.part("chrome", gw.revolve(knob, sides=32, axis="+y", at=(x, 0, .389), crease_deg=40))
        m.box("coal", (x, -.287, .409), (.003, .003, .016))
    m.box("mint", (-.044, -.262, .385), (.038, .004, .023), .001)
    m.box("mint", (-.044, -.262, .368), (.05, .004, .004))
    for x in (-.052, -.043, -.034):
        m.box("mint", (x, -.262, .407), (.003, .004, .011), turn=(0, 14, 0))
    for i in range(5):
        m.box("mint" if i < 3 else "slate", (.008+i*.014, -.262, .39), (.009, .004, .019))
    m.pipe("chrome", [(-.139, -.185, .286), (-.139, -.185, .222), (-.187, -.205, .161),
                      (-.187, -.205, .127)], .008, .016, sides=12)
    m.disc("coal", (-.139, -.185, .265), .018, .046)
    m.disc("chrome", (-.187, -.205, .132), .011, .022)


def kaffeeautomat(m):
    """The separately placed mug rests 81 mm above the counter."""
    m.finishes = METAL
    m.box("coal", (0, .056, .246), (.465, .351, .464), .028, segments=2)
    m.box("chrome", (0, -.122, .381), (.467, .247, .198), .029, segments=3)
    m.box("brushed", (0, -.096, .039), (.467, .347, .078), .017, segments=2)
    if m.lod == 2:
        return
    m.box("carbon", (0, .091, .506), (.337, .219, .056), .023)
    m.box("coal", (0, .091, .549), (.342, .219, .03), .011, segments=2)
    m.box("brushed", (0, -.122, .181), (.321, .016, .202), .006)
    m.box("coal", (0, -.187, .27), (.133, .114, .049), .012)
    m.box("silver", (0, -.194, .077), (.405, .134, .007), .003)
    for x in (-.021, .021):
        m.lathe("chrome", (x, -.195, 0), [(.012, .213), (.015, .217), (.015, .247)], 24)
    if m.lod:
        m.box("carbon", (0, -.244, .389), (.413, .022, .124))
        return
    for i in range(-10, 11):
        m.box("coal", (i*.018, -.194, .08), (.008, .098, .002))
    for x in (-.021, .021):
        m.disc("coal", (x, -.195, .213), .009, .003)
    brewer(m)


def kuehlschrank(m):
    m.finishes = METAL
    m.solid("fridge", (0, 0, .976), (.731, .721, 1.952))
    m.box("brushed", (0, .044, .974), (.73, .633, 1.944), .052, segments=2)
    if m.lod == 2:
        return
    for z, h in ((.364, .652), (1.337, 1.222)):
        m.box("cloud", (0, -.29, z), (.714, .129, h), .044, segments=2)
        half = min(h-.14, .533)/2
        m.pipe("silver", [(-.272, -.35, z-half), (-.272, -.404, z-half),
                          (-.272, -.404, z+half), (-.272, -.35, z+half)],
               .014, .029, sides=14 if not m.lod else 6)
    if not m.lod:
        m.box("paper", (.059, -.362, 1.437), (.223, .009, .286), turn=(0, 7, 0))
        for i in range(5):
            m.box("zinc", (.043+i*.004, -.368, 1.50-i*.033), (.147, .006, .009), turn=(0, 7, 0))
        m.disc("red", (.055, -.374, 1.552), .032, .02, "+y")


def wandregal(m):
    m.box("veneer", (0, -.141, .041), (1.613, .282, .082), .016)
    if m.lod < 2:
        for x in (-.636, .636):
            m.box("spruce", (x, -.035, .18475), (.046, .07, .2055))
            if not m.lod:
                m.box("brass", (x, -.117, .132), (.027, .031, .224), turn=(-45, 0, 0))
