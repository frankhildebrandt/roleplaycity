"""Serving sizes in metres. The pivot of each drink is on the supporting surface."""

from math import cos, radians, sin


def label(m, paint, r, bottom, top, half_angle):
    n = m.detail(10, 4, 2)
    for i in range(n):
        def point(j, y):
            a = radians(half_angle * (2 * j / n - 1))
            return r * sin(a), y, r * cos(a)
        m.face(paint, [point(i, bottom), point(i + 1, bottom), point(i + 1, top), point(i, top)],
               [(i / n, 1), ((i + 1) / n, 1), ((i + 1) / n, 0), (i / n, 0)])


def bottle(m, dark, lit, paint, cap):
    if not m.near:
        m.turn(dark, (0, 0, 0), [(0, .04), (.17, .04), (.25, .016)], 5)
        return
    n = m.detail(14, 8, 5)
    m.turn([dark, lit, dark, lit], (0, 0, 0),
           [(0, .032), (.008, .039), (.146, .039), (.182, .017), (.24, .015)], n)
    m.disk(cap, (0, .246, 0), .018, .012, n)
    label(m, paint, .0396, .031, .133, 65)
    if m.close:
        m.disk("gold", (0, .213, 0), .0175, .017, 14)
        m.disk(dark, (0, .226, 0), .0165, .006, 14)
        with m.at((0, 0, 0), yaw=76):
            label(m, "glass", .0395, .026, .137, 3)
        m.disk(dark, (0, .016, 0), .0395, .004, 14)


def kaigold(m):
    bottle(m, "brown", "ale", "beer", "honey")


def sanddorn(m):
    bottle(m, "bottle", "green", "soda", "coral")


def roter_priel(m):
    bottle(m, "shadow", "brown", "dark", "teal")


def pils(m):
    if not m.near:
        m.turn("amber", (0, 0, 0), [(0, .03), (.172, .044)], 6)
        return
    n = m.detail(16, 8, 6)
    m.turn(["glass", "ice", "ale", "amber", "milk"], (0, 0, 0),
           [(0, .032), (.009, .034), (.018, .031), (.058, .034), (.145, .044), (.17, .044)], n)
    if m.close:
        m.turn(["pearl", "milk"], (0, 0, 0), [(.168, .045), (.174, .045), (.179, .037)], 16)
        with m.at((0, 0, 0), yaw=47):
            m.rod("ivory", (0, .025, .032), (0, .14, .044), .0017, n=5)
        with m.at((0, .093, .039), pitch=83):
            m.circle("stamp", (0, .001, 0), .021, 14)


def wasserglas(m):
    if not m.near:
        m.disk("glass", (0, .054, 0), .04, .108, 5)
        return
    m.turn(["glass", "pearl", "ice", "glass", "milk", "steel"], (0, 0, 0),
           [(0, .031), (.009, .036), (.015, .035), (.084, .041), (.108, .043), (.108, .04), (.093, .038)],
           m.detail(12, 7, 5))
    if m.close:
        for i in (-1, 1):
            with m.at((0, 0, 0), yaw=i * 55):
                m.rod("pearl", (0, .012, .035), (0, .104, .043), .0018, n=5)


def bierdeckel(m):
    n = m.detail(18, 9, 5)
    m.disk("ivory", (0, .002, 0), .058, .004, n)
    if m.near:
        m.circle("stamp", (0, .0044, 0), .056, n)


def knabberschale(m):
    m.turn(["night", "teal", "honey", "ivory"], (0, 0, 0),
           [(0, .063), (.025, .076), (.072, .114), (.074, .106), (.052, .09)])
    if m.close:
        for i in range(19):
            a, r = i * 2.39, .02 * (i + 1)**.5
            with m.at((r * sin(a), .088 - r * .32, r * cos(a)), yaw=i * 37, roll=17):
                m.slab(("gold", "oak", "honey")[i % 3], (0, 0, 0), (.035, .019, .021), .009)
