"""Wide, shallow panels for neck, collarbones and the upper chest."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, MINT, OIL, PINK, RED, SILVER, TEAL, VIOLET, cut, rivet


def razors(p):
    for q in p.sides():
        q.solid("M14 79 Q49 120 103 110 L76 95 Q115 100 130 127 L128 187 107 145 "
                "Q72 116 38 132 L47 117 Q21 107 14 79", K)
        q.solid("M14 121 Q53 143 82 130 Q102 131 107 161 Q89 145 73 149 L80 163 "
                "Q48 156 14 121 M24 76 Q40 106 86 103 Q48 95 36 69 L38 88", K)
        q.solid("M36 103 Q60 120 101 116 L81 119 Q112 113 122 149 Q92 116 66 125 L73 119 "
                "M43 139 Q70 140 77 136 L66 143", 0)
        q.solid("M98 108 L123 123 126 148 116 125 M85 152 L110 164 123 188 106 172", TEAL)
        q.solid("M91 166 Q100 189 120 194 Q109 196 98 190", K)
    p.solid("M128 98 L136 125 128 165 120 125", K)
    p.line("M128 122 L128 142", 3.5, MINT)


def vertebrae(p):
    """Hollow bones interlock along the neckline around a central metal clamp."""
    p.line("M25 101 Q128 160 219 106", 13, K)
    for i, t in enumerate(p.along("M25 101 Q128 160 231 101", 16)):
        q = t.at(0, 0, scale=1-abs(6-i)*.048)
        cut(q, "M-9 -16 L-7 -23 2 -17 10 -20 6 -4 10 5 5 11 2 30 -6 15 -11 8 -6 0", BONE)
        q.solid("M-3 -14 L5 -10 -3 5 M-7 6 L3 17 2 8", ASH)
        q.line("M-4 -1 L4 -3 M-7 5 L4 3", 2.5, K)
    for q in p.sides():
        q.solid("M115 121 L106 103 95 112 100 95 88 82 117 96 128 125 "
                "M111 132 L94 166 75 174 106 170 128 154", K)
        q.line("M88 165 L104 160 M102 102 L115 109", 3, ASH)
    p.solid("M128 102 L147 124 143 153 128 187 113 153 109 124", K)
    cut(p, "M128 110 L141 126 136 153 128 173 119 151 115 126", ASH, 3)
    rivet(p, 128, 132, 11)
    p.solid("M123 146 L133 146 128 161", K)


def velvet(p):
    """A bitten lip and piercing against a narrow studded choker."""
    p.solid("M13 95 Q126 116 243 95 L236 128 Q128 150 20 128", K)
    p.line("M19 101 Q122 123 237 101 M21 123 Q127 144 236 123", 3, CHAR)
    for t in p.along("M29 112 Q129 132 235 112", 17):
        rivet(t, 0, 0, 7)
    cut(p, "M66 110 Q97 106 113 89 L132 97 Q146 79 168 97 L196 114 "
        "Q173 118 159 149 Q129 166 108 148 L89 123", RED, 5)
    p.solid("M75 110 Q104 118 115 105 L130 110 151 100 186 112 166 119 143 138 116 133 99 118", K)
    p.solid("M104 116 L123 112 127 119 133 113 156 109 148 119 112 123 "
            "M147 119 L156 116 150 132", BONE)
    p.solid("M95 105 L112 94 124 98 111 99 M111 138 Q143 150 161 131 Q139 160 111 138", PINK)
    p.line("M149 144 C136 160 154 182 166 155 L165 136", 8, K)
    p.line("M149 144 C136 160 154 182 166 155 L165 136", 3, SILVER)
    rivet(p, 151, 145, 7)
    p.solid("M159 166 Q141 185 157 199 Q173 185 159 166", K)
    p.line("M158 177 L158 189", 4, PINK)


def scorpion(p):
    p.solid("M37 78 Q9 82 17 116 Q21 144 61 130 L96 164 136 169 "
            "Q161 165 166 133 L186 147 214 121 Q251 108 238 78 Q207 87 198 107 "
            "L189 132 164 115 154 143 113 154 74 137 55 100 41 86 48 110 "
            "Q21 110 37 78", K)
    p.solid("M22 98 L24 118 46 123 35 128 20 121 M50 97 L62 120 51 115 "
            "M236 86 L224 111 200 122 209 101 218 110 219 96 M64 134 L91 152 81 140", TEAL)
    p.line("M63 128 L87 146 110 147 M140 151 L158 135 M187 137 L200 115", 12, K)
    p.line("M62 127 L84 143 M66 138 L81 149 M188 137 L198 120 M160 132 L159 140", 3, TEAL)
    p.line("M109 147 Q111 91 151 88 Q189 82 180 120", 19, K)
    for q in p.along("M109 147 Q111 91 151 88 Q189 82 180 120", 12):
        q.solid("M-4 -6 L2 -5 5 5 1 4", MINT)
    p.solid("M172 116 Q158 137 140 125 Q147 145 170 139 L186 120 M98 137 L73 109 "
            "L64 80 65 116 M112 131 L105 93 115 75 97 91 100 121", K)
    for q in p.sides():
        q.line("M121 146 L93 167 73 158 M119 155 L108 181 90 177 M125 166 L126 190", 5, K)
    cut(p, "M96 143 L108 123 126 120 144 144 131 171 106 165", OIL)
    p.solid("M103 136 L118 143 110 147 M122 143 L133 132 132 143 M112 155 L126 153 118 162", MINT)


def district(p):
    """A razed waterfront and a single half-submerged sun."""
    p.dot(147, 115, 49, K)
    p.dot(147, 115, 45, FIRE)
    for y, start in ((91, 123), (105, 99), (111, 92), (123, 86), (150, 112)):
        p.line(f"M{start} {y} L{282-start} {y}", 3, RED)
    p.solid("M11 132 L24 127 24 96 44 108 44 93 63 108 63 78 81 78 81 105 93 105 "
            "L93 62 108 55 112 115 135 114 135 98 155 102 154 134 172 134 172 110 201 107 "
            "L201 128 210 128 210 84 219 84 221 128 234 125 246 135 211 148 195 144 "
            "L153 163 132 155 115 173 91 152 54 151 70 145 38 146", K)
    p.solid("M22 135 L101 133 117 142 154 137 151 149 80 141 M122 149 L145 148 121 161 "
            "M170 141 L226 132 185 142", VIOLET)
    for x, y, rows in ((35, 113, 2), (70, 87, 4), (100, 72, 6), (143, 111, 3), (180, 118, 2)):
        for i in range(rows):
            q = p.at(x, y+i*8)
            q.line("M0 0 L4 0", 3.4, GOLD if i%3 else PINK)
    p.line("M69 158 L88 161 M151 170 L192 155 M122 181 L148 175 M60 89 L20 69 "
           "M21 68 L78 68 64 79 M33 67 L33 92", 3, K)
    p.solid("M121 85 L139 79 165 83 145 86 136 94 M157 53 Q174 51 180 62 Q189 53 198 55 "
            "Q188 57 179 69 Q172 58 157 53", K)


SHEET = [
    ("Kragentribal", 365, razors), ("Halswirbel", 310, vertebrae), ("Lippenring", 265, velvet),
    ("Stachelkragen", 380, scorpion), ("Brandviertel", 450, district),
]
