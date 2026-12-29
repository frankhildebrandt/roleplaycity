"""Heat, good luck and stolen suppers from the Glutmöwe kitchen."""

from abgrund.ink import ASH, BONE, K, SILVER, cut, rivet
from betrieb.marks import glint
from schicht.inks import CREAM, FOAM, HONEY, RUST, SEA, VERMILION


def wheel(p):
    """Run a guarded pizza wheel through the embers, lit from the left."""
    cut(p, "M31 179 Q10 150 25 101 Q37 118 46 114 C32 74 75 78 68 33 Q106 63 84 96 "
        "Q114 82 110 64 Q140 91 122 131 L152 162 C188 149 175 130 197 122 "
        "Q187 150 202 156 Q219 182 163 212 L101 220", VERMILION, 6)
    p.solid("M31 157 L33 123 61 133 Q44 97 71 75 Q64 103 83 105 L105 92 94 124 "
            "M147 186 Q180 173 190 151 Q202 181 174 189 L179 181 154 211", HONEY)
    p.line("M20 221 L64 225 M48 234 L145 235 M137 223 L214 218 M194 231 L232 227", 5, K)
    p.dot(96, 165, 64, K)
    p.dot(96, 165, 57, BONE)
    p.dot(96, 165, 49, ASH)
    p.solid("M54 141 Q78 104 117 122 L53 173 M63 197 L135 140 76 208 "
            "M92 212 L143 157 Q149 209 92 212", SILVER)
    p.solid("M47 176 L115 120 122 126 52 187 M82 212 L124 171 106 207", K)
    p.line("M57 140 Q73 117 94 117 M145 170 Q140 197 120 206", 4, BONE)
    p.ring(96, 165, 48, 3, K)
    q = p.at(96, 165, 43)
    cut(q, "M-9 4 L-11 -105 12 -105 11 2", BONE, 5)
    q.solid("M-7 -67 L-1 -67 4 -9 -6 -11", ASH)
    cut(q, "M-48 -69 Q-34 -88 -13 -88 L12 -88 Q39 -84 47 -69 "
        "L41 -63 Q0 -83 -42 -62", SILVER, 5)
    cut(q, "M-17 -86 Q-10 -119 -23 -147 C-38 -201 38 -201 23 -147 "
        "Q9 -118 17 -86", RUST, 6)
    q.solid("M-11 -98 Q-7 -123 -17 -151 Q-26 -178 -4 -183 L10 -182 "
            "Q-1 -175 7 -149 L2 -96", VERMILION)
    q.dot(0, -166, 12, K)
    q.dot(0, -166, 6, 0)
    q.line("M-12 -144 Q-5 -126 -6 -113", 4, CREAM)
    cut(q, "M-19 -100 L20 -100 20 -86 -19 -86", HONEY, 4)
    q.line("M-10 -94 L-2 -94", 4, CREAM)
    rivet(p, 96, 165, 15)
    p.line("M40 89 L22 66 M105 47 L121 26 M210 190 L232 170", 5, K)
    glint(p, 153, 43, 13, -9)


def oven(p):
    """Silhouette the shop cat against the last fire in a brick oven."""
    p.solid("M22 179 L24 117 C27 2 212 -15 227 115 L228 178", K)
    for i in range(-4, 5):
        q = p.at(126, 128, i*20)
        cut(q, "M-16 -96 L15 -96 11 -68 -11 -68", RUST if i%2 else VERMILION, 4)
        q.solid("M-12 -92 L10 -92 1 -87 -10 -80", HONEY)
        q.line("M-8 -73 L4 -73", 3, K)
    for x in (29, 198):
        for y in (134, 158):
            p.solid(f"M{x} {y} L{x+24} {y} {x+24} {y+19} {x} {y+18}", RUST)
            p.line(f"M{x+3} {y+5} L{x+15} {y+5}", 3, VERMILION)
    p.solid("M58 171 Q75 151 68 128 Q84 132 87 144 Q104 131 93 98 Q109 101 109 122 "
            "C112 104 138 97 124 71 Q159 86 149 122 L162 108 Q188 130 190 172", VERMILION)
    p.solid("M78 168 L89 151 102 160 Q98 142 122 123 L116 147 Q137 134 136 109 "
            "Q153 117 146 152 L163 138 176 172", HONEY)
    p.solid("M94 167 Q113 146 136 155 L128 146 Q152 148 157 170", CREAM)
    p.line("M73 174 L135 161 M92 160 L158 174", 11, K)
    cut(p, "M16 180 L235 180 231 198 25 198", RUST, 5)
    p.line("M26 185 L122 185", 4, HONEY)
    p.solid("M47 204 L188 190 224 207 167 224 24 213", K)
    cut(p, "M114 209 Q91 193 111 172 L118 158 115 147 115 123 131 135 151 134 165 118 "
        "L166 145 161 157 Q188 159 203 179 Q221 205 198 214 L138 218", K, 5)
    p.solid("M119 130 L130 142 120 140 M154 140 L162 127 162 140 M122 151 Q128 145 135 153 "
            "Q128 158 122 151 M144 153 Q150 145 158 150 Q152 158 144 153", HONEY)
    p.line("M137 159 L141 159 M127 169 L132 188 130 201 M144 179 L145 202 "
           "M113 203 Q122 196 129 205 M133 205 Q140 199 148 205", 4, CREAM)
    p.line("M110 154 L95 150 M111 160 L99 162 M169 155 L183 150", 3, K)
    p.line("M167 164 Q193 170 200 191 Q175 172 165 195", 5, VERMILION)
    p.line("M193 207 C218 228 154 245 110 222 Q83 210 66 228", 15, K)
    p.line("M203 211 Q214 225 169 228 M111 219 Q83 206 70 220", 3, HONEY)
    glint(p, 43, 46, 13)
    glint(p, 207, 42, 10, 12)


