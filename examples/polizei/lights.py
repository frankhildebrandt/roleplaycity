"""Maritime enamel fixtures. Only the demo client adds real local light sources."""

from examples.glow import lamp

LAMP = lamp("sun")


def deckenlicht(m):
    """Lower pole of the globe at the origin. Mount 64 cm below the ceiling."""
    if m.lod == 2:
        m.disc(LAMP, (0, 0, .185), .291, .14, sides=8)
        m.disc("navy", (0, 0, .416), .034, .448, sides=6)
        return
    m.disc("ink", (0, 0, .613), .144, .054)
    m.disc("brass", (0, 0, .46), .023, .336, sides=12)
    sides = 48 if not m.lod else 24
    m.lathe("navy", (0, 0, 0), [(.363, .121), (.361, .157), (.202, .246),
                                 (.105, .276), (.064, .334)], sides)
    m.lathe(LAMP, (0, 0, 0), [(.049, 0), (.153, .031), (.212, .096), (.216, .131)], sides)
    if not m.lod:
        m.disc("gold", (0, 0, .125), .378, .024, sides=sides)
        m.disc("ivory", (0, 0, .112), .334, .014, sides=sides)
        m.disc("teal", (0, 0, .273), .125, .043)
        m.disc("brass", (0, 0, .329), .077, .035)


def wandlicht(m):
    m.box("ink", (0, -.052, .339), (.149, .104, .495), .025)
    m.box("navy", (0, -.196, .507), (.069, .369, .076), .016)
    m.disc(LAMP, (0, -.312, .207), .131, .315)
    if m.lod == 2:
        return
    m.lathe("navy", (0, -.312, 0), [(.199, .347), (.198, .373), (.071, .471), (.043, .506)], 16)
    m.disc("navy", (0, -.312, .032), .164, .064)
    if not m.lod:
        m.disc("brass", (0, -.312, .351), .202, .024)
        m.disc("brass", (0, -.312, .062), .156, .022)
        for x in (-.096, .096):
            for y in (-.407, -.217):
                m.disc("ink", (x, y, .21), .012, .289, sides=6)


def schreibtischlampe(m):
    m.disc("navy", (0, 0, .02), .105, .04, sides=32 if not m.lod else 18)
    if m.lod == 2:
        m.box("brass", (0, -.045, .221), (.032, .034, .404))
        m.box("sea", (0, -.082, .432), (.176, .167, .099))
        return
    m.pipe("brass", [(0, 0, .029), (0, .032, .298), (0, -.158, .489)], .014)
    m.disc("navy", (0, .032, .298), .033, .058, "+x", 12)
    m.lathe("sea", (0, -.158, .331), [(.126, .018), (.125, .042), (.098, .103),
                                      (.052, .148), (.029, .171)], 32 if not m.lod else 18)
    m.disc(LAMP, (0, -.158, .346), .119, .014, sides=32 if not m.lod else 16)
    if not m.lod:
        m.disc("teal", (0, 0, .039), .088, .015)
        m.disc("gold", (0, .032, .298), .015, .068, "+x", 10)
        m.disc("gold", (0, -.158, .355), .131, .013, sides=32)
        m.oval(LAMP, (0, -.158, .359), (.061, .061, .055), sides=20)
        m.box("ink", (0, -.066, .047), (.041, .018, .022), .004)
