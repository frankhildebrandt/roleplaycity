"""Stand-alone clinical equipment. The monitor stands on a table or cart."""

from math import cos, pi, sin

from wheels import star


def monitor(m):
    if m.lod == 2:
        m.box("porcelain", (0, 0, .175), (.472, .192, .35))
        m.box("ink", (0, -.099, .176), (.412, .016, .26))
        return
    m.box("slate", (0, 0, .028), (.376, .208, .052))
    if m.lod:
        m.box("porcelain", (0, 0, .204), (.481, .182, .324))
        m.box("ink", (0, -.097, .205), (.436, .024, .269))
        m.print("werte", (-.016, -.113, .205), .376, .219)
        return
    m.rounded("porcelain", (0, 0, .204), (.486, .197, .333), .034, .018, True)
    m.rounded("ink", (-.025, -.104, .217), (.405, .029, .265), .019, upright=True)
    m.print("werte", (-.025, -.121, .217), .382, .223)
    for i, colour in enumerate(("aqua", "sky", "gold")):
        m.disc(colour, (.205, -.105, .302 - i * .05), .017, .026, 10, 1)
    m.disc("slate", (.205, -.105, .133), .028, .028, 14, 1)
    m.disc("aqua", (.205, -.126, .133), .018, .021, 12, 1)
    for x in (-.123, .123):
        m.box("petrol", (x, 0, .389), (.032, .046, .085))
    m.rounded("petrol", (0, 0, .423), (.272, .054, .031), .026)
    for i in range(-4, 5):
        m.box("gunmetal", (.023 * i, .10, .201), (.009, .009, .101))
    for i in range(3):
        m.disc("gunmetal", (-.245, 0, .123 + i * .068), .021, .02, 10, 0)
    m.box("lagoon", (0, -.101, .063), (.246, .021, .009))


def infusionsstaender(m):
    m.collision("Pole", (0, 0, 1.005), (.232, .232, 2.01))
    star(m, .296, .033)
    if m.lod == 2:
        m.box("chrome", (0, 0, 1.05), (.046, .046, 1.968))
        m.box("sky", (-.154, 0, 1.72), (.166, .078, .281))
        m.box("steel", (0, 0, 2.013), (.461, .035, .035))
        return
    m.disc("zinc", (0, 0, .58), .028, 1.06, 10)
    m.disc("chrome", (0, 0, 1.54), .017, .99, 8)
    m.disc("petrol", (0, 0, 1.071), .043, .115, 10)
    m.disc("steel", (0, 0, 2.02), .012, .456, 8, 0)
    if m.lod:
        m.box("cloud", (-.154, 0, 1.72), (.165, .067, .28))
        return
    m.disc("marine", (0, 0, 2.028), .037, .058, 12)
    m.disc("marine", (0, 0, .159), .054, .134, 12)
    for s in (-1, 1):
        for i in range(7):
            def hook(angle):
                return (s * (.18 + .049 * sin(angle)), 0, 1.97 + .05 * cos(angle))

            m.rod("chrome", hook(i * .677), hook((i + 1) * .677), .01, 6)
    m.rod("ice", (-.174, 0, 1.93), (-.107, 0, 1.841), .009)
    m.rod("ice", (-.174, 0, 1.93), (-.207, 0, 1.841), .009)
    m.rounded("ice", (-.154, 0, 1.72), (.176, .068, .282), .029, .015, True)
    m.rounded("sky", (-.154, -.024, 1.682), (.15, .043, .162), .019, .01, True)
    m.box("snow", (-.154, -.047, 1.725), (.114, .008, .091))
    for i in range(3):
        m.box("harbour", (-.154, -.053, 1.751 - i * .021), (.082 - .011 * i, .006, .007))
    m.disc("lagoon", (-.154, 0, 1.561), .023, .044, 10)
    m.disc("cloud", (-.154, 0, 1.514), .014, .069, 10)
    path = [(-.154, 0, 1.49), (-.171, -.01, 1.12), (-.17, -.019, .82), (-.116, -.032, .742),
            (-.055, -.035, .762), (-.027, -.04, 1.038)]
    for a, b in zip(path, path[1:]):
        m.rod("foam", a, b, .005, 5)
    m.box("gold", (-.17, -.015, .945), (.028, .026, .071))


def untersuchungslicht(m):
    """Balanced articulated arm, with a circular reflector angled towards the couch."""
    star(m, .307, .033)
    m.collision("Stand", (0, 0, .752), (.378, .378, 1.504))
    m.collision("Reflector", (0, -.566, 1.731), (.396, .836, .42))
    if m.lod == 2:
        m.box("chrome", (0, 0, .718), (.068, .073, 1.436))
        m.beam("porcelain", (0, 0, 1.43), (0, -.753, 1.878), .076)
        m.box("tealcloth", (0, -.744, 1.827), (.36, .362, .13))
        return
    m.disc("zinc", (0, 0, .763), .036, 1.38, 10)
    m.disc("tealcloth", (0, 0, .47), .055, .731, 10)
    joints = [(0, 0, 1.407), (0, -.308, 1.933), (0, -.744, 1.803)]
    for start, end in zip(joints, joints[1:]):
        m.beam("chrome", start, end, .059)
    for x, y, z in joints:
        m.disc("lagoon", (x, y, z), .062, .117, 10, 0)
        if not m.lod:
            m.disc("chrome", (x, y, z), .035, .132, 10, 0)
    m.rod("porcelain", (0, -.821, 1.658), (0, -.744, 1.804), .212, 16, .083)
    m.rod("petrol", (0, -.821, 1.658), (0, -.839, 1.628), .215, 16)
    if not m.lod:
        m.rod("lamp", (0, -.828, 1.655), (0, -.852, 1.616), .183, 20)
        m.rod("zinc", (0, -.852, 1.616), (0, -.884, 1.562), .026)
        for i in range(8):
            a = pi * i / 4
            x, y, z = .112 * cos(a), -.848 + .099 * sin(a), 1.616 - .058 * sin(a)
            m.rod("snow", (x, y, z), (x, y - .015, z - .023), .038, 8)