def wings(p):
    """Turn the long black primaries away from the pale leading edge."""
    for q in p.sides():
        cut(q, "M123 80 Q108 48 78 44 L15 16 Q21 39 48 57 L20 48 Q37 76 66 83 "
            "L41 81 Q62 103 88 103 L77 111 117 114", BONE, 6)
        q.solid("M21 21 L61 44 51 44 87 64 54 56 M30 56 L78 75 61 76 74 83 "
                "M51 85 L92 95 78 98 M86 109 L109 98 105 111", K)
        q.solid("M58 49 Q99 56 116 84 L91 76 93 82 72 69 84 70", SILVER)
        q.line("M22 91 L48 108 M60 115 L67 118 M50 135 L30 129", 4, K)


def last_slice(p):
    """Catch the crust in a diving gull's beak and let the cheese stretch below it."""
    wings(p)
    cut(p, "M101 104 Q89 74 113 68 C148 52 176 106 149 127 L128 142 96 115", BONE, 6)
    p.solid("M139 82 Q160 107 136 119 L116 115 126 130 149 118 153 94", SILVER)
    p.line("M106 80 L124 85", 5, K)
    p.dot(114, 88, 8, K)
    p.dot(112, 86, 2.5, BONE)
    cut(p, "M71 135 L184 131 150 197 143 224 Q136 235 131 218 L130 204 117 207 "
        "Q111 228 105 212 L104 187 97 182 94 195 Q84 203 82 188 L82 167", HONEY, 5)
    p.solid("M76 145 L179 135 169 150 121 152 116 163 105 151 83 159", RUST)
    p.solid("M90 164 L102 159 108 177 115 173 119 193 140 193 135 213 130 201 118 203 107 184", CREAM)
    for x, y, r in ((102, 158, 12), (147, 156, 13), (131, 185, 11)):
        p.dot(x, y, r+2, K)
        p.dot(x, y, r-1, VERMILION)
        p.dot(x-3, y-3, 2.5, CREAM)
    cut(p, "M73 148 C56 150 51 129 65 124 Q119 103 182 116 Q204 127 183 142 "
        "C155 129 114 136 73 148", HONEY, 6)
    p.solid("M64 135 L82 134 90 130 108 135 135 125 164 129 185 122 184 137 Q122 124 70 144", RUST)
    p.line("M72 128 L92 123 M146 119 L165 120", 4, CREAM)
    cut(p, "M107 97 Q68 100 63 116 L82 113 90 121 112 117 122 108", HONEY, 4)
    p.solid("M84 114 L91 109 98 117 90 118", VERMILION)
    p.line("M75 112 L104 108", 3, K)
    p.dot(99, 104, 2, K)
    p.dot(91, 208, 4, K)
    p.dot(136, 239, 5, K)
    glint(p, 131, 31, 16)
    glint(p, 194, 179, 11, -16)


def peppers(p):
    """Knot a pair of curved lucky peppers together with a loop of kitchen twine."""
    p.line("M113 80 C45 3 163 -9 133 74 C165 11 231 76 137 88", 15, K)
    p.line("M113 80 C45 3 163 -9 133 74 C165 11 231 76 137 88", 5, HONEY)
    p.solid("M105 81 C59 32 41 74 19 54 Q34 124 105 81 M149 94 Q201 69 230 117 Q174 136 149 94", K)
    p.solid("M96 80 Q58 58 29 66 Q52 99 96 80 M159 96 Q199 81 220 113 Q180 118 159 96", SEA)
    p.line("M94 83 L48 74 M161 97 L207 108", 3, FOAM)
    cut(p, "M155 108 C208 96 175 176 230 183 C195 201 149 173 136 134 Q128 114 155 108", HONEY, 6)
    p.solid("M141 127 Q165 168 208 178 Q188 168 184 142 Q197 176 217 184 Q162 187 141 127", RUST)
    p.line("M172 124 Q179 133 179 143", 5, CREAM)
    cut(p, "M104 104 C52 87 84 166 62 205 L39 236 C94 228 148 169 128 122 Q123 106 104 104", VERMILION, 7)
    p.solid("M82 124 Q78 155 92 169 L97 144 Q102 186 71 209 Q123 179 121 123 "
            "Q148 166 81 213 L52 230 Q82 198 76 170", RUST)
    p.line("M88 128 Q83 135 86 148 M114 142 L112 153 M87 187 L79 198", 5, CREAM)
    for x, y, angle in ((105, 107, 12), (154, 110, -19)):
        q = p.at(x, y, angle)
        cut(q, "M-26 8 Q-22 -8 -9 -9 L-5 -27 4 -29 7 -10 Q22 -8 26 9 "
            "L10 3 2 16 -9 3", SEA, 5)
        q.line("M-13 -2 L-5 -6", 3, FOAM)
    cut(p, "M102 79 Q124 69 143 72 L155 90 109 97", HONEY, 5)
    p.line("M119 78 L127 92 M130 77 L137 90", 4, RUST)
    p.line("M54 118 L31 108 M47 138 L24 140 M162 189 L179 207", 5, K)
    glint(p, 131, 214, 17)
    glint(p, 60, 33, 12)


SHEET = [
    ("Glutrad", 102, wheel), ("Ofenwache", 157, oven),
    ("Letztes Stück", 247, last_slice), ("Schotenglück", 76, peppers),
]
