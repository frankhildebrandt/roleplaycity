"""The Watch. A life-and-a-half size uniformed officer saluting the street."""
from math import cos, sin, tau

import numpy as np

from bronze import cast, finish, glove, legs, portrait, unit


def loft(m, alloy, rows, sleeve=False):
    """Sweep shaped rings along a sleeve, or loft horizontal sections for the tunic."""
    n = (28, 14, 8)[m.lod]
    points, faces = [], []
    rows = np.array(rows)
    centres = rows[:, :3]
    for i, (centre, row) in enumerate(zip(centres, rows)):
        w, d = row[3:]
        if sleeve:
            tangent = unit(centres[min(i+1, len(rows)-1)] - centres[max(i-1, 0)])
            across = unit(np.cross((0, 1, 0), tangent))
            depth = np.cross(tangent, across)
        else:
            across, depth = np.eye(3)[:2]
        for j in range(n):
            angle = tau*j/n
            radius = w*cos(angle)*across + d*sin(angle)*depth
            if alloy == "cloth":
                radius *= 1+.024*sin(6*angle+centre[2]*9)+.017*sin(11*angle+centre[0]*12)
            points.append(centre+radius)
            if i:
                a, b = i*n+j, i*n+(j+1)%n
                faces.extend(((a-n, b-n, a), (a, b-n, b)))
    start = len(points)
    end = start+n
    points.extend(points[:n]+points[-n:])
    for j in range(1, n-1):
        faces.extend(((start, start+j+1, start+j), (end, end+j, end+j+1)))
    cast(m, alloy, np.array(points), np.array(faces))


def sleeves(m):
    salute = (-.38, -.17, 2.416)
    rest = (.435, -.07, 1.43)
    glove(m, salute, (.85, .02, .56), (.15, -1, -.15), True)
    glove(m, rest, (.15, -.13, -1), (.1, 1, -.22))
    loft(m, "cloth", [
        (-.265, 0, 2.122, .11, .13), (-.362, -.003, 2.10, .145, .15),
        (-.466, -.019, 2.066, .128, .123), (-.515, -.029, 2.05, .113, .13),
        (-.568, -.044, 2.03, .122, .122), (-.638, -.065, 2.012, .104, .111),
        (-.691, -.082, 2.00, .105, .107), (-.735, -.094, 1.995, .062, .069)], True)
    loft(m, "cloth", [
        (-.77, -.083, 1.95, .046, .058), (-.743, -.095, 1.981, .096, .095),
        (-.692, -.101, 2.043, .115, .108), (-.664, -.11, 2.074, .1, .104),
        (-.623, -.119, 2.126, .116, .117), (-.562, -.132, 2.201, .102, .107),
        (-.447, -.157, 2.343, .081, .085), (*salute, .074, .078)], True)
    loft(m, "cloth", [
        (.304, 0, 2.194, .04, .081), (.343, 0, 2.153, .108, .131),
        (.357, 0, 2.092, .139, .144), (.389, .004, 1.99, .126, .128),
        (.411, .009, 1.901, .12, .126), (.416, .01, 1.824, .103, .109),
        (.421, .015, 1.793, .115, .125), (.426, .01, 1.752, .102, .123),
        (.429, -.012, 1.659, .113, .111), (.432, -.053, 1.51, .082, .084),
        (*rest, .074, .078)], True)
    for wrist, direction in [(salute, (.65, -.11, .755)), (rest, (.04, -.23, -.973))]:
        for alloy, start, end, radius in [
                ("dark", -.084, .014, .087), ("rim", -.076, -.066, .089),
                ("rim", -.01, -.004, .089), ("skin", .01, .045, .065)]:
            loft(m, alloy, [(*(wrist + np.array(direction)*t), radius, radius)
                            for t in (start, end)], True)


def shield(m, x, y, z, size):
    m.oval("gold", (x, y, z), (size*.83, .013, size), sides=16)
    if m.lod:
        return
    m.oval("dark", (x, y-.009, z), (size*.66, .006, size*.78), sides=14)
    star = [(x, y-.023, z)]
    faces = []
    for i in range(10):
        r = size*(.33 if i%2 else .67)
        star.append((x-r*sin(i*tau/10), y-.015, z+r*cos(i*tau/10)))
        faces.append((0, i+1, (i+1)%10+1))
    cast(m, "gold", np.array(star), np.array(faces))


