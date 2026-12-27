"""Receiving hall. Its origin is the centre of the passage through the rear wall."""

from bau import floor, wall
from werkstoffe import falz, terrazzo


def envelope(m):
    """The loading bay occupies the full interval 5..11, with the yard beyond it empty."""
    for a, b in ((.16, 5), (11, 16)):
        wall(m, f"torwand_{a}", -28, -27.66, a, b, 0, 6.02)
        m.box("petrol", (-27.81, (a+b)/2, .628), (.395, b-a-.034, 1.256))
        if m.lod < 2:
            m.panel("falz", (-28.016, (a+b)/2, 4.017), b-a, 3.856, (0, 0, -90), repeat=((b-a)/2, 2))
    wall(m, "torsturz", -28, -27.66, 5, 11, 4.63, 6.02, "navy")
    wall(m, "wand", -27.66, 7.86, 15.66, 16, 0, 4.617)
    wall(m, "oberzug", -27.66, 7.86, 15.66, 16, 5.666, 6.02, "petrol")
    wall(m, "trennung", 7.86, 8.14, .16, 16, 0, 6.02)
    wall(m, "dach", -28, 8.14, .16, 16, 6.02, 6.264)
    m.box("petrol", (-9.9, 15.83, .631), (35.52, .389, 1.262))
    m.box("navy", (-9.936, 15.971, 6.191), (36.219, .179, .321))
    m.box("navy", (-27.976, 8.076, 6.191), (.157, 15.91, .321))
    m.box("petrol", (7.824, 8.136, 4.023), (.102, 14.954, 2.384))
    if m.lod == 2:
        return
    m.box("gold", (7.81, 8.136, 2.812), (.132, 14.955, .067))
    for x in range(-27, 8, 2):
        m.box("stone", (x, 8.024, 6.271), (.054, 15.675, .046))
    m.panel("falz", (-9.9, 16.016, 2.946), 35.52, 3.319, (0, 0, 180), repeat=(15, 1))
    m.panel("falz", (8.152, 8.08, 4.993), 15.84, 1.992, (0, 0, 90), repeat=(7, 1))
    m.box("gold", (-9.9, 15.832, 1.296), (35.52, .391, .071))
    for z in (4.62, 5.67):
        m.box("navy", (-9.9, 15.83, z), (35.52, .411, .112))
    for i in range(1, 16):
        m.box("navy", (-27.66+2.22*i, 15.818, 5.14), (.081, .175, .992))
    for x in (-24, -16, -8, 0, 6):
        m.box("petrol", (x, 7.91, 5.768), (.23, 15.492, .501))
        if not m.lod:
            m.box("navy", (x, 7.91, 5.541), (.371, 15.49, .113))
            m.box("gold", (x, 7.91, 5.599), (.333, 15.463, .043))


def markings(m):
    """Two stop lines before the roller, a turning lane and a striped pedestrian route."""
    for y, lo, hi in ((5.29, -27.67, -2.104), (10.71, -27.67, 2.1)):
        m.box("gold", ((lo+hi)/2, y, .015), (hi-lo, .096, .004))
    for x, end in ((-2.156, 5.338), (2.152, 10.758)):
        m.box("gold", (x, (end+.19)/2, .015), (.096, end-.19, .004))
    for x in (-26.44, -26.14):
        m.box("white", (x, 8, .015), (.155, 5.281, .004))
    for i in range(7):
        m.box("white", (4.78, 4.131+i*.612, .015), (2.231, .274, .004))
    if m.lod == 0:
        for i in range(8):
            m.box("white", (-23.45+i*2.85, 8, .015), (1.305, .088, .004))
        m.box("gold", (0, 9.618, .015), (.142, 1.812, .004))
        for s in (-1, 1):
            m.box("gold", (-.489*s, 9.351, .015), (.126, 1.869, .004), turn=(0, 0, 34*s))


def lager(m):
    m.images.update(beton=terrazzo(), falz=falz())
    m.box("stone", (-9.93, 8.08, -.079), (36.14, 15.84, .15))
    floor(m, "beton", -28, 8.14, .16, 16, pitch=6)
    envelope(m)
    if m.lod < 2:
        markings(m)
