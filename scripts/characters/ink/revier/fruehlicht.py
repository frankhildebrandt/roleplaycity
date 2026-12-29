"""Things washed ashore, heard at first light or locked away at Wabengold."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def plaice(p):
    """Put seven red spots on the eyed side of the flatfish and hang its lot from the tail."""
    q = p.at(116, 117, 29)
    cut(q, "M-13 65 L11 66 Q13 90 37 108 Q4 131 -36 113 Q-18 97 -13 65", SEA, 6)
    for x in range(-24, 31, 9):
        q.line(f"M{x*.25:.1f} 78 L{x} {114-x*x//130}", 4, K)
    q.line("M-23 111 Q0 120 25 108", 4, HONEY)
    cut(q, "M0 -91 Q-65 -65 -72 -17 Q-78 27 -18 73 L9 80 "
        "C32 65 88 17 58 -39 Q46 -68 0 -91", NAVY, 6)
    for edge in ("M-13 -77 Q-56 -52 -64 -19 Q-71 15 -18 63",
                 "M11 68 Q63 25 58 -5 Q57 -44 24 -71"):
        for rib in q.along(edge, 8):
            rib.line("M0 0 L6 -18", 3, FOAM)
    cut(q, "M-14 -96 L-3 -94 3 -103 Q44 -71 45 -14 Q43 36 8 75 L-11 76 "
        "C-59 30 -69 -38 -14 -96", SEA, 5)
    q.solid("M-5 -90 Q31 -53 29 -15 Q28 32 0 73 Q53 27 39 -44 L21 -79 "
            "M-45 0 Q-38 38 -9 73 L-20 45 -18 51 -36 -9", NAVY)
    q.solid("M-42 -23 Q-39 -54 -14 -86 L-18 -62 -7 -61 Q-27 -57 -42 -23 "
            "M-44 -9 Q-39 14 -25 34 L-28 18 -22 22", FOAM)
    q.line("M-10 -92 L1 -86 M-35 -49 Q-9 -32 23 -56 M-13 69 L13 68", 5, K)
    q.line("M1 -40 Q-8 12 0 63", 3, FOAM)
    for x, y, r in ((-8,-74,11), (12,-66,10)):
        q.dot(x, y, r+2, K)
        q.dot(x, y, r-2, CREAM)
        q.dot(x+1, y-2, r-5, K)
        q.dot(x-1, y-4, 2, BONE)
    cut(q, "M-18 -36 Q6 -24 -15 -3 L-26 -21", HONEY, 4)
    q.line("M-17 -31 L-15 -16", 3, K)
    for x, y, r in ((23,-42,7), (9,-17,9), (-34,-13,6), (27,1,7), (-16,12,10), (11,30,8), (-9,45,6)):
        q.dot(x, y, r+2, K)
        q.dot(x, y, r, VERMILION)
        q.dot(x-2, y-2, r*.4, HONEY)
    cord = "M67 176 Q94 156 98 189 C105 220 141 219 154 187"
    p.line(cord, 9, K)
    p.line(cord, 3, CREAM)
    tag = p.at(186, 183, -17)
    cut(tag, "M-45 -12 L-29 -32 42 -32 42 32 -29 32 -45 15", HONEY, 6)
    tag.solid("M-39 12 L-28 20 38 20 38 28 -28 28", VERMILION)
    tag.dot(-31, 0, 7, K)
    tag.line("M-33 0 L-48 -4", 4, CREAM)
    tag.line("M-13 6 L-13 -9 C-13 -20 3 -20 3 -9 L3 6 C3 18 -13 18 -13 6 "
             "M12 -16 L30 -16 17 14", 7, K)
    p.line("M42 92 Q63 36 115 19 M48 59 L66 42 M166 237 Q210 232 239 204", 5, K)
    p.ring(210, 63, 10, 5, K)
    p.dot(224, 36, 5, K)
    p.dot(33, 115, 5, K)


def seal(p):
    """Lift a wet, curious muzzle above the near half of the training buoy."""
    rim = "M36 116 C16 22 230 13 224 118 L218 172 Q209 220 131 222 Q42 211 36 116"
    p.line(rim, 10, K)
    p.line(rim, 3, CREAM)
    p.dot(128, 132, 96, K)
    p.dot(128, 132, 89, VERMILION)
    p.dot(128, 132, 69, RUST)
    p.dot(128, 132, 59, K)
    for angle in (-57, 33, 123, 213):
        q = p.at(128, 132, angle)
        cut(q, "M-14 -91 Q-2 -94 15 -91 L11 -56 -10 -56", CREAM, 4)
        q.solid("M-11 -71 L10 -71 9 -59 -8 -59", SILVER)
    p.line("M47 125 Q47 110 57 98 M192 182 Q173 209 149 212 M70 192 L81 200", 4, HONEY)
    q = p.at(119, 105, -13)
    cut(q, "M-49 61 Q-69 0 -50 -35 Q-40 -69 1 -68 C50 -73 73 -30 59 12 "
        "L51 59 C32 82 -18 85 -49 61", SILVER, 7)
    q.solid("M-53 -12 Q-42 -51 -13 -50 L-21 -44 C-3 -49 43 -44 53 -12 L48 -40 "
            "Q13 -88 -37 -50 M-49 8 Q-46 51 9 42 Q46 39 56 10 L47 59 Q0 97 -46 59", ASH)
    q.solid("M-41 -20 Q-12 -42 4 -29 Q33 -38 44 -16 Q19 -26 15 3 "
            "C48 4 41 36 15 36 Q-1 48 -13 37 C-50 37 -41 5 -19 5 Q-17 -16 -41 -20", BONE)
    for x in (-30, 30):
        q.dot(x, -10, 13, K)
        q.dot(x-4, -14, 4, BONE)
        q.dot(x+3, -6, 2, FOAM)
    q.solid("M-12 9 Q-9 0 10 5 Q19 10 1 19 Q-9 17 -12 9", K)
    q.line("M0 15 Q2 30 -13 26 M0 20 Q5 29 13 24", 3.5, K)
    for side in (-1, 1):
        m = q.at(0, 0, flip=side < 0)
        m.line("M26 14 Q48 8 73 18 M25 21 Q48 21 68 33 M22 28 L55 43", 3, K)
        for x, y, r in ((17,13,2.4), (13,19,2), (23,19,2), (21,-39,3), (14,-51,4), (32,-46,3)):
            m.dot(x, y, r, K)
    for x, y, a in ((65, 158, 19), (169, 147, -28)):
        fin = p.at(x, y, a)
        cut(fin, "M-17 -11 Q-3 -28 16 -9 L20 19 14 33 8 30 3 39 -3 32 -12 34 Q-25 16 -17 -11", ASH, 5)
        fin.line("M-8 -7 Q-16 7 -10 18", 4, BONE)
        fin.line("M-5 12 L-3 32 M6 7 L8 30", 3, K)
    p.solid("M15 171 Q37 193 67 193 Q109 235 215 198 L197 214 230 205 "
            "Q188 241 123 237 L143 229 Q67 239 15 171", K)
    p.line("M75 211 Q124 237 191 214 M41 193 L54 200", 5, FOAM)
    p.solid("M39 62 Q6 60 17 36 Q23 28 39 62 M195 45 Q209 8 218 23 Q223 37 195 45", K)
    p.dot(52, 34, 6, K)
    p.dot(226, 56, 5, K)


def ghost(p):
    """Hide a skull in a ribbon microphone, framed by broken transmission arcs."""
    for side in p.sides():
        side.line("M40 143 Q-5 80 48 36 M54 119 Q30 81 63 53", 8, K)
        side.dot(62, 22, 6, K)
    p.solid("M45 158 L18 200 56 190 45 235 99 170 63 179 82 151", K)
    p.solid("M50 163 L33 190 68 180 56 210 83 178 55 189 63 161", VERMILION)
    cable = "M200 141 C262 178 216 242 185 217 C164 195 225 173 229 229"
    p.line(cable, 13, K)
    p.line(cable, 4, SILVER)
    crossing = "M214 202 Q228 211 229 229"
    p.line(crossing, 13, K)
    p.line(crossing, 4, SILVER)
    stem = "M53 109 L53 141 Q53 197 128 198 Q203 197 203 141 L203 109"
    p.line(stem, 19, K)
    p.line(stem, 6, SILVER)
    p.line("M59 154 Q69 179 98 184 M184 168 L191 155", 3, BONE)
    cut(p, "M113 194 L143 194 147 222 165 232 165 238 90 238 90 231 110 222", K)
    p.solid("M119 204 L128 205 125 223 104 233 137 232 127 224 135 222 136 206", SILVER)
    cut(p, "M75 111 L75 66 C75 -1 181 -1 181 66 L181 122 "
        "Q180 178 126 178 Q75 177 75 111", BONE, 7)
    p.solid("M81 63 C85 7 172 13 175 66 Q149 45 118 51 L138 39 Q101 39 81 63 "
            "M81 106 Q88 149 126 162 Q165 146 175 110 L169 144 142 169 105 170 83 140", ASH)
    hatch(p, "M160 35 Q175 55 171 78", 5, 15, ASH)
    for row in range(3):
        y = 41+10*row
        w = 17+10*row
        p.line(f"M{128-w} {y} Q128 {y-10} {128+w} {y}", 5, K)
    for side in p.sides():
        side.solid("M82 89 Q80 56 120 77 Q128 106 105 108 Q88 107 82 89 "
                   "M81 100 L99 120 94 130 106 156 84 139 M129 98 L116 118 127 121 130 115", K)
        side.line("M89 82 Q94 74 105 78", 3, SILVER)
        side.line("M101 127 L109 157 M114 129 L119 164", 6, K)
        cut(side, "M49 103 L79 101 79 123 49 121", ASH, 5)
        rivet(side, 53, 112, 16)
    p.solid("M160 24 L142 56 152 51 142 82 164 46 154 47 166 32", K)
    p.solid("M137 96 L154 73 150 86 163 82 143 105 148 92", VERMILION)
    p.line("M80 48 L119 79 M79 57 L112 82", 6, K)
    p.solid("M78 75 Q100 65 119 79 L114 103 Q96 119 83 105 Q76 98 78 75", K)
    p.line("M90 84 L105 98 M91 99 L104 84", 4, BONE)
    p.line("M128 130 L128 163", 6, K)
    cut(p, "M86 147 Q128 162 170 147 L161 169 Q128 183 94 169", K)
    p.line("M99 158 L116 163 M141 163 L157 158", 4, SILVER)
    p.dot(128, 164, 10, K)
    p.dot(128, 164, 6, VERMILION)
    p.dot(126, 162, 2, CREAM)


def honey_key(p):
    """Let the key bow grow from open wax cells and finish the bit with a drop."""
    q = p.at(134, 117, 24)
    cut(q, "M-14 -14 L13 -14 13 53 53 53 53 78 39 78 39 68 26 68 26 83 "
        "L12 83 12 95 -14 99", HONEY, 6)
    q.solid("M-12 0 L-2 -2 -5 92 -10 95 M8 18 L11 52 45 57 4 60", RUST)
    q.line("M4 -2 L4 35 M-5 55 L-5 79 M44 60 L46 69", 4, CREAM)
    cut(q, "M-21 7 L21 7 21 22 -21 22", HONEY, 5)
    q.line("M-11 13 L3 13", 3, CREAM)
    for x, y, angle in ((-26,-63,0), (26,-63,0), (0,-18,180)):
        cell = q.at(x, y, angle)
        cut(cell, "M0 -30 L26 -15 26 15 0 30 -26 15 -26 -15", HONEY, 6)
        cell.solid("M0 -20 L17 -10 17 10 0 20 -17 10 -17 -10", K)
        cell.solid("M0 -13 L11 -6 11 6 0 13 -11 6 -11 -6", 0)
        cell.line("M-19 -14 L0 -24 12 -17", 3, CREAM)
        cell.line("M-15 17 L1 24 18 14", 3.5, RUST)
    cut(q, "M-50 -54 Q-43 -48 -37 -52 Q-24 -62 -12 -44 C-2 -29 -20 -27 -23 -12 "
        "L-25 16 C-26 33 -43 34 -43 15 L-43 -13 C-43 -24 -54 -29 -54 -39", HONEY, 5)
    q.solid("M-49 -39 Q-44 -29 -36 -32 Q-26 -34 -19 -42 Q-15 -32 -29 -20 "
            "L-31 16 -38 21 -37 -15", RUST)
    q.line("M-43 -44 L-36 -45 M-31 -14 L-32 6", 4, CREAM)
    cut(p, "M151 201 C151 210 132 223 142 234 Q151 243 160 235 C170 223 154 211 151 201", HONEY, 5)
    p.line("M146 226 L148 231", 3, CREAM)
    stipple(p, "M210 99 C239 111 231 143 208 146", 8, 2.5)
    bee = p.at(183, 159, -23)
    cut(bee, "M-6 -5 C-39 -24 -8 -44 -1 -14 C7 -47 35 -27 4 -5", CREAM, 4)
    cut(bee, "M-17 1 C-15 -12 7 -14 22 2 Q-6 23 -17 1", HONEY, 5)
    bee.line("M-5 -8 L-5 8 M5 -6 L5 7", 4, K)
    bee.dot(-15, 0, 7, K)
    p.line("M89 67 L60 55 M95 43 L76 23 M79 88 L48 86", 5, K)
    p.spark(64, 130, 18, K)
    p.spark(211, 192, 14, K)
    p.dot(40, 146, 5, K)


SHEET = [
    ("Los 07", 114, plaice), ("Heimholer", 133, seal),
    ("Funkspuk", 135, ghost), ("Wachsschlüssel", 88, honey_key),
]
