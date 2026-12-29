"""Heavy tackle and late catches from Lindenholm's two harbours."""

from abgrund.ink import BONE, K, SILVER, cut, hatch, rivet
from schicht.inks import CREAM, FOAM, HONEY, NAVY, RUST, SEA, VERMILION, stipple


def hook(p):
    """Hang a worn lifting hook from a striped pulley block just above the wash."""
    for q in p.sides():
        q.line("M103 18 L103 52", 11, K)
        q.line("M102 18 L102 52", 4, SILVER)
        q.solid("M81 63 L55 49 69 67 45 67 76 81 M77 98 L54 107 81 110", K)
        q.dot(61, 90, 4, K)
    cut(p, "M113 90 L144 90 140 119 C210 143 193 217 132 225 "
        "C91 232 58 207 67 171 Q69 153 94 134 Q81 176 108 184 "
        "C150 199 159 154 126 148 L112 141", HONEY, 7)
    p.solid("M140 123 C206 153 170 222 121 213 Q80 208 74 179 "
            "C72 226 150 245 177 191 Q199 150 140 123", RUST)
    p.solid("M117 129 Q166 143 150 177 C179 138 123 126 117 115 "
            "M81 154 Q84 181 98 181 L90 165 M113 200 L140 198 127 202", K)
    p.line("M89 191 Q108 212 141 201 M164 151 Q171 163 166 173", 4, CREAM)
    p.line("M93 151 L123 121", 6, K)
    cut(p, "M86 46 Q128 5 170 46 L162 84 147 105 109 105 94 84", VERMILION, 6)
    p.solid("M91 46 L106 34 95 69 M101 88 L145 33 158 40 112 101 "
            "M134 102 L166 60 163 82 147 103", K)
    rivet(p, 128, 58, 20)
    p.ring(128, 58, 13, 3, CREAM)
    p.line("M106 111 L149 111", 10, K)
    p.line("M110 111 L132 111", 3, BONE)
    cut(p, "M39 184 Q77 224 99 211 Q122 203 134 216 Q105 216 110 233 "
        "Q83 226 75 213 Q56 206 39 184", SEA)
    cut(p, "M92 235 C163 245 148 195 207 179 Q186 189 195 207 Q206 201 219 205 "
        "Q192 214 183 230 Q164 224 151 235 Q133 245 92 235", SEA)
    p.solid("M111 237 Q157 232 174 205 L163 224 M183 226 L205 207 185 214 M57 201 L91 219 79 218", FOAM)
    for x, y, r in ((54, 166, 4), (45, 154, 2), (194, 169, 5), (204, 157, 3)):
        p.ring(x, y, r, 2.5, K)


def tug(p):
    """Draw the wheelhouse and tyres against a red sun and a curling plume."""
    p.dot(119, 111, 77, K)
    p.dot(119, 111, 72, VERMILION)
    for y in (71, 86, 101, 116, 131):
        p.line(f"M{44+(116-y)**2//140} {y} L{191-(116-y)**2//140} {y}", 3, HONEY)
    p.solid("M116 82 C125 64 101 45 84 54 Q73 36 50 42 Q30 28 12 38 "
            "Q35 41 36 57 Q57 52 68 67 Q88 58 92 79", K)
    p.line("M51 47 Q68 44 79 57 Q98 48 106 64", 3, BONE)
    p.line("M161 44 Q173 33 184 40 Q186 25 201 23 M200 72 Q210 61 218 67 Q221 56 232 54", 4, K)
    cut(p, "M79 73 L115 73 123 126 89 128", NAVY, 5)
    p.line("M83 85 L115 85", 7, CREAM)
    p.line("M145 48 L145 117 M126 71 L170 71 M129 98 L129 70 M164 96 L164 71", 4, K)
    p.solid("M144 50 Q127 43 112 51 L121 56 113 64 146 61", K)
    cut(p, "M64 150 L64 123 117 121 117 92 180 89 173 121 198 122 198 151", CREAM, 5)
    for x in (123, 141, 159):
        p.solid(f"M{x} 98 L{x+13} 97 {x+11} 114 {x} 115", NAVY)
    p.line("M111 91 L184 88 M123 121 L179 121 M60 123 L116 123", 6, K)
    for x in range(75, 186, 18):
        p.dot(x, 135, 5, K)
    cut(p, "M22 135 Q98 171 231 127 L207 173 Q123 219 46 176", NAVY, 6)
    p.line("M40 151 Q124 178 219 139", 4, HONEY)
    for x, y in ((62, 161), (106, 168), (151, 162), (195, 153)):
        p.ring(x, y, 13, 10, K)
        p.line(f"M{x-11} {y-5} Q{x-7} {y-14} {x+2} {y-12}", 3, SILVER)
    cut(p, "M16 171 Q34 185 60 180 Q43 165 44 155 C102 211 137 151 175 190 "
        "Q184 166 215 164 L205 179 239 168 Q217 203 161 215 Q167 206 163 203 "
        "Q98 246 16 171", SEA, 5)
    p.solid("M34 183 Q67 199 100 186 Q93 200 119 207 Q72 202 34 183 "
            "M126 187 Q167 171 171 199 Q149 183 143 200 "
            "M188 191 L222 179 Q203 199 179 203", FOAM)
    p.line("M62 213 Q94 231 132 223 M148 227 L171 223", 4, K)


