"""Furniture for the seated Lindenholm rig. Keep the top of each cushion at 47 cm."""

from math import cos, sin, tau


def barhocker(m):
    if not m.near:
        m.disk("night", (0, .186, 0), .095, .372, 5)
        m.disk("red", (0, .419, 0), .229, .102, 7)
    else:
        n = m.detail(18, 9, 7)
        m.turn(["iron", "night", "brass", "night", "brass", "walnut"], (0, 0, 0),
               [(0, .224), (.022, .224), (.056, .118), (.076, .085), (.291, .047),
                (.329, .104), (.368, .214)], n)
        m.turn(["brass", "honey", "wine", "red", "coral", "red"], (0, 0, 0),
               [(.363, .222), (.381, .228), (.394, .228), (.406, .235), (.453, .235),
                (.46, .225), (.47, .208)], n)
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
    m.box("walnut", (0, .207, 0), (1.94, .37, .571))
    m.box("night", (0, .651, -.239), (1.94, .88, .155))
    m.box("beam", (0, 1.103, -.24), (1.99, .062, .197))
    if m.near:
        m.box("brass", (0, .348, .283), (1.94, .031, .023))
        m.box("beam", (0, .067, 0), (1.97, .081, .592))
        for side in (-1, 1):
            m.slab("wine", (side * .47, .406, .049), (.927, .077, .506))
            m.slab("red", (side * .47, .449, .049), (.92, .042, .499))
            m.box("upright", (side * .954, .665, -.212), (.075, .804, .213))
            m.box("paint", (side * .465, .21, .286), (.856, .178, .018))
        count = m.detail(12, 2, 1)
        for i in range(count):
            x = ((i + .5) / count - .5) * 1.8
            with m.at((x, .772, -.138), pitch=-6):
                m.slab("wine", (0, 0, 0), (1.788 / count, .57, .101), .033)
                m.slab("red", (0, .002, .023), (1.72 / count, .55, .084), .028)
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
    m.slab("beam", (0, .714, 0), (1.92, .078, 1.02), .085)
    m.slab("oak", (0, .76, 0), (1.93, .032, 1.034), .084)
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
    n = m.detail(20, 10, 6)
    m.turn("beam", (0, 0, 0), [(0, .263), (.115, .292), (.344, .315), (.597, .29), (.706, .26)], n)
    m.disk("night", (0, .715, 0), .493, .062, n)
    m.disk("oak", (0, .759, 0), .505, .034, n)
    if m.near:
        for h, r in ((.049, .282), (.187, .307), (.523, .308), (.64, .289)):
            m.disk("iron", (0, h, 0), r, .044, n)
        if m.close:
            for i in range(12):
                with m.at((0, 0, 0), yaw=i * 30):
                    for y in (.187, .523):
                        m.rod("gold", (0, y, .306), (0, y, .314), .009, n=5)
            m.turn("honey", (0, 0, 0), [(.721, .494), (.735, .494)], n, caps=False)
    m.solid("Fass", (0, .388, 0), (.855, .776, .855))


def teppich(m):
    m.slab("night", (0, .004, 0), (2.81, .008, 1.96))
    if m.near:
        with m.at((0, .009, 0), pitch=-90):
            m.panel("rug", (0, 0, 0), 2.79, 1.94)
        if m.close:
            for s in (-1, 1):
                for i in range(28):
                    m.box("ivory", (s * 1.418, .003, (i - 13.5) * .068), (.051, .006, .035))
