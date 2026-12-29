"""Found in the fitting room, at the mending table and in the lining of a coat."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, hatch, rivet
from betrieb.marks import blanket, glint
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def scissors(p):
    """Thread a curling tape between the long blades of a pair of tailor's shears."""
    cut(p, "M166 168 L135 142 Q71 73 60 17 Q109 50 143 122 L180 152 "
        "C249 162 231 233 181 219 Q140 210 166 168", SILVER, 6)
    p.solid("M68 28 L131 118 151 151 132 136 M166 164 Q199 148 218 188 "
            "C212 242 139 222 166 164", K)
    p.solid("M179 175 C213 160 223 218 187 207 Q163 199 179 175", 0)
    p.line("M169 185 Q166 206 192 213 M188 165 L203 170 M80 49 L108 84", 3, BONE)
    p.solid("M43 40 Q19 50 33 79 L47 105 53 89 73 92 44 59 92 37", K)
    p.line("M41 78 L53 94", 4, SILVER)
    cut(p, "M34 65 Q19 23 90 40 C174 78 229 66 217 104 L209 118 185 102 "
        "Q197 94 160 91 Q112 84 78 66 Q43 49 34 65", BONE, 5)
    for i, t in enumerate(p.along("M42 54 Q56 47 82 62 Q118 80 165 86 L194 91", 9)):
        t.line("M0 0 L0 -17" if i%4 == 0 else "M0 0 L0 -8", 3, K)
    p.solid("M194 96 L207 80 213 87 198 101 M208 110 L215 92 203 107", ASH)
    cut(p, "M88 144 L113 119 Q145 40 177 15 Q169 77 136 136 L99 168 "
        "C86 238 28 252 21 209 Q17 165 88 144", K, 5)
    p.solid("M119 118 Q136 73 171 30 Q156 91 133 131 L102 159 88 147", SILVER)
    p.solid("M110 128 L153 68 133 127 119 140 M138 104 L167 40 148 74", BONE)
    p.solid("M79 163 C39 180 22 224 54 217 Q80 208 79 163", 0)
    p.line("M28 202 Q34 177 69 162 M42 226 Q76 231 89 185", 4, BONE)
    rivet(p, 126, 128, 15)
    p.line("M119 132 L132 124", 3, K)
    hatch(p, "M139 113 L156 77", 6, 8, ASH)
    glint(p, 51, 132, 15)
    glint(p, 199, 137, 11)
    stipple(p, "M99 201 Q127 220 157 183", 8, 2)


def mushroom(p):
    """Stretch pieced cloth over a turned wooden mushroom and pierce it with a needle."""
    p.line("M126 202 C49 246 18 174 51 174 Q74 174 53 201 Q33 228 66 236", 5, K)
    q = p.at(123, 123, 12)
    cut(q, "M-32 0 L31 0 C10 39 18 52 28 73 C49 127 -50 127 -28 73 Q-6 34 -32 0", HONEY, 6)
    q.solid("M-22 8 L21 10 Q5 42 21 72 Q36 109 -9 104 Q14 94 2 69 Q-6 39 -22 8", RUST)
    q.line("M-18 83 Q-21 90 -14 95 M-13 72 Q1 42 -9 30", 4, CREAM)
    q.line("M-18 57 Q2 62 18 57 M-25 73 Q-4 79 24 73", 5, K)
    cut(q, "M-90 1 C-86 -106 86 -112 93 1 L100 32 79 20 57 40 33 16 "
        "Q-14 3 -60 24 L-85 36 -82 14 -101 20", SEA, 6)
    q.solid("M-89 -2 L-57 -10 -65 18 -77 27 -74 0 -95 13 M42 -9 L79 -18 88 2 94 20 77 8 "
            "L58 29 47 17 70 -2 M-28 -56 Q0 -88 46 -61 L22 -64", NAVY)
    cut(q, "M-86 -17 Q-69 -62 -38 -68 L-12 -14 -38 16 -61 24", VERMILION, 4)
    blanket(q, "M-43 -61 L-21 -15 -44 11 -60 18", CREAM)
    cut(q, "M13 -52 L54 -56 65 -20 17 -13", NAVY, 4)
    for x in (20, 32, 44):
        y = -39-(x-20)//6
        q.line(f"M{x} {y} L{x+14} {y+16} M{x+6} {y+17} L{x+15} {y-3}", 3, FOAM)
    q.line("M-75 29 Q-6 -23 77 18 M-8 -65 L0 -36 M-6 -27 L-4 -21", 4, K)
    q.line("M-64 -38 Q-59 -48 -49 -52 M-26 -63 Q-10 -69 12 -68", 4, CREAM)
    p.solid("M65 159 L190 44 C227 7 252 50 206 63", K)
    p.solid("M92 135 L193 53 199 58", BONE)
    p.line("M206 49 L216 43", 5, BONE)
    p.line("M87 143 Q106 160 124 126", 9, K)
    p.line("M87 143 Q106 160 124 126", 4, CREAM)
    p.line("M213 45 Q245 69 220 102 Q207 125 233 144", 5, K)
    p.line("M213 45 Q242 33 233 75", 4, K)
    glint(p, 75, 35, 14)
    glint(p, 184, 205, 16, -12)


