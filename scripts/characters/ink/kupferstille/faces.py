"""Three constructed heads for the portraits. They follow proportions, not any person or picture.

Each frame puts the hairline near y -60 and the chin near y 61.
"""

from kupferstille.burin import BOLD, CONTOUR, FINE, HAIR

FRONT = ("M-37 -62 S-42 -40 -42 -16 -39 8 -33 30 -20 49 -8 59 0 61 8 59 20 49 33 30 39 8 42 -16 42 -40 37 -62")
QUARTER = ("M-29 -62 S-35 -44 -35 -30 -31 -17 -34 -3 -32 14 -27 30 -26 42 -21 55 -12 62 -2 61 14 53 32 34 "
           "41 10 44 -14 43 -40 38 -62")
PROFILE = ("M-8 -64 S-20 -46 -23 -30 -20 -19 -26 -5 -35 8 -34 14 -25 18 L-24.500 19 S-26 24 -30 28 -29 31 L-24 33 "
           "S-28 37 -27 41 -22 44 -23 50 -25 56 -20 63 -8 64 12 54 29 35 35 12 36 -30 30 -64")


def lashes(p, data, count, size=4, weight=FINE):
    """Fan the lashes outwards from the middle of the lid."""
    for i, q in enumerate(p.spread(data, count)):
        q.cut(f"M0 0 Q0 {size*.6} {(i-(count-1)*.4)*size*.16} {size}", weight, 1, .3)


def eye(p, mood, wide=1.0):
    """An eye in its own frame: 20 units across, outer corner on the right."""
    p = p.at(scale=1)
    if mood == "closed":
        lid = f"M{-10*wide} -1 Q{-1*wide} 9 {10*wide} -2"
        p.line(lid, CONTOUR)
        lashes(p, lid, 6, 5)
        p.cut(f"M{-9*wide} -6 Q0 -10 {11*wide} -5", FINE)
        return
    droop = 0 if mood == "open" else 2.6
    top = f"M{-10*wide} 2 Q{-3*wide} {-10+droop*2} {11*wide} -1"
    white = top + f" Q{2*wide} 7.500 {-10*wide} 2"
    p.clip(white, lambda q: (q.ring(0, -.6+droop*.9, 4.6*wide, FINE, None), q.disc(0, -.6+droop*.9, 2.5*wide),
                             q.hatch(f"M{-10*wide} -9 L{11*wide} -9 {11*wide} -2 {-10*wide} -2", 0, 2.4)))
    p.line(top, BOLD)
    p.cut(f"M{-9*wide} 3 Q{1*wide} 7.500 {10*wide} 0", FINE, .3, .8)
    p.cut(f"M{-8*wide} {-6+droop} Q0 {-13+droop} {12*wide} -5", FINE)
    p.cut(f"M{10*wide} -1 L{14*wide} -4", FINE, 1, .3)


def lips(p, weight=CONTOUR):
    """A closed, resting mouth 24 units across."""
    p.cut("M-12 0 Q-6 -1.500 -2 .500 Q0 1.500 2 .500 Q6 -1.500 12 0", weight, .6, .6)
    p.cut("M-11 -1 Q-5 -7 -1.500 -6 Q0 -4.500 1.500 -6 Q5 -7 11 -1", FINE)
    p.cut("M-8 4 Q0 11 8 4", FINE)


def front(p, eyes="closed"):
    p.shape(FRONT)
    for q in p.sides(0):
        eye(q.at(19, -8), eyes)
        q.cut("M7 -21 Q17 -29 31 -20", BOLD, .5, .2)
        q.cut("M6.500 17 Q10 20 6 23.500", FINE, .4, .8)
        q.ribs("M36 6 S31 27 20 44", "M20 8 S17 27 10 40", 9, 0, lambda t: .3+.35*t*(1-t)*3)
        q.ribs("M38 -52 S40 -40 40 -26", "M20 -52 L20 -26", 6, 0, .42)
    p.cut("M-4 23.500 Q0 27 4 23.500", FINE)
    p.cut("M5 -13 Q3 2 5 13", HAIR)
    lips(p.at(0, 37))
    p.cut("M-5 50 Q0 52.500 5 50", HAIR)


