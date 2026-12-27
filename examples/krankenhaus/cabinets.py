"""Freestanding casework, mobile treatment cart and separate instrument tray."""

from wheels import chassis


def drawer(m, x, y, z, width, height, colour):
    m.box(colour, (x, y, z), (width, .046, height))
    if m.lod:
        return
    m.box("chrome", (x, y - .029, z + .018), (width * .53, .021, .04))
    m.box("slate", (x, y - .043, z + .014), (width * .425, .014, .02))
    m.box("snow", (x - width * .393, y - .026, z), (width * .115, .01, .043))


def rollwagen(m):
    m.collision("Cart", (0, 0, .471), (.761, .527, .942))
    if m.lod == 2:
        m.box("porcelain", (0, 0, .471), (.672, .49, .942))
        m.box("lagoon", (0, -.233, .519), (.584, .047, .656))
        return
    chassis(m, .531, .366, .051, "marine")
    m.box("porcelain", (0, 0, .53), (.655, .458, .707))
    m.box("marine", (0, -.217, .514), (.591, .04, .642))
    m.box("lagoon", (0, 0, .178), (.692, .485, .068))
    for i, colour in enumerate(("tealcloth", "aqua", "foam", "salmon")):
        drawer(m, 0, -.241, .291 + .149 * i, .55, .136, colour)
    if m.lod:
        m.box("petrol", (0, 0, .909), (.701, .538, .064))
        return
    m.rounded("petrol", (0, 0, .886), (.718, .523, .068), .061, .016)
    m.rounded("snow", (0, 0, .923), (.671, .494, .037), .042, .01)
    for s in (-1, 1):
        m.rod("chrome", (.306, s * .178, .745), (.419, s * .178, .931), .018)
        m.box("zinc", (s * .306, -.234, .535), (.033, .027, .583))
        m.box("steel", (s * .339, .012, .947), (.016, .48, .054))
    m.box("steel", (0, .244, .947), (.662, .017, .054))
    m.disc("slate", (.419, 0, .931), .022, .393, 10, 1)
    m.rounded("gold", (-.381, .006, .579), (.136, .282, .207), .037, .017)
    m.rounded("coral", (-.381, .006, .692), (.142, .29, .039), .035)
    m.box("porcelain", (-.451, .006, .586), (.008, .173, .101))


def nachttisch(m):
    m.collision("Cabinet", (0, 0, .398), (.57, .525, .796))
    m.box("porcelain", (0, 0, .379), (.527, .489, .758))
    m.box("esche" if not m.lod else "birch", (0, 0, .769), (.589, .537, .055))
    if m.lod == 2:
        return
    m.box("slate", (0, 0, .048), (.486, .431, .091))
    drawer(m, 0, -.241, .625, .467, .179, "foam")
    m.box("darkwood", (0, -.24, .45), (.463, .021, .154))
    m.box("birch", (0, -.243, .382), (.46, .038, .025))
    drawer(m, 0, -.241, .231, .467, .257, "porcelain")
    if not m.lod:
        for i, colour in enumerate(("salmon", "chalk", "lagoon")):
            m.box(colour, (-.041 + .011 * i, -.24, .418 + i * .027), (.273, .033, .023))


def schrank(m):
    m.collision("Locker", (0, 0, 1.065), (1.182, .52, 2.13))
    m.box("porcelain", (0, 0, 1.063), (1.155, .444, 2.126))
    m.box("lagoon", (0, 0, 2.132), (1.211, .521, .063))
    if m.lod == 2:
        return
    m.box("slate", (0, 0, .057), (1.101, .403, .114))
    for s in (-1, 1):
        x = .279 * s
        m.box("haze", (x, -.242, .522), (.537, .054, .788))
        m.box("steel", (x, -.241, 1.523), (.536, .047, 1.104))
        m.box("harbour", (x, -.268, 1.523), (.466, .021, 1.032))
        if m.lod:
            continue
        for i in range(3):
            y = 1.036 + i * .328
            m.box("foam", (x, -.281, y), (.463, .021, .021))
            for j in range(4):
                colour = ("chalk", "ice", "peach", "aqua")[(j + i) % 4]
                h = .196 if j % 3 else .144
                m.box(colour, (x - .165 + .109 * j, -.281, y + h / 2 + .013), (.086, .011, h))
                m.box("steel", (x - .165 + .109 * j, -.29, y + .064), (.084, .009, .021))
        for z in (.811, 1.121):
            m.box("marine", (s * .085, -.307, z), (.026, .037, .151))
    if not m.lod:
        m.box("esche", (0, -.026, .949), (1.171, .556, .052))


def schale(m):
    m.box("chrome", (0, 0, .009), (.407, .264, .018))
    if m.lod == 2:
        return
    for s in (-1, 1):
        m.box("steel", (s * .20, 0, .024), (.013, .264, .042))
        m.box("steel", (0, s * .128, .024), (.408, .011, .042))
    if not m.lod:
        for x in (-.127, -.044):
            m.disc("snow", (x, .049, .054), .037, .073, 12)
            m.disc("foam", (x, .049, .091), .016, .006, 10)
        m.box("porcelain", (-.085, -.051, .028), (.144, .078, .019))
        for x in (.037, .094, .151):
            m.disc("lagoon", (x, .02, .029), .013, .142, 8, 1)
            m.disc("zinc", (x, -.071, .029), .007, .057, 6, 1)
