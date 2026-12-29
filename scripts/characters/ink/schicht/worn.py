"""An enamel mug, a crushed can, spare keys and the last match in the book."""

from abgrund.ink import ASH, BONE, CHAR, K, SILVER, cut, hatch
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def coffee(p):
    """Trace the chips in the enamel and allow a little steam to escape the rim."""
    p.solid("M81 83 C41 58 116 44 89 19 C132 47 58 57 97 82 "
            "M129 84 C82 49 167 57 133 12 C192 53 115 56 143 81", K)
    stipple(p, "M72 71 Q57 55 78 35 M119 76 C104 49 146 41 119 27 M149 71 L162 53", 6, 1.7)
    p.line("M171 126 C258 82 245 197 160 185", 23, K)
    p.line("M171 126 C258 82 245 197 160 185", 10, 0)
    p.solid("M44 195 Q11 198 18 215 Q35 244 177 228 Q241 214 213 205 Q190 197 179 202 "
            "C264 215 72 249 31 208 M48 209 Q81 194 171 201 Q118 238 48 209", K)
    cut(p, "M40 104 Q38 83 105 85 Q179 84 179 103 L168 191 C165 220 56 218 51 191", BONE, 6)
    p.solid("M44 118 L57 129 63 171 Q75 205 138 201 Q85 224 54 192 "
            "M163 124 L173 119 165 186 157 185 157 170 150 157 160 158", K)
    hatch(p, "M72 187 Q108 205 153 189", 5, 9, ASH)
    p.solid("M65 121 L106 142 91 159 116 164 112 204 107 172 78 166 93 146 "
            "M93 151 L107 145 121 152 108 150 M103 180 L84 187 107 176", K)
    cut(p, "M33 103 C34 77 185 74 186 102 C188 130 34 134 33 103", SILVER, 6)
    p.solid("M47 103 C59 86 166 85 174 104 Q129 132 47 103", K)
    p.line("M70 101 Q87 94 118 96 M129 96 L137 97", 3, BONE)
    p.solid("M132 125 L141 118 151 121 142 131 140 140 129 134", K)
    p.line("M23 130 L25 157 M33 149 L35 175 M178 209 L198 205", 3, K)
    for x, y, r in ((179, 68, 4), (186, 55, 2), (213, 192, 3), (35, 185, 4), (23, 178, 2)):
        p.dot(x, y, r, K)


def can(p):
    """Fold a battered tin into a zigzag with the tab still attached."""
    q = p.at(130, 126, -12)
    cut(q, "M-57 -84 L55 -84 65 -52 47 -22 60 -1 37 19 73 42 57 71 60 91 "
        "L-46 93 -64 69 -48 44 -70 27 -40 -4 -66 -40", SEA, 6)
    q.solid("M47 -76 L58 -52 35 -24 47 -7 8 -17 M-58 -47 L0 -26 -45 -33 -7 4 "
            "L-55 27 -22 41 -53 70 -42 88 47 80 38 63 63 46 12 23 25 51 -18 57 5 31 -15 20 "
            "L56 -1 -26 9 -34 -19", NAVY)
    q.solid("M-54 -38 L16 -14 -5 -29 56 -3 13 4 -14 -3 M-46 34 L-1 48 1 36 49 52 35 61 -55 49", VERMILION)
    q.solid("M-50 -54 L-43 -72 -17 -67 -28 -55 -13 -40 M7 11 L43 1 24 18 "
            "M-38 12 L-8 9 -28 30 -58 30 M-51 63 L-28 55 -40 78 13 74 -24 85", FOAM)
    q.line("M-60 -37 L-4 0 -29 8 M-49 45 L-2 31 30 33 M26 13 L62 39 M47 -20 L20 -29", 4, K)
    cut(q, "M-59 80 Q-5 98 57 78 L61 91 Q8 114 -53 98", SILVER, 5)
    cut(q, "M-60 -83 C-63 -103 58 -110 61 -82 C62 -55 -57 -56 -60 -83", BONE, 6)
    q.solid("M-47 -81 Q-28 -99 38 -88 Q16 -62 -47 -81", ASH)
    q.dot(-18, -80, 11, K)
    q.line("M0 -79 L21 -89", 16, K)
    q.line("M2 -80 L20 -89", 6, SILVER)
    for x, y, angle in ((36, 59, -35), (202, 44, 24), (213, 74, 56), (42, 168, -107)):
        p.at(x, y, angle).solid("M-4 2 Q-6 -9 0 -21 Q9 -4 3 3", K)
    p.line("M202 211 L221 204 M211 222 L243 204 M29 148 L46 144", 4, K)


