"""Deep-water flash with bioluminescent markings, fins and shell plates."""

from math import cos, exp, sin, tau

from riot import K, W, Y, patch

BLUE, CYAN, FOAM = "#13558b", "#18bacc", "#aefae1"
TEAL, CORAL, RED = "#128375", "#ff6552", "#ac2047"


def bubble(p, x, y, radius):
    p.ring(x, y, radius, 3.2, K)
    p.dot(x-radius*.35, y-radius*.32, radius*.28, W)


def manta(p):
    p.line("M128 130 C119 170 211 150 178 203 Q157 230 179 241", 6, K)
    p.line("M128 143 C139 174 200 156 177 200", 2, BLUE)
    for q in p.sides():
        q.solid("M129 62 L112 59 Q99 36 113 20 Q86 33 90 60 C65 63 38 38 12 38 "
                "Q44 62 61 113 C66 133 102 121 108 157 L129 144", K)
        q.solid("M119 77 Q107 83 92 70 Q82 68 69 60 Q96 84 80 114 L100 121 Q89 93 119 77", BLUE)
        q.solid("M25 45 Q53 57 74 97 Q64 100 59 87 L64 82 Q47 60 25 45", CYAN)
        q.solid("M126 95 Q100 94 105 122 L114 141 Q109 109 126 95", FOAM)
        for t in q.along("M51 58 Q85 89 73 111 M95 80 Q83 97 91 114", 8):
            t.dot(0, 0, 2.4, W)
        q.dot(96, 63, 4, Y)
        q.line("M102 47 L106 56", 2.7, W)
    p.line("M115 69 Q128 74 141 69", 3, W)
    p.solid("M128 101 L135 125 128 140 121 125", CYAN)


def jelly(p):
    for x, y, reach, hue in ((79, 205, -59, CYAN), (95, 235, 51, CORAL), (117, 207, 32, FOAM),
                             (140, 235, -47, CYAN), (157, 213, 55, CORAL), (178, 191, -30, FOAM)):
        path = f"M{x} 91 C{x-reach} 130 {x+reach} 145 {x} {y}"
        p.line(path, 9, K)
        p.line(path, 3.6, hue)
    for x, angle in ((114, 12), (143, -13)):
        q = p.at(x, 101, angle)
        patch(q, "M-9 0 C-35 33 22 41 -2 73 C-10 85 -7 104 8 111 C-2 86 31 71 15 56 Q-5 26 12 0",
              CORAL, 4)
        q.line("M-6 10 Q-11 30 9 54 M11 72 L2 87", 3, W)
    patch(p, "M47 98 C43 -12 214 -14 209 98 Q199 119 179 108 Q154 130 128 111 "
          "Q102 130 77 108 Q57 119 47 98", BLUE)
    p.solid("M53 88 C56 5 199 4 203 88 Q171 65 131 81 Q102 66 53 88", CYAN)
    for q in p.sides():
        q.line("M76 104 Q73 57 115 24 M109 87 Q101 54 123 26", 3.6, K)
        q.line("M61 96 Q84 88 104 99 M115 97 L123 102", 4, FOAM)
        for t in q.along("M55 82 Q77 60 95 78 M88 89 Q104 75 119 81", 8):
            t.dot(0, 0, 2.4, W)
    p.line("M75 53 Q92 30 122 30", 6, W)
    bubble(p, 201, 145, 8)
    bubble(p, 33, 54, 6)


def turtle(p):
    p = p.at(129, 125, 24).at(-128, -128)
    patch(p, "M108 68 C85 15 128 -3 144 25 Q157 41 145 67", TEAL, 5)
    p.line("M117 25 Q128 17 138 23", 3.6, FOAM)
    for q in p.sides():
        patch(q, "M93 84 Q31 34 15 135 Q20 151 36 129 Q47 111 80 116", TEAL, 6)
        q.solid("M27 120 Q39 72 77 83 Q53 81 27 120 M63 92 Q69 89 83 102 L66 104", FOAM)
        q.dot(46, 105, 5, K)
        q.dot(56, 95, 4, K)
        patch(q, "M88 165 Q49 190 70 232 Q83 202 115 193", TEAL, 5)
        q.line("M71 211 Q73 185 92 183", 4, FOAM)
        q.dot(114, 36, 4.5, K)
        q.dot(114, 35, 1.8, W)
    patch(p, "M128 50 C220 49 204 178 128 217 C52 178 36 49 128 50", Y)
    patch(p, "M128 60 C204 60 193 169 128 201 C63 169 52 60 128 60", TEAL, 4)
    for q in p.sides():
        q.line("M128 62 L128 86 M85 78 L99 103 76 129 103 140 94 170 128 165 128 202", 5, K)
        q.line("M92 101 L83 111 M92 140 L91 150 M103 85 L111 77", 4, FOAM)
    patch(p, "M128 81 L157 103 153 142 128 163 103 142 99 103", CYAN, 5)
    p.solid("M107 106 L128 90 145 103 128 99 117 115 112 131", FOAM)
    p.solid("M128 110 L140 126 128 149 116 126", TEAL)


