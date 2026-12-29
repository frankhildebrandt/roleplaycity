"""Blassquell's abandoned baths and ward share a tiled reception and a passage to the glasshouse."""

from examples.woodland.materials import (
    CEDAR, CREAM, GOLD, OAK, OXIDE, beam, panel, placard, planks, printwork, weather,
)
from examples.woodland.spa_tiles import CERAMIC, COPPER, MINT, STONE, cloudy, mosaic, plaster, rubble

RUST, ENAMEL = "#864930", "#335957"


def window(m, boarded):
    """False casements have opaque, fractured glass. Several were boarded up later."""
    m.box(cloudy(), (0, 0, 2.188), (1.794, .098, 2.269))
    m.box(ENAMEL, (0, 0, 1.074), (2.066, .341, .122))
    if m.near:
        for x in (-.913, 0, .913):
            m.box(ENAMEL, (x, 0, 2.204), (.096, .182, 2.317))
        for z in (2.429, 3.319):
            m.box(ENAMEL, (0, 0, z), (1.897, .172, .114))
        m.box(CERAMIC, (0, -.044, 3.442), (2.106, .222, .163))
        if boarded:
            wood = planks("#82543B", count=2)
            for i, tilt in enumerate((.091, -.228, .252)):
                z = 1.406+i*.599
                beam(m, wood, (-1.044, z-tilt), (1.037, z+tilt), -.137-i*.021, .068, .244)
            if m.fine:
                beam(m, CEDAR, (-.949, 1.184), (.764, 3.146), -.242, .064, .147)


def wall(m, x, y, dx, dy):
    """Use one collider per uninterrupted section and keep the paint line consistent inside."""
    panel(m, plaster(), (x, y, 2.09), (dx, dy, 4.18))
    m.box(weather(MINT), (x, y, .534), (dx+.017, dy+.017, 1.068))
    if m.near:
        for z, h in ((.121, .242), (1.068, .069)):
            m.box(ENAMEL, (x, y, z), (dx+.041, dy+.041, h))


def outside(m):
    for x, w in ((-6.675, 10.65), (4.175, 5.65)):
        wall(m, x, .148, w, .296)
    panel(m, plaster(), (0, .148, 3.48), (2.7, .296, 1.4))
    wall(m, -2.5, 13.064, 19, .272)
    wall(m, -11.857, 6.61, .286, 12.64)
    wall(m, 6.857, 1.248, .286, 1.904)
    wall(m, 6.857, 8.764, .286, 8.328)
    panel(m, plaster(), (6.857, 3.4, 3.416), (.286, 2.4, 1.528))
    for x in (-10.49, -7.52, -4.558, 4.666):
        with m.frame((x, -.058, 0)):
            window(m, x < -8 or x > -5)
        if m.fine:
            with m.frame((x, .358, 0), 180):
                window(m, False)
    for x in (-10.49, -7.52, -4.558, -1.58, 1.51, 4.666):
        with m.frame((x, 13.255, 0), 180):
            window(m, x < -8 or x > 0)
    for y in (1.77, 4.81, 8.04, 11.239):
        with m.frame((-12.056, y, 0), -90):
            window(m, y < 3 or y > 10)
    if m.near:
        for x in (-11.938, -3.055, 3.054, 6.95):
            m.box(weather(STONE), (x, -.084, 2.049), (.316, .216, 4.098))
        for x in (-11.629, 6.553):
            m.rail(weather(RUST, True), [(x, -.417, .227), (x, -.142, .546),
                   (x, -.142, 3.791), (x, -.423, 4.066)], .084, .175)


def interior(m):
    """The two western treatment rooms connect separately to the reception and the rest hall."""
    for y, length in ((.943, 1.294), (6.4, 4.4), (11.964, 1.928)):
        wall(m, -4, y, .236, length)
    for x, length in ((-4.555, 14.89), (6.14, 1.72)):
        wall(m, x, 6.5, length, .241)
    for x, y, heading, title in ((-4, 2.895, 90, "Wannenbad"), (-4, 9.8, 90, "Inhalation"),
                                  (6.857, 3.4, -90, "Wintergarten"), (4.085, 6.5, 0, "Ruhesaal")):
        if x == -4:
            panel(m, plaster(), (x, y, 3.389), (.236, 2.61, 1.582))
        if heading == 0:
            panel(m, plaster(), (x, y, 3.389), (2.399, .241, 1.582))
        if m.near:
            with m.frame((x, y, 0), heading):
                placard(m, (0, -.194, 2.959), (1.895, .094, .431),
                        printwork(title, "", ENAMEL, CREAM, True), CEDAR)
                for side in (-1, 1):
                    m.box(COPPER, (side*1.182, -.116, 1.346), (.121, .17, 2.692))
                m.box(COPPER, (0, -.134, 2.606), (2.461, .152, .132))
    if m.near:
        placard(m, (0, 6.301, 2.267), (2.733, .132, .605),
                printwork("Aufnahme", "BITTE   KURKARTE   BEREITHALTEN", ENAMEL, CREAM, True), CEDAR)