def keys(p):
    """Hang a filed-down door key and a smaller bit key from a split ring."""
    p.ring(127, 55, 38, 9, K)
    p.line("M98 54 Q99 27 121 27", 3, K)
    q = p.at(102, 80, 23)
    q.solid("M-25 -5 L-8 -15 17 -8 25 10 16 32 6 36 8 61 14 67 5 75 13 84 10 95 17 102 "
            "L5 116 12 124 0 142 -9 133 -10 38 -24 26 -31 9", K)
    q.line("M-4 19 L-4 118 M0 50 L0 74", 3, 0)
    q.ring(-3, 9, 17, 3, 0)
    q.dot(-4, 2, 6, 0)
    q = p.at(153, 94, -21)
    for x, y, r in ((-13, 12, 14), (13, 12, 14), (0, -4, 13)):
        q.ring(x, y, r, 7, K)
    q.line("M0 19 L0 126 M-10 33 L10 33 M-9 88 L11 88", 12, K)
    q.line("M-1 39 L-1 80", 2, 0)
    q.solid("M0 95 L29 95 29 106 21 106 21 113 31 113 31 126 11 126 11 118 1 118", K)
    p.solid("M106 100 L127 80 147 106 124 159 105 130", K)
    p.solid("M111 104 L127 89 140 106 123 143 113 126", 0)
    p.line("M116 112 L126 102 135 113 M122 112 L121 120 127 120 129 114", 3, K)
    stipple(p, "M115 168 Q126 198 103 224 M164 35 Q191 48 174 75 M85 42 L71 71", 7, 2)
    p.line("M57 83 L31 66 M55 94 L32 93 M188 87 L207 72 M196 96 L229 91", 4, K)
    p.spark(77, 29, 11, K)
    p.spark(150, 203, 16, K)


def matchbook(p):
    """Pin one lit match in a book of broken cardboard stems."""
    q = p.at(123, 164, 9)
    cut(q, "M-62 -85 L56 -90 71 -66 66 66 -55 66 -69 52", RUST, 6)
    q.solid("M-60 -75 L53 -82 51 -30 -54 -23", K)
    q.solid("M-48 -61 L42 -70 39 -45 -52 -35", VERMILION)
    for x, h in ((-48, -11), (-33, -18), (-18, -4), (-3, -21), (12, -9), (27, -16), (42, -4)):
        cut(q, f"M{x} 20 L{x} {h} {x+5} {h+4} {x+11} {h-6} {x+11} 20", CREAM, 3)
    cut(q, "M-66 3 L72 -1 66 66 -55 66", HONEY, 5)
    q.solid("M-60 12 L66 8 61 52 -53 56", CHAR)
    for j in range(4):
        for i in range(10):
            q.dot(-50+i*11+4*(j%2), 20+9*j-i*.4, 2.5, SILVER)
    q.line("M-15 58 L12 57", 5, BONE)
    p.line("M74 194 L152 85", 18, K)
    p.line("M75 193 L149 89", 8, CREAM)
    cut(p, "M139 94 C85 52 155 43 143 14 Q176 27 163 58 Q185 48 184 36 "
        "C213 87 160 103 139 94", VERMILION, 5)
    p.solid("M145 90 Q121 71 151 49 L150 76 178 63 Q178 87 145 90", HONEY)
    p.line("M141 98 L151 83", 19, K)
    p.line("M146 87 L149 84", 4, VERMILION)
    p.spark(96, 46, 16, K)
    p.line("M195 99 L219 93 M205 83 L228 61 M98 76 L65 59", 4, K)


SHEET = [
    ("Tassensprung", 72, coffee), ("Dosenknick", 124, can),
    ("Zweitschlüssel", 96, keys), ("Restwärme", 103, matchbook),
]
