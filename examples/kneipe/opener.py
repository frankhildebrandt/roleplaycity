"""Stamped bar blade with a hooked crown slot and an open hanging eye."""

from math import cos, pi, sin


def profile(m):
    """Trace one half of each punched contour in millimetres, from left to right."""
    if m.close:
        edge = [(-80, 0), (-79, 10), (-77, 15), (-73, 18), (-68, 20), (-49, 20),
                (-42, 19), (-33, 16), (-26, 15), (33, 15), (60, 17), (67, 16),
                (73, 13), (77, 9), (79, 5), (80, 0)]
        jaw = [(-72, 0), (-71, 8), (-68, 12), (-64, 14), (-50, 14), (-46, 13),
               (-43, 10), (-43, 7), (-44, 5), (-48, 4), (-49, 2), (-49, 0)]
    elif m.near:
        edge = [(-80, 0), (-77, 15), (-68, 20), (-45, 20), (-29, 15),
                (33, 15), (65, 17), (76, 11), (80, 0)]
        jaw = [(-72, 0), (-68, 13), (-45, 13), (-43, 6), (-49, 4), (-49, 0)]
    else:
        edge = [(-80, 0), (-74, 20), (-44, 20), (-24, 15), (68, 16), (80, 0)]
        jaw = [(-72, 0), (-68, 13), (-45, 13), (-49, 0)]
    n = m.detail(12, 6, 3)
    eye = [(52, 0)] + [(62 - 10 * cos(i * pi / n), 10 * sin(i * pi / n)) for i in range(1, n)] + [(72, 0)]
    return edge, jaw, eye


def flaschenoeffner(m):
    """Split the two flat faces through both holes, deburring the punched edges in close-up."""
    def flare(path, centre):
        return [(x + .05 * (x - centre), z * 1.05) for x, z in path] if m.close else path

    edge, jaw, eye = profile(m)
    inset = [(x * .99, z * .95) for x, z in edge] if m.close else edge
    slot, loop = flare(jaw, -57), flare(eye, 62)
    top = inset + loop[::-1] + slot[::-1]
    bottom = edge + eye[::-1] + jaw[::-1]
    for half, color, y, winding in ((top, "enamel", .004, 1), (bottom, "steel", 0, -1)):
        for sign in (-1, 1):
            points = [(x, sign * z) for x, z in half[::sign * winding]]
            uv = [(.5 + x / 160, .5 + z / 40) for x, z in points]
            m.face(color, [(x / 1000, y, z / 1000) for x, z in points], uv)

    def ring(path, y):
        outline = path + [(x, -z) for x, z in path[-2:0:-1]]
        return [(x / 1000, y, z / 1000) for x, z in outline]

    def band(color, a, b):
        for i in range(len(a)):
            m.face(color, [a[i - 1], a[i], b[i], b[i - 1]], smooth=True)

    shoulder = .0032 if m.close else .004
    band("steel", ring(edge, 0), ring(edge, shoulder))
    if m.close:
        band("pearl", ring(edge, shoulder), ring(inset, .004))
    for hole, lip in ((eye, loop), (jaw, slot)):
        band("iron", ring(hole, shoulder), ring(hole, 0))
        if m.close:
            band("pearl", ring(lip, .004), ring(hole, shoulder))
