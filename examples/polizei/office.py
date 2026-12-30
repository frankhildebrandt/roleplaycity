"""Desk accessories have no player collision. Their pivots sit on the work surface."""

from math import cos, sin, tau

from examples.glow import screen
import paper


def revierkarte(m, artwork=paper.chart):
    m.box("veneer", (0, -.047, .707), (2.18, .094, 1.414), .024)
    if m.lod < 2:
        m.box("lime", (0, -.093, .707), (2.086, .027, 1.314))
        if not m.lod:
            for x in (-1.05, 1.05):
                for z in (.054, 1.36):
                    m.disc("brass", (x, -.092, z), .017, .021, "+y", 8)
    m.panel(artwork(), (0, -.11, .707), 2, 1.25)


def funkgeraet(m, artwork=paper.channel):
    """Desktop radio with a captive handset, spiral lead and separate aerial rings."""
    m.box("enamel", (0, .002, .088), (.318, .212, .148), .021)
    if m.lod == 2:
        m.box("carbon", (.186, -.049, .095), (.066, .112, .172))
        return
    m.box("carbon", (0, -.109, .09), (.296, .031, .126), .009)
    m.box("ink", (-.023, -.128, .099), (.135, .016, .067))
    m.panel(artwork(), (-.023, -.137, .099), .115, .052)
    m.disc("coal", (-.122, .06, .315), .008, .333, sides=8)
    m.disc("slate", (-.122, .06, .183), .024, .053, sides=8)
    m.box("slate", (.166, -.018, .073), (.104, .103, .126), .014)
    m.box("ink", (.202, -.064, .127), (.087, .069, .159), .026, (-12, 0, -8))
    m.disc("silver", (.112, -.136, .097), .032, .046, "+y", 12)
    if m.lod == 0:
        m.disc("coal", (.112, -.155, .097), .029, .028, "+y", 16)
        m.box("gold", (.101, -.171, .115), (.006, .005, .012))
        for i in range(4):
            m.box("ink", (-.131+i*.011, -.127, .089), (.006, .012, .074))
            m.box("steel", (-.074+i*.03, -.132, .044), (.018, .016, .012))
        for i in range(8):
            m.box("carbon", (-.067+i*.026, .004, .163), (.013, .164, .006))
        m.box("salmon", (.247, -.059, .137), (.016, .028, .05), .004)
        for i in range(4):
            m.box("slate", (.198, -.098, .138+i*.012), (.057, .013, .004))
        m.disc("leaf", (.069, -.128, .135), .009, .011, "+y", 8)
        m.disc("brass", (-.122, .06, .214), .014, .014, sides=10)
        cable = [(.052, -.13, .047), (.056, -.171, .022)]
        for i in range(41):
            a = tau*i/5
            cable.append((.063+i*.00316, -.18+.012*cos(a), .016+.012*sin(a)))
        cable.extend(((.204, -.157, .024), (.204, -.084, .074)))
        m.pipe("coal", cable, .0038, sides=5)
        for x in (-.115, .115):
            m.box("ink", (x, 0, .011), (.042, .191, .022))


def notebook(m, artwork=paper.screen):
    m.box("carbon", (0, 0, .013), (.416, .288, .026), .01)
    m.box("brushed", (0, .165, .143), (.41, .024, .257), .009, (-14, 0, 0))
    if m.lod == 2:
        return
    m.panel(screen(artwork()), (0, .151, .146), .384, .225, turn=(-14, 0, 0))
    if not m.lod:
        m.panel(paper.keys(), (0, .034, .0265), .383, .133, (-90, 0, 0))
        m.box("steel", (0, -.082, .026), (.126, .07, .002))
        m.disc("navy", (0, .135, .022), .016, .359, "+x", 12)
        m.box("teal", (0, .178, .142), (.068, .004, .032), turn=(-14, 0, 0))
        m.disc("mint", (.171, -.146, .013), .004, .004, "+y", 8)


def akten(m, artwork=paper.report):
    if m.lod == 2:
        m.box("oak", (0, 0, .055), (.281, .372, .11))
        return
    for i, colour in enumerate(("blue", "gold", "salmon")):
        with m.frame((0, 0, i*.037), (5, -4, 0)[i]):
            m.box(colour, (0, 0, .0185), (.268, .36, .037), .006)
            if not m.lod:
                m.box("linen", (.008, -.003, .019), (.255, .36, .025))
                m.box(colour, (-.067+i*.065, .182, .031), (.076, .031, .005))
                m.box("silver", (-.105, 0, .038), (.019, .096, .004))
    m.panel(artwork(), (.012, -.003, .1115), .184, .272, turn=(-90, 0, -3))


def formular(m, artwork=paper.report):
    m.box("veneer", (0, 0, .006), (.27, .366, .012), .005)
    if m.lod == 2:
        return
    m.box("paper", (0, 0, .014), (.229, .33, .007))
    m.panel(artwork(), (0, 0, .018), .22, .304, (-90, 0, 0))
    if not m.lod:
        m.box("steel", (0, .157, .023), (.12, .039, .015), .004)
        m.disc("blue", (.123, -.033, .02), .007, .149, "+y", 8)
        m.disc("gold", (.123, .02, .02), .008, .02, "+y", 8)


def becher(m):
    """Glazed porcelain mug, open handle and crema ring under the rolled lip."""
    if m.lod == 2:
        m.disc("white", (0, 0, .057), .049, .114, sides=8)
        return
    sides = 32 if not m.lod else 20
    m.lathe("white", (0, 0, 0), [(.034, 0), (.035, .006), (.043, .01), (.048, .022),
                                  (.052, .111), (.048, .116), (.044, .111), (.044, .081)], sides)
    m.disc("nut", (0, 0, .095), .045, .007, sides=sides)
    m.pipe("white", [(.041, 0, .087), (.089, 0, .09), (.081, 0, .036), (.044, 0, .024)],
           .0075, .017, sides=12 if not m.lod else 6)
    if not m.lod:
        m.lathe("spruce", (0, 0, 0), [(.052, .106), (.053, .112), (.05, .117),
                                       (.046, .117), (.043, .113), (.043, .106)], sides)
        m.disc("bark", (0, 0, .098), .041, .003, sides=sides)
        m.disc("spruce", (0, 0, .014), .046, .004, sides=sides)


def pinnwand(m, artwork=paper.notices):
    m.box("veneer", (0, -.045, .611), (2, .09, 1.222), .017)
    if m.lod < 2:
        m.box("nut", (0, -.09, .611), (1.946, .018, 1.164))
        if not m.lod:
            m.box("maple", (0, -.125, .065), (2.037, .103, .068), .012)
            for x in (-.936, .936):
                m.disc("brass", (x, -.092, 1.182), .017, .015, "+y", 8)
    m.panel(artwork(), (0, -.106, .625), 1.846, 1.101)
