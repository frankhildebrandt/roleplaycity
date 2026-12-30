"""The centre of each cushion is the local sitting reference. Seat top at 47 cm."""


import greenware as gw
from greenware.geom import profile_circle


def cushion(m, w, depth, colour="twill"):
    m.box("ink", (0, 0, .379), (w-.012, depth-.008, .076), .028)
    m.box(colour, (0, -.009, .427), (w, depth, .086), .035, segments=3)
    if not m.lod:
        m.box("slate", (0, -.009, .414), (w+.003, depth+.003, .008), .003)


def stuhl(m):
    """Sled-base visitor chair with a curved plywood back."""
    m.solid("seat", (0, 0, .449), (.578, .571, .898))
    if m.lod == 2:
        m.box("twill", (0, 0, .425), (.52, .48, .09))
        m.box("veneer", (0, .235, .62), (.54, .074, .546))
        for x in (-.211, .211):
            m.box("ink", (x, 0, .19), (.055, .38, .38))
        return
    cushion(m, .512, .477)
    for s in (-1, 1):
        x = .248*s
        rail = [(x, .235, .023), (x, -.226, .023), (x, -.226, .365), (x, .196, .365), (x, .256, .841)]
        m.pipe("navy", rail, .021, .055, sides=12 if not m.lod else 5)
        if not m.lod:
            for y in (-.126, .168):
                m.box("coal", (x, y, .019), (.052, .084, .038), .01)
            m.disc("gold", (x, .217, .772), .019, .025, "+y", 8)
    if m.lod:
        m.box("veneer", (0, .239, .752), (.554, .046, .292))
    else:
        section = [(-.017, -.144), (.017, -.144), (.024, .128), (.014, .146), (-.018, .146)]
        curve = [(.27*i/9, .262-.064*(i/9)**2, .747) for i in range(-9, 10)]
        m.part("veneer", gw.sweep(section, curve, up=(0, 0, 1), crease_deg=38))
        cap = profile_circle(.012, sides=6)[:4]
        m.part("maple", gw.sweep(cap, [(x, y, .893) for x, y, _ in curve], up=(0, 0, 1)))
        for x in (-.224, .224):
            m.disc("steel", (x, .197, .756), .014, .02, "+y", 16)
            m.box("coal", (x, .186, .756), (.017, .003, .003))


def wartebank(m):
    """Two places on a shared tubular frame, with clear sitting space at both ends."""
    m.solid("bench", (0, 0, .484), (1.926, .634, .968))
    m.box("navy", (0, 0, .331), (1.807, .147, .126))
    for x in (-.733, .733):
        m.box("slate", (x, 0, .171), (.092, .166, .302), .014)
        m.box("ink", (x, 0, .035), (.146, .602, .07), .025)
    if m.lod == 2:
        m.box("twill", (0, 0, .433), (1.824, .51, .074))
        m.box("veneer", (0, .26, .695), (1.846, .074, .548))
        return
    for direction in (-1, 1):
        with m.frame((direction*.466, 0, 0)):
            cushion(m, .818, .531)
            m.box("veneer", (0, .264, .711), (.844, .079, .513), .027, (-9, 0, 0))
            m.box("twill", (0, .209, .743), (.775, .092, .361), .038, (-9, 0, 0), segments=3)
            if not m.lod:
                for x in (-.296, .296):
                    m.pipe("navy", [(x, 0, .313), (x, .223, .318), (x, .32, .797)], .024, .077)
                    m.disc("brass", (x, .319, .724), .02, .021, "+y", 8)
        x = .932*direction
        m.pipe("navy", [(x, -.12, .333), (x, -.209, .633), (x, .234, .633),
                       (x, .154, .333), (x, -.12, .333)], .031, .057, sides=12 if not m.lod else 6)
        if not m.lod:
            m.box("veneer", (x, -.012, .652), (.086, .378, .048), .017, segments=2)
    if not m.lod:
        m.box("teal", (0, 0, .33), (1.803, .173, .034))


def drehstuhl(m):
    m.solid("swivel", (0, .015, .549), (.67, .659, 1.098))
    m.disc("slate", (0, 0, .215), .047, .303, sides=10)
    if m.lod == 2:
        m.box("denim", (0, 0, .416), (.556, .522, .108))
        m.box("denim", (0, .255, .766), (.51, .093, .636))
        m.disc("ink", (0, 0, .063), .309, .08, sides=8)
        return
    cushion(m, .548, .517, "denim")
    for i in range(5):
        with m.frame((0, 0, 0), i*72):
            m.box("ink", (0, .147, .112), (.066, .312, .052), .017, (-12, 0, 0))
            if not m.lod:
                m.disc("coal", (0, .291, .043), .043, .067, "+x", 16)
                m.disc("silver", (0, .291, .043), .02, .071, "+x", 8)
    m.box("carbon", (0, .226, .538), (.147, .099, .402), .023, (-12, 0, 0))
    m.box("ink", (0, .302, .826), (.519, .087, .539), .039, (-8, 0, 0))
    m.box("denim", (0, .226, .837), (.472, .096, .469), .043, (-8, 0, 0), segments=3)
    if not m.lod:
        m.box("twill", (0, .178, .741), (.475, .087, .132), .038, (-8, 0, 0), segments=2)
        m.disc("silver", (0, 0, .24), .051, .114, sides=20)
        m.pipe("steel", [(.075, 0, .344), (.251, -.046, .312)], .009)
        m.box("carbon", (.257, -.046, .312), (.071, .049, .026), .01, (0, 10, 0))
        for x in (-.295, .295):
            m.pipe("slate", [(x*.75, 0, .34), (x, 0, .353), (x, 0, .631)], .023, .044)
            m.box("ink", (x, -.018, .645), (.074, .287, .043), .018)
        for x in (-.136, .136):
            m.box("steel", (x, .35, .899), (.038, .041, .234), .012, (-8, 0, 0))
