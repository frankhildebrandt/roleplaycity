"""Mascots of imaginary Lindenholm neighbourhoods and a cut through the yards."""

from abgrund.ink import BONE, K, SILVER, cut, hatch
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def gull(p):
    """A dockside gull guards a single stolen chip under a rolled wool cap."""
    p.solid("M14 137 L44 136 27 161 55 154 30 193 67 179 48 216 122 194 155 226 179 199 "
            "L211 209 188 181 222 167 181 154 164 112 55 103", NAVY)
    p.solid("M25 144 L60 147 47 154 M49 173 L80 153 72 178 M159 201 L176 189 154 185", FOAM)
    cut(p, "M53 183 Q80 153 71 127 C37 63 104 31 155 56 Q183 67 181 106 L163 126 "
        "Q148 166 177 185 L150 182 158 202 120 181 96 193 94 174 75 188", BONE, 6)
    p.solid("M69 94 L99 93 Q86 132 122 156 L94 144 106 162 89 152 77 163 "
            "M147 135 L165 130 155 154 168 175 140 158 150 158", SILVER)
    cut(p, "M194 120 L226 171 215 179 185 128", HONEY, 4)
    p.line("M198 134 L218 172", 3, CREAM)
    cut(p, "M149 105 C184 105 232 100 240 130 L223 126 Q216 150 183 141 L145 129 136 134", HONEY, 5)
    p.line("M145 125 Q179 133 220 124 M180 115 L188 115", 3, K)
    p.solid("M192 133 L202 133 199 139 190 139", VERMILION)
    p.dot(130, 105, 17, K)
    p.dot(130, 105, 13, HONEY)
    p.dot(135, 105, 9, K)
    p.dot(132, 101, 3, BONE)
    p.solid("M101 88 L160 90 140 100 119 97 M99 112 L118 127 95 120", K)
    cut(p, "M53 92 Q44 67 56 48 Q74 13 113 20 Q146 24 165 51 L175 76", RUST, 6)
    p.solid("M57 77 Q67 42 100 29 Q80 45 80 66 L107 32 102 58 128 33 144 55", VERMILION)
    cut(p, "M46 81 Q107 45 176 57 L185 85 Q120 69 55 112", VERMILION, 6)
    for t in p.along("M55 86 Q113 56 173 64", 10):
        t.line("M0 0 L1 13", 3, RUST)
    cut(p, "M67 175 Q113 197 160 164 L175 181 Q144 221 74 203 L29 233 35 205 18 201", VERMILION, 5)
    p.line("M79 188 Q119 205 157 180 M59 196 L42 208", 4, CREAM)
    p.solid("M105 210 L149 204 130 238 M20 80 L40 88 17 95 M198 87 L216 62 218 79", K)
    p.line("M199 97 L226 91 M188 73 L191 54", 4, K)


def yard(p):
    """Lead the eye along a wet alley towards one lit lamp behind the washing."""
    p.dot(126, 91, 61, K)
    p.dot(126, 91, 57, 0)
    p.solid("M76 104 L107 91 120 104 120 122 145 122 145 80 156 80 156 109 173 90 "
            "L180 168 76 164 M100 167 L155 167 173 179 56 214 85 186 42 195", K)
    p.line("M111 192 L165 183 M88 210 L158 197 M156 210 L108 224 M105 234 L137 229", 4, K)
    for q in p.sides():
        q.solid("M25 39 L94 80 94 158 21 198 30 101 17 95 30 96 M12 35 L36 43 26 17 "
                "L49 25 48 52 99 77 81 83", K)
        q.line("M29 51 L87 84 M29 170 L87 150 M62 75 L59 159", 2, BONE)
        for i in range(3):
            y = 69+i*32
            q.solid(f"M37 {y} L51 {y+5-i*5} 50 {y+24-i*5} 36 {y+21}", 0)
            q.line(f"M45 {y+1} L44 {y+22}", 3, K)
            q.line(f"M77 {85+i*22} L77 {96+i*22}", 9, 0)
        hatch(q, "M30 198 L104 161", 6, 12)
    p.line("M49 32 Q138 94 208 32 M61 62 Q140 102 222 74", 3, K)
    p.solid("M88 54 L114 62 108 79 87 70 M134 64 L154 60 162 77 153 81 148 72 149 81 139 83", K)
    p.line("M108 116 L97 169 M98 114 L118 118 M91 171 L104 174", 8, K)
    cut(p, "M97 94 L111 86 124 98 118 118 99 114", BONE, 4)
    p.line("M107 161 L147 161 M126 157 L145 157 M100 151 L114 151 M132 137 L138 137", 3, BONE)
    p.line("M109 122 L102 159", 2, BONE)
    p.line("M111 101 L109 110 M129 104 L136 103 M126 90 L131 85", 2.5, K)


