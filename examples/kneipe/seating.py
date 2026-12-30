"""Furniture for the seated Lindenholm rig. Keep the top of each cushion at 47 cm."""

from math import cos, sin, tau


def barhocker(m):
    if not m.near:
        m.turn("night", (0, 0, 0), [(0, .22), (.063, .085), (.372, .056)], 7)
        m.disk("red", (0, .419, 0), .229, .102, 7)
    else:
        n = m.detail(28, 10, 7)
        m.turn(["iron", "night", "brass", "night", "brass", "walnut"], (0, 0, 0),
               [(0, .224), (.022, .224), (.056, .118), (.076, .085), (.291, .047),
                (.329, .104), (.368, .214)], n)
        m.turn(["brass", "honey", "wine", "red", "coral", "red"], (0, 0, 0),
               [(.363, .222), (.381, .228), (.394, .228), (.406, .235), (.453, .235),
                (.46, .225), (.47, .208)], n, top="stitched")
        if m.close:
            m.turn("gold", (0, 0, 0), [(.144, .192), (.163, .192), (.163, .176), (.144, .176),
                                       (.144, .192)], n, caps=False)
            for i in range(3):
                with m.at((0, 0, 0), yaw=i * 120):
                    m.rod("brass", (0, .153, .045), (0, .153, .18), .011, n=6)
            for j in range(12):
                a = tau * j / 12
                m.rod("gold", (.233 * sin(a), .419, .233 * cos(a)),
                      (.24 * sin(a), .419, .24 * cos(a)), .009, n=5)
    m.solid("Sitz", (0, .235, 0), (.409, .47, .409))


def polsterbank(m):
    m.box("walnut", (0, .207, 0), (1.92, .37, .571))
    m.box("night", (0, .651, -.239), (1.94, .88, .155))
    m.box("beam", (0, 1.103, -.24), (1.99, .062, .197))
    if m.near:
        m.box("brass", (0, .348, .283), (1.94, .031, .023))
        m.box("beam", (0, .067, 0), (1.97, .081, .592))
        for side in (-1, 1):
            m.slab("wine", (side * .47, .406, .049), (.927, .077, .506))
            m.slab("leather", (side * .47, .449, .049), (.92, .042, .499), steps=4)
            m.box("upright", (side * .954, .665, -.212), (.075, .804, .213))
            m.box("paint", (side * .465, .21, .286), (.856, .178, .018))
        count = m.detail(12, 2, 1)
        for i in range(count):
            x = ((i + .5) / count - .5) * 1.8
            with m.at((x, .772, -.138), pitch=-6):
                m.slab("wine", (0, 0, 0), (1.788 / count, .57, .101), .033)
                m.slab("leather", (0, .002, .023), (1.72 / count, .55, .084), .028, steps=3)
                if m.close:
                    m.rod("honey", (0, .016, .063), (0, .016, .079), .011, n=6)
        if m.close:
            for i in (-1, 1):
                m.box("gold", (0, 1.068, -.24 + i * .093), (1.96, .016, .019))
                m.box("gold", (i * .94, .413, .023), (.016, .017, .504))
    else:
        m.box("red", (0, .43, .031), (1.91, .08, .54))
        m.box("wine", (0, .779, -.123), (1.85, .56, .091))
    m.solid("Bank", (0, .56, 0), (1.95, 1.12, .608))


def stammtisch(m):
    m.slab("beam", (0, .714, 0), (1.92, .078, 1.02), .085, steps=5)
    m.slab("oak", (0, .76, 0), (1.93, .032, 1.034), .084, steps=5)
    for side in (-1, 1):
        m.box("night", (side * .591, .35, 0), (.133, .69, .23))
        m.slab("walnut", (side * .591, .046, 0), (.22, .092, .805))
        if m.near:
            for h in (.131, .603):
                m.slab("brass", (side * .591, h, 0), (.156, .065, .288))
            m.slab("beam", (side * .591, .651, 0), (.23, .059, .785))
    if m.near:
        m.box("beam", (0, .205, 0), (1.36, .108, .103))
        if m.close:
            for z in (-.323, -.108, .108, .323):
                m.box("cedar", (0, .7765, z), (1.918, .0014, .005))
            for side in (-1, 1):
                m.box("gold", (0, .73, side * .511), (1.73, .019, .005))
                for z in (-.382, .382):
                    m.disk("brass", (side * .835, .777, z), .015, .002, n=9)
    m.solid("Tisch", (0, .388, 0), (1.92, .776, 1.02))


def fasstisch(m):
    n = m.detail(40, 12, 8)
    m.turn("staves", (0, 0, 0), [(0, .263), (.115, .292), (.344, .315), (.597, .29), (.706, .26)],
           m.detail(24, 10, 8), wrap=True, top="walnut", bottom="walnut")
    m.turn(["night", "brass", "walnut", "cedar"], (0, 0, 0),
           [(.684, .482), (.726, .493), (.744, .493), (.761, .505), (.776, .496)], n, top="oak")
    if m.near:
        for h, r in ((.049, .282), (.187, .307), (.523, .308), (.64, .289)):
            m.turn("iron", (0, h, 0), [(-.022, r), (.022, r)], m.detail(24, 10, 6))
        if m.close:
            for i in range(12):
                with m.at((0, 0, 0), yaw=i * 30):
                    for y in (.187, .523):
                        m.rod("gold", (0, y, .306), (0, y, .314), .009, n=5)
    m.solid("Fass", (0, .388, 0), (.855, .776, .855))


def teppich(m):
    if not m.near:
        m.box("night", (0, .0045, 0), (2.81, .009, 1.96), omit=("top",))
        m.face("rug", [(-1.405, .009, .98), (1.405, .009, .98), (1.405, .009, -.98), (-1.405, .009, -.98)])
        return
    m.slab("night", (0, .0045, 0), (2.81, .009, 1.96), top="rug")
    if m.close:
        for s in (-1, 1):
            for i in range(28):
                z = (i - 13.5) * .068
                with m.at((s * 1.405, .004, z), yaw=90 * s):
                    m.face("ivory", [(-.019, 0, 0), (-.012, -.002, .039), (.012, -.002, .039), (.019, 0, 0)])
