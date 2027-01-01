"""Folding tables with what the evening leaves on them, drinks and tools."""

from math import cos, pi, sin

from colours import ALU, CHROME, GOLD, ORANGE, RED, SOOT, TEAK, TEAKLIGHT, TURQUOISE, WHITE
from labels import wrap
from prints import can, keg


def wooden(m):
    """An acacia table on crossed legs, 70 cm square."""
    for i in range(7 if m.near else 1):
        m.box(TEAKLIGHT if i % 2 else TEAK, (0, -.3+.1*i if m.near else 0, .715), (.7, .094 if m.near else .69, .02), .004)
    for side in (-1, 1):
        x = side*.31
        m.box(TEAK, (x, 0, .695), (.03, .66, .03), .004)
        m.box(TEAK, (x, 0, .35), (.024, .045, .84), .004, (34, 0, 0))
        m.box(TEAK, (x-side*.028, 0, .35), (.024, .045, .84), .004, (-34, 0, 0))
    if m.near:
        for y, z in ((-.19, .07), (.19, .07), (-.13, .55), (.13, .55)):
            m.box(TEAK, (0, y, z), (.6, .035, .022), .004)
    m.solid("table", (0, 0, .36), (.7, .7, .725))


def drink(m, x, y, z):
    """A slim can with a printed wrap and a bright lid."""
    part = m.disc(can, (x, y, z+.073), .029, .146, sides=14)
    wrap(m, part, (x, y), (z, .146), x*37 % 1)
    m.disc(CHROME, (x, y, z+.149), .026, .008, sides=14)


def remote(m, body, x, y, turn):
    m.box(body, (x, y, .752), (.05, .17, .016), .005, (0, 0, turn))
    if m.fine:
        a = turn*pi/180
        for i in range(5):
            for k in (-1, 0, 1):
                u, v = k*.013, -.06+.024*i
                m.box((RED if i == 4 and k == 1 else "#8A9094"), (x+u*cos(a)-v*sin(a), y+u*sin(a)+v*cos(a), .7615),
                      (.008, .011, .004), 0, (0, 0, turn))


def camping(m):
    """A black folding table in an aluminium rim with remotes, a cup and a tray of iced tea."""
    w, d = 1.2, .68
    m.box("#1D2022", (0, 0, .725), (w-.03, d-.03, .026))
    for side in (-1, 1):
        m.box(ALU, (0, side*(d/2-.008), .725), (w, .018, .034), .004)
        m.box(ALU, (side*(w/2-.008), 0, .725), (.018, d, .034), .004)
    for x in (-.52, .52):
        for y in (-.27, .27):
            m.rail(SOOT, [(x, y, .71), (x*1.04, y*1.05, .3)], .013, sides=8)
            m.rail(ALU, [(x*1.04, y*1.05, .32), (x*1.08, y*1.1, .01)], .011, sides=8)
        if m.near:
            m.rail(SOOT, [(x, -.28, .5), (x, .28, .5)], .009, sides=6)
            m.rail(SOOT, [(x*1.03, -.27, .4), (x*.62, -.27, .7)], .008, sides=6)
    if m.near:
        remote(m, WHITE, -.33, -.06, 62)
        remote(m, SOOT, -.22, .03, 48)
        m.lathe(TURQUOISE, (.02, .17, .738), [(.031, 0), (.036, .03), (.042, .12), (.038, .12), (.03, .01)], 16)
        drink(m, -.1, .2, .738)
        m.box("#196A68", (.03, -.1, .757), (.13, .08, .036), .008)
        tray(m, (.36, .02, .738), rows=3, columns=4)
    m.solid("table", (0, 0, .37), (w, d, .745))


def tray(m, at=(0, 0, 0), rows=4, columns=6):
    """A cardboard tray of iced tea, one can already taken."""
    x, y, z = at
    w, d = rows*.064+.012, columns*.064+.012
    m.box("#23788C", (x, y, z+.004), (w, d, .006))
    for side in (-1, 1):
        m.box("#23788C", (x+side*w/2, y, z+.03), (.004, d, .06))
        m.box("#23788C", (x, y+side*d/2, z+.03), (w, .004, .06))
    for i in range(rows):
        for k in range(columns):
            if i or k:
                drink(m, x+(i-(rows-1)/2)*.064, y+(k-(columns-1)/2)*.064, z+.007)


def barrel(m):
    """A five litre party keg with a red vent and a tap at its foot."""
    m.lathe(CHROME, (0, 0, 0), [(0, 0), (.078, 0), (.084, .006), (.084, .02)], 32)
    body = m.lathe(keg, (0, 0, 0), [(.084, .02), (.086, .045), (.083, .06), (.083, .185), (.086, .2), (.084, .225)], 36)
    wrap(m, body, (0, 0), (.02, .205), .25)
    m.lathe(CHROME, (0, 0, 0), [(.084, .225), (.085, .236), (.08, .24), (.076, .228), (0, .228)], 32)
    if m.near:
        m.disc(SOOT, (0, 0, .234), .02, .014, sides=16)
        m.box(RED, (0, 0, .247), (.03, .012, .014), .004, (0, 0, 24))
        m.box(RED, (0, -.095, .045), (.018, .03, .016), .004)
        m.box(SOOT, (0, -.115, .036), (.01, .012, .026), .002)


def toolbox(m):
    """A sorting box for screws with a black rim, a yellow latch and grey bins."""
    m.box(SOOT, (0, 0, .035), (.44, .33, .07), .012)
    m.box("#9AA1A3", (0, .01, .073), (.4, .27, .008), .003)
    for i in range(4 if m.near else 0):
        m.box("#5C6366", (-.145+.097*i, .01, .0785), (.086, .25, .004))
    if m.fine:
        for i in range(4):
            for k in range(4):
                m.box((GOLD, CHROME, ORANGE, "#71787B")[(i+2*k) % 4], (-.145+.097*i, -.08+.06*k, .082), (.05, .03, .005), 0, (0, 0, 20*i+35*k))
    m.box(GOLD, (0, -.16, .05), (.16, .02, .03), .004)
    m.rail(SOOT, [(-.07, -.165, .05), (-.07, -.2, .05), (.07, -.2, .05), (.07, -.165, .05)], .009, .01, 8)
