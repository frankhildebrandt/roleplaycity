"""Freestanding hand-wash station, drinking water and small loose props."""

from math import cos, pi, sin, tau


def basin(m):
    """Sweep from the rectangular worktop into the curved sink and recessed drain."""
    n = 32
    ring = [(cos(i * tau / n), sin(i * tau / n)) for i in range(n)]
    previous = [(.605 * x / max(abs(x), abs(y)), .301 * y / max(abs(x), abs(y)), .883)
                for x, y in ring]
    for w, d, z, colour in ((.396, .211, .883, "porcelain"), (.375, .201, .902, "chrome"),
                            (.341, .175, .902, "snow"), (.303, .149, .843, "cloud"),
                            (.224, .114, .807, "ice"), (.04, .04, .801, "ice")):
        current = [(x * w, y * d - .046, z) for x, y in ring]
        faces = [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
        m.part(colour, previous + current, faces)
        previous = current
    m.disc("slate", (0, -.046, .80), .041, .005, 16)


def waschplatz(m):
    m.collision("Vanity", (0, 0, .456), (1.187, .599, .912))
    m.box("foam", (0, 0, .397), (1.132, .535, .794))
    if m.lod:
        m.box("porcelain", (0, 0, .834), (1.21, .603, .102))
    else:
        for s in (-1, 1):
            m.box("porcelain", (.582 * s, 0, .83), (.046, .602, .105))
            m.box("porcelain", (0, .28 * s, .83), (1.118, .042, .105))
        basin(m)
    if m.lod == 2:
        return
    m.box("marine", (0, 0, .049), (1.061, .483, .098))
    m.box("ice", (0, .259, 1.152), (1.19, .053, .582))
    m.box("petrol", (0, .259, 1.449), (1.187, .057, .045))
    m.box("steel", (0, .172, .992), (.044, .044, .255))
    m.box("chrome", (0, .074, 1.124), (.041, .234, .04))
    for s in (-1, 1):
        m.box("jade", (.277 * s, -.275, .466), (.533, .049, .682))
        m.box("marine", (.062 * s, -.313, .685), (.032, .046, .14))
    if not m.lod:
        m.disc("steel", (0, -.027, 1.097), .025, .04, 10)
        m.disc("zinc", (0, .172, 1.08), .021, .19, 8, 0)
        for s in (-1, 1):
            m.disc("coral" if s < 0 else "blue", (s * .093, .172, 1.08), .029, .028, 8, 0)
        for i in range(-4, 5):
            m.box("foam", (.132 * i, .23, 1.159), (.005, .012, .526))


def wasserspender(m):
    m.collision("Cooler", (0, 0, .728), (.436, .437, 1.456))
    m.box("porcelain", (0, 0, .513), (.429, .401, 1.026))
    if m.lod == 2:
        m.box("sky", (0, 0, 1.225), (.344, .344, .437))
        return
    n = 16 if not m.lod else 8
    m.box("petrol", (0, 0, .06), (.446, .412, .119))
    m.box("marine", (0, -.207, .689), (.334, .014, .398))
    m.box("sky", (0, 0, 1.014), (.447, .416, .058))
    m.rod("cloud", (0, 0, 1.04), (0, 0, 1.119), .096, n, .178)
    m.disc("sky", (0, 0, 1.279), .178, .33, n)
    if not m.lod:
        m.box("chrome", (0, -.234, .493), (.36, .116, .044))
        for z in (1.161, 1.385, 1.451):
            m.disc("cloud", (0, 0, z), .184, .033, n)
        for s in (-1, 1):
            m.disc("lagoon" if s < 0 else "salmon", (s * .082, -.231, .821), .044, .049, 10, 1)
            m.disc("chrome", (s * .082, -.235, .766), .018, .075, 8)
        m.box("marine", (0, -.219, .953), (.154, .026, .03))
        for i in range(3):
            m.box("aqua", ((i - 1) * .043, -.237, .95), (.014, .01, .01))


def becher(m):
    n = (16, 8, 5)[m.lod]
    m.rod("aqua", (0, 0, 0), (0, 0, .115), .035, n, .045)
    if not m.lod:
        m.disc("chalk", (0, 0, .108), .047, .013, n)
        m.disc("lagoon", (0, 0, .117), .038, .006, n)


def zeitschrift(m):
    m.box("marine", (0, 0, .005), (.224, .29, .01))
    if m.lod < 2:
        m.print("inselpost", (0, 0, .012), .219, .285, pitch=-pi / 2)
    if not m.lod:
        m.box("snow", (0, 0, .005), (.225, .291, .006))
        m.box("petrol", (-.111, 0, .008), (.008, .294, .012))
