"""The broken winter garden has two open doors, missing panes, exposed roof ribs and trailing vines."""

from math import cos, pi, sin, tau

import greenware as gw

from examples.woodland.foliage import GREEN, leaf, vine
from examples.woodland.materials import CREAM, OAK, beam, panel, placard, printwork, weather
from examples.woodland.spa_tiles import COPPER, STONE, cloudy, mosaic, rubble

FRAME = "#31574D"
BAYS = (0, 2.6, 5.2, 7.6, 9.8, 12)


def roof(m):
    """Leave daylight above the aisle and much of the roof open to the elements."""
    arch = [(4.985*cos(i*pi/8), 3.38+2.613*sin(i*pi/8)) for i in range(9)]
    ribs = BAYS if m.near else (0, 5.2, 12)
    for i, (a, b) in enumerate(zip(arch, arch[1:])):
        for y in ribs:
            beam(m, FRAME, a, b, y, .143, .143, .064)
        if i%2 == 0 or m.near:
            m.box(COPPER, (a[0], 6, a[1]), (.086, 12.132, .086))
        for j, (front, back) in enumerate(zip(BAYS, BAYS[1:])):
            if (i+j*3)%11 < 5:
                beam(m, cloudy(), a, b, (front+back)/2, back-front, .052)
    if m.near:
        for i in (1, 2, 3, 5, 6, 7):
            x, z = arch[i]
            for y in (0, 12):
                m.box(COPPER, (x, y, (z+3.38)/2), (.09, .09, z-3.38))
        if m.fine:
            for x in (-.68, .68):
                m.rail(COPPER, [(x, -.043, 3.617), (x, -.043, 4.783), (0, -.043, 5.691)], .051)
            m.disc(COPPER, (0, -.039, 4.773), .593, .088, "+y", 24)
            m.disc("#B8CEAD", (0, -.092, 4.773), .509, .048, "+y", 24)
            for i in range(6):
                a = tau*i/6
                m.rail(FRAME, [(0, -.127, 4.773), (.57*cos(a), -.127, 4.773+.57*sin(a))], .034)
    m.solid("roof", (0, 6, 4.36), (9.74, 12, .162))


def exterior(m):
    """Sills carry the window collision. Open bays line up with the ward and the east court."""
    curb = weather(STONE)
    panel(m, curb, (4.915, 6, .326), (.204, 12.192, .652))
    panel(m, curb, (0, 11.988, .326), (9.726, .224, .652))
    for y, length in ((2.598, 5.196), (9.8, 4.4)):
        panel(m, curb, (-4.915, y, .326), (.204, length, .652))
    for side in (-1, 1):
        panel(m, curb, (side*3.052, 0, .326), (3.642, .224, .652))
        x = side*4.912
        for y in BAYS:
            m.box(FRAME, (x, y, 1.942), (.149, .15, 2.936))
        m.box(FRAME, (x, 6, 3.334), (.192, 12.193, .236))
        if m.near:
            for z in (.732, 2.58):
                m.box(FRAME, (x, 2.582, z), (.108, 5.231, .104))
                m.box(FRAME, (x, 9.8, z), (.108, 4.45, .104))
                if side == 1:
                    m.box(FRAME, (x, 6.4, z), (.121, 2.473, .101))
            for y in (1.3, 3.9, 8.7, 10.9):
                m.box(COPPER, (x, y, 1.952), (.096, .071, 2.624))
                if (y < 3 or y > 8) and side == 1:
                    m.box(cloudy(), (x, y-.523, 1.632), (.04, 1.14, 1.735))
        for y in (0, 12):
            if side == 1:
                m.box(FRAME, (0, y, 3.362), (9.928, .217, .227))
            m.box(FRAME, (side*1.253, y, 1.715), (.158, .182, 3.428))
            if m.near:
                for i in range(1, 4):
                    m.box(COPPER, (side*(1.231+i*.917), y, 1.972), (.081, .131, 2.656))
                for z in (.706, 2.634):
                    m.box(FRAME, (side*3.096, y, z), (3.673, .145, .109))
                for i in (1, 3):
                    m.box(cloudy(), (side*(.759+i*.923), y, 1.653 if side == 1 else 2.963),
                          (.91, .052, 1.846 if side == 1 else .641))
    if m.near:
        for z in (.691, 2.605):
            m.box(FRAME, (0, 12, z), (2.426, .132, .078))
    m.box(cloudy(), (0, 12, 1.703), (2.427, .043, 1.94))
    panel(m, FRAME, (0, 0, 2.96), (2.428, .174, .618))
    placard(m, (0, -.128, 2.967), (2.927, .124, .572), printwork("Wintergarten", "", FRAME, CREAM, True), OAK)


def conservatory(m):
    m.box(mosaic(), (0, 6, .012), (10.02, 12.096, .024))
    rubble(m, 2.26, 3.313, 137)
    rubble(m, -2.716, 8.272, 32)
    exterior(m)
    roof(m)


def fern(m):
    """Large folded fronds with serrated edges from one rootstock."""
    n = (12, 9, 6)[m.lod]
    if m.near:
        m.oval("#574934", (0, 0, .026), (.526, .35, .092), sides=6)
        m.oval(GREEN[0], (.319, .109, .037), (.306, .247, .086), sides=5)
    for i in range(n):
        with m.frame((0, 0, 0), i*360/n):
            reach = .869+.337*cos(i*1.734)
            height = 1.236+.423*sin(i*1.834)
            steps = (11, 6, 4)[m.lod]
            pts, faces = [], []
            for j in range(steps+1):
                f = j/steps
                x, y = .095*f*sin(i*2), -f**1.43*reach
                z = height*(1.627*f-.989*f*f)
                w = .014+.173*sin(pi*f)**.7*(1-.38*(j%2))
                pts.extend(((x-w, y, z+.37*w), (x, y, z), (x+w, y, z+.37*w)))
                if j:
                    k = 3*j
                    for a in (k-3, k-2):
                        faces.extend(((a, a+3, a+1), (a+1, a+3, a+4)))
            m.put(GREEN[(i+2)%5], gw.mesh(pts, faces, two_sided=True, crease_deg=61))
    if m.fine:
        for i in range(5):
            leaf(m, GREEN[3], (0, 0, .081), (.326*sin(i), .422*cos(i), 1.287+i*.063), .18)


def hanging(m):
    """Roof weeds drape over the ironwork and trail into the ruined bays."""
    for i in range(8):
        x = -1.33+i*.38
        length = .53+1.29*abs(sin(i*1.357))
        n = (7, 4, 2)[m.lod]
        path = [(x+.096*sin(1.75*j+i), -.218*min(1, j), .074-length*j/n) for j in range(n+1)]
        vine(m, path, (.072, .121, .181)[m.lod], GREEN[i%3])
        if m.near:
            for j, (u, v, h) in enumerate(path):
                leaf(m, GREEN[(i+j)%5], (u, v, h), (u+(-1)**j*.208, v-.151, h-.31), .154)


models = {"wald_wintergarten": conservatory, "wald_farn": fern, "wald_ranken": hanging}
