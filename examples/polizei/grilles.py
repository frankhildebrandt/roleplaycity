"""Blue sliding grille leaves and matching fixed panels on a 3.32 m bay."""

from printshop import plaque
from signs import sign


def bars(m, span, top, bottom, count):
    if m.lod == 2:
        m.box("slate", (0, 0, (top+bottom)/2), (span, .056, top-bottom))
        return
    for i in range(1, count):
        x = span*(i/count-.5)
        m.box("spruce", (x, 0, (top+bottom)/2), (.033, .045, top-bottom))
    for z in (1.061, 1.969):
        m.box("navy", (0, 0, z), (span, .067, .055))
    if not m.lod:
        m.box("steel", (0, 0, bottom+.0145), (span, .082, .029))


def zellenfront(m):
    """The lintel and two jambs leave a clear 1.32 by 2.32 metre opening."""
    for name, x, w in (("post", -1.47, .22), ("fixed", .77, 1.62)):
        m.solid(name, (x, 0, 1.16), (w, .166, 2.32))
    m.solid("lintel", (0, 0, 2.718), (3.16, .168, .796))
    top = 2.9695 if m.lod < 2 else 3.12
    m.box("lime", (0, 0, (top+2.4)/2), (3.16, .154, top-2.4))
    m.box("navy", (0, 0, 2.36), (3.16, .25, .08))
    m.box("blue", (-1.47, 0, 1.16), (.22, .165, 2.32))
    m.box("navy", (.77, 0, .341), (1.51, .13, .682))
    for x in (.015, 1.524):
        m.box("blue", (x, 0, 1.16), (.11, .167, 2.32))
    with m.frame((.77, 0, 0)):
        bars(m, 1.416, 2.32, .68, 9)
    if m.lod < 2:
        m.box("sea", (.77, 0, .397), (1.252, .142, .397))
        m.box("ink", (-.028, .165, 2.389), (2.887, .164, .114))
        m.box("spruce", (0, 0, 3.045), (3.16, .192, .151))
        if not m.lod:
            for x in (-1.47, .015, 1.524):
                width = .229 if x == -1.47 else .119
                m.box("gold", (x, 0, 1.107), (width, .187, .06))
                m.box("ink", (x, 0, .083), (width, .198, .166))
            m.box("gold", (0, -.135, 2.362), (3.11, .019, .025))
            for z in (.295, .365, .435, .505):
                m.box("navy", (.77, 0, z), (.709, .149, .024))


def zellentuer(m):
    """The handle is accessible from both faces of the sliding leaf."""
    m.solid("leaf", (0, 0, 1.155), (1.316, .112, 2.31))
    m.box("blue", (0, 0, .241), (1.309, .082, .438))
    m.box("navy", (0, 0, 2.257), (1.309, .091, .105))
    for x in (-.601, .601):
        m.box("blue", (x, 0, 1.161), (.105, .092, 2.277))
    bars(m, 1.11, 2.21, .46, 8)
    if m.lod == 2:
        return
    m.box("navy", (-.509, 0, 1.035), (.286, .105, .388), .022)
    m.box("sea", (0, 0, .24), (1.035, .096, .259), .02)
    for side in (-1, 1):
        m.box("gold", (-.464, side*.075, 1.056), (.045, .048, .226), .013)
        if not m.lod:
            for z in (.942, 1.165):
                m.disc("brass", (-.464, side*.063, z), .033, .045, "+y", 10)
            m.disc("silver", (-.578, side*.053, 1.04), .039, .017, "+y", 12)
            m.box("ink", (-.578, side*.064, 1.04), (.013, .008, .041))
    if not m.lod:
        for x in (-.535, .535):
            m.box("steel", (x, 0, 2.32), (.113, .058, .105))
            m.disc("slate", (x, 0, 2.363), .038, .076, "+y", 10)


def gewahrsam(m):
    sign(m, 1.76, .406, plaque("Gewahrsam", "03"))


def zelle_01(m):
    sign(m, 1.24, .336, plaque("Zelle", "01"))


def zelle_02(m):
    sign(m, 1.24, .336, plaque("Zelle", "02"))


def zelle_03(m):
    sign(m, 1.24, .336, plaque("Zelle", "03"))
