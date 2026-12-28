"""Fictional harbour crews. Every crest, mascot and letter is drawn here."""

from riot import B, K, R, W, Y, patch

VIOLET, AZURE = "#7637bc", "#2868bb"


def cats(p):
    """Three peaked moorings above the grinning cats of the quay."""
    for q in p.sides():
        q.solid("M129 67 L88 77 19 42 46 132 18 153 53 160 38 183 75 182 74 203 129 235", K)
        q.solid("M34 59 L75 83 52 95 M88 173 L60 171 78 165 49 150 82 155", B)
        q.solid("M47 109 Q80 100 114 136 Q63 143 47 109", Y)
        q.solid("M73 109 Q71 123 82 136 Q92 124 86 110", K)
        q.line("M69 143 L14 124 M57 145 L13 141", 3.8, K)
        q.solid("M68 182 Q100 201 128 228 L127 207", VIOLET)
        q.line("M89 103 L112 116 M96 89 L121 111", 3, VIOLET)
    patch(p, "M82 75 L72 32 102 49 128 14 154 49 184 32 174 75 Q125 64 82 75", Y, 6)
    p.solid("M128 35 L137 49 128 61 119 49 M101 65 L95 55 110 63 M155 65 L161 55 146 63", K)
    p.solid("M112 140 Q128 133 144 140 L128 153", R)
    p.solid("M85 155 Q128 175 171 155 L155 181 152 171 Q128 191 104 171 L101 181", W)
    p.line("M119 164 L120 181 M135 164 L134 181", 3, K)


def dogs(p):
    """A broad muzzle on a riveted red and ivory club patch."""
    p.dot(128, 120, 110, K)
    p.ring(128, 120, 100, 8, R)
    for i in range(-4, 5):
        q = p.at(128, 120, 12*i)
        q.solid("M-6 -86 L0 -94 6 -86 0 -81", W)
    for q in p.sides():
        patch(q, "M99 81 Q62 7 19 101 L58 94 72 135", "#994228", 5)
    patch(p, "M67 184 Q30 146 64 114 Q51 55 128 54 Q205 55 192 114 Q226 146 189 184 "
          "L170 213 86 213", "#d4864a")
    for q in p.sides():
        q.solid("M78 90 Q96 84 120 111 L97 118 72 106 M75 114 L101 123 70 132", K)
        q.dot(94, 103, 5, W)
        q.solid("M125 83 Q116 61 90 76 L108 75 124 96 M49 142 L64 113 72 119 61 154", "#994228")
        patch(q, "M128 120 Q74 104 60 163 Q75 196 128 170", W, 4)
        patch(q, "M74 169 L83 142 104 170", W, 4)
        q.dot(102, 144, 3, K)
        q.dot(111, 152, 3, K)
    p.solid("M108 122 Q128 101 148 122 L141 135 128 140 115 135", K)
    p.line("M122 121 L134 119 M86 183 Q128 210 170 183", 4, W)
    p.line("M104 166 Q128 147 152 166 M128 131 L128 156", 5, K)
    patch(p, "M43 175 Q128 216 213 175 L212 202 Q128 258 44 202", R, 6)
    for t in p.along("M50 192 Q128 237 206 192", 22, 5):
        t.dot(0, 0, 6, K)
        t.dot(-1, -1, 3, Y)


