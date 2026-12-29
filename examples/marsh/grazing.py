"""One resting chestnut, with its weight on three legs and the off hind foot cocked."""

from math import cos, sin, tau

import greenware as gw

from surfaces import CREAM, TAR

COAT, MANE, HOOF = "#94492C", "#432923", "#322B27"


def form(m, paint, sections, horizontal=False, count=12):
    """Loft oval sections along X for the barrel and along Z for the limbs."""
    n = m.sides(count)
    points, faces = [], []
    for x, y, z, u, v in sections:
        for i in range(n):
            a, b = u*cos(tau*i/n), v*sin(tau*i/n)
            points.append((x, y+a, z+b) if horizontal else (x+a, y+b, z))
    end = len(points)-n
    for i in range(1, n-1):
        faces.extend(((0, i+1, i), (end, end+i, end+i+1)))
    for k in range(0, end, n):
        for i in range(n):
            a, b = k+i, k+(i+1) % n
            faces.extend(((a, b, b+n), (a, b+n, a+n)))
    m.put(paint, gw.mesh(points, faces, crease_deg=77))


def leg(m, front, side):
    y = side*.176
    if front:
        knee, ankle, toe = -.546, -.538, -.59
        if side < 0:
            knee, ankle, toe = -.668, -.804, -.884
        top = [(-.55, .646, .085), (-.465, .79, .155), (-.505, .996, .216), (-.481, 1.31, .178)]
    else:
        knee, ankle, toe = .844, .744, .682
        if side > 0:
            knee, ankle, toe = .768, .525, .441
        top = [(.714, .686, .107), (.588, .808, .183), (.572, 1.05, .264), (.622, 1.32, .196)]
    sock = CREAM if side == (1 if front else -1) else COAT
    form(m, HOOF, [(toe-.019, y, 0, .096, .082), (toe, y, .085, .072, .065)], count=10)
    form(m, sock, [(toe, y, .078, .069, .064), (ankle, y, .174, .068, .059),
                   (ankle, y, .229, .052, .044), ((ankle+knee)/2, y, .352, .044, .037)], count=9)
    profile = [((ankle+knee)/2, .352, .044), (knee, .498, .068), *top]
    form(m, COAT, [(x, y, z, r, r*.86) for x, z, r in profile], count=11)


def head(m):
    form(m, COAT, [(-1.43, 0, .108, .096, .093), (-1.396, 0, .24, .093, .093),
                   (-1.345, 0, .40, .124, .103), (-1.254, 0, .528, .173, .139),
                   (-1.242, 0, .649, .138, .128), (-1.258, 0, .706, .076, .071)])
    m.oval("#55322D", (-1.427, 0, .119), (.12, .107, .092), sides=10)
    for sign in (-1, 1):
        m.oval(COAT, (-1.322, sign*.093, .681), (.049, .029, .139), (0, -56, 0), 8)
        m.oval(TAR, (-1.33, sign*.124, .518), (.031, .019, .025), sides=7)
        if m.fine:
            m.oval(TAR, (-1.484, sign*.087, .154), (.029, .014, .02), sides=7)
            m.oval(CREAM, (-1.344, sign*.141, .525), (.006, .004, .005), sides=5)
    if m.near:
        m.rail(CREAM, [(-1.493, 0, .224), (-1.464, 0, .403), (-1.426, 0, .526),
                       (-1.38, 0, .641)], .028, sides=7)


def horse(m):
    m.solid("body", (.061, 0, .75), (1.71, .67, 1.50))
    m.solid("neck", (-1.149, 0, .55), (.746, .321, 1.10))
    for side in (-1, 1):
        leg(m, True, side)
        leg(m, False, side)
    barrel = [(-.778, 1.126, .101, .123), (-.686, 1.154, .262, .278),
              (-.486, 1.188, .344, .408), (-.224, 1.145, .38, .351),
              (.097, 1.118, .396, .354), (.373, 1.18, .335, .328),
              (.595, 1.218, .392, .338), (.814, 1.219, .324, .261), (.93, 1.236, .162, .154)]
    form(m, COAT, [(x, 0, z, w, h) for x, z, w, h in barrel], True, 18)
    form(m, COAT, [(-1.255, 0, .633, .124, .135), (-1.07, 0, .843, .178, .201),
                   (-.866, 0, 1.164, .212, .262), (-.646, 0, 1.262, .23, .294),
                   (-.422, 0, 1.37, .21, .22)], True)
    form(m, MANE, [(-1.276, .01, .701, .053, .101), (-1.054, .071, 1.023, .079, .123),
                   (-.865, .08, 1.351, .086, .142), (-.626, .08, 1.476, .09, .121),
                   (-.414, 0, 1.537, .067, .066)], True)
    head(m)
    form(m, MANE, [(1.144, -.153, .196, .046, .075), (1.065, -.114, .394, .095, .077),
                   (1.014, -.044, .799, .078, .07), (.986, 0, 1.166, .068, .063),
                   (.855, 0, 1.439, .084, .088)], count=10)
    if m.fine:
        for i in range(6):
            y = -.035+i*.011
            m.rail("#5B3526", [(.97, y, 1.31), (1.055, y, .933),
                                (1.103, y-.09, .443), (1.21-i*.016, y-.142, .14+i*.025)],
                   .012, .12, 5)
