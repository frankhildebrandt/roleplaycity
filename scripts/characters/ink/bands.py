"""Low horizontal designs for wrists, ankles and collarbones."""


def waves(p):
    """Face paired breakers inward, leaving room for a small star in the trough."""
    for side in p.sides():
        for x in (11, 61):
            wave = side.at(x, 128)
            wave.solid("M0 10 C21 11 19 -22 44 -17 Q57 -15 57 -4 C48 -14 37 2 52 10 "
                       "Q36 18 29 6 Q17 17 0 10")
            wave.solid("M20 8 Q27 5 31 -6 Q31 4 41 10 Q33 9 29 3", 0)
            wave.dot(18, -10, 3.2)
            wave.dot(25, -19, 2.1)
        side.solid("M11 144 Q56 152 116 144 Q107 157 19 150 "
                   "M28 103 Q67 93 107 102 L68 101")
        side.dot(113, 109, 3)
    p.spark(128, 119, 12)
    p.solid("M118 146 L128 138 138 146 128 157")


def rope(p, path):
    """Reserve a small gap at each overpass before cutting out the rope's core."""
    p.line(path, 20, 0)
    p.line(path, 13)
    p.line(path, 4.8, 0)


def knot(p):
    """Weave a pair of opposed bights and taper the free ends."""
    for side in p.sides():
        side.solid("M11 113 L38 107 38 119 M11 143 L38 149 38 137")
        rope(side, "M35 113 C66 113 74 97 99 97 C129 97 145 140 175 140 "
             "Q192 140 192 128 Q192 116 175 116 C145 116 129 159 99 159 C74 159 66 143 35 143")
    for side in p.sides():
        side.line("M43 107 L47 118 M59 104 L64 114 M75 98 L81 107 "
                  "M43 149 L47 138 M59 152 L64 142 M75 158 L81 149", 3)
        side.dot(49, 128, 3.2)
        side.dot(30, 128, 1.8)


def ivy_leaf(p):
    """A lobed ivy leaf with two small side veins."""
    p.solid("M0 0 Q-3 -8 -15 -3 Q-12 -9 -12 -13 L-21 -23 Q-5 -19 0 -35 "
            "Q4 -19 20 -23 L12 -13 Q12 -7 15 -3 Q4 -8 0 0")
    p.solid("M0 -3 L-2 -10 -12 -17 -2 -13 0 -26 2 -13 11 -17 2 -10", 0)


def ivy(p):
    """Alternate leaf sizes along a continuous stem with curling tendrils."""
    p.line("M13 130 C37 107 52 121 76 129 Q112 147 142 127 C176 105 205 149 243 121", 3.1)
    for x, y, angle, scale in ((36, 119, -33, .61), (55, 121, 218, .87), (77, 129, -21, .99),
                               (109, 136, 158, .88), (127, 134, -36, 1.17), (160, 122, 159, 1.04),
                               (184, 125, 23, .95), (214, 132, 140, .67)):
        ivy_leaf(p.at(x, y, angle, scale))
    p.line("M73 128 C104 136 104 111 92 116 Q86 119 92 123 "
           "M140 129 C156 112 143 97 136 107 Q132 114 142 112 "
           "M186 126 C206 135 194 155 189 144 Q188 140 192 140", 2.2)
    for x, y, r in ((24, 136, 2.5), (72, 143, 3), (83, 148, 1.8), (137, 147, 2.4),
                    (153, 99, 2.2), (161, 106, 3), (218, 112, 2.8), (226, 116, 1.7)):
        p.dot(x, y, r)
    p.solid("M10 133 Q15 123 26 122 Q22 130 10 133 M231 128 Q237 117 246 119 Q240 127 231 128")


def moons(p):
    """Set crescents and half moons along the axis of a ray-traced full moon."""
    for side in p.sides():
        side.solid("M11 128 L30 123 36 128 30 133 M57 114 C36 115 36 141 57 142 "
                   "Q41 128 57 114")
        side.ring(81, 128, 13, 2.6)
        side.solid("M81 115 C64 115 64 141 81 141")
        side.dot(63, 128, 2.5)
        side.dot(103, 128, 2.5)
        side.spark(81, 105, 5)
        side.dot(81, 149, 2)
    p.ring(128, 128, 16, 3.4)
    for angle in range(0, 360, 15):
        if angle % 180 == 90:
            continue
        ray = p.at(128, 128, angle)
        if angle % 45 == 0:
            ray.solid("M-3 -22 L0 -35 3 -22")
        else:
            ray.line("M0 -21 L0 -26", 2.2)
    p.spark(128, 128, 9.5)
