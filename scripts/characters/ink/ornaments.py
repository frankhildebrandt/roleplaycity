"""Fine radial work, open facets and hanging drops for larger placements."""


def rosette(p):
    """Interleave three ranks of pointed petals, from the outside in."""
    p.ring(128, 128, 79, 2.2)
    for i in range(8):
        ray = p.at(128, 128, 45*i+22.5)
        ray.outline("M0 -43 C-13 -65 -24 -71 0 -99 C24 -71 13 -65 0 -43", 3)
        ray.solid("M0 -57 Q-14 -73 0 -90 Q14 -73 0 -57")
        ray.solid("M0 -65 L-3 -74 0 -82 3 -74", 0)
        ray.dot(0, -107, 3.1)
        ray.dot(0, -116, 1.8)
        ray.dot(15, -94, 2.1)
        ray.dot(-15, -94, 2.1)
    for angle in range(0, 360, 45):
        ray = p.at(128, 128, angle)
        ray.outline("M0 -105 C-4 -80 -41 -73 -13 -43 L0 -23 13 -43 C41 -73 4 -80 0 -105", 3.6)
        ray.solid("M0 -91 Q-27 -62 -9 -50 Q-15 -61 0 -71 Q15 -61 9 -50 Q27 -62 0 -91")
        ray.solid("M0 -62 Q-17 -46 0 -29 Q17 -46 0 -62")
        ray.dot(0, -46, 3.8, 0)
        ray.dot(0, -114, 3.2)
    p.dot(128, 128, 34, 0)
    p.ring(128, 128, 33, 3)
    for angle in range(0, 360, 45):
        p.at(128, 128, angle).solid("M0 -29 Q-16 -12 0 -5 Q16 -12 0 -29")
    p.dot(128, 128, 13, 0)
    p.dot(128, 128, 8)


def sprig(p):
    """Leave a narrow reserve between paired leaves and the crescent."""
    p.line("M0 0 C12 -20 -6 -37 5 -61", 2.8)
    p.solid("M4 -5 Q7 -24 27 -26 Q19 -8 4 -5 M5 -17 Q-13 -19 -15 -40 Q1 -34 5 -17 "
            "M3 -28 Q2 -43 21 -49 Q19 -34 3 -28 M2 -40 Q-12 -47 -8 -63 Q4 -56 2 -40 "
            "M3 -52 Q-2 -67 17 -79 Q19 -61 3 -52")
    p.line("M3 -20 L-7 -31 M7 -10 L18 -19 M5 -54 L11 -68", 1.65, 0)


def crescent(p):
    """Scatter a small constellation into the sky cradled by the crescent."""
    p.solid("M157 22 C9 -11 -31 194 104 223 Q180 244 230 166 C131 226 27 81 157 22")
    p.solid("M128 25 Q31 28 28 134 Q30 39 128 25 M43 151 Q76 235 194 201 "
            "Q88 246 43 151 M86 77 Q61 150 140 183 Q67 164 86 77", 0)
    for x, y, size in ((59, 104, 13), (78, 162, 8), (95, 43, 6), (119, 196, 9)):
        p.spark(x, y, size, 0)
    for x, y, r in ((67, 69, 3), (45, 93, 1.8), (49, 124, 3.6), (66, 135, 2.6),
                    (91, 177, 2.4), (70, 177, 1.7), (150, 200, 2.3)):
        p.dot(x, y, r, 0)
    for angle in (0, 45, 90, 135):
        ray = p.at(163, 90, angle)
        ray.solid("M0 -44 L5 -6 0 0 -5 -6 M0 44 L5 6 0 0 -5 6")
    p.dot(163, 90, 11)
    p.dot(163, 90, 5, 0)
    p.spark(217, 51, 10)
    p.spark(120, 71, 8)
    p.line("M181 76 L216 52 M146 107 L129 125", 1.8)
    p.dot(128, 125, 3)
    p.dot(116, 99, 2.5)
    p.dot(192, 34, 3)
    sprig(p.at(167, 188, 21, .94))
    sprig(p.at(133, 220, 100, .75))
    p.dot(233, 142, 3)
    p.dot(213, 212, 2.3)


