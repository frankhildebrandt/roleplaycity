"""One clockwise drawing per right lens, in millimetres above and beside the pupils.

The upper path starts at the bridge and ends at the hinge. The lower path returns
to the bridge. On a wraparound shield the two ends lie on the centre line.
"""

from dataclasses import dataclass


@dataclass(frozen=True)
class Cut:
    upper: str
    lower: str
    gauge: float
    rim: str = "full"
    bridge: str = "arch"
    bend: float = 10
    finish: str = "polish"

    @property
    def shield(self):
        return self.bridge == "shield"


# Kaimetrik: round wire, flattened hexagon, drilled lens and a double bridge.
CLEAR = [
    Cut("M10 3 C12 29 54 31 58 4",
        "C63 -32 7 -33 10 3", 2),
    Cut("M10 6 Q10 9 13 11 L24 18 Q26 20 30 20 L51 18 Q55 18 57 14 L65 2",
        "Q67 -1 64 -5 L53 -18 Q51 -20 48 -20 L27 -20 Q23 -20 21 -17 L11 -4 Q9 -1 10 6", 2.4),
    Cut("M12 5 C12 14 29 14 53 13 Q65 13 65 6",
        "C65 -10 59 -15 34 -15 Q12 -15 12 5", 1.8, "bare"),
    Cut("M10 7 Q10 16 19 17 L56 17 Q66 17 66 8",
        "L65 -8 Q64 -16 54 -17 L30 -19 Q21 -19 17 -13 Q10 -2 10 7", 2.2, bridge="double"),

    # Bogenkoje: heavy brow over wire, keyhole panto, low oval and a blocky square.
    Cut("M10 7 Q11 15 24 17 Q46 22 66 14 L66 9",
        "Q64 -22 40 -22 Q16 -22 10 7", 5.7, "brow", finish="shell"),
    Cut("M10 6 C10 20 51 30 63 9",
        "C68 -3 56 -25 36 -24 C17 -24 9 -9 10 6", 4.7, bridge="key", finish="shell"),
    Cut("M10 1 C10 19 62 20 63 2",
        "C64 -17 10 -19 10 1", 3.2, bridge="straight"),
    Cut("M9 8 Q9 19 19 20 L59 21 Q69 21 69 11",
        "L68 -12 Q68 -22 56 -23 L27 -23 Q17 -23 15 -14 Q9 2 9 8", 6.5, bridge="key"),

    # Flutlauf: suspended lower edge, clipped corners, reverse half-rim and deep wrap.
    Cut("M10 5 Q12 16 40 15 Q57 15 71 8",
        "Q66 -12 54 -14 L30 -17 Q22 -18 15 -9 Q10 -1 10 5", 4.6, "upper", "flat", 19, "rubber"),
    Cut("M11 5 Q11 12 16 12 L59 15 Q65 15 68 9",
        "L63 -8 Q62 -11 56 -12 L27 -14 Q21 -14 17 -8 Q11 -1 11 5", 3.5, "full", "straight", 15),
    Cut("M10 3 C10 19 50 21 67 5",
        "C64 -19 18 -25 10 3", 4.1, "lower", "arch", 17),
    Cut("M10 8 Q11 14 20 15 L62 20 Q73 20 73 10",
        "L70 -2 Q69 -7 63 -9 L36 -18 Q26 -21 20 -13 Q11 -3 10 8", 3.2, "full", "double", 21, "rubber"),

    # Faltlicht: swept wingtip, cut stone, floating butterfly and a tall theatre frame.
    Cut("M11 3 Q12 12 34 15 Q58 18 68 24 Q74 26 70 17 L67 10",
        "C60 -24 22 -28 13 -7 Q11 -2 11 3", 4.5, bridge="key"),
    Cut("M10 3 Q9 7 12 9 L32 21 Q35 23 39 22 L62 15 Q67 14 67 9",
        "L64 -5 Q63 -9 59 -11 L36 -21 Q32 -23 28 -19 L15 -8 Q11 -4 10 3", 2.9),
    Cut("M12 3 Q17 11 41 16 L66 21 Q71 22 69 16 L67 9",
        "Q64 -6 52 -13 Q33 -24 20 -12 Q12 -4 12 3", 2.4, "bare", "flat"),
    Cut("M10 8 Q12 22 29 24 C46 26 68 22 69 10",
        "Q70 -6 61 -18 Q52 -29 34 -25 Q19 -23 15 -10 Q10 1 10 8", 4, bridge="straight", finish="shell"),
]


