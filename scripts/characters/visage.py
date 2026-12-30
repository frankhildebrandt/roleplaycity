"""The finer half of the face: every MakeHuman target beyond the original sliders, grouped by what it carries along."""

SIDES = ("l", "r")
VERTICAL, DEPTH, SPAN, TURN = ("down", "up"), ("backward", "forward"), ("decr", "incr"), ("in", "out")

# Name, gain, target and its two directions. A target without directions only grows from the neutral face.
HEAD = (
    ("headWidth", 0.55, "head/head-scale-horiz", SPAN),
    ("headDepth", 0.60, "head/head-scale-depth", SPAN),
    ("headHeight", 0.55, "head/head-scale-vert", SPAN),
    ("headBack", 0.60, "head/head-back-scale-depth", SPAN),
    ("headAngle", 0.55, "head/head-angle", TURN),
    ("headFat", 0.80, "head/head-fat", SPAN),
    ("headOval", 0.80, "head/head-oval", None),
    ("headDiamond", 0.65, "head/head-diamond", None),
    ("headOblong", 0.80, "head/head-rectangular", None),
    ("headPear", 0.80, "head/head-triangular", None),
    ("headHeart", 0.80, "head/head-invertedtriangular", None),
    ("foreheadSlope", 0.32, "forehead/forehead-nubian", SPAN),
    ("foreheadHeight", 0.45, "forehead/forehead-scale-vert", SPAN),
    ("foreheadDepth", 0.70, "forehead/forehead-trans", DEPTH),
    ("temples", 0.55, "forehead/forehead-temple", SPAN),
)
CHEEKS = (
    ("cheekInner", 0.80, "cheek/{}-cheek-inner", SPAN),
    ("cheekHeight", 0.80, "cheek/{}-cheek-trans", VERTICAL),
)
JAW = (
    ("chinCleft", 0.90, "chin/chin-cleft", SPAN),
    ("chinPoint", 0.80, "chin/chin-triangle", None),
    ("chinForward", 0.70, "chin/chin-prognathism", SPAN),
    ("jawDrop", 0.70, "chin/chin-jaw-drop", SPAN),
    ("doubleChin", 0.80, "neck/neck-double", SPAN),
)
EYES = (
    ("eyeHeight", 0.70, "eyes/{}-eye-trans", VERTICAL),
    ("eyeInner", 0.80, "eyes/{}-eye-corner2", VERTICAL),
    ("epicanthus", 0.80, "eyes/{}-eye-epicanthus", TURN),
    ("foldAngle", 0.80, "eyes/{}-eye-eyefold-angle", VERTICAL),
    ("foldVolume", 0.80, "eyes/{}-eye-eyefold", ("concave", "convex")),
    ("lidInner", 0.50, "eyes/{}-eye-height1", SPAN),
    ("lidMiddle", 0.50, "eyes/{}-eye-height2", SPAN),
    ("lidOuter", 0.50, "eyes/{}-eye-height3", SPAN),
    ("eyePushInner", 0.70, "eyes/{}-eye-push1", TURN),
    ("eyePushOuter", 0.70, "eyes/{}-eye-push2", TURN),
    ("bagVolume", 0.80, "eyes/{}-eye-bag", SPAN),
    ("bagHeight", 0.80, "eyes/{}-eye-bag-height", SPAN),
    ("bagDepth", 0.80, "eyes/{}-eye-bag", TURN),
    ("browDepth", 0.45, "eyebrows/eyebrows-trans", DEPTH),
)
NOSE = (
    ("noseVolume", 0.75, "nose/nose-volume", SPAN),
    ("noseForward", 0.70, "nose/nose-trans", DEPTH),
    ("noseY", 0.70, "nose/nose-trans", VERTICAL),
    ("noseHump", 0.80, "nose/nose-hump", SPAN),
    ("noseGreek", 0.80, "nose/nose-greek", SPAN),
    ("nosePress", 0.80, "nose/nose-compression", ("compress", "uncompress")),
    ("noseRoot", 0.80, "nose/nose-width1", SPAN),
    ("noseLower", 0.80, "nose/nose-width3", SPAN),
    ("tipWidth", 0.80, "nose/nose-point-width", SPAN),
    ("septum", 0.80, "nose/nose-septumangle", SPAN),
    ("noseBase", 0.80, "nose/nose-base", VERTICAL),
    ("nostrilFlare", 0.80, "nose/nose-flaring", SPAN),
    ("nostrilWidth", 0.80, "nose/nose-nostrils-width", SPAN),
    ("nostrilAngle", 0.80, "nose/nose-nostrils-angle", VERTICAL),
)
MOUTH = (
    ("mouthHeight", 0.70, "mouth/mouth-scale-vert", SPAN),
    ("mouthDepth", 0.70, "mouth/mouth-scale-depth", SPAN),
    ("mouthForward", 0.70, "mouth/mouth-trans", DEPTH),
    ("upperVolume", 0.80, "mouth/mouth-upperlip-volume", SPAN),
    ("upperHeight", 0.80, "mouth/mouth-upperlip-height", SPAN),
    ("upperWidth", 0.80, "mouth/mouth-upperlip-width", SPAN),
    ("upperMiddle", 0.80, "mouth/mouth-upperlip-middle", VERTICAL),
    ("upperCorner", 0.80, "mouth/mouth-upperlip-ext", VERTICAL),
    ("lowerVolume", 0.80, "mouth/mouth-lowerlip-volume", SPAN),
    ("lowerHeight", 0.80, "mouth/mouth-lowerlip-height", SPAN),
    ("lowerWidth", 0.80, "mouth/mouth-lowerlip-width", SPAN),
    ("lowerMiddle", 0.80, "mouth/mouth-lowerlip-middle", VERTICAL),
    ("lowerCorner", 0.80, "mouth/mouth-lowerlip-ext", VERTICAL),
    ("cupidBow", 0.90, "mouth/mouth-cupidsbow", SPAN),
    ("cupidWidth", 0.90, "mouth/mouth-cupidsbow-width", SPAN),
    ("philtrum", 0.90, "mouth/mouth-philtrum-volume", SPAN),
    ("dimples", 0.90, "mouth/mouth-dimples", TURN),
    ("laughLines", 0.90, "mouth/mouth-laugh-lines", TURN),
)
EARS = (
    ("earHeight", 0.80, "ears/{}-ear-scale-vert", SPAN),
    ("earDepth", 0.80, "ears/{}-ear-scale-depth", SPAN),
    ("earLobe", 0.80, "ears/{}-ear-lobe", SPAN),
    ("earFlap", 0.80, "ears/{}-ear-flap", SPAN),
    ("earWing", 0.80, "ears/{}-ear-wing", SPAN),
    ("earTurn", 0.80, "ears/{}-ear-rot", DEPTH),
    ("earForward", 0.70, "ears/{}-ear-trans", DEPTH),
    ("earY", 0.55, "ears/{}-ear-trans", VERTICAL),
    ("earPointed", 0.80, "ears/{}-ear-shape-pointed", None),
    ("earRound", 0.90, "ears/{}-ear-shape-round", None),
    ("earSquare", 0.90, "ears/{}-ear-shape-square", None),
    ("earTriangle", 0.90, "ears/{}-ear-shape-triangle", None),
)
GROUPS = (HEAD, CHEEKS, JAW, EYES, NOSE, MOUTH, EARS)
MOVED = {group: {row[0] for row in group} for group in GROUPS}
FEATURES = set().union(*MOVED.values())


def targets(offset, still):
    """Return each named direction. The still points, both eyes, keep their place when the skull changes."""
    shapes = {}
    for group in GROUPS:
        for name, gain, path, directions in group:
            sides = SIDES if "{}" in path else ("",)
            for suffix, ending in zip(SPAN if directions else SPAN[1:], directions or (None,)):
                paths = (path.format(side) + (f"-{ending}" if ending else "") for side in sides)
                delta = gain * sum(offset(item) for item in paths)
                if group is HEAD:
                    delta = delta - delta[still].mean(axis=0)
                # Anything below two hundredths of a millimetre only costs space.
                shapes[f"{name}-{suffix}"] = delta * (abs(delta).max(axis=1, keepdims=True) > 0.0002)
    return shapes


def carries(name, key):
    """Tell which of the parts inside the face move along with a target."""
    feature = key.rsplit("-", 1)[0]
    if feature in MOVED[HEAD]:
        return True
    if name == "teeth":
        return feature in MOVED[MOUTH] or feature in ("jawDrop", "chinForward")
    return feature in MOVED[EYES]
