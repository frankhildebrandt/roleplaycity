"""Independent fittings for the extension, all measured from its connector or mounting surface."""

from math import cos, pi, sin


def ostdach(m):
    """A low standing-seam roof with paired rooflights and a sheltered exit."""
    m.collision("Ceiling", (2.976, 0, .079), (5.741, 8.659, .158))
    m.box("ceiling", (2.976, 0, .047), (5.741, 8.659, .094))
    m.box("roof", (3.03, 0, .146), (5.83, 8.822, .185))
    if m.lod == 2:
        return
    m.box("cream", (3.025, 0, .017), (5.897, 8.889, .088))
    m.box("ridge", (3.044, 0, .204), (5.887, 8.953, .102))
    m.box("marine", (6.062, 0, -.627), (1.147, 2.814, .142))
    m.box("gold", (6.634, 0, -.588), (.057, 2.79, .046))
    for s in (-1, 1):
        m.box("marine", (3.048, 4.437*s, .258), (5.889, .096, .153))
        m.box("petrol", (3.052, 2.497*s, .324), (2.085, 1.126, .18))
        m.box("harbour", (3.052, 2.497*s, .418), (1.965, 1.011, .062))
        if m.lod:
            continue
        for offset in (-1.018, -.509, 0, .509, 1.018):
            m.box("chrome", (3.052 + offset, 2.497*s, .453), (.059, 1.112, .039))
        m.box("cream", (3.048, 4.426*s, -.164), (5.81, .065, .088))
        m.beam("marine", (5.745, 1.218*s, -1.231), (6.409, 1.218*s, -.67), .10)
        m.disc("lamp", (6.201, .743*s, -.713), .143, .035)
    if not m.lod:
        for i in range(-8, 9):
            m.box("roof", (3.044, i * .50, .276), (5.87, .038, .046))
        m.box("brass", (5.934, 0, .022), (.074, 8.833, .06))


def ostweg(m):
    paving = "pflaster" if not m.lod else "paving"
    m.box(paving, (4.659, -6.254, -.062), (5.598, 3.927, .14))
    m.box(paving, (6.596, -1.134, -.062), (1.724, 6.313, .14))
    if m.lod == 2:
        return
    m.box("kerb", (7.51, -3.099, -.077), (.106, 10.232, .184))
    m.box("kerb", (4.693, -8.265, -.077), (5.644, .102, .184))
    if not m.lod:
        for s in (-1, 1):
            m.box("cream", (6.601, 1.221*s, .01), (1.69, .078, .006))
        for i in range(10):
            m.box("cream", (2.159 + i*.527, -7.826, .01), (.261, .131, .006))


def buerotuer(m):
    """A 1.216 m sliding leaf. Its closed centre is also the collision origin."""
    m.collision("Leaf", (0, 0, 1.21), (1.216, .10, 2.42))
    m.box("petrol", (0, 0, 1.217), (1.216, .10, 2.397))
    m.box("esche" if not m.lod else "birch", (0, 0, 1.221), (1.094, .117, 2.261))
    if m.lod == 2:
        return
    m.box("steel", (0, 0, .181), (1.106, .126, .159))
    m.box("marine", (0, 0, 1.768), (.89, .133, .616))
    m.box("haze", (0, 0, 1.768), (.805, .138, .532))
    for s in (-1, 1):
        m.box("brass", (-.484, .087*s, 1.118), (.043, .052, .364))
        if not m.lod:
            for z in (.958, 1.278):
                m.disc("gold", (-.484, .071*s, z), .037, .058, 10, 1)
            m.print("buero", (0, .07*s, 1.768), .674, .1324, yaw=pi if s > 0 else 0)
            for i in (-1, 1):
                m.box("snow", (0, .069*s, 1.768 + .177*i), (.793, .009, .021))


def haltegriff(m):
    """Support rail anchored at the centre of its two wall plates."""
    m.smooth_rounds = True
    if m.lod == 2:
        m.box("lagoon", (0, -.068, 0), (.76, .055, .055))
        return
    if m.lod:
        m.disc("lagoon", (0, -.087, 0), .024, .727, 10, 0)
    else:
        m.disc("lagoon", (0, -.087, 0), .024, .592, 16, 0)
    for s in (-1, 1):
        if m.lod:
            m.disc("chrome", (.343*s, -.045, 0), .025, .095, 8, 1)
            continue
        m.disc("petrol", (.343*s, -.012, 0), .064, .023, 20, 1)
        for z in (-.044, .044):
            m.disc("chrome", (.343*s, -.024, z), .006, .005, 8, 1)
        path = [(.343*s, -.019, 0)]
        for i in range(7):
            a = i * pi / 12
            path.append((s * (.293 + .05 * cos(a)), -.037 - .05 * sin(a), 0))
        m.tube("edelstahl", path, .025, 12)
