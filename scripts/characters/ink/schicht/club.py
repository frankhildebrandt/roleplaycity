"""Neon, broken reflections and the last guests to leave the club."""

from abgrund.ink import BONE, CHAR, K, SILVER, cut
from schicht.inks import CREAM, ICE, PLUM, PUNCH, VERMILION, stipple


def cocktail(p):
    """Splash a coupe over its rim under the orbit of a skewered cherry."""
    q = p.at(129, 128, -15)
    cut(q, "M-8 9 L8 9 4 78 47 93 Q21 105 -49 97 L-6 79", PLUM, 6)
    q.line("M-2 19 L-2 75 M-28 92 L-6 87", 3, ICE)
    cut(q, "M-84 -45 Q0 -53 84 -45 L19 18 Q2 34 -15 20", PLUM, 7)
    q.solid("M-60 -34 L61 -34 17 10 Q0 26 -18 9", PUNCH)
    q.solid("M-49 -30 L-34 -29 -4 9 M43 -29 L17 2 32 -28", BONE)
    q.line("M-71 -40 L69 -40", 3, ICE)
    q.line("M-24 -20 L76 -84", 10, K)
    q.line("M-24 -20 L76 -84", 3, CREAM)
    q.dot(14, -43, 21, K)
    q.dot(14, -43, 16, VERMILION)
    q.line("M3 -44 Q4 -52 10 -53", 3, CREAM)
    cut(q, "M-72 -44 Q-82 -73 -63 -92 Q-68 -72 -48 -72 Q-28 -73 -35 -100 "
        "Q-7 -91 -12 -68 Q-13 -52 4 -46 L-7 -29 -37 -30", PUNCH, 4)
    q.solid("M-62 -51 Q-46 -61 -39 -57 Q-24 -54 -24 -81 Q-13 -51 -33 -46", CREAM)
    p.line("M190 117 C241 99 230 146 181 170 Q140 190 96 186 "
           "M81 187 C13 183 15 148 64 126", 4, K)
    p.spark(199, 157, 21, K)
    p.spark(199, 157, 11, ICE)
    p.spark(48, 47, 14, K)
    p.spark(167, 193, 13, K)
    for x, y, r in ((53, 144, 5), (133, 34, 6), (83, 27, 4), (30, 78, 4), (210, 80, 5)):
        p.ring(x, y, r, 3, K)


def pulse(p):
    """Suspend a broken waveform in the open centre of a pair of headphones."""
    p.line("M55 158 C32 -2 224 -2 201 158", 30, K)
    p.line("M55 158 C32 -2 224 -2 201 158", 15, PLUM)
    for q in p.sides():
        q.line("M47 125 Q43 49 116 31", 4, ICE)
        q.line("M59 96 L65 81 M67 76 L77 65", 3, PUNCH)
        q.line("M58 166 Q45 218 101 213", 8, K)
        q.line("M58 166 Q45 218 101 213", 2, ICE)
        t = q.at(65, 155, -12)
        cut(t, "M-6 -31 Q-39 -25 -36 2 Q-32 31 -6 33 L13 18 12 -23", PLUM, 6)
        t.line("M-25 -14 Q-34 7 -21 16", 4, PUNCH)
        cut(t, "M-9 -34 Q4 -47 19 -38 Q30 4 21 38 Q10 44 2 39 Q-14 3 -9 -34", K)
        t.line("M1 -30 L10 31", 7, ICE)
        t.line("M10 -29 L14 5", 3, BONE)
        q.line("M19 93 Q9 114 15 134 M31 100 L27 119", 4, K)
    p.line("M84 126 L102 126 115 92 128 161 141 116 150 140 156 125 174 125", 12, K)
    p.line("M84 126 L102 126 115 92 128 161 141 116 150 140 156 125 174 125", 5, PUNCH)
    p.line("M101 213 C143 212 166 248 116 241 C84 234 125 204 155 213", 6, K)
    p.spark(127, 188, 12, K)


