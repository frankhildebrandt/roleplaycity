"""Flyers, cheap instruments and hand-sewn mascots from the practice cellar."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, PUNCH, RUST, VERMILION, stipple


def loud(p):
    """Cut each letter separately, like pasted-up type on a photocopied gig poster."""
    p.solid("M14 104 L33 70 21 29 69 36 96 10 126 36 169 19 167 44 221 24 204 72 "
            "L238 74 193 111 128 68 92 94 79 82", VERMILION)
    for x, y, angle, glyph in (
        (22, 38, -14, "M0 0 L12 1 11 39 30 39 29 51 3 53"),
        (67, 25, 4, "M0 58 L7 0 28 1 41 54 28 55 25 43 14 43 12 57"),
        (117, 33, -6, "M0 0 L15 0 14 36 Q20 50 25 35 L27 4 41 2 38 43 Q22 64 3 45"),
        (168, 30, 9, "M0 3 L45 0 45 12 30 14 28 53 14 56 14 16 0 16"),
    ):
        q = p.at(x, y, angle)
        q.line(glyph+" Z", 7, CREAM)
        q.solid(glyph, K)
    p.solid("M83 43 L89 57 81 57", CREAM)
    q = p.at(120, 146, -17)
    q.solid("M-69 17 L-40 20 -47 39 -33 67 -37 76 -62 79 -76 28 M-69 -20 L-98 -15 -102 9 -67 21", K)
    q.line("M-95 -5 L-95 4 M-68 31 L-56 68", 4, BONE)
    cut(q, "M-81 -23 L-32 -19 47 -54 45 54 -38 21 -81 20", BONE, 6)
    q.solid("M-77 -19 L-43 -17 -45 15 -76 16 M-39 14 L42 23 43 49 "
            "M-29 1 L27 -7 -28 -6 21 -29 -35 -10", K)
    q.line("M-63 -10 L-63 7 M-56 -10 L-56 7", 3, BONE)
    cut(q, "M36 -48 C50 -86 84 -53 86 0 C87 51 54 83 37 47 Q21 -1 36 -48", VERMILION, 6)
    q.solid("M53 -48 C73 -62 96 27 60 49 Q46 35 44 0 Q44 -34 53 -48", K)
    q.solid("M39 -12 L62 -21 Q73 -9 63 9 L42 15", BONE)
    q.line("M58 -14 L59 5", 3, K)
    p.solid("M205 102 L236 82 228 104 M217 117 L242 114 235 127 M205 148 L237 153 240 171", K)
    hatch(p, "M111 195 L154 199", 6, 14)
    p.line("M125 218 L177 209 M155 222 L168 219", 4, K)


def neck(p):
    """Let three unruly strings unwind from a snapped six-string neck."""
    p.line("M99 35 C56 51 46 79 61 98 C91 138 88 42 39 110 Q26 135 69 166 "
           "M162 68 C198 73 190 44 213 49 C247 60 201 78 205 93 L213 121 "
           "M144 137 Q205 173 190 199 L219 179", 3, K)
    q = p.at(136, 122, 13)
    cut(q, "M-29 52 L-30 123 -19 100 -13 110 0 85 10 112 15 91 33 105 27 12 -23 8", K, 4)
    for y in range(41, 90, 12):
        q.line(f"M-26 {y} L26 {y}", 3, SILVER)
    for x in range(-19, 22, 8):
        q.line(f"M{x} 27 L{x} {95-abs(x%16-6)}", 2, BONE)
    for side in (-1, 1):
        for y in (-72, -37, -2):
            t = q.at(41*side, y, flip=side < 0)
            t.solid("M-22 -4 L6 -5 8 -11 19 -10 19 12 8 11 7 4 -14 5", K)
            t.line("M12 -5 L12 2", 2, BONE)
    cut(q, "M-49 -85 L-23 -106 0 -95 36 -106 47 -91 34 -35 40 -6 24 33 -23 33 -42 -3 -38 -48", ASH, 5)
    q.solid("M-42 -81 L-23 -99 1 -89 32 -99 -9 -72 17 -54 -19 -22 5 -10 -32 23 "
            "L-35 -3 -30 -42 -39 -57 M12 -86 L41 -88 24 30 -9 29 20 1 -2 -17 22 -41", K)
    for side in (-1, 1):
        for i, y in enumerate((-72, -37, -2)):
            q.line(f"M{side*24} {y} L{side*(4+i*8)} 31", 2, BONE)
            rivet(q, 24*side, y, 9)
    q.line("M-24 32 L23 32", 5, K)
    q.line("M-21 31 L21 31", 2, BONE)
    q.solid("M-19 -58 L9 -78 1 -53 16 -59 -8 -15 -6 -37 -21 -33", BONE)
    p.solid("M56 178 L76 189 58 147 91 184 82 181 94 207 "
            "M151 232 L164 189 166 209 189 190 M193 145 L217 128 215 145", K)
    stipple(p, "M60 187 Q66 211 81 218 M194 29 Q223 20 234 43", 7, 2)


def rag(p):
    """Sew a tilted button and a crooked grin into a torn scrap of checked cloth."""
    for q in p.sides():
        q.solid("M83 151 L20 185 50 192 22 215 77 205 66 234 122 210", K)
        q.line("M72 172 L51 181 M92 196 L57 206 M84 219 L106 202", 3, BONE)
    q = p.at(128, 128, -9)
    cut(q, "M-69 -35 L-96 -88 -80 -78 -72 -101 -46 -71 -23 -64 -10 -94 3 -77 13 -107 "
        "L26 -62 57 -68 82 -88 87 -42 72 -16 Q100 36 48 65 L12 80 -2 70 -14 85 -30 67 "
        "Q-97 52 -69 -35", K, 5)
    q.solid("M-61 -51 L-78 -81 -48 -60 -19 -49 5 -53 45 -48 76 -70 60 -27 "
            "Q84 16 51 45 L26 61 -6 52 -33 66 -55 36 -64 1", RUST)
    for row in range(4):
        for col in range(5):
            if (row+col)%2:
                x, y = 19*col-53, 17*row-48
                q.solid(f"M{x} {y} L{x+19} {y-2} {x+17} {y+15} {x-2} {y+17}", VERMILION)
    q.dot(-29, -12, 26, K)
    q.ring(-29, -12, 19, 5, CREAM)
    for x in (-34, -24):
        for y in (-17, -7):
            q.dot(x, y, 3.5, PUNCH)
    q.line("M12 -29 L45 5 M45 -32 L13 1", 15, K)
    q.line("M12 -29 L45 5 M45 -32 L13 1", 5, CREAM)
    q.solid("M-48 21 Q6 45 57 5 Q28 70 -24 49", K)
    for t in q.along("M-36 32 Q6 57 46 21", 10):
        t.line("M-3 -8 L2 8", 4, CREAM)
    for t in q.along("M-62 -52 Q-18 -62 18 -52 L54 -53 M61 -26 Q80 -4 64 24 M-66 -30 L-61 24", 10):
        t.line("M-4 -5 L1 5", 3, BONE)
    p.line("M40 107 L18 92 M43 119 L18 122 M210 54 L227 31 M217 67 L240 60", 5, K)


def spool(p):
    """Leave a loose running stitch around the spool and a live loop at the eye."""
    p.line("M172 70 C241 76 243 28 214 27 C182 26 186 66 222 94 C267 134 201 161 173 147 "
           "M83 165 C16 159 14 190 36 192 C52 194 59 164 30 138 Q11 123 26 99", 4, K)
    q = p.at(121, 127, 24)
    cut(q, "M-57 -63 L56 -63 48 66 -47 66", K)
    for i in range(-5, 6):
        y = 10*i
        q.line(f"M-44 {y} Q-10 {y+18} 45 {y+3}", 3, SILVER)
        q.line(f"M-38 {y+2} L-13 {y+8}", 3, BONE)
    for s in (-1, 1):
        t = q.at(0, 71*s, 180 if s < 0 else 0)
        cut(t, "M-65 -17 Q-4 -6 63 -18 L65 0 Q0 26 -67 2", BONE, 6)
        t.solid("M-53 -9 Q0 1 56 -12 L42 -2 5 5 -21 -2", K)
    p.solid("M30 228 L181 50 C220 14 244 61 195 80", K)
    p.solid("M54 203 L180 65 187 68", BONE)
    p.line("M192 59 L203 54", 5, BONE)
    p.line("M91 125 Q103 151 161 148 M80 135 Q98 159 147 157", 4, BONE)
    stipple(p, "M61 49 C2 74 61 101 87 81 C136 42 59 4 51 72", 6, 2)
    for x, y in ((51, 109), (191, 176), (205, 198), (186, 218)):
        p.at(x, y, 17).line("M-7 -7 L7 7 M7 -7 L-7 7", 4, K)


SHEET = [
    ("Laut", 109, loud), ("Saitenriss", 156, neck), ("Knopfkopp", 111, rag), ("Heftstich", 77, spool),
]
