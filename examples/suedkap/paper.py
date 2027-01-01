"""Party paper: honeycomb ball, garland, streamers, spiral and lantern. All of them hang from their origin."""

from math import cos, hypot, pi, sin, tau

import greenware as gw

from examples.glow import Glow

from colours import BLACK, FLAG, GOLD, RED, SOOT, WHITE


def honeycomb(m):
    """Glued tissue opens into pointed ribs. Eighteen gores repeat black, red and gold."""
    gores, rows, r = (18, 9, 6)[m.lod], (14, 8, 5)[m.lod], .28
    top = -.12-r
    for g in range(gores):
        points, faces = [], []
        for j in range(rows+1):
            a = pi*(.02+.96*j/rows)
            shift = (.3 if j % 2 else -.3)*(m.near)
            for k, reach in ((0, .8), (.5, 1), (1, .8)):
                wave = shift if k != .5 else -shift*.35
                b = tau*(g+k+wave)/gores
                rho = r*sin(a)*reach
                points.append((rho*sin(b), -rho*cos(b), top+r*cos(a)))
        for j in range(rows):
            for k in range(2):
                p = 3*j+k
                faces.extend(((p, p+3, p+1), (p+1, p+3, p+4)))
        m.put(FLAG[g % 3], gw.mesh(points, faces, two_sided=True, crease_deg=12))
    if m.near:
        m.disc(WHITE, (0, 0, -.06), .0025, .12, sides=5)
        m.disc(WHITE, (0, 0, top+r), .022, .004, sides=10)


def garland(m):
    """Scalloped tissue rounds, strung close together in blocks of one colour."""
    blocks, rounds = 12, (3, 1, 1)[m.lod]
    length, drop = 3.2, .34
    for i in range(blocks):
        for k in range(rounds):
            t = (i+(k+.5)/rounds)/blocks
            x, z = (t-.5)*length, -.1-drop*4*t*(1-t)
            slope = -drop*4*(1-2*t)/length
            petals = (11, 8, 6)[m.lod]
            n = petals*(2 if m.near else 1)
            radius = .118
            ring = [(radius*(1 if j % 2 or not m.near else .84)*cos(tau*j/n+k), radius*(1 if j % 2 or not m.near else .84)*sin(tau*j/n+k))
                    for j in range(n)]
            thick = length/blocks/rounds*.92
            m.put(FLAG[(2-i) % 3], gw.loft([ring, ring], path=[(x-thick/2, 0, z-slope*thick/2), (x+thick/2, 0, z+slope*thick/2)], crease_deg=30))
    if m.fine:
        for side in (-1, 1):
            m.rail(WHITE, [(side*length/2, 0, -.1), (side*length/2, 0, 0)], .002, sides=4)


def ribbon(m, colour, path, half):
    """A paper strip between two edges that follow the path."""
    points, faces = [], []
    for (x, y, z), (u, v, w) in zip(path, half):
        points.extend(((x-u, y-v, z-w), (x+u, y+v, z+w)))
    for i in range(len(path)-1):
        a = 2*i
        faces.extend(((a, a+1, a+2), (a+2, a+1, a+3)))
    m.put(colour, gw.mesh(points, faces, two_sided=True, crease_deg=45))


def streamers(m):
    """Three curled strips droop from a thread in uneven bows, each in its own colour."""
    steps = (150, 60, 24)[m.lod]
    ends = (-1.3, -.72, -.1, .45, 1.3)
    for s, colour in enumerate((GOLD, RED, BLACK)):
        path, half = [], []
        for i in range(steps+1):
            x = -1.3+2.6*i/steps
            k = next(j for j in range(4) if x <= ends[j+1]+1e-6)
            t = (x-ends[k])/(ends[k+1]-ends[k])
            z = -.03-(.34, .2, .3, .42)[k]*4*t*(1-t)
            a = tau*(i*9/steps)+s*.8
            path.append((x+.03*cos(a), .05*cos(a), z+.05*sin(a)))
            half.append((.017, .003, .006*sin(a)))
        ribbon(m, colour, path, half)


def spiral(m):
    """A foil twister turns six times on its way down."""
    steps, turns, length = (96, 40, 14)[m.lod], 6, .72
    for s, colour in enumerate((RED, GOLD, BLACK)):
        path, half = [], []
        for i in range(steps+1):
            t = i/steps
            a = tau*turns*t
            w = .0165
            centre = (s-1)*2*w
            path.append((centre*cos(a), centre*sin(a), -.05-length*t))
            half.append((w*cos(a), w*sin(a), 0))
        ribbon(m, colour, path, half)
    if m.near:
        m.disc(SOOT, (0, 0, -.025), .002, .05, sides=5)


def lantern(m):
    """A ribbed paper lantern on a wire hook. Red and gold glow softly after dusk."""
    r, h = .165, .3
    ribs = (15, 9, 6)[m.lod]
    bands = ((SOOT, 0), (Glow(RED, 1.5), 1), (Glow(GOLD, 1.5), 2))
    for colour, band in bands:
        profile = []
        for i in range(ribs//3*2+1):
            t = (band + i/(ribs//3*2))/3
            angle = pi*(.17+.66*t)
            bulge = .006 if i % 2 and m.near else 0
            profile.append((r*sin(angle)+bulge, -.17-h*t))
        m.lathe(colour, (0, 0, 0), profile[::-1], sides=28)
    for z in (-.162, -.478):
        m.disc(SOOT, (0, 0, z), .088, .02, sides=24)
    if m.near:
        m.rail(SOOT, [(.0, 0, -.15), (0, 0, -.07), (.016, 0, -.045), (0, 0, -.02), (0, 0, 0)], .0035, sides=6)
