"""Last call at the club, first wave at Kammwind and two stowaways at the coast."""

from abgrund.ink import BONE, K, SILVER, cut
from schicht.inks import CREAM, FOAM, HONEY, NAVY, PLUM, PUNCH, RUST, SEA, VERMILION, stipple

ACID = "#b9ed42"


def jack(p):
    """Point the two insulating collars of the plug at the upper fang."""
    cut(p, "M-9 -51 L-9 -96 -5 -101 -8 -107 0 -119 9 -108 5 -100 9 -96 9 -51", SILVER, 5)
    p.line("M-7 -91 L8 -91 M-7 -78 L8 -78", 5, K)
    p.line("M-2 -71 L-2 -62 M-2 -109 L-1 -105", 3, BONE)
    cut(p, "M-17 -55 L17 -55 18 -7 10 -2 9 16 -9 16 -10 -3 -17 -7", PLUM, 6)
    p.line("M-11 -46 L-11 -12 M-7 -1 L8 -1 M-7 8 L8 8", 4, K)
    p.line("M-6 -45 L-6 -18 M1 -46 L1 -40", 3, BONE)


def viper(p):
    """Turn a guitar lead into a viper about to bite its own jack plug."""
    p.solid("M42 138 L12 132 32 111 14 92 44 89 21 51 69 70 49 22 "
            "L91 48 93 13 117 38 144 19 147 50", K)
    p.solid("M28 103 L54 102 37 121 M39 68 L78 85 61 48 98 72 105 33 126 67", PUNCH)
    p.solid("M66 70 C6 111 32 223 122 222 Q157 227 196 218 L192 198 "
            "C85 212 36 137 109 88", K)
    p.solid("M54 102 Q37 142 69 168 L55 163 66 183 Q38 165 54 102 "
            "M63 187 L93 195 88 187 113 203 116 196 Q132 206 177 208 Q91 223 63 187", ACID)
    for i, t in enumerate(p.along("M79 88 Q26 154 112 197", 15)):
        t.solid("M-2 0 L6 -10 3 -2 8 10", PUNCH if i%2 else BONE)
    cord = "M163 210 Q242 223 218 189"
    p.line(cord, 21, K)
    p.line(cord, 6, ACID)
    jack(p.at(208, 178, -43, .95))
    cut(p, "M76 116 Q92 116 99 129 Q106 142 143 143 "
        "L137 152 Q113 166 75 139 L62 120", K, 5)
    p.solid("M81 126 Q102 146 135 148 Q114 158 81 126", PUNCH)
    p.solid("M94 120 Q116 109 137 123 L153 120 140 129 144 137 132 129 119 121", PUNCH)
    cut(p, "M50 103 Q38 69 97 41 L107 27 119 43 Q178 34 182 74 "
        "L174 82 Q123 77 103 97 L81 123", ACID, 7)
    p.solid("M53 109 Q63 83 92 75 L65 74 105 62 81 58 112 48 "
            "L107 40 122 50 128 46 139 63 Q154 49 169 62 L156 65 170 77 "
            "Q127 73 107 92 L79 123 82 100 59 122", K)
    p.solid("M99 62 L130 53 Q144 72 117 76 M64 94 L86 82 71 96", PUNCH)
    p.solid("M113 61 L120 58 124 73", K)
    p.line("M144 51 L153 50 M84 66 L98 62", 3.5, BONE)
    for x, y, a in ((164, 79, 10), (115, 86, 21)):
        cut(p.at(x, y, a), "M-9 -3 L9 -3 Q15 15 1 32 Q4 12 -9 -3", BONE, 4)
    p.solid("M189 57 L210 19 208 42 239 34 199 76 209 54 "
            "M193 91 L234 69 225 90 243 97 199 109 219 94", K)
    p.line("M19 183 L35 199 M42 211 L63 225 M128 237 L162 236", 5, K)


