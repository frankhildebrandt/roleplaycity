"""Seat surfaces match Lindenholm's fixed sitting animation at about 48 cm."""

from wheels import star


def wartestuhl(m):
    m.collision("Seat", (0, .006, .45), (.614, .592, .90))
    if m.lod == 2:
        m.box("tealcloth", (0, .02, .238), (.52, .48, .476))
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
        if not m.lod:
            m.rod("zinc", (s * .278, .162, .46), (s * .278, .156, .659), .018)
            m.rod("zinc", (s * .278, -.186, .412), (s * .278, -.186, .659), .018)
            m.rounded("esche", (s * .278, -.01, .66), (.067, .453, .038), .031, .007)
            for y in (-.217, .21):
                m.box("rubber", (x, y, .012), (.045, .082, .024))
    if m.lod:
        m.box("tealcloth", (0, -.034, .433), (.536, .493, .089))
        m.box("petrol", (0, .233, .712), (.531, .086, .481), -.16)
        return
    m.rounded("birch", (0, -.031, .409), (.558, .516, .053), .089, .013)
    m.rounded("petrol", (0, -.034, .441), (.532, .497, .076), .083, .023)
    m.rounded("tealcloth", (0, -.034, .459), (.526, .489, .054), .083, .016)
    m.rounded("esche", (0, .247, .706), (.558, .059, .512), .095, .014, True, pitch=-.16)
    m.rounded("petrol", (0, .201, .71), (.509, .057, .428), .079, .016, True, pitch=-.16)
    m.rounded("tealcloth", (0, .182, .719), (.503, .048, .416), .079, .013, True, pitch=-.16)
    for x in (-.155, 0, .155):
        m.disc("jade", (x, .163, .766), .013, .013, 8, 1)


def hocker(m):
    m.collision("Stool", (0, 0, .238), (.46, .46, .476))
    star(m, .246, .028)
    if m.lod == 2:
        m.box("steel", (0, 0, .235), (.089, .089, .33))
        m.box("petrol", (0, 0, .436), (.367, .367, .096))
        return
    n = 20 if not m.lod else 8
    m.disc("marine", (0, 0, .174), .048, .215, n)
    m.disc("chrome", (0, 0, .331), .031, .152, n)
    m.disc("petrol", (0, 0, .433), .209, .083, n)
    if not m.lod:
        m.disc("gold", (0, 0, .419), .213, .012, n)
        m.rod("tealcloth", (0, 0, .469), (0, 0, .487), .21, n, .189)
        m.rod("zinc", (0, 0, .379), (.186, -.105, .35), .012)
        m.box("marine", (.168, -.10, .35), (.082, .067, .022))


def tisch(m):
    m.collision("Table", (0, 0, .268), (.675, .675, .536))
    n = (28, 12, 6)[m.lod]
    m.disc("marine", (0, 0, .036), .292, .07, n)
    m.disc("petrol", (0, 0, .278), .059, .459, n)
    m.disc("esche" if not m.lod else "birch", (0, 0, .51), .383, .053, n)
    if not m.lod:
        m.disc("gold", (0, 0, .491), .386, .014, n)
        m.disc("brass", (0, 0, .089), .084, .047, n)
        m.rod("steel", (0, 0, .406), (0, 0, .49), .087, n, .199)