def lowrider(p):
    """An off-level front end above two whitewalls, framed by the waterfront."""
    p.dot(128, 120, 98, K)
    p.dot(128, 120, 92, Y)
    p.solid("M36 124 L36 86 73 86 73 44 99 44 99 76 120 76 120 54 151 54 151 31 "
            "179 31 179 82 214 82 214 128", K)
    for x, y in ((81, 52), (91, 52), (81, 65), (130, 62), (160, 41), (169, 41), (160, 54)):
        p.line(f"M{x} {y} L{x} {y+5}", 4, Y)
    for x, y in ((49, 201), (192, 180)):
        q = p.at(x, y, -13)
        patch(q, "M-19 -31 L16 -31 17 20 Q0 37 -17 23", K)
        q.line("M-12 -20 L-12 16 M-2 0 L-2 21 M8 -1 L8 17", 3, W)
    p = p.at(128, 149, -10)
    patch(p, "M-103 -15 L-70 -29 -46 -63 47 -63 70 -29 106 -15 104 46 -104 46", R)
    patch(p, "M-56 -27 L-40 -54 39 -54 55 -27", AZURE, 5)
    p.solid("M-32 -51 L-17 -51 -35 -30 -48 -30 M-8 -51 L-2 -51 -21 -30 -27 -30", W)
    p.line("M-91 -12 L-36 -6 0 -12 36 -6 91 -12", 4, K)
    patch(p, "M-106 26 L-37 33 37 33 106 26 106 42 0 52 -106 42", W, 5)
    patch(p, "M-46 2 L46 2 38 25 -38 25", K)
    for x in range(-33, 35, 11):
        p.line(f"M{x} 6 L{x} 23", 3, W)
    for x in (-89, -64, 64, 89):
        p.dot(x, 12, 12, K)
        p.dot(x, 12, 8, Y)
        p.dot(x-3, 10, 4, W)
    p.spark(-78, -13, 12, W)
    p.spark(65, -18, 8, W)


def rats(p):
    """The tunnel crew's rat with a tied scarf and a broken ring."""
    p.ring(127, 121, 97, 12, K)
    p.ring(127, 121, 85, 4, VIOLET)
    patch(p, "M89 88 Q27 68 43 40 Q71 11 109 40 Q133 56 127 79", VIOLET)
    p.solid("M51 47 Q75 23 98 49 Q75 48 78 68", R)
    patch(p, "M84 91 Q42 90 31 126 L61 123 39 150 68 146 51 171 84 167 133 197 "
          "L176 160 211 155 235 135 Q198 121 150 71 Q86 42 84 91", "#a9a9c5")
    p.solid("M42 117 L98 100 79 123 105 112 78 154 53 145 77 135 M117 86 L177 110 "
            "Q134 127 117 86 M179 126 Q193 130 214 125 L234 135 225 152 208 145", K)
    p.dot(145, 105, 5, Y)
    p.line("M159 135 L237 105 M168 139 L240 122 M181 141 L241 155 M157 147 Q177 159 203 150", 3.6, K)
    patch(p, "M174 151 L192 155 186 172 170 167", W, 4)
    patch(p, "M55 141 L30 122 17 127 27 147 15 170 41 167 61 190 73 157", R, 5)
    patch(p, "M77 126 Q112 158 170 168 L135 235 42 166", R)
    p.line("M62 167 L131 219 154 178 M78 156 L129 196 138 178", 4, W)
    p.solid("M83 146 L133 167 122 173", K)


def yard(p):
    """Letter the yard crest in three interlocking slab capitals."""
    p.solid("M18 72 L53 79 97 38 128 53 159 38 203 79 238 72 224 155 174 196 "
            "L139 188 128 226 117 188 82 196 32 155", K)
    p.line("M35 88 L88 74 128 87 166 74 220 88 M46 165 L87 183 128 167 169 183 210 165", 5, B)
    p.solid("M62 60 L37 21 93 47 M194 60 L219 21 163 47", K)
    p.line("M28 199 L64 201 M193 201 L229 199", 5, K)
    patch(p, "M31 97 L57 92 56 113 74 109 77 88 104 82 98 157 68 166 71 135 55 138 54 155 "
          "L34 151", W, 4)
    p.line("M41 103 L43 142 M85 101 L79 152", 4, B)
    patch(p, "M95 146 L103 101 127 85 163 100 160 147 130 164", W, 4)
    p.solid("M116 135 L122 111 139 108 137 138 123 143", K)
    p.line("M101 142 L112 108 126 100 M141 147 L152 141 153 126", 4, B)
    patch(p, "M162 85 L227 95 219 117 190 109 188 122 217 125 210 141 186 138 180 164 "
          "L152 157", W, 4)
    p.line("M165 149 L176 96 211 102 M187 130 L205 132", 4, B)
    p.spark(128, 66, 12, Y)
    p.spark(128, 190, 10, Y)


SHEET = [
    ("Kaimiezen", cats), ("Deckhunde", dogs), ("Betonflotte", lowrider), ("Tunnelratten", rats), ("Hinterhof", yard),
]