def surf(p):
    """Split the sunset into bands and let only one of the board's fins clear the foam."""
    p.dot(104, 96, 71, K)
    p.dot(104, 96, 64, VERMILION)
    p.solid("M44 76 Q64 23 122 37 L103 45 131 43 Q92 67 44 76", HONEY)
    p.line("M48 69 L147 69 M39 81 L141 81 M40 99 L162 99", 6, K)
    p.solid("M92 101 L159 103 154 181 73 175", 0)
    p.line("M63 59 L113 59 M111 89 L132 89", 4, CREAM)
    p.line("M54 27 L66 42 M80 15 L84 30 M26 55 L43 62 M18 83 L31 85", 5, K)
    q = p.at(169, 116, 22)
    cut(q, "M-16 101 C-39 49 -46 -54 0 -108 Q54 -51 19 99 L2 88", CREAM, 6)
    q.solid("M-20 80 Q-47 -40 0 -103 Q-32 -34 -13 62 "
            "M17 86 L11 49 21 16 26 -41 Q38 -4 17 86", HONEY)
    q.line("M0 -98 L2 81", 3, K)
    cut(q, "M-21 -69 L27 -32 28 -12 -27 -50", VERMILION, 4)
    q.solid("M-28 -44 L27 -7 25 3 -28 -33", K)
    cut(q, "M1 -7 Q-2 24 -34 33 Q-3 46 12 20 L14 13", NAVY, 5)
    q.line("M2 14 L-9 28", 3, FOAM)
    cut(p, "M17 186 C54 177 26 89 91 85 C125 82 149 110 132 132 "
        "Q120 112 101 128 C77 157 145 198 220 124 Q209 174 181 186 "
        "L232 168 Q210 213 130 225 Q74 230 27 206 L53 205", SEA, 7)
    p.solid("M22 186 Q54 168 50 131 Q57 81 104 90 Q60 97 76 144 "
            "C94 192 172 196 212 137 Q188 188 126 189 L165 193 "
            "Q77 210 66 129 Q72 164 39 186 M65 209 Q145 229 211 189 Q166 232 65 209", NAVY)
    p.solid("M16 184 Q54 148 57 112 Q47 142 42 124 Q52 83 88 79 "
            "Q68 77 71 63 Q96 60 113 78 Q111 60 128 71 Q142 75 133 88 "
            "C175 90 157 134 137 138 Q140 116 126 113 Q134 133 120 137 Q102 109 91 135 "
            "Q82 115 108 101 Q93 94 79 114 L84 97 Q59 109 57 152", K)
    p.solid("M50 119 Q69 82 104 89 L86 72 117 88 Q115 75 127 79 L124 92 "
            "Q156 95 146 118 Q135 94 114 106 L121 120 Q109 110 100 118 L112 96 81 98", FOAM)
    p.line("M59 179 Q75 172 65 154 M71 182 Q98 210 153 196 M162 205 L198 192 "
           "M148 167 Q179 163 201 141", 5, FOAM)
    p.line("M90 90 Q100 88 114 94 M70 111 L77 103 M69 198 L80 203", 4, BONE)
    for x, y, r in ((31,114,7), (22,137,4), (131,60,5), (145,75,3), (227,104,7), (237,123,4)):
        p.dot(x, y, r, K)
    p.line("M85 236 Q163 249 214 210 M47 224 L66 231", 5, K)


def rings(p):
    """Pass the first band over the second only at the lower crossing."""
    for x in (-36, 36):
        p.ring(x, 0, 56, 23, K)
        p.ring(x, 0, 56, 12, HONEY)
        arc = p.at(x, 0)
        arc.line("M-47 -29 Q-32 -54 -6 -56 M4 -55 L18 -52", 5, CREAM)
        arc.line("M41 38 Q22 57 -1 56", 5, RUST)
    bridge = "M18 15 Q8 48 -24 55"
    p.line(bridge, 23, K)
    p.line("M20 5 Q15 53 -34 56", 12, HONEY)
    p.line("M9 34 Q0 46 -11 50", 5, CREAM)


def rose(p):
    """Fold a beach rose around the two rings left beneath the wedding arch."""
    rings(p.at(128, 157, -14))
    for x, y, angle, scale in ((74,89,-72,.88), (111,74,50,1.22), (143,78,78,1.05)):
        leaf = p.at(x, y, angle, scale)
        cut(leaf, "M0 0 L-14 -12 -11 -14 -21 -26 -16 -28 -19 -44 -15 -44 "
             "L-12 -54 0 -71 14 -52 13 -46 20 -35 15 -34 19 -24 14 -23 14 -15", SEA, 5)
        leaf.solid("M-1 -5 L-12 -27 -6 -24 -11 -40 -5 -36 1 -61 M4 -19 L9 -44 12 -23", FOAM)
        leaf.line("M0 -3 L-1 -57 M0 -22 L12 -33 M0 -29 L-10 -38", 3, K)
    flower = p.at(91, 77, -9)
    for i, angle in enumerate(range(0, 360, 72)):
        petal = flower.at(0, 0, angle, (1, .84, 1, .92, .9)[i])
        cut(petal, "M-9 -6 C-43 -22 -39 -57 -15 -56 Q-8 -62 1 -55 "
             "C37 -66 43 -34 13 -9 L3 2", PUNCH, 5)
        petal.solid("M-8 -10 L-22 -35 -10 -28 -9 -43 1 -29 14 -40 10 -24 19 -28 6 -8", RUST)
        petal.line("M-24 -44 Q-22 -51 -14 -50 M4 -49 L10 -50", 3, CREAM)
    flower.dot(0, 0, 18, K)
    flower.dot(0, 0, 9, HONEY)
    for angle in range(0, 360, 40):
        flower.at(0, 0, angle).dot(0, -16, 3, CREAM)
    p.spark(226, 204, 16, K)
    p.spark(235, 88, 10, K)
    p.line("M30 193 L15 202 M41 214 L31 229", 4, K)
    stipple(p, "M133 232 Q170 240 201 212", 8, 2.4)


