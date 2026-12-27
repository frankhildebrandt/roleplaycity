"""Small heirlooms from the harbour, drawn around a bright centre."""


def bottle(p):
    """Stopper a tilted glass bottle above a rolled letter and a sliver of sea."""
    glass = p.at(129, 126, 23)
    glass.solid("M-18 -114 L18 -114 14 -87 -14 -87")
    glass.line("M-10 -109 L-9 -101 M0 -107 L0 -104 M9 -109 L8 -99", 3, 0)
    glass.outline("M-21 -87 L21 -87 21 -49 C21 -37 59 -39 59 -7 L59 82 "
                  "Q59 102 37 102 L-37 102 Q-59 102 -59 82 L-59 -7 "
                  "C-59 -39 -21 -37 -21 -49", 6)
    glass.outline("M-24 -94 Q-31 -86 -24 -79 L24 -79 Q31 -86 24 -94", 6)
    glass.solid("M12 -78 L20 -79 20 -49 Q19 -38 42 -32 Q26 -33 13 -42 "
                "M-50 -5 Q-53 -27 -22 -33 Q-43 -23 -40 -5 L-40 41 -50 61")
    glass.line("M-12 -74 L-12 -66 M46 -6 L46 7", 3.5)
    cord = "M-25 -64 Q-10 -59 26 -68 M-25 -58 Q-6 -54 25 -61"
    glass.line(cord, 12, 0)
    glass.line(cord, 5)
    glass.line("M19 -64 C40 -116 77 -67 24 -62 C78 -62 60 -24 22 -61 "
               "M23 -63 Q43 -50 69 -46 M24 -62 Q36 -43 65 -35", 4)
    glass.dot(24, -63, 8)
    letter = glass.at(0, 29, 28)
    letter.outline("M-12 -45 L12 -45 Q21 -39 17 -25 L17 39 Q17 45 12 45 "
                   "L-12 45 Q-19 42 -17 29 L-17 -32 Q-17 -45 -12 -45", 4.5)
    letter.solid("M-15 -28 L-8 -35 -8 34 8 34 -12 42 M-17 -5 L17 -10 17 2 -17 7")
    letter.line("M-12 -39 Q9 -33 12 -42 M9 -27 L9 -18 M9 14 L9 26", 3.4)
    letter.dot(6, -2, 11)
    letter.spark(6, -2, 7, 0)
    glass.solid("M-56 59 Q-42 78 -10 71 Q13 67 22 55 Q34 43 57 42 L57 82 "
                "Q56 99 37 101 L-38 101 Q-57 101 -57 82")
    glass.solid("M-43 82 Q-12 97 41 59 Q31 79 15 83 Q39 80 46 73 Q31 99 -43 82", 0)
    glass.spark(37, 28, 8)
    glass.dot(-23, -10, 4)
    glass.dot(4, -26, 3)
    p.spark(64, 59, 16)
    p.dot(84, 36, 4)
    p.spark(200, 187, 14)
    p.dot(173, 210, 4)
    p.ring(39, 101, 6, 3.5)


def lantern(p):
    """Hang a hurricane lantern in a halo of short glints."""
    p.ring(128, 40, 24, 7)
    p.line("M77 87 C34 46 69 21 112 31 M179 87 C222 46 187 21 144 31", 4.2)
    for side in p.sides():
        side.line("M92 75 Q61 64 61 98 L54 168 Q54 197 84 204", 17)
        side.line("M77 74 Q58 70 58 112 L51 168 Q51 187 67 194", 3, 0)
        side.solid("M75 90 L89 76 96 53 128 53 128 96 74 96")
        side.line("M91 46 L128 46", 8)
        side.solid("M102 57 L119 57 113 73 97 73 M90 82 L128 82 128 86 83 86", 0)
        side.dot(112, 65, 3.5)
        side.line("M88 96 C97 121 51 174 104 199", 5)
        side.solid("M89 102 Q95 120 81 146 L87 110 M81 160 Q91 180 109 180 L111 199 92 189")
        side.solid("M128 193 L84 193 68 224 Q63 239 79 239 L128 239")
        side.line("M87 204 L128 204 M79 228 L128 228", 3.8, 0)
        side.spark(34, 88, 10)
        side.line("M40 118 L21 111 M36 140 L16 140 M35 161 L23 168", 4.7)
        side.dot(37, 194, 3.8)
    p.solid("M126 184 C84 171 116 147 106 133 Q117 135 118 147 Q137 128 125 103 "
            "C156 121 139 138 146 149 Q153 143 154 136 Q172 167 133 184 L133 194 124 194")
    p.solid("M128 177 Q114 169 132 147 Q130 158 137 161 Q144 172 128 177", 0)
    p.line("M104 188 L152 188", 6)
    p.dot(128, 216, 8, 0)
    p.dot(128, 216, 4)
