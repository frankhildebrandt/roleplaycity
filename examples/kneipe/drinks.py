"""Serving sizes in metres. The pivot of each drink is on the supporting surface."""

from math import cos, sin


def bottle(m, dark, paint, cap):
    """The label, neck foil and edge glints share a seam opposite the guest."""
    if not m.near:
        m.turn(dark, (0, 0, 0), [(0, .04), (.17, .04), (.25, .016)], 5)
        return
    if m.close:
        profile = [(0, .033), (.012, .039), (.136, .039), (.149, .0375),
                   (.161, .031), (.182, .017), (.24, .015)]
        m.turn([cap, "gold"], (0, 0, 0),
               [(.237, .019), (.248, .019), (.252, .016)], 12, top="stamp")
    else:
        profile = [(0, .039), (.144, .039), (.181, .017), (.24, .016)]
        m.disk(cap, (0, .246, 0), .018, .012, 8)
    m.turn(paint, (0, 0, 0), profile, m.detail(18, 8, 5), wrap=True, top=dark, bottom=dark)


def kaigold(m):
    bottle(m, "brown", "beer", "honey")


def sanddorn(m):
    bottle(m, "bottle", "soda", "coral")


def roter_priel(m):
    bottle(m, "shadow", "dark", "teal")


def pils(m):
    if not m.near:
        m.turn("amber", (0, 0, 0), [(0, .03), (.172, .044)], 6)
        return
    n = m.detail(24, 8, 6)
    m.turn(["glass", "ice", "ale", "amber", "milk"], (0, 0, 0),
           [(0, .032), (.009, .034), (.018, .031), (.058, .034), (.145, .044), (.17, .044)], n)
    if m.close:
        m.turn(["pearl", "milk"], (0, 0, 0), [(.168, .045), (.174, .045), (.179, .037)], n, top="foam")
        with m.at((0, 0, 0), yaw=47):
            m.rod("ivory", (0, .025, .032), (0, .14, .044), .0017, n=5)
        with m.at((0, .093, .039), pitch=83):
            m.circle("stamp", (0, .001, 0), .021, 14)


def wasserglas(m, *, used=False):
    """Keep the heavy foot and roll the lip around an open, empty tumbler."""
    n = m.detail(24, 8, 6)
    seat, edge = (.015, .035), (.1065, .043)
    if m.close:
        foot = [(0, .031), (.008, .036), seat, (.014, .032), (.011, .027)]
        m.turn(["steel", "glass", "pearl", "glass"], (0, 0, 0), foot, n, top="steel")
    else:
        m.turn("glass", (0, 0, 0), [(0, .031), seat], n, top="steel")
    m.turn("clear", (0, 0, 0), [seat, edge], n, caps=False)
    if m.close:
        lip = [edge, (.10756, .04256), (.108, .0415), (.10756, .04044), (.1065, .04)]
    else:
        lip = [edge, (.108, .0415), (.1065, .04)]
    if used and m.near:
        middle = len(lip) // 2
        m.turn("brine", (0, 0, 0), lip[:middle+1], n, caps=False, wrap=True)
        m.turn("inside", (0, 0, 0), lip[middle:], n, caps=False, wrap=True)
        lip = lip[-1:]
    m.turn("pearl", (0, 0, 0), lip + [edge], n, caps=False)


def bierdeckel(m):
    n = m.detail(32, 9, 5)
    if m.near:
        m.turn(["ivory", "honey"], (0, 0, 0), [(0, .058), (.003, .058), (.004, .056)], n, top="stamp")
    else:
        m.disk("ivory", (0, .002, 0), .058, .004, n)


def knabberschale(m):
    m.turn(["night", "teal", "honey", "ivory"], (0, 0, 0),
           [(0, .063), (.025, .076), (.072, .114), (.074, .106), (.052, .09)], m.detail(32, 10, 6))
    if m.close:
        for i in range(19):
            a, r = i * 2.39, .02 * (i + 1)**.5
            with m.at((r * sin(a), .088 - r * .32, r * cos(a)), yaw=i * 37, roll=17):
                m.slab(("gold", "oak", "honey")[i % 3], (0, 0, 0), (.035, .019, .021), .009)
