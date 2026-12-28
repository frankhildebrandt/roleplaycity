"""Five seamless bracelets, each drawn beyond its 224-pixel repeat."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, RED, SILVER, cut, hatch
from atelier.seam import finish_band


def wire(p):
    """Four open twists, caught between outward-facing groups of barbs."""
    for x in range(16, 240, 56):
        q = p.at(x, 128)
        q.line("M0 -8 L4 -8 C22 -8 34 8 52 8 L56 8 "
               "M0 8 L4 8 C22 8 34 -8 52 -8 L56 -8", 11, K)
    for x in range(16, 240, 56):
        q = p.at(x, 128)
        q.line("M0 -9 L4 -9 19 -6 M0 7 L4 7 Q16 7 28 -3 M33 4 L52 7 56 7 M45 -7 L52 -9 56 -9", 3, SILVER)
        q.solid("M14 -28 L34 -11 49 -27 39 -5 43 7 50 18 42 17 42 39 "
                "L26 12 8 28 20 4 18 -7 8 -14 22 -13", K)
        q.line("M19 -12 L31 10 M25 -14 L37 9 M33 -13 L44 4", 3, ASH)
        q.line("M26 -9 L31 0 M32 -8 L37 2", 2, BONE)
    finish_band(p)


def ruby(p):
    p.line("M5 89 L250 89 M6 102 L251 102", 6, K)
    p.line("M5 83 L251 83", 2.5, K)
    for x in (72, 184):
        q = p.at(x, 101)
        q.solid("M-51 -4 Q-32 -4 -28 15 Q-17 42 0 52 Q17 42 28 15 Q32 -4 51 -4 "
                "L37 19 23 43 0 76 -23 43 -37 19", K)
        q.line("M-47 2 Q-38 50 0 62 Q38 50 47 2 M-51 1 Q-30 78 0 69 Q30 78 51 1", 3, K)
        for t in q.along("M-46 33 Q-4 114 46 33", 9):
            t.dot(0, 0, 3.4, K)
        for dx in (-38, 38):
            q.line(f"M{dx} 0 L{dx} 43", 3, K)
            q.dot(dx, 37, 5, K)
            q.dot(dx, 37, 2, GOLD)
            q.dot(dx, 49, 3, K)
        cut(q, "M-24 13 L0 -38 24 13 0 48", RED, 6)
        q.solid("M-15 9 L0 -25 0 1 11 13 0 31 -3 14", FIRE)
        q.solid("M-17 10 L0 1 18 9 0 8 M0 12 L5 16 0 37", K)
        q.line("M-10 5 L-3 -11", 3, BONE)
        q.solid("M0 72 Q-19 97 0 109 Q19 97 0 72", K)
        q.dot(0, 94, 6, RED)
        q.dot(-2, 91, 2, BONE)
    finish_band(p)


def chain(p):
    """Dark iron links with alternating open faces and edge views."""
    for x in (-40, 72, 184, 296):
        q = p.at(x, 126)
        q.line("M-19 0 L19 0", 73, K)
        q.line("M-19 0 L19 0", 63, ASH)
        q.line("M-19 0 L19 0", 50, CHAR)
        q.line("M-19 0 L19 0", 41, K)
        q.line("M-19 0 L19 0", 29, 0)
        q.line("M-43 -13 Q-36 -30 -13 -29 L11 -29 M22 28 Q37 24 40 14", 3.5, BONE)
        hatch(q, "M-25 20 L14 20 M-19 -31 L23 -31", 7, 8)
    for x in (16, 128, 240):
        q = p.at(x, 126)
        q.line("M-30 0 L30 0", 26, K)
        q.line("M-30 0 L30 0", 16, ASH)
        q.line("M-30 -3 L30 -3", 4, SILVER)
        q.dot(0, 0, 8, K)
        q.dot(0, 0, 5, ASH)
        q.dot(0, -2, 2.5, BONE)
    finish_band(p)


def breakers(p):
    """Clear channels of skin cut through two crests of solid blackwork."""
    p.solid("M6 60 L250 60 250 189 6 189", K)
    p.line("M6 46 L250 46 M6 202 L250 202", 6, K)
    for x in (16, 128):
        q = p.at(x, 124)
        q.solid("M4 -57 L56 -57 Q-5 -43 34 8 Q27 -17 52 -28 Q89 -37 103 -57 "
                "Q98 -27 72 -17 Q51 -9 61 14 Q69 30 88 22 Q54 55 42 19 "
                "L46 47 15 18 20 31 7 18 Q2 -10 25 -42", 0)
        q.solid("M106 57 L59 57 Q115 45 83 -7 L81 11 69 14 Q61 8 68 -5 L81 -19 "
                "L91 -7 102 -29 107 -42 105 -9 94 -4 104 17 95 43 "
                "M4 35 L28 57 4 57 M69 -57 L54 -46 41 -36 84 -48 88 -57", 0)
        q.solid("M13 -14 L28 9 12 -23 M44 -12 Q28 -2 39 15 L48 25 M49 53 L20 33 37 55", K)
        q.dot(32, -40, 5, K)
        q.dot(36, 54, 4, 0)
    finish_band(p)


def backbone(p):
    p.line("M4 128 L252 128", 37, K)
    p.line("M4 128 L252 128", 20, CHAR)
    p.line("M4 125 L252 125", 4, SILVER)
    for x in (44, 100, 156, 212):
        q = p.at(x, 128)
        cut(q, "M-21 -23 L-10 -42 -3 -59 5 -34 17 -31 21 -10 15 -2 18 26 "
            "L5 47 -1 64 -9 34 -20 21 -17 5", ASH, 5)
        q.solid("M-14 -23 L-3 -45 0 -19 11 -23 16 -14 5 -10 -4 -14 -12 -6 "
                "M-12 5 L-2 12 11 7 11 26 0 44 0 25", BONE)
        q.solid("M-14 -12 L-5 -19 14 -11 -3 -14 M-15 14 L-5 17 0 32 10 17 3 37 0 45 "
                "M-10 -10 L11 -7 14 2 0 10 -12 4", K)
        q.line("M-4 -1 L4 1", 3, SILVER)
    finish_band(p)


SHEET = [
    ("Stacheldraht", 230, wire), ("Rubinlitze", 285, ruby), ("Werftkette", 255, chain),
    ("Brandungstribal", 325, breakers), ("Wirbelreif", 275, backbone),
]
