"""Loose items from a round at Kuttermond, each resting on its own local Y = 0."""

from math import cos, sin, tau


def kronkorken(m):
    """Crimp 21 teeth around the printed crown. The opener pulls one lip up and dents the centre."""
    n = m.detail(42, 14, 6)
    angles = [tau * i / n for i in range(n)]

    def ring(radius, height, flare=0, lift=0):
        points = []
        for i, a in enumerate(angles):
            bite = max(0, cos(a - .45)) ** 12
            r = radius + flare * ((-1) ** i + 1.4 * bite)
            points.append((r * sin(a), height + lift * bite, r * cos(a)))
        return points

    def skirt(color, lower, upper):
        for i in range(n):
            m.face(color, [lower[i - 1], lower[i], upper[i], upper[i - 1]])

    rim = ring(.0175 if m.near else .0185, 0, m.detail(.0012, .0007, 0), .004)
    lining = ring(.0145, .0038) if m.near else rim
    crown = ring(.0145, .009, lift=.001)
    m.face("ivory", lining[::-1], [(0, 0)] * n)
    if m.close:
        inner = ring(.0166, 0, .0012, .004)
        shoulder = ring(.016, .0076, lift=.001)
        skirt("brass", lining, inner)
        skirt("pearl", inner, rim)
        skirt("gold", rim, shoulder)
        skirt("honey", shoulder, crown)
    else:
        if m.near:
            skirt("brass", lining, rim)
        skirt("gold", rim, crown)
    for i in range(n):
        face = [crown[i - 1], crown[i], (.004, .0049, -.002)]
        m.face("stamp", face, [(.5 + x / .029, .5 + z / .029) for x, _, z in face], smooth=True)


def bon(m):
    """Fold a 76 mm receipt under itself at the back and curl the torn end towards the guest."""
    folds = [(-21, .25, 0, -.25), (-52, .25, 0, -.25), (-53, .86, -.25, 0), (-52, 1.5)]
    if m.close:
        folds += [(-35, 3.6), (-18, 1.3), (-7, .25), (-4.5, .8), (0, 4.6), (1.6, 4.4),
                  (24, .25), (42, .8), (52, 3.7)]
    elif m.near:
        folds += [(-23, 1.6), (-4.5, .25), (0, 4.6), (24, .25), (52, 3.7)]
    else:
        folds = [(-52, .25), (0, 4.6), (24, .25), (52, 3.7)]

    def section(z, y, dz=0, dy=.25):
        """Turn the paper thickness through the bend at the back of the folded slip."""
        curl = max(z - 36, 0) * .46
        return [(x / 1000, (y + s * dy + lift) / 1000, (z + s * dz) / 1000)
                for s in (1, -1) for x, lift in ((-38, curl), (38, 0))]

    rows = [section(*fold) for fold in folds]
    for i, (a, b) in enumerate(zip(rows, rows[1:])):
        v0, v1 = ((folds[j][0] + 53) / 105 for j in (i, i + 1))
        paint = "ivory" if m.near and i < 3 else "receipt"
        m.face(paint, [a[0], b[0], b[1], a[1]], [(0, v0), (0, v1), (1, v1), (1, v0)])
        m.face("ivory", [a[2], a[3], b[3], b[2]])
        m.face("ivory", [a[0], a[2], b[2], b[0]])
        m.face("ivory", [a[1], b[1], b[3], a[3]])
    for row, order in ((rows[0], (0, 1, 3, 2)), (rows[-1], (2, 3, 1, 0))):
        m.face("ivory", [row[i] for i in order])


def wasserglas_benutzt(m):
    """Leave the tumbler empty. The lip stain runs over the rim into the inside of the glass."""
    n = m.detail(24, 10, 6)
    foot = [(0, .031)]
    if m.near:
        foot += [(.009, .036), (.015, .035)] if m.close else [(.015, .035)]
        m.turn(["glass", "pearl"] if m.close else "glass", (0, 0, 0), foot, n, caps=False)
    if m.close:
        outer = [foot[-1], (.1065, .043), (.10755, .04255), (.108, .0415)]
        inner = [outer[-1], (.10755, .04045), (.1065, .04), (.015, .032)]
    else:
        outer = [foot[-1], (.108, .043)]
        inner = [outer[-1], (.108, .04), (.015, .032)]
    m.turn("brine", (0, 0, 0), outer, n, caps=False, wrap=True)
    m.turn("inside", (0, 0, 0), inner, n, caps=False, wrap=True)
    m.circle("ice", (0, .015, 0), .032, n)
    bottom = [(.031 * sin(tau * i / n), 0, .031 * cos(tau * i / n)) for i in reversed(range(n))]
    m.face("glass", bottom, [(0, 0)] * n)
