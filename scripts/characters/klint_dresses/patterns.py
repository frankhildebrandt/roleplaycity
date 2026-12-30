"""Klint pattern book. Keep each group of six in its original save slots."""

from dataclasses import dataclass

from dresses.cuts import Cut


@dataclass(frozen=True)
class Pattern(Cut):
    """Add a shaped hem, waistband depth in mm, and the placement of folded trim."""

    edge: str = "level"
    belt: int = 0
    trim: str = "welt"


PATTERNS = {
    # Tailored daywear
    59: Pattern("sheath", "boat", 0.61, .512, .247, 6, .004, .004, "vent", 24),
    60: Pattern("shirt", "shirt", 1.62, .458, .288, 9, .009, .011, "tails", 37, "pin"),
    61: Pattern("wrap", "vee", 1.18, .542, .263, 5, .006, .009, "overlap", 0, "panel"),
    62: Pattern("aline", "boat", 1.48, .479, .313, 8, .011, .009, "arc", 19, "braid"),
    63: Pattern("evening", "vee", 1.78, .338, .322, 6, .010, .004, "vent", 50, "panel"),
    64: Pattern("aline", "square", 0.49, .425, .346, 12, .016, .008, "level", 42, "box"),

    # Evening
    65: Pattern("gothic", "high", 1.48, .246, .432, 12, .018, .005, "shell", 22, "lace"),
    66: Pattern("ball", "boat", 0, .155, .474, 16, .026, .004, "star", 40, "gore"),
    67: Pattern("heart", "scoop", 0, .227, .357, 8, .020, .003, "arc", 0, "pin"),
    68: Pattern("evening", "square", 0, .164, .433, 14, .027, .004, "shell", 16, "flounce"),
    69: Pattern("wrap", "bias", 0.49, .271, .372, 9, .017, .008, "train", 0, "braid"),
    70: Pattern("evening", "boat", 0.39, .186, .392, 8, .011, .004, "overlap", 61, "panel"),

    # Dance floor
    71: Pattern("cocktail", "high", 0, .633, .268, 5, .009, .004, "overlap", 0, "rail"),
    72: Pattern("punk", "bias", 1.48, .586, .314, 9, .012, .006, "arc", 26, "gore"),
    73: Pattern("sheath", "square", 0, .613, .257, 8, .008, .003, "vent", 64, "panel"),
    74: Pattern("fan", "boat", 0, .414, .332, 11, .018, .005, "shell", 0, "pin"),
    75: Pattern("cocktail", "scoop", 0, .571, .321, 16, .016, .007, "star", 35, "fringe"),
    76: Pattern("tennis", "high", 0.49, .642, .304, 12, .014, .004, "kite", 32, "box"),

    # Street
    77: Pattern("punk", "round", 0.83, .610, .326, 14, .013, .010, "vent", 51, "box"),
    78: Pattern("shirt", "round", 0.72, .578, .297, 6, .006, .022, "tails", 0, "rail"),
    79: Pattern("pinafore", "square", 0, .627, .290, 8, .009, .012, "arc", 57, "panel"),
    80: Pattern("sailor", "high", 0.56, .555, .302, 10, .014, .015, "vent", 21, "pin"),
    81: Pattern("knit", "high", 1.78, .473, .304, 7, .009, .023, "overlap", 0, "braid"),
    82: Pattern("aline", "shirt", 1.18, .509, .344, 6, .012, .017, "arc", 41, "gore"),

    # Everyday
    83: Pattern("wrap", "vee", 0.72, .378, .337, 9, .014, .007, "overlap", 39, "lace"),
    84: Pattern("knit", "high", 1.62, .432, .274, 8, .006, .016, "tails", 26, "rail"),
    85: Pattern("pinafore", "square", 0, .455, .322, 8, .009, .015, "vent", 30, "pin"),
    86: Pattern("cocktail", "square", 0.49, .627, .307, 10, .011, .010, "shell", 23, "braid"),
    87: Pattern("sheath", "round", 1.36, .494, .294, 6, .007, .012, "level", 0, "panel"),
    88: Pattern("tiered", "boat", 0.61, .317, .397, 12, .021, .010, "shell", 17, "tiers"),

    # Sport
    89: Pattern("tennis", "vee", 0, .692, .291, 18, .016, .004, "arc", 43, "rail"),
    90: Pattern("polo", "shirt", 0.49, .638, .268, 8, .006, .007, "vent", 0, "braid"),
    91: Pattern("sheath", "high", 1.78, .628, .270, 4, .005, .006, "tails", 35, "rail"),
    92: Pattern("tennis", "round", 0.39, .660, .317, 12, .013, .007, "vent", 30, "panel"),
    93: Pattern("sailor", "shirt", 1.36, .592, .311, 14, .013, .011, "arc", 46, "box"),
    94: Pattern("aline", "high", 0, .602, .290, 7, .007, .012, "overlap", 28, "pin"),

    # Work
    95: Pattern("pinafore", "scoop", 0, .393, .320, 6, .007, .013, "arc", 50, "panel"),
    96: Pattern("shirt", "vee", 0.56, .481, .296, 8, .008, .014, "vent", 0, "braid"),
    97: Pattern("wrap", "square", 0.83, .440, .316, 7, .011, .016, "overlap", 54, "welt"),
    98: Pattern("aline", "round", 1.48, .529, .304, 6, .006, .019, "tails", 35, "panel"),
    99: Pattern("shirt", "high", 0.72, .504, .286, 6, .009, .013, "level", 28, "pin"),
    100: Pattern("polo", "shirt", 1.18, .532, .296, 8, .007, .016, "vent", 44, "rail"),

    # Retro
    101: Pattern("sailor", "vee", 0.49, .497, .368, 16, .019, .008, "level", 32, "rail"),
    102: Pattern("ball", "scoop", 0, .412, .422, 14, .023, .004, "shell", 57, "flounce"),
    103: Pattern("dirndl", "square", 0.72, .361, .381, 16, .017, .005, "arc", 44, "lace"),
    104: Pattern("tiered", "round", 1.18, .292, .386, 11, .017, .011, "tails", 0, "tiers"),
    105: Pattern("wrap", "shirt", 1.62, .515, .299, 7, .007, .009, "train", 37, "panel"),
    106: Pattern("fan", "bias", 0, .391, .396, 12, .016, .006, "arc", 23, "fringe"),

    # Summer
    107: Pattern("sundress", "scoop", 0, .531, .366, 15, .017, .006, "shell", 31, "lace"),
    108: Pattern("kaftan", "vee", 1.48, .286, .382, 9, .019, .032, "vent", 0, "braid"),
    109: Pattern("ball", "square", 0.39, .206, .405, 15, .020, .005, "train", 27, "lace"),
    110: Pattern("aline", "bias", 0, .379, .363, 10, .014, .008, "kite", 19, "gore"),
    111: Pattern("tiered", "square", 0.49, .425, .389, 14, .019, .008, "arc", 38, "tiers"),
    112: Pattern("sundress", "scoop", 0, .298, .392, 12, .021, .009, "star", 0, "flounce"),

    # Runway
    113: Pattern("ball", "high", 0, .236, .469, 12, .035, .006, "kite", 48, "gore"),
    114: Pattern("fan", "bias", 1.36, .329, .429, 13, .023, .012, "star", 0, "flounce"),
    115: Pattern("evening", "high", 1.78, .178, .458, 8, .022, .007, "train", 58, "braid"),
    116: Pattern("gothic", "high", 1.62, .305, .401, 14, .025, .009, "kite", 34, "lace"),
    117: Pattern("punk", "square", 1.18, .405, .371, 10, .019, .010, "overlap", 64, "gore"),
    118: Pattern("tiered", "boat", 0.83, .238, .454, 16, .027, .008, "star", 21, "tiers"),
}