def hammerhead(p):
    """Align the narrow caudal fin with the bend of the body."""
    patch(p, "M32 75 Q20 59 30 37 Q111 7 196 37 L202 70 178 59 143 71 L211 121 236 153 "
          "Q198 152 148 127 Q147 184 81 202 Q63 230 21 240 L52 203 18 174 Q58 174 75 188 "
          "Q112 160 97 120 Q65 144 21 143 Q34 122 90 75 L54 62", BLUE, 6)
    p.solid("M31 43 Q111 17 193 42 L187 53 Q143 41 98 57 Q76 51 31 43 "
            "M41 133 L94 84 Q89 109 100 110 Q96 109 87 115 M103 111 Q126 156 81 187 "
            "Q111 163 103 111", CYAN)
    p.solid("M126 85 L144 80 128 94 M126 99 L145 93 129 108 M126 113 L144 106 129 122", K)
    p.line("M49 44 Q92 31 135 36 M170 104 L218 145 M74 195 L46 222", 4, FOAM)
    for x, y in ((33, 54), (192, 49)):
        p.dot(x, y, 7, K)
        p.dot(x, y, 3, Y)


def ammonite(p):
    """Fit sixteen curved chambers into each turn of a logarithmic shell."""
    p = p.at(107, 124, -25, 1.06)
    p.dot(0, 0, 11, K)
    for i in reversed(range(48)):
        a = i*tau/16
        r = 126*exp(-a*.152)
        q = p.at(r*cos(a), r*sin(a), 90+i*22.5, r/100)
        patch(q, "M0 0 Q19 2 36 13 Q40 34 14 66 Q8 62 0 62 Q23 28 0 0", CORAL, 5)
        q.solid("M6 4 Q23 25 6 60 L12 62 Q32 27 16 6", RED)
        q.line("M22 13 Q32 27 21 45", 3.8, W)
        q.line("M9 5 L20 9", 3.4, Y)
    bubble(p, 31, -84, 9)
    bubble(p, -5, -98, 6)


def lionfish(p):
    for i in range(10):
        q = p.at(131, 117, i*12-52, 1-abs(i-4)*.063)
        patch(q, "M-10 0 Q-25 -53 -4 -107 L12 -53 18 2", CORAL, 4)
        q.line("M0 -43 L-3 -86", 3, W)
    patch(p, "M168 119 Q203 73 237 73 L227 111 244 136 226 149 233 182 Q199 178 168 144", CORAL)
    p.line("M190 121 L227 103 M184 130 L226 132 M184 139 L217 157", 4, W)
    patch(p, "M18 146 Q37 75 97 77 Q149 72 189 121 L187 143 Q118 202 46 167 L18 170 34 152", W)
    p.solid("M52 99 Q96 71 123 90 Q83 92 78 129 L65 101 M98 84 Q66 123 87 173 L103 173 "
            "Q84 134 124 86 M134 92 Q103 118 114 173 L132 166 Q120 130 157 105 "
            "M168 111 Q148 131 148 156 L162 151 Q163 123 183 122", RED)
    patch(p, "M43 112 L34 82 59 97", CORAL, 4)
    p.line("M20 145 Q39 156 65 145", 5, K)
    p.dot(56, 122, 14, K)
    p.dot(52, 119, 5, Y)
    for i in range(5):
        q = p.at(93, 137, i*16+12, 1-i*.04)
        patch(q, "M0 0 Q63 -8 111 8 L89 29 Q36 24 0 0", CORAL, 4)
        q.line("M25 5 L91 16", 4, W)
        q.dot(78, 13, 4, K)
    bubble(p, 26, 58, 9)


def angler(p):
    p.line("M169 101 C151 -2 58 8 45 67", 7, K)
    p.dot(45, 70, 19, K)
    p.dot(45, 70, 13, CYAN)
    p.spark(43, 68, 11, W)
    patch(p, "M160 102 L192 67 193 101 232 90 Q210 127 242 176 Q208 180 184 163 L155 196", BLUE)
    p.line("M208 109 Q194 140 220 160 M175 179 Q197 139 179 106", 4, CYAN)
    p.solid("M19 121 C107 37 208 65 194 155 C185 225 53 250 16 195 Q75 183 81 142", K)
    p.solid("M69 94 Q147 55 180 114 L154 105 169 123 141 118 Q110 84 69 94 "
            "M168 153 Q147 217 49 206 Q122 226 179 166", BLUE)
    p.solid("M24 120 Q99 78 126 161 Q119 207 22 196 Q74 146 24 120", RED)
    p.solid("M37 118 Q109 109 116 159 Q107 197 29 194 Q76 154 37 118", K)
    p.solid("M33 118 L49 115 46 150 M51 115 L67 116 61 143 M69 116 L84 121 76 147 "
            "M86 122 L99 130 90 151 M103 133 L114 147 101 153 M34 194 L54 192 52 162 "
            "M56 192 L71 190 66 168 M74 189 L89 182 78 166 M91 181 L103 176 91 162 "
            "M105 174 L114 159 99 161", W)
    p.ring(130, 113, 15, 5, CYAN)
    p.dot(126, 111, 5, FOAM)
    p.line("M132 167 Q153 150 142 138 M150 165 Q169 143 154 132", 4, BLUE)
    for t in p.along("M56 207 Q138 223 178 162", 12):
        t.dot(0, 0, 3.8, CYAN)