def cap(m):
    loft(m, "dark", [(0, 0, 2.563, .14, .191), (0, 0, 2.576, .153, .2),
                     (0, 0, 2.657, .161, .21)])
    loft(m, "cloth", [(0, 0, 2.631, .162, .205), (0, -.017, 2.681, .198, .222),
                      (0, -.027, 2.716, .209, .231), (0, -.03, 2.739, .198, .226),
                      (0, -.034, 2.765, .142, .15), (0, -.042, 2.775, .036, .043)])
    m.oval("dark", (0, -.164, 2.57), (.156, .158, .016), (9, 0, 0), 32)
    if m.lod < 2:
        for z, w, d, y, alloy in [(2.6, .157, .206, 0, "gold"), (2.722, .207, .233, -.03, "rim")]:
            loft(m, alloy, [(0, y, z, w, d), (0, y, z+.01, w, d)])
        shield(m, 0, -.252, 2.683, .047)


def tunic(m):
    loft(m, "cloth", [(0, 0, 1.36, .34, .238), (0, 0, 1.388, .345, .24),
                      (0, 0, 1.56, .303, .20), (0, 0, 1.639, .307, .194),
                      (0, -.007, 1.669, .33, .208), (0, 0, 1.711, .315, .20),
                      (0, 0, 1.79, .319, .211), (0, -.01, 1.93, .362, .237),
                      (0, -.014, 2.026, .378, .243), (0, -.008, 2.119, .39, .219),
                      (0, 0, 2.19, .37, .168), (0, 0, 2.243, .193, .145),
                      (0, 0, 2.265, .13, .127)])
    loft(m, "dark", [(0, 0, 1.549, .33, .218), (0, 0, 1.642, .327, .22)])
    loft(m, "dark", [(0, 0, 2.196, .162, .163), (0, 0, 2.299, .134, .137)])
    m.box("gold", (0, -.22, 1.595), (.125, .021, .073), .009)
    if m.lod == 2:
        return
    loft(m, "dark", [(0, -.255, 2.026, .009, .009), (0, -.254, 2.058, .042, .016),
                     (0, -.224, 2.126, .027, .016), (0, -.174, 2.198, .021, .02)])
    loft(m, "rim", [(0, -.19, 2.16, .018, .021), (0, -.17, 2.207, .042, .031),
                    (0, -.154, 2.227, .039, .017)])
    for s in (-1, 1):
        with m.frame((s*.169, -.221, 1.965), 19*s):
            m.box("cloth", (0, 0, 0), (.145, .038, .141), .009)
            m.box("rim", (0, -.016, .047), (.151, .023, .041), .008)
            m.disc("gold", (0, -.03, .043), .01, .011, "-y", 10)
            m.box("dark", (0, -.019, -.023), (.012, .007, .09), .002)
        loft(m, "dark", [(s*.041, -.252, 2.059, .008, .012),
                         (s*.09, -.216, 2.148, .048, .038),
                         (s*.13, -.15, 2.219, .065, .049),
                         (s*.109, -.083, 2.259, .036, .053)])
        m.box("rim", (s*.26, -.006, 2.227), (.219, .103, .023), .008, (0, 15*s, 0))
        m.disc("gold", (s*.19, -.006, 2.257), .013, .011, sides=10)
        m.box("dark", (s*.288, -.103, 1.578), (.105, .13, .162), .021, (0, 0, 48*s))
        m.box("rim", (s*.142, -.197, 1.596), (.025, .02, .115), .005, (0, 0, 17*s))
    shield(m, .167, -.233, 2.086, .054)
    m.box("gold", (-.17, -.225, 2.071), (.104, .016, .023), .004, (0, 0, -20))
    for i, y in enumerate((-.215, -.214, -.228, -.251, -.256)):
        m.disc("gold", (0, y, 1.7+.084*i), .013, .018, "-y", 12)


def officer(m):
    m.lathe("dark", (0, 0, 0), [(.68, 0), (.68, .047), (.664, .061), (.65, .08), (.001, .08)], 80 if not m.lod else 56)
    legs(m)
    tunic(m)
    sleeves(m)
    portrait(m)
    cap(m)
    finish(m)