def crystal(p, *, hatch=False):
    """Separate the long faces with thin facets and a dark band of hatching."""
    p.outline("M0 -137 L25 -91 21 -14 0 0 -29 -17 -34 -92", 3.6)
    p.line("M-34 -92 L-10 -81 25 -91 M-10 -81 L-8 -5 M0 -137 L-10 -81", 2.9)
    p.solid("M-34 -92 L-10 -81 -9 -21 -17 -46 -29 -19 M-34 -92 L0 -137 -23 -87 "
            "M14 -87 L25 -91 21 -14 11 -9 18 -59 M-8 -5 L21 -31 21 -14 0 0")
    p.solid("M-28 -84 L-15 -77 -16 -55 M-24 -45 L-20 -66 -18 -54", 0)
    if hatch:
        for y in range(-39, -15, 5):
            p.line(f"M-7 {y} L5 {y-11}", 1.7)
    p.line("M2 -73 L4 -57 M4 -51 L4 -47", 1.8)


def quartz(p):
    """Grow a cluster in front of two fine orbital lines."""
    p.ring(128, 124, 83, 2.4)
    p.ring(128, 124, 74, 1.55)
    for angle in (-80, -71, -62, -53, -44, 44, 53, 62, 71, 80):
        p.at(128, 124, angle).dot(0, -92, 1.9)
    crystal(p.at(125, 186, -32, .94))
    crystal(p.at(143, 185, 29, .94, flip=True))
    crystal(p.at(125, 187, 5, 1.25))
    crystal(p.at(98, 197, -56, .71), hatch=True)
    crystal(p.at(157, 199, 53, .68, flip=True), hatch=True)
    crystal(p.at(126, 207, -7, .67, flip=True), hatch=True)
    p.spark(74, 37, 10)
    p.spark(188, 39, 8)
    p.dot(203, 54, 2.6)
    p.dot(62, 52, 2)
    p.line("M128 207 L128 224", 2.2)
    p.solid("M128 218 L134 230 128 243 122 230")


def lotus(p):
    """Mirror an open lotus above three scalloped strings of beads."""
    for side in p.sides():
        side.outline("M126 130 Q102 66 40 56 Q47 91 79 116 L124 144", 3.7)
        side.solid("M50 64 Q79 77 103 119 Q67 101 50 64")
        side.solid("M60 75 L92 107 Q71 91 60 75", 0)
        side.outline("M128 139 Q111 83 11 106 Q27 118 48 137 Q79 162 128 139", 3.6)
        side.solid("M23 110 Q76 105 109 137 Q68 121 48 130 Q88 111 23 110 "
                   "M60 138 Q94 138 110 142 Q81 151 60 138")
        side.outline("M127 139 C78 122 69 84 80 32 Q118 59 128 106", 3.5)
        side.solid("M84 53 Q109 88 117 126 Q88 102 84 53")
        side.line("M93 75 Q102 100 109 108", 2, 0)
        side.line("M45 138 Q53 185 102 154 M88 162 Q93 187 127 182", 2)
        for x, y in ((51, 153), (59, 161), (69, 164), (94, 174), (103, 180), (114, 182)):
            side.dot(x, y, 3.1)
        side.solid("M126 140 Q83 137 64 182 Q98 156 126 163")
        side.solid("M89 164 Q101 148 121 146 Q100 156 89 164", 0)
        side.line("M60 162 L60 180 M103 180 L103 194", 2.2)
        side.solid("M60 178 L64 186 60 194 56 186 M103 191 L108 201 103 212 98 201")
        side.spark(34, 80, 8)
        side.dot(58, 38, 2.5)
    p.outline("M128 13 C122 39 70 76 128 142 C186 76 134 39 128 13", 3.8)
    p.solid("M128 31 Q161 90 128 128 Q95 90 128 31")
    p.solid("M128 48 Q149 81 128 111 Q107 81 128 48", 0)
    p.solid("M128 64 L134 82 128 99 122 82")
    p.outline("M128 135 L146 151 128 178 110 151", 3.7)
    p.solid("M128 143 L137 152 128 166 119 152")
    p.line("M128 177 L128 211", 2.7)
    p.dot(128, 193, 4)
    p.outline("M128 206 L136 225 128 243 120 225", 3)