def quarter(p, eyes="down"):
    p.shape(QUARTER)
    eye(p.at(11, -9), eyes)
    if eyes == "closed":
        p.line("M-30 -9 Q-25 -2 -20 -8", CONTOUR)
        lashes(p, "M-30 -8 Q-25 -2 -21 -7", 3, 4)
        p.cut("M-30 -14 Q-25 -17 -20 -13", FINE)
    else:
        p.clip("M-31 -8 Q-27 -15 -19 -10 Q-23 -4 -31 -8", lambda q: q.disc(-26, -9, 3))
        p.line("M-31 -9 Q-26 -15 -19 -10", BOLD)
        p.cut("M-30 -7 Q-25 -3 -20 -7", FINE)
    p.cut("M-6 -21 S6 -29 26 -20", BOLD, .6, .2)
    p.cut("M-19 -22 S-26 -26 -33 -22", CONTOUR, .7, .3)
    p.cut("M-15 -12 S-16 -3 -21 8 -24 15 -21 20 -15 21", CONTOUR, .2, .7)
    p.cut("M-6 13 S-3 17 -6 21 -10 21", FINE, .3, .7)
    p.cut("M-23 37 Q-18 34.500 -14 36.500 Q-7 34.500 3 37", CONTOUR, .5, .6)
    p.cut("M-22 36 Q-18 30 -14.500 32 Q-8 30 2 36", FINE)
    p.cut("M-20 41 Q-13 47 -4 41", FINE)
    p.cut("M-17 51 Q-12 53 -8 51", HAIR)
    p.ribs("M39 8 S30 33 10 52", "M15 8 S12 26 -2 42", 11, 0, lambda t: .35+.9*t*(1-t))
    p.ribs("M41 -50 S43 -36 42 -22", "M20 -50 L20 -22", 6, 0, .5)


def profile(p, eyes="down"):
    p.shape(PROFILE)
    if eyes == "closed":
        p.line("M-18 -12 Q-11 -5 -2 -12", CONTOUR)
        lashes(p, "M-18 -12 Q-11 -5 -2 -12", 5, 5)
        p.cut("M-17 -17 Q-9 -21 0 -15", FINE)
    else:
        p.clip("M-19 -9 Q-14 -19 -2 -13 Q-9 -7 -19 -9", lambda q: q.disc(-14, -12, 3.4))
        p.line("M-20 -10 Q-15 -19 -2 -13", BOLD)
        p.cut("M-18 -9 Q-10 -6 -3 -12", FINE)
        p.cut("M-17 -20 Q-9 -24 1 -17", FINE)
        p.cut("M-20 -11 L-24 -12", FINE, 1, .3)
    p.cut("M-20 -27 S-10 -32 4 -26", BOLD, .6, .2)
    p.cut("M-23 13 S-19 11 -20 17", FINE)
    p.cut("M-24 33 Q-18 32 -13 35", CONTOUR, .8, .3)
    p.ribs("M33 14 S27 37 6 56", "M12 14 S8 30 -8 46", 11, 0, lambda t: .35+.9*t*(1-t))


def neck(p, left=(-15, 52), right=(24, 42), drop=46, lean=0):
    """Two open lines and a little weight under the jaw, left to run out on the skin."""
    (a, b), (c, d) = left, right
    p.cut(f"M{a} {b} S{a+3+lean} {b+drop*.45} {a-6+lean} {b+drop}", CONTOUR, 1, .2)
    p.cut(f"M{c} {d} S{c-2+lean} {d+drop*.6} {c+10+lean} {d+drop*1.2}", CONTOUR, 1, .2)
    p.ribs(f"M{c-1} {d+4} L{c-1+lean} {d+drop*.7}", f"M{a} {b+8} L{a+lean} {b+drop*.7}", 6, 0,
           lambda t: .55-.4*t)
