"""Wall pieces start at their lower rear edge and project toward the viewer."""

from examples.glow import sign as lit
from printshop import dial, directory, mat, plaque, station


def sign(m, width, height, face):
    m.box("ink", (0, -.04, height/2), (width, .08, height), .019)
    if m.lod == 0:
        m.box("silver", (0, -.082, height/2), (width-.03, .02, height-.025), .007)
    m.panel(face, (0, -.10, height/2), width-.06, height-.05)
    if m.lod < 2:
        for x in (-width/2+.065, width/2-.065):
            m.disc("silver", (x, -.1, height/2), .016, .014, "+y", 8)


def schild_stadt(m):
    sign(m, 4.7, .97, lit(station("STADTWACHE", "AM LOTSENTOR")))


def schild_land(m):
    sign(m, 3.75, .78, lit(station("LANDWACHE", "DEICHWINKEL")))


def schild_posten(m):
    sign(m, 3.38, .71, lit(station("HAFENPOSTEN", "MÖWENPIER")))


def gespraech(m):
    sign(m, 1.57, .39, plaque("Gespräch", "01"))


def dienst(m):
    sign(m, 1.57, .39, plaque("Dienstzimmer", "02"))


def ausgang(m):
    sign(m, 1.24, .317, plaque("Ausgang", "A"))


def empfang(m):
    with m.frame((0, 0, .028)):
        sign(m, .84, .227, plaque("Empfang", "i"))
    m.box("brass", (0, -.041, .014), (.90, .154, .028), .01, segments=2)


def wanduhr(m, artwork=dial):
    m.disc("ink", (0, -.062, .385), .385, .124, "+y", 72 if not m.lod else 48)
    if m.lod < 2:
        m.disc("brass", (0, -.12, .385), .364, .042, "+y", 72 if not m.lod else 48)
    m.panel(artwork(), (0, -.143, .385), .687, .687, sides=72 if not m.lod else 48)
    if not m.lod:
        m.disc("gold", (0, -.155, .385), .019, .025, "+y", 10)


def stele(m):
    m.solid("stand", (0, 0, 1.045), (.76, .35, 2.09))
    m.box("ink", (0, 0, .066), (.82, .42, .132), .03)
    m.box("navy", (0, 0, 1.085), (.717, .19, 2), .052)
    if m.lod < 2:
        m.box("teal", (0, 0, .34), (.721, .198, .218))
        m.box("gold", (0, 0, .496), (.723, .199, .06))
        if not m.lod:
            for i in range(4):
                m.box("steel", (0, 0, .599+i*.051), (.59, .214, .021))
            m.box("silver", (0, 0, 2.08), (.733, .2, .049), .012)
    for side in (-1, 1):
        m.panel(directory(), (0, .101*side, 1.471), .653, .914, turn=(0, 0, 90+90*side))


def fussmatte(m):
    m.box("ink", (0, 0, .005), (1.66, .84, .01))
    if m.lod < 2:
        m.panel(mat(), (0, 0, .011), 1.64, .82, turn=(-90, 0, 0))
    if not m.lod:
        for x in (-.81, .81):
            m.box("slate", (x, 0, .011), (.022, .806, .003))
