"""Ornaments shared by several plates. Each sits at the origin of its own frame."""

from math import cos, pi, sin, tau

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR, bezier, loop, resample, trace


def gem(p, w, h):
    """A cut drop with one shaded half."""
    p.shape(f"M0 {-h} L{w} {-h*.2} 0 {h} {-w} {-h*.2}", FINE)
    p.solid(f"M0 {-h*.8} L{w*.8} {-h*.15} 0 {h*.8}")


def shell(p, r):
    """A fan shell standing on its hinge."""
    edge = []
    for i in range(7):
        a, b = (-66+i*132/7)*pi/180, (-66+(i+1)*132/7)*pi/180
        m = (a+b)/2
        s, e = complex(r*sin(a), -r*cos(a)), complex(r*sin(b), -r*cos(b))
        edge += list(bezier(s, complex(1.25*r*sin(m), -1.25*r*cos(m)), e))
    p.shape([complex(-r*.22, r*.12)]+edge+[complex(r*.22, r*.12)])
    for i in range(1, 7):
        a = (-66+i*132/7)*pi/180
        p.cut(f"M0 {r*.05:.3f} L{r*.92*sin(a):.3f} {-r*.92*cos(a):.3f}", FINE, .5, 1)


def coil(p, r, turns=1.6, weight=CONTOUR, clear=True):
    """A spiral curl of hair, rope or fern."""
    if clear:
        p.disc(0, 0, r, 0)
    n = 40
    p.cut([complex((r*(1-.86*i/n))*cos(i/n*tau*turns), (r*(1-.86*i/n))*sin(i/n*tau*turns)) for i in range(n+1)],
          weight, .6, .5)


def wave(p, span, count, height=5):
    """Two rows of small rolling crests."""
    step = span/count
    for i in range(count):
        q = p.at(i*step, 0)
        q.cut(f"M0 0 S{step*.4} {-height} {step*.75} {-height*.6} {step*.7} {height*.3} {step*.5} 0", FINE, .4, .5)


def leaf(p, size, width, veins=4, weight=CONTOUR):
    """A pointed leaf growing upwards, engraved on its right half only."""
    left = f"M0 0 Q{-width*1.1} {-size*.45} 0 {-size}"
    right = f"M0 0 Q{width*1.1} {-size*.45} 0 {-size}"
    p.solid(left+f" Q{width*1.1} {-size*.45} 0 0", 0)
    p.line(left, weight)
    p.line(right, weight)
    p.cut(f"M0 0 L0 {-size*.92}", FINE, 1, .3)
    for i in range(veins):
        y = -size*(.16+.62*i/max(1, veins-1))
        reach = width*.5*sin(pi*min(1, -y/size+.12))
        p.cut(f"M0 {y} Q{reach*.6} {y-size*.04} {reach} {y-size*.12}", HAIR, 1, .4)


def feather(p, size, width, gaps=(.42, .7), weight=CONTOUR, barbs=None):
    """A plume growing upwards. Notches break the edge, and the barbs lean towards the tip."""
    n = 40
    rib = lambda t: complex(size*.07*sin(t*2.6), -size*t)

    def edge(side):
        points = []
        for i in range(n+1):
            t = .12+.88*i/n
            w = width*(min(1, (t-.12)*5+.15))**.7*max(0, 1-((t-.12)/.88)**4)**.6
            for g in gaps:
                if side*(g-.55) < 0 and 0 <= t-g < .035:
                    w *= .5
            points.append(rib(t)+side*w-1j*w*.25)
        return points
    left, right = edge(-1), edge(1)
    p.solid(left+right[::-1], 0)
    p.line(left, weight)
    p.line(right, weight)
    p.line([rib(i/n) for i in range(n+1)], weight)
    count = barbs or max(5, round(size/p.mm(5)))
    for i in range(count):
        t = .2+.72*i/count
        k = round((min(1, t+.07)-.12)/.88*n)
        for points, reach in ((right, .92), (left, .6 if i % 3 else .85)):
            q = points[min(n, k)]
            a = rib(t)
            p.cut([a, a+(q-a)*.5+1j*size*.008, a+(q-a)*reach], HAIR, 1, .4)


def wing(p, size, primaries=8, spread=78, lean=0, weight=CONTOUR):
    """An open wing: the wrist sits at the origin and the long feathers fan from right to down."""
    for i in range(primaries):
        t = i/(primaries-1)
        quill(p.at(size*.10*(1-t), size*.04*t, 88+lean+spread*t), size*(1-.42*t), size*.085, weight)
    for i in range(primaries):
        t = i/(primaries-1)
        quill(p.at(-size*.02*t, size*.02, 82+lean+(spread+6)*t), size*(.50-.16*t), size*.075, FINE, False)
    scales(p, size, lean, spread)


def scales(p, size, lean, spread):
    for ring, count in ((.24, 6), (.13, 4)):
        for i in range(count):
            q = p.at(0, 0, 78+lean+(spread+10)*i/(count-1))
            r, w = size*ring, size*.055
            q.solid(f"M{-w} {-r*.4} L{-w} {-r} Q0 {-r-w*1.6} {w} {-r} L{w} {-r*.4}", 0)
            q.line(f"M{-w} {-r} Q0 {-r-w*1.6} {w} {-r}", FINE)


