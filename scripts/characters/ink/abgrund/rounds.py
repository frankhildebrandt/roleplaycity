"""Larger repeating wraps and a narrow tyre tread."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, MINT, OIL, PINK, RED, TEAL, VIOLET, cut
from atelier.seam import finish_band


def waterfront(p):
    """Cables, windows and their broken reflections cross an industrial channel."""
    p.solid("M6 97 L28 97 28 75 37 75 37 61 48 61 48 74 64 74 64 91 74 91 74 73 "
            "L91 79 91 123 164 123 164 100 179 100 179 85 194 85 194 48 212 48 212 88 "
            "L221 88 221 97 250 97 250 155 206 155 194 182 172 155 66 155 48 179 33 155 6 155", K)
    p.dot(125, 99, 38, K)
    p.dot(125, 99, 32, VIOLET)
    p.dot(137, 92, 23, PINK)
    p.solid("M83 114 L94 107 153 94 174 103 151 101 127 113 158 109 175 118 "
            "L145 135 100 128", VIOLET)
    p.line("M63 63 L63 140 M165 66 L165 139 M44 92 Q64 91 63 63 Q117 154 165 66 "
           "Q174 98 197 99 M0 132 L255 132", 6, K)
    for x, y in ((74, 84), (86, 95), (99, 103), (111, 109), (125, 110), (138, 106), (151, 94)):
        p.line(f"M{x} {y} L{x} 129", 3, K)
    for x, y, rows in ((40, 70, 5), (54, 91, 4), (186, 98, 3), (203, 60, 6), (216, 103, 2)):
        for i in range(rows):
            p.at(x, y+i*10).line("M-2 0 L2 0", 3.5, PINK if i%2 else GOLD)
    p.line("M1 142 L255 142 M1 160 L32 160 M224 160 L255 160 M71 165 L141 165 M147 172 L178 172",
           3.5, VIOLET)
    p.solid("M95 147 L130 151 147 140 172 144 150 161 132 158 142 175 112 168 "
            "L123 185 102 178 113 204 91 190", K)
    p.line("M96 154 L143 154 M109 163 L126 163 M95 171 L120 171 M106 182 L114 182", 3.5, PINK)
    finish_band(p)


def jaws(p):
    p.solid("M8 80 L248 80 248 171 8 171", K)
    p.line("M8 73 L248 73 M8 179 L248 179", 3.5, K)
    for x in (72, 184):
        q = p.at(x, 128)
        q.solid("M-54 -41 L-34 -40 -31 -7 -47 -20 M-30 -39 L-6 -45 -18 13 -25 -7 "
                "M1 -40 L16 -36 2 -12 -3 -20 M21 -39 L44 -42 37 23 25 -17 "
                "M-50 30 L-34 -12 -26 33 M-22 34 L-2 -10 12 35 M12 35 L20 -13 29 30 "
                "M35 32 L48 5 53 33", BONE)
        q.solid("M-50 -40 L-38 -18 -47 -21 M-29 -40 L-22 -30 -17 7 -26 -7 "
                "M20 -40 L30 -34 37 23 25 -17 M-49 32 L-35 5 -33 32 M-19 33 L-1 -5 -8 29", ASH)
        q.solid("M-37 47 L-29 66 -21 47 M-7 47 L4 87 13 47 M31 -51 L42 -70 49 -52", K)
        q.dot(1, 68, 3, 0)
    finish_band(p)


def thorns(p):
    """Alternate heavy roses with open skin between the thorny vines."""
    for x in (72, 184):
        q = p.at(x, 126)
        q.line("M-56 8 L-49 8 C-27 8 -32 -28 0 -28 Q32 -30 49 8 L56 8 "
               "M-56 -11 L-48 -11 Q-40 -16 -12 23 Q22 48 41 -8 L48 -11 56 -11", 8, K)
        q.solid("M-43 2 Q-55 45 -33 63 Q-19 34 -43 2 M23 -22 Q17 -50 39 -66 "
                "Q56 -38 23 -22 M34 4 L33 52 47 39 48 18 M-35 -3 L-42 -38 -28 -32 "
                "M-11 20 L0 74 9 23 M36 -14 L49 -41 31 -21", K)
        q.line("M-42 21 L-34 47 M31 -34 L39 -53 M0 41 L0 51 M39 22 L41 33", 3, TEAL)
        cut(q, "M-32 -19 L-11 -37 11 -29 25 -34 35 -13 30 9 18 27 -8 36 -29 20", RED, 5)
        q.solid("M-25 -14 L-9 -30 7 -25 -14 -14 M12 18 L28 -5 26 12 5 25 "
                "M-22 5 L-9 13 -5 25 -19 20", FIRE)
        q.line("M-25 -26 L-15 -4 5 4 12 -8 0 -14 -7 -7 M-31 16 L-12 5 12 17 "
               "L25 -7 8 -22 -12 -17 M-6 34 L10 17 M11 -21 L19 -30", 4, K)
        q.line("M-8 -16 L4 -16 M-24 10 L-18 7", 2.5, GOLD)
    finish_band(p)


def eyes(p):
    p.solid("M4 75 L252 75 252 185 4 185", K)
    p.line("M4 82 L252 82 M4 178 L252 178", 2.5, TEAL)
    for x in (72, 184):
        q = p.at(x, 130)
        q.solid("M-49 -1 Q-30 -44 -1 -43 Q37 -37 49 1 Q8 73 -49 -1", OIL)
        q.solid("M-43 1 Q-5 -54 43 1 Q-2 51 -43 1", MINT)
        q.dot(0, 0, 29, K)
        q.dot(0, 0, 23, TEAL)
        q.solid("M0 -25 Q-19 0 0 25 Q19 0 0 -25", K)
        q.dot(-9, -10, 5, BONE)
        q.dot(11, 12, 3.5, MINT)
        for i in range(2):
            t = q.at(0, 0, 180*i)
            t.solid("M-47 -50 Q-25 -49 -3 -82 L-10 -59 5 -76 24 -61 19 -77 48 -46", K)
            t.line("M-44 -9 Q-32 -31 -14 -36 M-31 -45 L-21 -48 M6 -59 L12 -52", 3, TEAL)
            t.solid("M-34 -33 L-49 -39 -37 -22 M-46 -14 L-53 -25 -50 -9", 0)
    finish_band(p)


def tracks(p):
    p.line("M1 91 L255 91 M1 165 L255 165", 5, K)
    for x in range(16, 240, 32):
        q = p.at(x, 128)
        q.solid("M3 -29 L11 -29 29 -9 18 -1 29 14 29 30 17 30 3 14 12 4 3 -11 "
                "M17 -32 L28 -32 29 -17 M3 19 L11 30 3 30", K)
        q.line("M8 -19 L18 -11 M18 14 L23 23", 2.5, ASH)
    p.line("M1 127 L255 127", 6, K)
    p.line("M1 97 L255 97 M1 159 L255 159", 2.5, CHAR)
    finish_band(p)


SHEET = [
    ("Nachtbrücke", 340, waterfront), ("Fangzahnreif", 295, jaws), ("Dornenranken", 260, thorns),
    ("Wachaugen", 320, eyes), ("Reifenspur", 195, tracks),
]
