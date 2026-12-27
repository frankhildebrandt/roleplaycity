"""Heavy iron, cut sails and wind at the Lindenholm quays."""


def anchor(p):
    """Wrap three visible reaches of rope alternately behind and across the shank."""
    rear = "M126 42 C55 81 63 111 135 137 C201 161 201 201 139 218"
    p.line(rear, 16)
    p.line(rear, 6, 0)
    for twist in p.along(rear, 16, 5):
        twist.line("M-2 -5 L2 5", 3.2)
    p.solid("M115 53 L141 53 145 172 Q145 195 196 152 L179 149 224 112 226 172 214 161 "
            "C194 206 151 213 128 239 C105 213 62 206 42 161 L30 172 32 112 77 149 60 152 "
            "Q111 195 111 172")
    p.dot(128, 37, 25)
    p.dot(128, 37, 11, 0)
    p.line("M110 33 Q116 14 136 19 M122 63 L119 161", 3.5, 0)
    for side in p.sides():
        side.solid("M128 66 L64 65 Q54 55 48 69 L48 84 Q52 99 65 88 L128 86")
        side.line("M62 72 L116 73 M55 71 L55 81", 3.5, 0)
        side.solid("M38 126 L42 150 46 145 61 146", 0)
        side.solid("M53 163 Q70 188 104 187 L114 198 Q73 193 53 163", 0)
        side.spark(51, 40, 10)
        side.dot(73, 42, 3.5)
        side.spark(83, 225, 8)
    p.solid("M120 203 L128 209 136 203 128 224", 0)
    rope = "M153 43 C194 54 201 93 146 112 C98 128 55 146 94 166"
    for width, ink in ((24, 0), (17, 255), (7, 0)):
        p.line(rope, width, ink)
    for twist in p.along(rope, 16, 4):
        twist.line("M-2 -5 L2 5", 3.6)


def gull(p, x, y, size):
    """Draw a distant gull with two tapered wing strokes."""
    p.at(x, y, scale=size/20).solid(
        "M-20 -7 Q-7 -8 0 0 Q7 -11 22 -10 Q6 -5 0 7 Q-9 -4 -20 -7")


def lighthouse(p):
    """Cut alternating diagonal bands into the tower and let the foam obscure its foot."""
    for side in p.sides():
        side.solid("M92 65 L18 54 20 69 92 70 M92 75 L18 81 24 97 92 80")
        side.line("M89 59 L47 43 M87 87 L57 103", 3)
        side.spark(77, 29, 10)
        side.dot(36, 110, 3.5)
        side.solid("M128 27 Q117 28 96 48 L93 54 128 54")
    p.line("M128 35 L128 17", 5)
    p.dot(128, 18, 5)
    p.outline("M103 54 L153 54 153 89 103 89", 5)
    p.solid("M128 53 Q130 67 143 71 Q130 75 128 88 Q126 75 113 71 Q126 67 128 53")
    p.line("M85 81 L85 96 171 96 171 81 M85 85 L171 85", 5)
    p.solid("M85 95 L171 95 158 109 174 197 82 197 98 109")
    p.solid("M103 110 L152 110 153 115 99 135 M95 159 L157 136 160 153 92 179", 0)
    p.line("M111 116 L110 123 M141 148 L142 155", 4.5)
    p.line("M97 101 L148 101 M100 141 L98 151 M96 183 L95 188", 3, 0)
    p.solid("M25 161 L50 131 68 147 74 144 96 166 108 191 155 191 174 154 185 144 "
            "191 148 201 131 228 162 209 180 128 209 47 181")
    p.solid("M202 140 L194 156 203 151 M49 138 L39 155 50 149 64 156", 0)
    wave = ("M15 185 C15 151 61 146 77 178 Q56 167 49 186 C74 170 83 200 123 200 "
            "C173 200 173 166 205 179 Q198 162 178 169 C204 136 243 161 240 186 "
            "Q225 174 203 194 Q164 230 123 225 C72 223 42 160 15 185")
    p.line(wave, 10, 0)
    p.solid(wave)
    p.solid("M23 171 Q37 151 60 167 Q39 162 36 178 M195 161 Q222 153 233 174 Q216 164 206 169 "
            "M55 186 Q76 179 101 209 Q82 199 55 186 M103 208 Q149 218 198 181 Q148 235 103 208", 0)
    p.solid("M56 202 Q83 225 128 233 Q90 236 56 202 M134 235 Q177 223 210 198 Q170 239 134 235")
    p.dot(26, 132, 5)
    p.dot(219, 126, 4)
    p.dot(76, 134, 3)
    gull(p, 65, 118, 18)
    gull(p, 190, 117, 24)


