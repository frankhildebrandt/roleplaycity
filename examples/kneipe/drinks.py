"""Serving sizes in metres. The pivot of each drink is on the supporting surface."""

from math import cos, sin, sqrt, tau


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


def pils_stamp(m, sides):
    """Print the cutter on the tapered facets, splitting the ink at each vertical edge."""
    step = tau / sides

    def point(u, v):
        y = .093 + .020 * v
        angle = u * sqrt(2) * step
        radius = .034 + (y - .058) * .010 / .087
        r = radius * cos(step / 2) / cos(angle % step - step / 2) + .00008
        return (r * sin(angle), y, r * cos(angle)), ((1 + u) / 2, (1 - v) / 2)

    previous = [point(-1, 0)]
    for i in range(-3, 5):
        u, v = sin(i * tau / 16), cos(i * tau / 16)
        edge = [point(u, -v), point(u, v)] if i < 4 else [point(1, 0)]
        points, uv = zip(*(previous[:1] + edge + previous[1:]))
        m.face("stamp", points, uv, smooth=True)
        previous = edge


def pils(m):
    """Keep 2.2 mm of glass between the drink and the outer wall, right up to the rolled lip."""
    n = m.detail(16, 8, 4)
    seat, lip = (.018, .031), (.169, .045)
    foot = [(0, .032), (.009, .034), seat] if m.close else [(0, .032), seat]
    m.turn(["steel", "glass"] if m.close else "glass", (0, 0, 0), foot, n, bottom="steel")
    wall = [seat]
    if m.close:
        wall.append((.058, .034))
    if m.near:
        wall.append((.145, .044))
    wall.append(lip)
    m.turn("clear", (0, 0, 0), wall, n, caps=False)
    fill = [(y, r - .0022) for y, r in wall]
    edge = fill[-1]
    if m.close:
        fill.append((.174, .0425))
    fill.append((.179, .037))
    m.turn("lager", (0, 0, 0), fill, n, caps=False, wrap=True)
    m.circle("foam", (0, .179, 0), .037, n)
    rim = [lip, (.1701, .0439), edge, lip] if m.close else [lip, edge]
    m.turn("pearl", (0, 0, 0), rim, n, caps=False)
    if m.close:
        pils_stamp(m, n)


def wasserglas(m, *, used=False):
    """Draw the inside before the outside. The used glass shares its 24 facets with the salt trace."""
    n = m.detail(24 if used else 16, 8, 4)
    seat, edge = (.015, .035), (.1065, .043)
    if m.close:
        foot = [(0, .031), (.008, .036), seat, (.011, .027)]
        m.turn(["steel", "glass", "pearl"], (0, 0, 0), foot, n, top="steel")
        inside = (.0135, .032)
        lip = [edge, (.10756, .04256), (.108, .0415), (.10756, .04044), (.1065, .04)]
    else:
        m.turn("glass", (0, 0, 0), [(0, .031), seat], n, top="steel")
        inside = (.015, .032)
        lip = [edge, (.108, .0415), (.1065, .04)]
    m.turn("clear", (0, 0, 0), [lip[-1], inside], n, caps=False)
    m.turn("clear", (0, 0, 0), [seat, edge], n, caps=False)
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
