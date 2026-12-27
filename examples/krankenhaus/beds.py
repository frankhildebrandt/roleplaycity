"""Height-adjustable examination couch and wheeled ward bed. The foot ends face -Y."""

from wheels import chassis


def scissors(m):
    chassis(m, .57, 1.43, .06)
    for s in (-1, 1):
        m.box("porcelain", (s * .254, 0, .199), (.103, 1.52, .083))
        m.box("steel", (s * .218, 0, .659), (.11, 1.514, .077))
        for t in (-1, 1):
            x = s * (.226 + t * .032)
            m.beam("lagoon" if t == 1 else "slate", (x, t * .56, .229), (x, -t * .56, .659),
                   .066, .059)
        if not m.lod:
            for y, z in ((.56, .235), (-.56, .235), (.56, .659), (-.56, .659), (0, .444)):
                m.disc("zinc", (s * .255, y, z), .047, .119, 12, 0)
                m.disc("chrome", (s * .312, y, z), .021, .02, 8, 0)
            m.box("petrol", (s * .326, -.527, .177), (.089, .281, .038))
            m.box("gold", (s * .358, -.527, .194), (.038, .151, .023))
    if not m.lod:
        m.rod("steel", (0, -.562, .22), (0, .127, .449), .061, 10)
        m.rod("chrome", (0, .115, .446), (0, .627, .626), .033, 10)
        for y, z in ((-.562, .22), (.627, .626)):
            m.disc("gunmetal", (0, y, z), .031, .435, 10, 0)


def liege(m):
    m.collision("Couch", (0, 0, .43), (.765, 1.99, .86))
    m.collision("Head", (0, .714, .976), (.745, .576, .235))
    angle = .463
    if m.lod == 2:
        m.box("steel", (0, 0, .352), (.54, 1.42, .704))
        m.box("tealcloth", (0, -.301, .78), (.736, 1.42, .152))
        m.box("tealcloth", (0, .692, .939), (.736, .649, .152), angle)
        return
    scissors(m)
    m.box("porcelain", (0, -.152, .708), (.742, 1.636, .092))
    m.box("marine", (0, .73, .873), (.668, .647, .065), angle)
    if m.lod:
        m.box("lagoon", (0, -.299, .808), (.75, 1.415, .109))
        m.box("lagoon", (0, .694, .945), (.75, .642, .124), angle)
        return
    for y, length in ((-.743, .532), (-.034, .863)):
        m.rounded("petrol", (0, y, .791), (.765, length, .093), .055, .019)
        m.rounded("tealcloth", (0, y, .837), (.758, length - .004, .064), .052, .017)
    m.rounded("lagoon", (0, .693, .951), (.758, .626, .124), .051, .022, pitch=angle)
    m.rounded("linen", (0, .778, 1.099), (.627, .237, .089), .061, .031, pitch=angle)
    for s in (-1, 1):
        x = .356 * s
        m.disc("zinc", (x, .418, .766), .065, .075, 12, 0)
        m.disc("gold", (x * 1.12, .418, .766), .029, .028, 10, 0)
        m.rod("gunmetal", (.219 * s, .536, .711), (.219 * s, .91, .916), .022)
        m.box("marine", (s * .373, -.169, .704), (.023, .294, .081))
        for i, colour in enumerate(("aqua", "gold", "ice")):
            m.disc(colour, (s * .389, -.241 + .072 * i, .704), .021, .016, 8, 0)
        m.box("zinc", (s * .304, .977, .958), (.029, .29, .046), angle)
    m.disc("linen", (0, 1.10, 1.002), .068, .56, 14, 0)
    m.disc("sand", (0, 1.10, 1.002), .027, .61, 10, 0)


def endboard(m, s):
    y = s * 1.081
    h = .938 if s < 0 else 1.084
    for t in (-1, 1):
        m.box("chrome", (t * .404, y, .686), (.055, .039, .481))
    m.rounded("porcelain", (0, y, h - .138), (.99, .078, .362), .069, .017, True)
    m.rounded("jade", (0, y + s * .044, h - .117), (.816, .022, .155), .041, upright=True)
    m.rounded("petrol", (0, y + s * .056, h - .10), (.41, .016, .057), .026, upright=True)
    m.rounded("birch", (0, y, h + .038), (.892, .097, .036), .042, .008)


def bett(m):
    m.collision("Bed", (0, 0, .462), (1.078, 2.226, .924))
    if m.lod == 2:
        m.box("steel", (0, 0, .286), (.755, 1.74, .572))
        m.box("snow", (0, 0, .632), (.989, 2.20, .231))
        m.box("sky", (0, -.30, .762), (1, 1.521, .097))
        return
    chassis(m, .765, 1.72, .077)
    m.box("steel", (0, 0, .243), (.652, 1.784, .081))
    for s in (-1, 1):
        m.box("chrome", (0, s * .586, .409), (.41, .175, .31))
        m.box("zinc", (0, s * .586, .351), (.46, .22, .174))
    m.box("marine", (0, 0, .541), (1.005, 2.195, .118))
    if m.lod:
        m.box("porcelain", (0, 0, .677), (.948, 2.085, .17))
        m.box("sky", (0, -.296, .76), (.986, 1.521, .09))
        for s in (-1, 1):
            m.box("chrome", (0, s * 1.063, .838), (.981, .08, .388))
        return
    m.rounded("snow", (0, 0, .673), (.96, 2.089, .175), .082, .041)
    m.rounded("shadeblue", (0, -.276, .749), (.99, 1.517, .104), .076, .028)
    m.rounded("sky", (0, -.278, .787), (.987, 1.50, .076), .068, .024)
    m.rounded("cloud", (0, .382, .821), (.989, .187, .053), .053, .016)
    for i in range(-3, 4):
        m.box("cloud", (i * .123, -.339, .825), (.008, 1.213, .003))
    for y in (-.843, -.807):
        m.box("linen", (0, y, .829), (.976, .019, .008))
    for s in (-1, 1):
        endboard(m, s)
        for y in (-.499, .533):
            x = s * .511
            for t in (-1, 1):
                m.rod("zinc", (x, y + t * .32, .507), (x, y + t * .32, .844), .02)
            m.box("porcelain", (x, y, .702), (.047, .671, .041))
            m.rounded("porcelain", (x, y, .846), (.071, .79, .062), .033, .012)
            m.box("lagoon", (x * 1.069, y, .845), (.011, .423, .026))


def kissen(m):
    if m.lod == 2:
        m.box("linen", (0, 0, .072), (.69, .406, .144))
        return
    if m.lod:
        m.rounded("linen", (0, 0, .076), (.725, .437, .152), .117, steps=1)
        return
    m.rounded("snow", (0, 0, .072), (.719, .448, .149), .116, .054)
    m.rounded("ice", (0, 0, .077), (.731, .459, .014), .115)
    m.rounded("linen", (0, 0, .137), (.618, .35, .074), .13, .034)
