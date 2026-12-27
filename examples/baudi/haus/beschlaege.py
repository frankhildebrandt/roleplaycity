"""An opaque pocket door for the wet rooms and office, and a compact flush ceiling light."""

from werkstoffe import esche


def schiebetuer(m):
    """Both faces and their recessed pulls fit in a 24 cm partition."""
    m.solid("blatt", (0, 0, 1.214), (1.4, .124, 2.428))
    m.box("navy", (0, 0, 1.214), (1.399, .099, 2.428))
    m.box("petrol", (0, 0, 1.232), (1.285, .11, 2.28))
    m.box("silver", (0, 0, .151), (1.287, .118, .177))
    if m.lod == 2:
        return
    m.images["esche"] = esche()
    for s in (-1, 1):
        turn = (0, 0, 180 if s > 0 else 0)
        m.panel("esche", (0, s*.061, 1.82), 1.198, 1.039, turn)
        m.box("gold", (0, s*.062, 1.253), (1.241, .019, .042))
        m.box("black", (-.528, s*.071, 1.02), (.118, .022, .306), .009)
        m.box("silver", (-.528, s*.089, 1.02), (.042, .033, .264), .011)
        if not m.lod:
            for z in (.902, 1.138):
                m.disc("gold", (-.528, s*.087, z), .035, .045, "+y", 12)
            for x in (-.528, .528):
                m.disc("slate", (x, s*.067, .15), .012, .018, "+y", 8)


def deckenfeld(m):
    m.box("slate", (0, 0, .064), (1.205, .601, .078))
    m.box("white", (0, 0, .022), (1.143, .536, .044))
    if m.lod < 2:
        m.box("silver", (0, 0, .056), (1.217, .606, .046))
    if m.lod == 0:
        for i in range(-4, 5):
            m.box("ice", (.113*i, 0, .006), (.015, .538, .015))
