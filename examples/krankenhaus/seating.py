"""Seat surfaces match Lindenholm's fixed sitting animation at about 48 cm."""

from wheels import star


def wartestuhl(m):
    m.smooth_rounds = True
    m.collision("Seat", (0, .006, .45), (.614, .592, .90))
    if m.lod == 2:
        for x in (-.239, .239):
            m.box("marine", (x, -.064, .2075), (.054, .14, .415))
        m.box("tealcloth", (0, -.034, .436), (.536, .493, .096))
        m.box("petrol", (0, .24, .709), (.535, .092, .484))
        return
    for s in (-1, 1):
        x = s * .239
        m.beam("marine", (x, -.242, .028), (x, -.159, .415), .034)
        m.beam("marine", (x, .237, .028), (x, .13, .408), .034)
        m.beam("marine", (x, .14, .405), (x, .293, .855), .036)
        m.box("marine", (x, 0, .394), (.05, .441, .036))
        foot = 0 if m.lod else .006
        m.box("marine", (x, -.003, (.036 + foot) / 2), (.034, .513, .036 - foot))
        if m.lod:
            m.box("birch", (s * .278, -.01, .66), (.067, .453, .038))
            m.box("zinc", (s * .278, -.028, .528), (.041, .063, .242))
        else:
            m.rod("zinc", (s * .278, .162, .412), (s * .278, .156, .659), .018)
            m.rod("zinc", (s * .278, -.186, .412), (s * .278, -.186, .659), .018)
            m.rounded("esche", (s * .278, -.01, .66), (.067, .453, .038), .031, .007)
            for y in (-.217, .21):
                m.box("rubber", (x, y, .012), (.045, .082, .024))
    if m.lod:
        m.box("tealcloth", (0, -.034, .433), (.536, .493, .089))
        m.box("petrol", (0, .233, .712), (.531, .086, .481), -.16)
        return
    m.rounded("esche", (0, -.031, .409), (.558, .516, .053), .089, .013)
    m.rounded("petrol", (0, -.034, .441), (.532, .497, .076), .083, .023)
    m.rounded("polster", (0, -.034, .459), (.526, .489, .054), .083, .016, steps=4)
    m.rounded("esche", (0, .247, .706), (.558, .059, .512), .095, .014, True, pitch=-.16)
    m.rounded("petrol", (0, .201, .71), (.509, .057, .428), .079, .016, True, pitch=-.16)
    m.rounded("polster", (0, .182, .719), (.503, .048, .416), .079, .013, True, pitch=-.16)
    for x in (-.155, 0, .155):
        m.disc("petrol", (x, .166, .766), .015, .012, 12, 1)
        m.disc("jade", (x, .159, .766), .011, .006, 12, 1)


def hocker(m):
    m.smooth_rounds = True
    m.collision("Stool", (0, 0, .238), (.46, .46, .476))
    star(m, .246, .028)
    if m.lod == 2:
        m.box("steel", (0, 0, .235), (.089, .089, .33))
        m.disc("petrol", (0, 0, .436), .206, .096, 6)
        return
    n = 20 if not m.lod else 8
    m.disc("marine", (0, 0, .174), .048, .215, n)
    m.disc("chrome", (0, 0, .331), .031, .152, n)
    if m.lod:
        m.disc("petrol", (0, 0, .433), .209, .083, n)
    else:
        m.turned("petrol", [(.391, .185), (.403, .209), (.444, .209)], 28)
        m.disc("gold", (0, 0, .419), .213, .012, n)
        m.turned("polster", [(.43, .204), (.443, .211), (.467, .207), (.484, .185), (.487, .149)], 28)
        m.rod("zinc", (0, 0, .379), (.186, -.105, .35), .012)
        m.box("marine", (.168, -.10, .35), (.082, .067, .022))


def tisch(m):
    m.smooth_rounds = True
    m.collision("Table", (0, 0, .268), (.675, .675, .536))
    n = (28, 12, 6)[m.lod]
    m.disc("petrol", (0, 0, .278), .059, .459, 8 if m.lod == 1 else n)
    if m.lod:
        m.disc("marine", (0, 0, .036), .292, .07, n)
        m.disc("birch", (0, 0, .51), .383, .053, n)
    else:
        m.turned("marine", [(0, .283), (.018, .292), (.05, .282), (.071, .095)], n)
        m.turned("esche", [(.4835, .369), (.492, .383), (.524, .383), (.5365, .371)], 36)
        m.disc("gold", (0, 0, .491), .386, .014, n)
        m.disc("brass", (0, 0, .089), .084, .047, n)
        m.rod("steel", (0, 0, .406), (0, 0, .49), .087, n, .199)
