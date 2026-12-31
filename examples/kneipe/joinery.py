"""Continuous boards with a small rolled edge and square modular ends."""


def board(m, width, top, front, back, depth, *, corner=False, shelf=False):
    """Run the grain along the board. Cut both returns on the same 45 degree mitre."""
    bottom, lip = top - depth, top - .018
    if m.close:
        r = .004 if shelf else .006
        a = .293 * r
        section = [(front, bottom), (front, lip), (front, top-r), (front-a, top-a), (front-r, top),
                   (back+r, top), (back+a, top-a), (back, top-r), (back, lip), (back, bottom)]
    else:
        section = [(front, bottom), (front, top), (back, top), (back, bottom)]

    def face(key, points, uv, smooth=False):
        m.face(key, points, uv, smooth=smooth)
        if corner:
            m.face(key, [(z, y, x) for x, y, z in reversed(points)], uv[::-1], smooth=smooth)

    left = -width / 2
    ends = [[(left, y, z), (z if corner else -left, y, z)] for z, y in section]
    for i, (c, d) in enumerate(ends):
        a, b = ends[i-1]
        if a == b and c == d:
            continue
        points = ([a] if a == b else [a, b]) + ([d] if c == d else [d, c])
        if i == 0:
            face("skirt", points, [((x-left)/1.8, .5 + z) for x, _, z in points])
        elif min(a[1], c[1]) < lip:
            uv = [((x-left)/1.8, .25 + (top-y)) for x, y, _ in points]
            face("skirt", points, uv)
        else:
            uv = [((x-left)/1.8, .5 + z + (top-y) * (1 if z > (front+back)/2 else -1))
                  for x, y, z in points]
            face("shelfwood" if shelf else "barwood", points, uv, a[1] != c[1])
    caps = [((z-back)/.9, (top-y)/.09) for z, y in section]
    face("endgrain", [edge[0] for edge in ends], caps)
    if not corner:
        face("endgrain", [edge[1] for edge in ends[::-1]], caps[::-1])
    if not shelf and (m.close or top == 1.056):
        key, low, high, out = ("gold", .7315, .7485, .005) if top == .81 else ("brass", .98, 1, .012)
        if not corner:
            m.box(key, (0, (low+high)/2, front+out/2), (width, high-low, out), omit=("back",))
        else:
            strip = [(front, low), (front+out, low), (front+out, high), (front, high)]
            for (z, y), (v, h) in zip(strip, strip[1:]):
                face(key, [(left, y, z), (z, y, z), (v, h, v), (left, h, v)], [(.5, .5)]*4)
