"""Wall accessories are hung from the back centre. The light hangs from its top."""


def uhr(m):
    n = (40, 20, 8)[m.lod]
    m.disc("marine", (0, -.046, 0), .311, .092, n, 1)
    if not m.lod:
        m.disc("brass", (0, -.091, 0), .291, .025, n, 1)
    m.dial("zeit", (0, -.106, 0), .273, n)


def bild(m):
    m.box("oak", (0, -.04, 0), (1.76, .08, 1.16))
    if m.lod < 2:
        m.print("hafen", (0, -.091, 0), 1.488, .93)
    if not m.lod:
        m.box("chalk", (0, -.047, 0), (1.665, .078, 1.066))
        for x in (-.858, .858):
            m.box("esche", (x, -.082, 0), (.039, .015, 1.16))


def spender(m):
    m.smooth_rounds = True
    if m.lod:
        m.box("porcelain", (0, -.057, 0), (.193, .114, .278))
        if m.lod == 1:
            m.box("petrol", (0, -.109, .032), (.147, .039, .176))
            m.box("steel", (0, -.095, -.284), (.192, .19, .035))
        return
    m.rounded("emaille", (0, -.057, 0), (.193, .114, .278), .034, .012, True, steps=2)
    m.rounded("petrol", (0, -.109, .032), (.147, .039, .176), .023, .008, True, steps=2)
    m.rounded("steel", (0, -.095, -.284), (.192, .19, .035), .029, steps=2, rim=(.009, .013))
    m.box("chrome", (0, -.02, -.179), (.154, .026, .204))
    m.rounded("aqua", (0, -.13, .032), (.027, .012, .103), .012, upright=True)
    for i in range(4):
        m.box("foam", (-.006, -.137, .013 + i * .018), (.011, .003, .003))
    m.disc("marine", (0, -.069, -.15), .021, .039, 12)
    m.disc("chrome", (0, -.069, -.175), .012, .023, 10)
    m.rod("zinc", (0, -.061, .126), (0, -.205, .189), .012)
    m.rounded("chrome", (0, -.193, .187), (.062, .081, .012), .022, .004, steps=2)


def leuchte(m):
    n = (24, 10, 6)[m.lod]
    m.disc("marine", (0, 0, -.038), .145, .076, n)
    m.disc("brass", (0, 0, -.172), .022, .215, n)
    m.disc("petrol", (0, 0, -.323), .442, .12, n)
    m.disc("lamp", (0, 0, -.389), .394, .052, n)
    if not m.lod:
        m.disc("gold", (0, 0, -.364), .448, .027, n)
        m.rod("jade", (0, 0, -.263), (0, 0, -.224), .437, n, .34)


def versorgung(m):
    m.smooth_rounds = True
    if m.lod:
        m.box("steel", (0, -.064, 0), (1.91, .128, .267))
    else:
        m.rounded("edelstahl", (0, -.064, 0), (1.91, .128, .267), .037, .014, True)
    if m.lod == 2:
        return
    m.box("snow", (0, -.112, 0), (1.87, .044, .218))
    m.box("petrol", (0, -.128, .087), (1.85, .032, .046))
    m.box("lamp", (0, -.07, -.144), (1.65, .072, .023))
    if not m.lod:
        for i, colour in enumerate(("gold", "aqua", "sky")):
            x = -.748 + .156 * i
            m.disc("zinc", (x, -.143, -.021), .06, .035, 18, 1)
            m.disc(colour, (x, -.167, -.021), .049, .029, 18, 1)
            m.disc("marine", (x, -.181, -.021), .023, .017, 12, 1)
        for i in range(3):
            x = .285 + i * .137
            m.box("chrome", (x, -.151, -.015), (.122, .036, .122))
            m.disc("slate", (x, -.175, -.015), .044, .022, 16, 1)
            for s in (-1, 1):
                m.disc("ink", (x + .017 * s, -.188, -.015), .008, .015, 6, 1)
        m.box("marine", (.796, -.148, -.012), (.139, .04, .133))
        m.disc("salmon", (.796, -.18, -.012), .041, .033, 16, 1)
        for i in range(7):
            m.box("zinc", (-.11 + .034 * i, -.137, -.012), (.01, .012, .068))