def toad(p):
    """A bottle cap worn at an angle and a little fly make a kiosk regular."""
    for q in p.sides():
        cut(q, "M51 128 Q13 124 17 167 Q22 189 66 192 L94 166", SEA, 6)
        q.solid("M27 169 Q47 173 49 152 L82 185 39 186", NAVY)
        q.line("M26 146 Q34 134 46 138", 4, FOAM)
    cut(p, "M128 94 Q185 62 201 120 Q235 153 187 197 Q128 231 69 197 Q21 153 55 120 "
        "Q71 62 128 94", SEA, 6)
    cut(p, "M52 136 Q70 166 128 157 Q183 168 205 136 Q200 206 130 211 Q67 210 52 136", CREAM, 5)
    for q in p.sides():
        q.dot(80, 104, 35, K)
        q.dot(80, 104, 30, SEA)
        q.dot(82, 105, 24, K)
        q.dot(82, 105, 19, HONEY)
        q.solid("M65 107 Q75 93 98 105 Q87 117 65 107", K)
        q.dot(74, 103, 4, BONE)
        q.solid("M50 95 Q60 48 111 92 L106 104 Q66 76 50 95", NAVY)
        q.line("M52 135 Q67 141 88 141 M111 127 L116 130", 4, K)
        q.line("M93 174 Q107 180 121 179", 3, RUST)
        cut(q, "M61 159 L82 174 80 194 102 210 87 209 85 224 66 207 48 214 59 197", SEA, 4)
        q.line("M66 180 L69 195", 3, FOAM)
        for x, y in ((51, 125), (38, 156), (96, 129), (57, 151)):
            q.dot(x, y, 3, NAVY)
    q = p.at(136, 56, 13)
    cut(q, "M-60 1 Q-58 -42 12 -33 Q52 -27 56 -6 L62 12 -55 20", RUST, 6)
    q.solid("M-49 -7 C-40 -35 36 -39 48 -10 Q24 4 -49 -7", VERMILION)
    q.line("M-40 -13 Q-20 -28 6 -26", 4, CREAM)
    for x in range(-55, 59, 16):
        t = q.at(x, 6-x*.06)
        cut(t, "M-7 -7 L6 -9 11 12 -11 12", VERMILION, 3)
        t.line("M-2 -3 L-4 6", 2.5, HONEY)
    p.line("M33 59 Q16 37 25 36 Q34 37 33 59 Q48 35 52 46 Q53 55 33 59", 3, K)
    p.dot(32, 63, 6, K)
    stipple(p, "M18 107 Q38 84 23 73", 6, 2)


def thistle(p):
    """Engrave the thistle in alternating combs of solid ink and exposed skin."""
    p.solid("M123 212 Q138 157 117 95 L125 94 Q141 140 135 155 L143 151 133 169 135 201 "
            "M51 94 L87 108 85 117 107 120 102 126 130 156 83 145 88 138 61 135 65 128 42 113 57 112 "
            "M136 167 L153 129 162 133 177 100 182 113 216 86 209 119 193 121 "
            "L201 128 177 136 186 141 157 153 161 158", K)
    p.line("M65 116 L110 138 M155 146 L198 109", 3, 0)
    p.solid("M130 186 L98 166 99 159 84 167 67 155 75 173 57 173 91 184 86 190 126 195 "
            "M134 180 L172 163 170 171 203 158 181 178 189 179 156 188", K)
    p.line("M88 172 L114 185 M146 180 L171 174", 2, 0)
    for i in range(-7, 8):
        q = p.at(118+i*3, 80, 5*i-7)
        q.line(f"M0 0 Q-8 -27 1 {-60+abs(i)*3+i%3*3}", 3 if i%2 else 4, K)
        q.dot(1, -60+abs(i)*3+i%3*3, 3, K)
    p.solid("M75 41 Q105 75 118 67 Q148 64 160 37 L151 68 166 60 152 86 138 106 105 110 "
            "L87 85 69 60 88 67", K)
    for row in range(4):
        for i in range(4-row):
            q = p.at(93+row*9+i*16, 69+row*9)
            q.line("M0 0 L7 6 13 0", 2, 0)
    p.solid("M20 209 L65 191 116 208 92 213 122 232 52 214 77 212 54 204 "
            "M134 207 L181 189 237 198 198 205 212 211 151 215 160 208 139 211 "
            "M147 224 L183 222 125 243 133 232", K)
    stipple(p, "M36 197 L72 184 M96 220 L129 230 M195 190 L227 184 M62 91 Q42 59 66 28 "
            "M162 26 Q201 65 163 100", 6, 1.8)
    p.spark(64, 60, 10, K)
    p.spark(157, 109, 12, K)


SHEET = [
    ("Molenmöwe", 114, gull), ("Hoflicht", 164, yard),
    ("Kioskkröte", 119, toad), ("Betondistel", 151, thistle),
]