def dry_dock(p):
    """Converging rails lead to a ship on blocks between two lattice cranes."""
    for q in p.sides():
        q.solid("M14 171 L48 165 60 178 111 195 59 194 59 203 38 199 23 207 "
                "M43 235 L108 195 120 195 76 235 M11 223 L64 202 26 224", K)
        q.line("M26 165 L40 99 48 95 57 170 M29 148 L53 130 34 120 48 104 M23 101 L58 101", 5, K)
        q.solid("M20 97 L20 73 40 73 49 80 55 96", K)
        q.solid("M27 79 L35 79 35 89 27 89", BONE)
        q.line("M41 79 L95 22 51 98 Z M95 22 L95 50 M24 70 L95 22", 3, K)
        q.line("M51 70 L58 80 61 59 67 65 72 46 77 48", 2, K)
        q.dot(95, 51, 4, K)
        q.solid("M65 160 L51 95 108 74 128 81 128 190 96 190", K)
        q.line("M58 104 L122 85 M59 115 L121 99", 3, BONE)
        q.solid("M62 124 L117 110 121 177 97 164 83 152", SILVER)
        q.solid("M68 127 L109 117 80 136 101 135 93 141 116 159 96 154", BONE)
        hatch(q, "M70 128 L92 155", 4, 17)
        q.line("M101 123 L91 130 M91 130 L89 141", 5, K)
        q.line("M57 92 L57 81 77 74 77 87 M67 88 L67 78 M88 82 L88 62 128 59", 3, K)
        q.solid("M89 64 L126 62 126 72 89 75", K)
        for x in range(94, 125, 9):
            q.line(f"M{x} 66 L{x} 70", 3, BONE)
        stipple(q, "M37 213 L102 191", 6, 1.5)
    p.line("M128 25 L128 59 M109 39 L147 39 M109 56 L147 56", 5, K)
    p.line("M116 39 L110 57 M140 39 L146 57 M128 86 L128 170", 2.5, BONE)
    for i in range(4):
        x, y = 104-i*3, 195+i*10
        p.line(f"M{x} {y} L{256-x} {y}", 5, K)


def herring(p):
    """A silver catch doubles back through the torn diamond mesh of a net."""
    p.line("M46 111 Q60 72 103 58 Q171 38 204 81 M44 125 Q71 165 99 177 "
           "M197 96 Q197 139 168 165 M46 123 L120 47 M67 151 L153 50 M86 167 L179 57 "
           "M117 179 L197 74 M155 174 L200 115 M44 103 L124 183 M57 85 L157 177 "
           "M79 67 L178 153 M109 54 L193 131 M147 52 L201 99", 3, K)
    for x, y, angle in ((55, 92, 26), (82, 65, 53), (163, 53, -68), (192, 68, -54)):
        q = p.at(x, y, angle)
        cut(q, "M-8 -10 Q0 -15 8 -10 L8 10 Q0 16 -8 10", HONEY, 3)
        q.line("M-4 -6 L-4 5", 2.5, CREAM)
    cut(p, "M78 127 L48 137 69 102 M125 170 L110 205 96 161", SEA, 4)
    cut(p, "M131 17 L158 43 144 40 C97 72 87 124 129 156 Q152 175 151 194 "
        "Q181 194 200 216 L154 212 126 241 Q120 219 138 198 "
        "C25 165 50 63 102 37 Q111 30 131 17", CREAM, 5)
    p.solid("M118 33 Q39 100 103 163 Q126 183 139 192 C14 138 76 54 118 33", NAVY)
    p.solid("M117 40 Q52 99 116 161 C83 119 84 81 143 39", SEA)
    p.line("M83 102 C88 148 116 160 139 186 M143 202 L133 222 M152 201 L179 208", 3, K)
    for j in range(3):
        q = p.at(4*j, 5*j)
        for mark in q.along("M77 82 Q63 118 95 148", 9):
            mark.line("M-3 -1 Q0 -7 4 -2", 2, FOAM)
    cut(p, "M77 64 Q92 41 130 17 L157 42 143 41 138 57 Q125 63 117 79 Q96 86 77 64", FOAM, 5)
    p.solid("M82 61 Q98 42 129 23 L119 35 Q96 43 96 60 L104 75", NAVY)
    p.line("M155 42 L123 45 M99 55 Q94 67 115 73", 3.5, K)
    p.dot(113, 46, 11, K)
    p.ring(113, 46, 7, 3, HONEY)
    p.dot(116, 43, 2, BONE)
    cut(p, "M91 87 Q114 81 144 116 Q113 103 96 112", VERMILION, 4)
    p.line("M99 93 L122 104 M109 94 L118 98", 2, K)
    p.line("M49 159 L82 185 100 178 115 186 M167 164 L159 180 171 188", 3, K)
    p.dot(50, 148, 4, K)
    p.ring(166, 27, 6, 3, K)


SHEET = [
    ("Last am Haken", 124, hook), ("Kaischlepper", 126, tug),
    ("Trockendock", 325, dry_dock), ("Netzhering", 178, herring),
]