def compass(p):
    """Split each blade into ink and skin along the central ridge."""
    p.ring(128, 128, 76, 5)
    p.ring(128, 128, 65, 2.5)
    for angle in range(0, 360, 5):
        spoke = p.at(128, 128, angle)
        if angle % 45:
            spoke.line("M0 -79 L0 -87" if angle % 15 else "M0 -79 L0 -94", 2.8)
        if angle % 45 == 20:
            spoke.dot(0, -93, 3.5)
    for angle in range(0, 360, 45):
        spoke = p.at(128, 128, angle)
        spoke.solid("M-12 -41 L0 -60 12 -41 0 -18")
        if angle % 90:
            spoke.outline("M0 -93 L17 -13 -17 -13", 4)
            spoke.solid("M0 -93 L17 -13 0 -13")
            spoke.spark(0, -108, 8)
    for angle in range(0, 360, 90):
        spoke = p.at(128, 128, angle)
        blade = "M0 -114 L22 -22 0 0 -22 -22"
        spoke.line(blade + "Z", 11, 0)
        spoke.outline(blade, 4.5)
        spoke.solid("M0 -114 L22 -22 0 0")
        spoke.solid("M-5 -54 L-6 -26 -12 -30")
    p.dot(128, 128, 21, 0)
    p.dot(128, 128, 16)
    p.spark(128, 128, 11, 0)


def schooner(p):
    """Set a topsail, mainsail and two jibs over a low, heeling hull."""
    p.line("M29 175 L99 39 168 69 221 160 M98 46 L37 164 M169 69 L106 171", 2.8)
    p.line("M100 25 L100 184 M169 49 L169 173 M120 181 L235 153", 5)
    p.solid("M102 25 C78 29 75 9 44 24 L64 28 52 41 Q70 34 100 44 "
            "M170 50 Q149 38 134 50 L144 54 136 62 169 64")
    p.solid("M90 73 Q53 126 36 167 L90 158 Q76 125 90 73 "
            "M181 89 Q193 112 221 148 L181 159 Q190 132 181 89")
    p.solid("M71 117 L48 159 56 157 M193 121 L209 146 202 147", 0)
    for sail in ("M108 51 Q139 63 158 72 Q146 89 160 108 Q132 98 107 104 Q119 81 108 51",
                 "M107 110 Q128 102 161 115 Q147 140 162 163 Q135 151 105 170 Q123 133 107 110"):
        p.outline(sail, 4.5)
    p.solid("M113 56 Q135 79 116 99 L137 97 Q126 82 132 67 "
            "M112 109 Q132 132 112 164 L139 156 Q127 132 140 110")
    p.line("M148 70 Q140 83 150 99 M152 118 Q141 133 152 153", 2.7)
    p.solid("M23 171 Q111 193 223 160 L198 197 Q154 220 50 209")
    p.line("M39 183 Q124 202 207 172", 3.5, 0)
    for i, y in enumerate((197, 200, 201, 199, 196, 191)):
        p.dot(63+24*i, y, 3.4, 0)
    tide = ("M20 204 Q36 190 53 205 Q68 221 87 208 Q107 195 130 208 Q153 222 171 206 "
            "C193 184 207 215 235 191")
    p.line(tide, 14, 0)
    p.line(tide, 6)
    p.solid("M35 213 Q62 232 97 216 Q112 209 128 220 Q108 217 98 223 Q61 242 35 213 "
            "M107 228 Q150 237 178 214 Q193 203 218 212 Q199 210 181 222 Q144 247 107 228")
    gull(p, 35, 91, 20)
    gull(p, 210, 56, 20)
    gull(p, 223, 81, 13)