def container(p):
    """Leave the dark end open and hand-paint the customs number on the corrugated wall."""
    cut(p, "M56 52 L172 26 223 57 202 156 85 169 34 139", NAVY, 7)
    cut(p, "M57 53 L169 25 223 57 105 85", FOAM, 6)
    p.solid("M76 53 L167 33 154 42 95 59 M95 68 L183 42 201 54 108 75", SEA)
    cut(p, "M105 85 L223 57 202 157 85 169", SEA, 6)
    p.solid("M108 90 L215 65 212 73 107 99 M92 156 L202 141 201 151 92 164", NAVY)
    for i in range(6):
        rib = p.at(118+i*17, 92-i*4, 12)
        rib.line("M0 0 L0 60", 6, NAVY)
        rib.line("M5 0 L5 55", 3, FOAM)
    cut(p, "M157 92 L211 82 202 130 147 139", CREAM, 5)
    p.line("M161 109 Q165 97 174 104 L171 120 Q168 131 158 126 L161 109 "
           "M187 111 C179 108 187 93 197 99 Q202 104 187 111 C199 111 195 125 183 122 Q177 119 187 111", 5, K)
    p.solid("M60 67 L96 88 81 154 39 134", K)
    p.line("M52 93 L59 64 77 76 M116 81 L141 75", 4, FOAM)


def crab(p):
    """Give the hermit crab a container shell, uneven claws and two high stalks."""
    container(p)
    for i in range(3):
        leg = p.at(139+i*19, 170-i*4, -7+i*3)
        cut(leg, "M-8 -6 L15 -18 30 -9 36 18 28 40 22 13 12 6 -4 15", VERMILION, 5)
        leg.line("M11 -11 L22 -6", 4, HONEY)
        leg.line("M21 7 L31 4", 3, K)
    cut(p, "M44 132 Q82 98 118 130 Q148 148 126 186 "
        "Q87 211 40 175", VERMILION, 6)
    p.solid("M43 148 Q62 171 105 154 L123 160 122 182 81 189 46 176", RUST)
    p.line("M65 136 Q63 96 24 94 M88 132 Q109 91 132 111", 4, K)
    p.line("M45 98 Q54 101 59 113", 2.5, HONEY)
    for x, y in ((55,119), (93,113)):
        p.line(f"M{x} {y} L{x+2} 135", 12, K)
        p.dot(x, y, 15, CREAM)
        p.ring(x, y, 15, 5, K)
        p.dot(x-1, y+1, 10, K)
        p.dot(x+3, y-3, 3.5, BONE)
    p.line("M67 143 Q79 150 88 139", 4, K)
    for x, y, a, scale in ((41,175,-14,.85), (112,192,20,1.07)):
        claw = p.at(x, y, a, scale)
        cut(claw, "M-2 26 C-36 32 -41 -10 -10 -43 Q-5 -15 5 -11 "
            "L21 -37 C43 -6 33 26 -2 26", VERMILION, 6)
        claw.solid("M-26 1 Q-6 28 26 3 Q19 28 -7 23 Q-21 22 -26 1", RUST)
        claw.line("M-19 -6 L-14 -19 M21 -11 L22 -4", 5, HONEY)
        claw.line("M4 -13 L-5 2", 4, K)
    p.line("M25 218 L68 222 M56 232 L136 234 M168 218 L216 209 M221 195 L240 184", 5, K)
    p.dot(153, 226, 4, K)
    p.line("M33 62 L15 56 M38 46 L25 31 M52 35 L49 17", 5, K)


SHEET = [
    ("Kabelbiss", 135, viper), ("Finnenflug", 145, surf),
    ("Dünenbund", 65, rose), ("Blindfracht", 154, crab),
]