def orca(p):
    p.solid("M237 71 Q217 8 136 50 L109 66 Q76 28 30 36 Q60 51 60 102 "
            "C4 158 42 204 111 202 Q142 251 202 225 L172 194 Q202 184 195 142 "
            "Q145 148 112 183 Q56 170 113 128 Q199 128 230 90 Q242 83 237 71", K)
    p.solid("M59 157 Q60 183 94 184 Q57 166 119 121 Q177 123 214 96 "
            "Q94 108 59 157 M156 78 Q169 49 197 61 Q182 80 156 78", W)
    p.solid("M126 108 C75 116 125 162 169 151 Q140 134 147 106", K)
    p.line("M135 62 Q174 38 201 46 M49 150 Q54 120 86 100 M63 51 Q83 66 86 79 "
           "M140 205 L175 220 M152 178 L180 159", 4, CYAN)
    p.line("M205 86 Q228 86 233 76 M118 122 Q115 131 138 141", 3.3, W)
    p.dot(202, 76, 4, CYAN)
    for x, y, r in ((26, 83, 9), (34, 105, 5), (216, 128, 9)):
        bubble(p, x, y, r)


def lobster(p):
    for q in p.sides():
        q.line("M119 105 C126 41 85 1 36 25", 4, K)
        q.line("M115 126 L62 120 40 155 M111 140 L64 145 45 174 M112 151 L76 166 62 198", 5, K)
        patch(q, "M114 121 L73 120 47 93 C14 89 5 58 26 31 Q29 67 51 63 L61 38 Q85 63 62 87 L83 99", RED, 5)
        q.solid("M26 50 Q26 79 56 70 Q39 98 26 72 M70 99 L80 112 102 112", CORAL)
        q.line("M22 61 Q23 73 29 77 M58 71 L62 60", 3, W)
        q.dot(106, 79, 8, K)
        q.dot(104, 77, 3, Y)
        patch(q, "M129 187 Q92 176 77 222 L100 226 118 241 129 222", CORAL, 5)
        q.line("M96 215 L119 191", 4, RED)
    for i in range(4):
        t = p.at(128, 179-i*16, scale=.74+i*.112)
        patch(t, "M-28 0 Q0 -29 28 0 L26 19 Q0 3 -26 19", RED, 4)
        t.line("M-17 1 L0 -5 13 -2", 4, CORAL)
    patch(p, "M128 56 L144 89 C177 112 148 125 157 141 Q128 122 99 141 Q82 108 112 88", CORAL, 5)
    p.solid("M128 68 L137 102 128 123 119 102", RED)
    p.line("M109 106 L104 119 M147 106 L150 116", 3, W)


def reef(p):
    """Branching coral rises between two sponges from a single rock."""
    for x, y, angle, scale in ((103, 180, -22, .71), (148, 186, 29, .78), (122, 194, 5, 1)):
        q = p.at(x, y, angle, scale)
        coral = ("M0 0 Q10 -55 0 -99 L-6 -166 M-1 -113 Q-39 -111 -41 -144 "
                 "M3 -75 Q32 -83 33 -115 L28 -146 M33 -112 Q54 -116 55 -131")
        q.line(coral, 18, K)
        q.line(coral, 10, CORAL)
        q.line("M-8 -164 L-6 -145 M-43 -142 L-40 -133 M26 -144 L29 -127 M0 -92 L2 -70", 3, W)
    patch(p, "M23 221 Q48 169 74 198 Q106 133 163 170 Q209 153 233 221 Q151 207 111 232 Z", BLUE)
    for x, y, angle, size in ((76, 222, -30, .85), (90, 225, -6, .69), (162, 221, 12, 1), (185, 218, 29, .68)):
        q = p.at(x, y, angle, size)
        patch(q, "M-13 0 L-22 -80 Q0 -93 22 -80 L13 0 Q0 9 -13 0", Y, 5)
        q.solid("M-17 -77 Q0 -89 17 -77 Q0 -65 -17 -77", K)
        q.line("M-12 -62 L-7 -28", 4, W)
        for t in q.along("M8 -63 L5 -15", 10):
            t.dot(0, 0, 2.8, RED)
    bubble(p, 29, 128, 8)
    bubble(p, 200, 36, 7)


SHEET = [
    ("Mantarochen", manta), ("Leuchtqualle", jelly), ("Meeresschildkröte", turtle), ("Hammerhai", hammerhead),
    ("Ammonit", ammonite), ("Feuerfisch", lionfish), ("Anglerfisch", angler), ("Schwertwal", orca),
    ("Hummer", lobster), ("Korallenriff", reef),
]