def quill(p, size, width, weight=CONTOUR, barbs=True):
    """One long flight feather with a rounded tip and an off-centre shaft."""
    left = f"M0 0 L{-width*.55} {-size*.2} S{-width*.8} {-size*.8} {-width*.3} {-size*.97} 0 {-size}"
    right = f" S{width*.7} {-size*.9} {width} {-size*.6} {width*.8} {-size*.25} 0 0"
    p.shape(left+right, weight)
    p.cut(f"M0 0 Q{width*.18} {-size*.5} 0 {-size*.95}", FINE, 1, .5)
    if barbs:
        for i in range(max(3, round(size/p.mm(6.5)))):
            t = .3+.6*i/max(3, round(size/p.mm(6.5)))
            p.cut(f"M{width*.12} {-size*t} L{width*.8} {-size*(t+.09)}", HAIR, 1, .4)


def crescent(p, r, phase=.45, weight=CONTOUR):
    """A waning moon with its lit rim on the left and hatching along the inner edge."""
    n = 28
    outer = [complex(-r*sin(pi*i/n), -r*cos(pi*i/n)) for i in range(n+1)]
    inner = [complex(-r*phase*sin(pi*i/n), -r*cos(pi*i/n)) for i in range(n+1)]
    p.shape(outer+inner[::-1], weight)
    p.ribs(inner[3:-3], outer[3:-3], max(5, round(2.2*r/p.mm(4))), 0, .55)


def finger(p, joints, base, tip, nail=True, weight=CONTOUR):
    """A tapering finger along its joints, left open where it joins the hand."""
    x, y, rest = joints.split(" ", 2)
    path = resample(trace(f"M{x} {y} S{rest}")[0], 30)
    left, right = [], []
    for i, z in enumerate(path):
        a, b = path[max(0, i-1)], path[min(29, i+1)]
        n = (b-a)/abs(b-a)*1j
        t = i/29
        w = base+(tip-base)*t
        w *= 1+.10*sin(t*pi*3-.6)
        if t > .9:
            w *= max(0, 1-((t-.9)/.1)**2)**.5
        left.append(z+n*w)
        right.append(z-n*w)
    outline = left+right[::-1]
    p.solid(outline, 0)
    p.line(outline, weight)
    for t in (.36, .68):
        k = round(t*29)
        p.cut([left[k]*.9+right[k]*.1, left[k]*.45+right[k]*.55], HAIR, 1, .3)
    if nail:
        k = 26
        p.cut([left[k]*.75+right[k]*.25, (left[28]+right[28])/2, left[k]*.2+right[k]*.8], HAIR, .8, .8)


def moth(p, k=1.0):
    """Wings spread flat, antennae raised."""
    p = p.at(scale=k)
    for s in p.sides(0):
        s.shape("M3 6 S20 6 30 20 24 40 14 38 3 18", CONTOUR)
        s.ribs("M29 22 S24 39 15 37", "M5 12 L5 16", 6, 0, .5)
        s.shape("M2 -8 S18 -32 44 -38 62 -34 S58 -14 44 2 20 12 3 6", CONTOUR)
        s.ribs("M60 -32 S56 -12 43 2 24 10", "M6 -4 L6 2", 10, 0, .3)
        s.cut("M50 -34 S46 -14 34 4", FINE)
        s.cut("M4 -4 L42 -34 M4 0 L44 -16", FINE, 1, .4)
        s.ring(33, -17, 5.5, CONTOUR)
        s.disc(33, -17, 2.4)
        s.ring(16, 22, 3, FINE)
        s.cut("M2 -14 S6 -28 16 -34", FINE, 1, .6)
        for q in s.along("M4 -20 S9 -30 16 -34", 3.4):
            q.cut("M0 0 L2 -4 M0 0 L2 4", HAIR, 1, .5)
    p.shape("M0 -16 S6 -12 5 0 4 22 0 32 -4 22 -5 0 -6 -12 0 -16", CONTOUR)
    for y in (6, 12, 18, 24):
        p.cut(f"M-4 {y} Q0 {y+2.5} 4 {y}", FINE, 1, 1)


def gear(p, radius, teeth, clear=0, spokes=5, hub=.22, weight=CONTOUR):
    """A spoked wheel with square teeth. Clear=255 draws it in skin on a black ground."""
    ink = 255-clear
    outer = []
    for i in range(teeth):
        for f, r in ((-.27, .84), (-.2, 1), (.2, 1), (.27, .84)):
            a = (i+f)*tau/teeth
            outer.append(complex(radius*r*sin(a), -radius*r*cos(a)))
    if clear:
        p.solid(outer, ink)
        p.disc(0, 0, radius*.56, clear)
        for i in range(spokes):
            p.at(0, 0, 360*i/spokes).line(f"M0 0 L0 {-radius*.7}", weight, ink)
        p.disc(0, 0, radius*hub, ink)
        p.disc(0, 0, radius*hub*.45, clear)
        return
    p.shape(outer, weight)
    p.ring(0, 0, radius*.62, FINE, None)
    for i in range(spokes):
        q = p.at(0, 0, 360*i/spokes+9)
        q.line(f"M{-radius*.05} {-radius*hub} L{-radius*.035} {-radius*.62} "
               f"M{radius*.05} {-radius*hub} L{radius*.035} {-radius*.62}", HAIR)
    p.ring(0, 0, radius*hub, weight)
    p.disc(0, 0, radius*hub*.4)
