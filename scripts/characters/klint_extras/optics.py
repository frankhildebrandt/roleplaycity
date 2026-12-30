"""Klint lens patterns. Each path runs clockwise from bridge to hinge and back."""

from eyewear.front import Front
from eyewear.profiles import Cut

# Maker, atlas pane, and the two edges of the right lens in millimetres.
FRONTS = (
    (0, 2, Cut("M11 5 L20 13 L54 13 L64 6", "L61 -9 L49 -14 L21 -14 L12 -8 L11 5", 1.9, bridge="flat")),
    (1, 2, Cut("M10 4 Q12 20 34 21 L61 17 Q66 16 66 8",
               "C65 -24 22 -29 14 -11 Q10 -4 10 4", 5.2, "brow", "key", finish="shell")),
    (0, 2, Cut("M12 1 Q15 9 44 10 L62 9 Q66 9 66 4",
               "L62 -11 Q26 -23 15 -10 Q12 -6 12 1", 2.2, "lower", "straight")),
    (3, 2, Cut("M10 3 Q18 18 42 17 Q64 17 72 22 L68 8",
               "Q57 -20 36 -20 Q13 -20 10 3", 3.8, "upper", "arch")),
    (0, 21, Cut("M12 4 L36 19 L61 12 L66 4",
                "L58 -14 L34 -23 L16 -13 L12 4", 1.9, "bare", "double", 12)),
    (3, 30, Cut("M10 1 L27 11 L68 14 L72 6", "L57 -6 L20 -10 L10 1", 4, "full", "straight", 17)),
    (2, 29, Cut("M0 16 L28 12 L62 19 Q73 20 71 9",
                "L56 -11 L20 -12 L8 3 L0 5", 4.1, "upper", "shield", 22)),
    (1, 23, Cut("M9 8 L16 18 L62 18 Q71 18 71 8",
                "L70 -19 L58 -22 L22 -19 L9 8", 7.8, "full", "flat", 13, "shell")),
    (2, 27, Cut("M11 3 L21 10 L56 18 L73 10",
                "L64 -12 L48 -16 L23 -14 L11 3", 4.6, "lower", "double", 21, "rubber")),
    (1, 2, Cut("M11 5 C12 26 54 27 62 6", "C67 -30 12 -35 11 5", 3.8, bridge="key", finish="shell")),
    (0, 2, Cut("M12 3 L16 12 L52 16 Q65 17 66 6",
               "Q66 -15 45 -16 L21 -15 Q12 -13 12 3", 2.7, "bare", "arch")),
    (2, 26, Cut("M0 19 Q46 30 71 13", "L70 -5 L32 -19 L17 -14 L8 3 L0 4", 4.8, "upper", "shield", 20, "rubber")),
    (2, 28, Cut("M9 5 Q35 24 72 7", "Q58 -13 36 -11 Q13 -10 9 5", 5.3, "full", "straight", 19, "rubber")),
    (2, 2, Cut("M10 6 L26 19 L67 16 L73 9", "L68 -8 L43 -21 L18 -12 L10 6", 3.6, "upper", "double", 19)),
    (2, 2, Cut("M0 23 Q42 28 66 21 L71 11",
               "L70 -16 L61 -22 L23 -23 L12 -14 L6 0 L0 2", 5.4, "upper", "shield", 20, "rubber")),
    (0, 2, Cut("M11 4 L18 16 L42 19 L61 14 L67 6",
               "Q67 -20 48 -22 L28 -22 Q14 -20 11 4", 3.1, bridge="double", finish="shell")),
    (1, 24, Cut("M10 2 Q12 10 21 12 L68 23 L64 9",
                "C55 -16 19 -23 10 2", 6.1, "brow", "key", finish="shell")),
    (0, 18, Cut("M10 7 Q32 27 63 13 L67 7", "C73 -26 61 -34 44 -30 Q14 -20 10 7", 2.1, bridge="flat", bend=14)),
    (1, 2, Cut("M12 3 C10 33 58 32 58 3", "C58 -27 13 -30 12 3", 5.2, bridge="straight")),
    (3, 25, Cut("M10 4 Q13 21 29 22 L59 25 Q73 25 72 10",
                "C73 -35 20 -41 10 4", 6.4, bridge="arch", finish="shell")),
    (1, 22, Cut("M10 2 Q21 23 62 17 L71 7",
                "Q70 -10 49 -20 Q19 -26 10 2", 5.7, "full", "straight", 16)),
    (3, 33, Cut("M9 2 L34 25 L69 6", "L43 -22 L9 2", 3.7, "full", "arch")),
    (3, 20, Cut("M12 2 Q30 5 70 27 L68 8", "L53 -12 L30 -19 L12 2", 3.3, "lower", "straight")),
    (3, 32, Cut("M0 21 L19 26 L58 12 L71 10",
                "L63 -17 L36 -27 L15 -14 L9 2 L0 4", 3.1, "bare", "shield", 17)),
)


def frames():
    for index, (maker, tint, cut) in enumerate(FRONTS, 52):
        front = Front(index, cut, maker=maker, tint=tint)
        front.temple_spread = 7
        yield front
