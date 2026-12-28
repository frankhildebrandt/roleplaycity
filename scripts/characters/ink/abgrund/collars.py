"""Broad collars with a low centre and rising outer ends."""

from abgrund.ink import ASH, BONE, CHAR, FIRE, GOLD, K, MINT, OIL, RED, SILVER, TEAL, rivet


def sutures(p):
    """Stagger teeth of the tear and open a deeper pocket at the sternum."""
    p.solid("M12 85 Q64 111 82 109 L78 97 117 115 131 106 164 112 158 103 184 109 245 81 "
            "L216 108 220 119 188 125 165 147 165 134 147 151 125 194 108 150 84 158 "
            "L83 139 59 142 44 120 18 115 45 110", K)
    p.solid("M31 99 L81 119 118 123 135 114 162 122 210 103 179 129 148 129 135 159 "
            "L125 180 120 146 103 138 61 131", RED)
    p.solid("M77 128 L124 130 153 126 132 147 128 165 120 136 M181 123 L198 111 189 121", FIRE)
    for i, t in enumerate(p.along("M32 106 Q125 159 226 99", 18)):
        q = t.at(0, 0, (-10 if i%2 else 13), .7 if i in (0, 11) else 1)
        q.line("M-7 -16 L4 14", 10, K)
        q.line("M-7 -16 L4 14", 4, BONE)
        rivet(q, -7, -16, 6)
        rivet(q, 4, 14, 6)
    p.line("M109 142 L144 161 M149 134 L113 165", 7, K)
    p.line("M109 142 L144 161 M149 134 L113 165", 3.5, BONE)
    p.solid("M132 202 Q122 216 135 219 Q142 218 132 202 M118 184 Q105 205 119 200", RED)


def cathedral(p):
    """Beneath the collarbone each arch carries a suspended teardrop."""
    for q in p.sides():
        q.solid("M13 68 Q69 108 130 101 L130 142 Q56 133 20 90", K)
        q.line("M17 56 Q69 93 128 91 M24 105 Q76 149 129 152", 3.5, K)
        q.line("M21 75 Q68 114 128 112", 3, SILVER)
        for i, t in enumerate(q.along("M35 90 Q75 121 130 122", 20)):
            s = t.at(0, 0, -10, scale=.76+.08*i)
            s.solid("M-14 3 Q-4 23 0 42 Q6 21 15 3 Q0 -10 -14 3", K)
            s.solid("M-6 7 Q0 -2 6 7 L0 26", 0)
            s.dot(0, 18, 3.2, K)
            s.solid("M0 39 Q-9 54 0 61 Q9 54 0 39", K)
            s.dot(-1, 52, 2, BONE)
        for t in q.along("M20 61 Q74 95 126 92", 10):
            t.dot(0, 0, 4.5, K)
            t.dot(0, 0, 2, BONE)
    p.solid("M128 71 L143 107 157 128 145 171 128 212 111 171 99 128 115 107", K)
    p.solid("M128 94 L149 130 128 179 107 130", ASH)
    p.solid("M128 108 L140 131 128 161 116 131", K)
    p.spark(127, 131, 10, BONE)
    for y in (181, 190, 199):
        p.dot(128, y, 2.4, SILVER)


def bat(p):
    p.dot(128, 120, 55, K)
    p.dot(128, 120, 49, RED)
    for y, x in ((84, 99), (91, 77), (98, 86), (157, 89), (167, 107)):
        p.line(f"M{x} {y} L{262-x} {y}", 3, K)
    for q in p.sides():
        q.solid("M130 126 Q93 100 59 65 L51 46 46 67 Q23 65 11 86 Q46 83 21 141 "
                "Q51 113 63 152 Q84 128 97 169 Q112 151 129 200", K)
        q.solid("M47 75 Q47 97 34 125 Q52 110 62 126 M55 73 L68 131 Q86 120 92 139 "
                "M72 91 L100 146 109 131 M16 82 Q33 65 47 71", CHAR)
        q.line("M26 76 L44 71 M57 80 Q83 112 106 121 M53 85 L63 138 M75 102 L95 145", 2.5, ASH)
        q.solid("M128 114 L110 95 100 76 100 113 111 138 108 170 128 189", K)
        q.solid("M105 94 L116 109 106 108 M110 142 L124 148 121 159", RED)
        q.solid("M109 117 L124 121 121 126 M118 136 L124 137 123 147", BONE)
    p.solid("M128 139 L142 135 128 166 114 135", K)
    p.line("M120 147 L130 152 136 148", 3, RED)


