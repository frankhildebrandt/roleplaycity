"""Spray paint, streetwear, dance floors and a pair of rolling dice."""

from atelier import crews
from riot import B, K, R, W, Y, patch


def spray(p):
    p.solid("M91 70 L16 14 48 78 13 83 56 94 27 142 86 110 79 82", K)
    p.solid("M67 71 L26 32 52 73 M37 87 L66 84 78 100 48 118 63 91", B)
    for x, y, r in ((72, 39, 9), (105, 25, 6), (81, 126, 5), (29, 162, 7), (42, 187, 3), (16, 51, 4)):
        p.dot(x, y, r, K)
    p = p.at(149, 142, -24)
    patch(p, "M-21 -69 L-21 -103 21 -103 21 -69", R, 5)
    p.line("M-18 -89 L-5 -89", 5, K)
    patch(p, "M-39 -45 Q-35 -82 0 -81 Q35 -82 39 -45", Y)
    patch(p, "M-50 -54 Q0 -42 50 -54 L50 84 Q0 96 -50 84", B)
    p.line("M-50 -38 Q0 -26 50 -38 M-50 67 Q0 78 50 67", 5, K)
    p.line("M-39 -28 L-39 49 M28 -22 L36 -23", 4, W)
    p.solid("M-32 -11 L-13 3 0 -20 16 1 36 -11 23 25 -17 25", K)
    p.line("M-12 21 L-12 42 M13 16 L13 51 M24 16 L24 33", 6, K)
    p.spark(-13, -60, 10, W)


def shoes(p):
    """Hang a mismatched pair from one continuous lace."""
    p.line("M36 113 Q116 108 126 36 C133 1 75 29 113 38 Q159 50 183 94", 6, K)
    p.line("M48 99 Q77 125 124 39 M124 37 Q158 74 203 86", 3, K)
    for x, y, angle, flip, base in ((67, 151, -24, False, B), (178, 126, 21, True, R)):
        q = p.at(x, y, angle, .91, flip=flip)
        patch(q, "M-35 -61 L25 -52 28 -21 38 -28 47 -21 39 2 65 47 C77 102 -40 100 -44 68 "
              "L-35 16", base)
        patch(q, "M-44 56 Q-9 85 64 42 L71 66 Q74 103 -44 78", W, 5)
        patch(q, "M-30 -41 L19 -37 17 -18 -29 -23", W, 4)
        q.line("M-25 -9 Q-5 3 -32 38 M-22 69 Q8 84 51 65", 4, K)
        q.line("M-14 -7 Q-2 17 -8 42 L23 35", 4, W)
        q.dot(-4, 17, 7, K)
        q.dot(-4, 17, 3.5, W)
        for i in range(4):
            t = q.at(20+5*i, -5+11*i, -20)
            t.line("M-12 0 L17 0", 8, K)
            t.line("M-11 0 L15 0", 3, W)


def vinyl(p):
    p = p.at(128, 128, -11, .975)
    patch(p, "M-101 -91 L101 -91 101 91 -101 91", "#63598a")
    p.line("M-92 81 L93 81 93 -73", 4, R)
    p.dot(-20, -8, 74, K)
    for radius in (36, 44, 54, 64):
        p.ring(-20, -8, radius, 2.8, "#4a4566")
    p.solid("M-84 -39 L-60 -61 -24 -15 M22 46 L7 55 -20 -6 M-54 -64 L-46 -70 -31 -27", W)
    p.dot(-20, -8, 27, R)
    p.ring(-20, -8, 18, 3.2, W)
    p.dot(-20, -8, 7, K)
    p.dot(70, -54, 17, K)
    p.dot(70, -54, 10, Y)
    p.line("M70 -54 L63 11 19 42", 14, K)
    p.line("M70 -54 L63 11 22 40", 5, W)
    patch(p, "M4 35 L31 19 43 39 15 56", B, 4)
    for x in (-83, -64, 71):
        p.dot(x, 58, 9, K)
        p.dot(x, 58, 5, Y)


def dice(p):
    """The back die and foreground die turn around different axes."""
    patch(p, "M45 151 Q6 119 27 61 L62 96 Q38 65 93 13 Q83 51 128 66 L139 32 "
          "Q148 66 191 86 L204 65 Q247 134 175 164", R)
    p.solid("M40 95 Q53 120 90 107 L89 62 Q140 98 174 99 L192 140 43 141", Y)
    for x, y, angle, flip, colour in ((89, 134, -21, False, Y), (165, 165, 19, True, W)):
        q = p.at(x, y, angle, flip=flip)
        patch(q, "M-63 -32 L-4 -64 57 -31 58 34 -2 69 -60 34", colour)
        q.solid("M0 5 L54 -26 54 32 -1 64", R if flip else B)
        q.line("M-60 -32 L0 1 57 -32 M0 1 L-2 65", 5, K)
        q.dot(-3, -34, 9, K)
        for a, b in ((-45, -5), (-16, 12), (-46, 22), (-16, 39), (16, 38), (40, 1)):
            q.dot(a, b, 5.3, K)
        if flip:
            q.dot(-31, 16, 5.3, K)
            q.dot(28, 19, 5.3, K)
    p.spark(227, 41, 12, K)
    p.spark(55, 222, 14, K)


def headset(p):
    for q in p.sides():
        q.line("M128 25 Q41 25 36 129", 26, K)
        q.line("M126 25 Q40 28 36 124", 10, B)
        patch(q, "M39 123 L63 121 82 202 57 216 Q26 211 22 165 Q19 138 39 123", R)
        patch(q, "M52 119 L72 113 96 200 76 211", K, 5)
        q.line("M61 132 L77 188 M31 155 L34 181", 4.5, W)
        q.line("M88 61 L109 56", 4, B)
    p.line("M91 20 Q129 13 165 20", 12, K)
    p.line("M192 207 Q195 241 153 240 L116 240", 6, K)
    p.line("M134 240 L113 240", 13, K)
    for i, height in enumerate((16, 43, 62, 33, 54, 79, 45, 28, 54, 36, 12)):
        q = p.at(78+i*10, 149)
        q.line(f"M0 16 L0 {-height}", 6.8, K)
        q.line(f"M0 {-height} L0 {-height+9}", 6.8, Y if i%2 else R)
        q.line(f"M0 27 L0 {29+height*.24}", 6, B)


SHEET = crews.SHEET + [
    ("Sprühkrone", spray), ("Straßenschuhe", shoes), ("Plattenteller", vinyl), ("Glückswurf", dice),
    ("Stadtklang", headset),
]