def ticket(p):
    """Tie a scarf to a wooden hanger and hang a torn admission ticket from the bar."""
    p.line("M128 81 C122 55 157 62 151 35 C146 12 104 13 107 43", 12, K)
    p.line("M128 63 Q144 54 147 43 M113 28 Q125 16 141 26", 3, BONE)
    p.line("M26 143 L226 143", 13, K)
    p.line("M26 141 L226 141", 4, HONEY)
    cut(p, "M17 128 L97 79 Q127 53 163 82 L237 127 235 146 218 149 "
        "L137 98 Q127 93 119 98 L36 150 17 145", HONEY, 6)
    p.solid("M22 135 L99 90 Q125 65 156 85 L231 130 232 140 151 91 Q127 79 104 96 "
            "L29 144", RUST)
    p.line("M64 108 L92 90 M113 77 Q129 70 146 79 M168 90 L194 106", 3, CREAM)
    cut(p, "M62 112 C57 145 22 168 17 198 L43 189 54 209 77 156 79 223 "
        "L99 211 116 230 Q117 185 87 120", NAVY, 6)
    p.solid("M28 188 L64 141 39 183 M88 151 Q106 194 108 213 L90 204 M79 157 L84 191 80 207", SEA)
    p.line("M41 169 L57 178 M36 177 L54 185 M84 195 L109 188 M84 203 L111 197", 4, FOAM)
    cut(p, "M44 106 L80 83 Q103 90 98 118 L71 140 Q54 133 44 106", SEA, 6)
    p.solid("M51 108 L75 92 66 108 91 97 91 110 67 126", FOAM)
    p.line("M58 123 L85 111 M72 131 L91 120", 4, NAVY)
    p.line("M147 175 Q165 110 175 168", 5, K)
    q = p.at(169, 193, -13)
    cut(q, "M-31 -34 L29 -34 29 3 Q16 10 29 17 L29 40 19 36 11 41 2 37 -9 41 "
        "L-19 35 -30 40 -30 16 Q-18 10 -30 3", VERMILION, 5)
    q.dot(-17, -23, 6, K)
    q.line("M-17 -23 L-10 -40", 7, K)
    q.line("M-17 -23 L-10 -40", 3, CREAM)
    q.spark(3, -11, 14, CREAM)
    stipple(q, "M-18 11 L20 11", 7, 2, K)
    q.line("M-19 22 L19 22 M-18 29 L1 29", 3, K)
    glint(p, 58, 60, 16)
    glint(p, 204, 67, 12, 14)


def bouquet(p):
    """Set three small blooms in an upturned thimble with staggered rows of dimples."""
    p.line("M128 158 Q95 87 59 78 M133 156 L120 54 M131 154 L183 74", 8, K)
    for x, y, angle in ((113, 141, -76), (127, 123, -30), (136, 146, 59), (153, 111, 71), (92, 83, -51)):
        q = p.at(x, y, angle)
        cut(q, "M0 0 Q-34 -35 0 -66 Q28 -23 0 0", SEA, 5)
        q.solid("M0 -7 L-9 -32 -3 -28 0 -56 2 -38 10 -42", FOAM)
        q.line("M0 -4 L1 -40", 3, K)
    for x, y, scale, ink in ((66, 88, .91, HONEY), (174, 76, 1, VERMILION), (119, 49, .9, FOAM)):
        for angle in range(0, 360, 72):
            q = p.at(x, y, angle+x, scale)
            cut(q, "M-5 -3 C-28 -15 -17 -41 0 -36 Q23 -40 16 -16 L4 -3", ink, 4)
            q.solid("M-4 -8 L-10 -23 -1 -17 5 -25 6 -9", K)
            q.line("M-10 -25 L-6 -30", 3, CREAM)
        p.dot(x, y, 13, K)
        p.dot(x, y, 7, CREAM)
        p.dot(x, y, 3, RUST)
    q = p.at(128, 177, -8)
    cut(q, "M-53 -43 L52 -43 36 44 Q31 65 -34 47", SILVER, 6)
    q.solid("M-48 -27 L-31 -25 -19 44 -32 41 M24 -36 L47 -36 32 43 2 48 24 31", ASH)
    q.solid("M-25 -26 L-6 -27 5 41 -13 38", BONE)
    for i in range(5):
        for j in range(6-i%2):
            x = (j-2.5+.5*(i%2))*(13-i)
            q.dot(x, -19+13*i-x*x*.004, 4, K)
    cut(q, "M-58 -49 Q0 -37 58 -49 L56 -31 Q0 -18 -57 -31", HONEY, 6)
    q.line("M-48 -42 L-7 -38 M-22 42 Q4 49 25 41", 3, CREAM)
    p.line("M58 168 L35 175 M68 189 L50 207 M198 154 L228 149 M194 178 L215 190", 5, K)
    glint(p, 54, 31, 12)
    glint(p, 202, 213, 14)


SHEET = [
    ("Bandschnitt", 142, scissors), ("Stopfglück", 131, mushroom),
    ("Tanzkarte", 166, ticket), ("Fingerhutstrauß", 74, bouquet),
]