def stiletto(p):
    """A fishnet stocking ends at a patent heel with a single bare reflection."""
    p.line("M116 33 L95 106 M191 51 L135 134 M119 29 L197 44", 6, K)
    for i in range(5):
        a = 34+i*15
        p.line(f"M{117-i*4} {a} L{178-i*9} {a+34-i*2}", 2.5, K)
    p.line("M121 35 L113 48 M145 37 L104 83 M167 40 L101 116 M190 45 L121 133 "
           "M179 74 L132 134", 2.5, K)
    p.solid("M111 24 L204 42 196 57 108 39 M73 88 L100 105 93 71 124 98 114 112", K)
    p.line("M120 32 L193 48", 3, BONE)
    cut(p, "M79 80 Q110 107 138 110 Q122 141 172 175 C187 184 218 178 234 207 L181 223 "
        "Q150 226 119 177 Q101 150 75 147 L64 225 48 225 48 168 Q26 120 79 80", K, 6)
    p.solid("M69 97 Q94 135 132 115 Q121 140 171 182 Q195 187 215 204 Q153 210 128 169 "
            "Q84 118 45 150 Q43 119 69 97", CHAR)
    p.solid("M122 146 Q147 184 183 190 L164 191 186 202 Q148 197 122 146 "
            "M63 122 L76 106 88 118 71 112 56 135 M52 156 L61 156 53 198", BONE)
    p.line("M82 124 Q119 139 142 175 Q170 211 221 206", 3, SILVER)
    p.line("M39 236 L105 231 M126 234 L181 229", 3, K)
    for x, y, size in ((52, 48, 20), (76, 53, 8), (179, 123, 14), (207, 142, 20)):
        p.spark(x, y, size, K)
    stipple(p, "M25 181 Q12 113 55 84 M163 160 Q185 178 228 162", 6, 1.8)


def heron(p):
    """A neon heron bends its neck around the crescent of a shattered mirror."""
    p.dot(129, 114, 84, K)
    p.dot(129, 114, 78, PLUM)
    p.dot(112, 99, 65, 0)
    for a in range(0, 130, 13):
        q = p.at(129, 114, a-28)
        q.solid("M65 -5 L77 -6 76 5 64 6", ICE if a%2 else PUNCH)
    p.line("M107 154 L95 199 126 232 105 232 M129 155 L128 187 160 193 111 210", 7, K)
    p.line("M106 161 L98 199 118 225 M130 166 L131 184 153 193", 2, PUNCH)
    cut(p, "M43 189 Q64 115 132 137 C173 123 82 114 115 60 Q129 39 160 44 "
        "C196 48 177 89 152 77 Q133 73 142 89 Q225 154 136 170 L78 173", PUNCH, 6)
    p.solid("M124 68 Q139 39 165 54 Q133 51 130 81 M129 96 Q134 113 159 131 Q159 124 144 106", CREAM)
    cut(p, "M165 59 Q198 58 208 90 L173 78 154 74", CREAM, 4)
    p.solid("M187 67 Q199 71 207 89 L185 80", K)
    p.dot(151, 60, 6, K)
    p.dot(153, 59, 2, BONE)
    p.solid("M124 61 L90 64 129 51 99 49 150 41", K)
    cut(p, "M136 139 Q105 114 63 139 L33 153 63 152 26 180 56 176 17 208 "
        "Q76 206 104 178 Q124 171 136 139", PLUM, 5)
    p.solid("M50 192 Q86 181 107 152 L58 177 101 144 68 148 Q107 125 127 143 "
            "L116 153 120 143 Q106 175 50 192", PUNCH)
    p.line("M64 188 L93 172 M93 138 L110 136", 3, CREAM)
    p.spark(78, 82, 18, K)
    p.spark(49, 49, 12, K)
    p.spark(196, 184, 20, K)
    p.spark(196, 184, 10, ICE)
    p.line("M65 225 L93 221 M140 229 L169 223 M151 236 L195 230", 3.5, K)


SHEET = [
    ("Letzte Runde", 103, cocktail), ("Pulsprobe", 115, pulse),
    ("Tanzklinge", 137, stiletto), ("Neonreiher", 170, heron),
]