def ward(m):
    m.box(mosaic(), (-2.5, 6.6, .012), (18.964, 13.162, .024))
    rubble(m, -9.93, 9.56, -22)
    rubble(m, -7.412, 11.71, 78)
    outside(m)
    interior(m)
    roof = weather("#536455", True)
    for x, y, w, d in ((-2.5, 3.205, 20.239, 7.47), (1.093, 10.267, 13.053, 6.662),
                       (-11.617, 10.267, 2.004, 6.662), (-8.025, 12.62, 5.185, 1.956)):
        panel(m, roof, (x, y, 4.268), (w, d, .264))
    for x in (-12.383, 7.383):
        m.box(ENAMEL, (x, 6.481, 4.373), (.285, 14.032, .536))
    for y in (-.415, 13.446):
        m.box(weather(COPPER, True), (-2.5, y, 4.373), (19.956, .292, .536))
    if m.near:
        for x in (-10.174, -8.628, -6.68):
            m.box(CEDAR, (x, 9.354, 4.18), (.187, 5.184, .232))
        for y in (7.157, 8.137, 9.464, 11.245):
            m.box(OAK, (-10.001, y, 4.302), (2.079, .421, .115), turn=(0, (y-7)*4, 0))
        for y in (-.18, 13.36):
            m.box(CERAMIC, (-2.5, y, 3.994), (19.429, .434, .152))


def tower(m):
    """An oxidised lantern over the porte-cochère, with a four-sided band of louvres."""
    metal = weather(COPPER, True)
    for x in (-2.45, 2.45):
        panel(m, plaster(), (x, -2.984, 1.89), (.474, .469, 3.78))
        m.box(ENAMEL, (x, -2.984, .23), (.659, .672, .444))
        m.box(CERAMIC, (x, -2.984, 3.518), (.739, .779, .315))
        if m.near:
            m.box(metal, (x, -1.638, 3.521), (.311, 3.129, .169))
            beam(m, ENAMEL, (x, 2.591), (x*.611, 3.636), -3.014, .141, .116)
    panel(m, metal, (0, -1.696, 3.777), (6.761, 3.748, .287))
    panel(m, plaster(), (0, -.587, 4.626), (5.162, 5.101, 1.478))
    m.box(ENAMEL, (0, -.587, 5.417), (5.585, 5.504, .227))
    m.disc(CERAMIC, (0, -.495, 6.36), 2.12, 1.721, sides=32)
    m.lathe(metal, (0, -.495, 7.139), [(0, 0), (2.547, 0), (2.51, .171), (2.219, .266),
             (1.997, .983), (1.452, 1.726), (.684, 2.165), (.216, 2.236), (0, 2.244)], 32)
    m.disc(ENAMEL, (0, -.495, 9.79), .078, 1.309, sides=12)
    m.oval(GOLD, (0, -.495, 9.665), (.239, .239, .312), sides=9)
    placard(m, (0, -3.677, 4.327), (6.337, .197, 1.365),
            printwork("Blassquell", "K U R K L I N I K     •     S O L E B Ä D E R", ENAMEL, CERAMIC, True, "italic"), RUST)
    if m.near:
        for i in range(12):
            with m.frame((0, -.495, 0), i*30):
                m.box(ENAMEL, (0, -2.039, 6.346), (.809, .187, 1.253))
                if m.fine:
                    for j in range(5):
                        m.box(COPPER, (0, -2.144, 5.874+j*.237), (.741, .121, .123), turn=(28, 0, 0))
        for x in (-2.49, 2.49):
            m.box(RUST, (x, -3.392, 4.47), (.187, .557, .386))
        placard(m, (-1.978, -.068, 1.67), (1.036, .107, .232),
                printwork("GESCHLOSSEN", "", OXIDE, CERAMIC, True), OXIDE)


models = {"wald_kurklinik": ward, "wald_badehaus": tower}