# The first two pilots have different bridges, drop and shoulder lines.
SUN = [
    Cut("M10 6 C11 24 61 24 65 8",
        "C72 -15 59 -31 42 -29 C24 -27 9 -5 10 6", 2.3, bridge="double", bend=14),
    Cut("M9 8 Q9 20 19 20 L58 20 Q69 20 69 11",
        "L68 -10 Q67 -19 58 -20 L36 -24 Q24 -25 19 -15 Q9 -1 9 8", 3, bridge="flat", bend=12),
    Cut("M13 1 C13 30 55 31 55 1",
        "C55 -28 13 -28 13 1", 2.5, bridge="key", bend=7),
    Cut("M11 5 Q11 9 15 12 L30 19 Q33 21 37 20 L56 16 Q60 15 63 12 L68 5",
        "Q70 2 67 -2 L55 -19 Q52 -22 48 -22 L30 -22 Q24 -22 22 -17 L12 -1 Q11 1 11 5",
        2.3, "bare", "double", 14),

    # Bogenkoje: fishing boats, port windows and a 1960s acetate oval.
    Cut("M10 7 C11 18 32 22 66 20 Q73 20 71 14 L69 8",
        "L63 -13 Q61 -23 51 -24 L35 -25 Q25 -26 20 -16 Q10 3 10 7", 6.4, bridge="key", finish="shell"),
    Cut("M10 6 Q10 15 22 17 Q39 24 70 14 L69 8",
        "Q64 -27 40 -26 Q15 -25 10 6", 7.6, "brow", "straight", 14),
    Cut("M9 4 C10 33 65 36 66 4",
        "C68 -36 14 -38 9 4", 6.3, bridge="key", finish="shell"),
    Cut("M10 0 C12 17 66 22 69 6",
        "C71 -15 9 -25 10 0", 6.5, bridge="straight"),

    # Flutlauf: continuous racing lens, frameless visor, surf wrap and notched shield.
    Cut("M0 17 Q36 24 68 18 Q77 16 75 9",
        "L68 -12 Q67 -16 61 -17 L32 -23 Q21 -24 15 -10 L9 1 Q6 6 0 6", 4.5, "upper", "shield", 25, "rubber"),
    Cut("M0 25 L62 25 Q76 25 76 10",
        "L74 -10 Q73 -26 60 -27 L31 -30 Q20 -31 16 -18 L10 -5 Q7 1 0 1", 2.7, "bare", "shield", 24),
    Cut("M10 7 C11 22 65 24 71 9",
        "Q73 -14 58 -18 Q30 -26 21 -16 Q10 -4 10 7", 5.5, bridge="flat", bend=21, finish="rubber"),
    Cut("M0 13 L23 20 Q27 21 33 21 L70 19 Q76 19 74 13 L71 7",
        "L61 5 Q57 4 60 0 L64 -4 Q66 -7 61 -9 L32 -19 Q24 -21 18 -14 L9 0 Q6 5 0 5",
        3.9, "upper", "shield", 28),

    # Faltlicht: narrow club slit, high glamour wings, oversized square and heart lobes.
    Cut("M10 2 Q11 7 18 7 L64 11 Q70 11 69 6",
        "Q65 -5 57 -7 L28 -10 Q20 -11 14 -5 Q10 -1 10 2", 3.3, bridge="straight", bend=14),
    Cut("M10 1 Q10 9 25 12 Q61 18 73 28 Q78 31 75 21 L70 10",
        "C60 -27 24 -29 12 -5 Q10 -2 10 1", 5.7, bridge="arch", finish="shell"),
    Cut("M9 8 Q11 22 27 24 L64 28 Q77 29 76 15",
        "L72 -15 Q70 -25 60 -27 L36 -31 Q23 -33 19 -20 Q10 1 9 8", 6.2, bridge="flat", bend=14),
    Cut("M10 6 C10 21 25 28 37 19 Q40 17 43 21 C58 33 74 22 71 8",
        "Q68 -8 37 -27 Q32 -30 28 -24 Q10 -4 10 6", 3.5, bridge="arch"),
]