def hounds(p):
    """Two growling dogs tear at opposite ends of a heavy ring."""
    for q in p.sides():
        q.solid("M11 96 L40 88 30 55 60 79 74 59 80 93 97 105 94 118 121 120 "
                "L111 148 86 146 94 162 114 165 110 182 74 172 51 149 27 157 37 136 12 141 24 118", K)
        q.solid("M25 102 L47 98 43 75 58 99 67 83 75 111 52 106 68 123 78 145 49 130 "
                "L56 143 37 136 47 116 26 129 34 116 M84 127 L98 125 106 132 89 139 "
                "M79 158 L89 168 107 171 103 176", ASH)
        q.solid("M60 106 L87 110 79 120 M90 137 L100 138 98 155 M78 138 L85 139 88 151 "
                "M89 164 L94 153 97 165 M60 137 L80 163 66 155", BONE)
        q.dot(78, 113, 3.2, K)
        q.line("M45 95 L50 105 M28 108 L40 103 M40 130 L47 120", 3, SILVER)
        q.line("M39 150 L58 171 93 188", 12, K)
        for t in q.along("M42 154 L60 172 93 188", 16):
            t.solid("M-5 4 L6 4 2 19", K)
            rivet(t, 0, 0, 5)
    p.ring(128, 151, 23, 12, K)
    p.ring(128, 151, 23, 5, SILVER)
    p.line("M128 124 L128 136 M117 170 L134 174", 4, K)
    p.line("M119 100 L112 83 M136 101 L144 87 M126 199 L128 185", 4, K)


def love(p):
    """Strip torn tissue away from a chain-wrapped heart."""
    for q in p.sides():
        q.solid("M119 110 Q76 121 57 88 L38 59 39 88 13 74 Q17 126 52 124 L33 131 "
                "L69 147 57 156 99 161 119 176", K)
        q.solid("M22 89 Q44 119 77 120 L54 102 49 86 Q91 117 107 110 L94 137 "
                "M40 118 L85 132 69 137 M59 144 L103 147 99 155", TEAL)
        q.line("M29 97 Q46 116 63 116 M67 114 L87 121 M47 130 L64 138", 3, MINT)
        q.solid("M128 103 C88 55 57 123 96 151 L129 197", K)
        q.solid("M129 114 Q98 76 88 116 Q84 135 129 181", RED)
        q.solid("M95 117 Q104 94 124 117 L110 114 98 128", FIRE)
    p.solid("M134 98 L116 128 136 127 119 146 134 151 128 184 148 142 128 139 149 119 131 120", K)
    p.line("M68 156 Q121 159 185 107", 9, K)
    for t in p.along("M68 156 Q121 159 185 107", 16):
        t.line("M-4 0 L6 0", 8, GOLD)
        t.line("M-3 0 L5 0", 3, OIL)
    p.solid("M128 203 Q114 226 129 225 Q143 225 128 203 M121 91 L109 56 127 69 "
            "L141 45 148 79 135 75", K)
    p.solid("M124 81 L117 67 129 74 139 56 144 71 135 68", GOLD)


SHEET = [
    ("Platznaht", 405, sutures), ("Spitzenkragen", 355, cathedral), ("Nachtbiss", 455, bat),
    ("Kettenhunde", 420, hounds), ("Herzzerreißer", 390, love),
]
