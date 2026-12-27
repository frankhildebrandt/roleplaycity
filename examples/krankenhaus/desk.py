"""Freestanding reception counter with a low writing surface and a staff worktop."""

from math import pi


def empfang(m):
    m.collision("Counter", (0, 0, .408), (4.11, .911, .816))
    m.collision("Top", (-.464, -.208, .951), (3.18, .472, .269))
    if m.lod == 2:
        m.box("petrol", (0, 0, .392), (4.17, .85, .784))
        m.box("birch", (-.46, -.28, .914), (3.22, .45, .338))
        return
    m.box("marine", (0, -.289, .38), (3.99, .195, .76))
    for x in (-1.84, 1.84):
        m.box("petrol", (x, 0, .379), (.325, .753, .744))
    if m.lod:
        m.box("birch", (0, -.386, .418), (4.06, .09, .676))
        m.box("chalk", (0, 0, .761), (4.18, .95, .09))
        m.box("petrol", (-.46, -.28, .91), (3.21, .415, .213))
        m.box("chalk", (-.46, -.28, 1.049), (3.25, .48, .068))
        return
    m.rounded("marine", (0, -.244, .119), (4.06, .369, .164), .114)
    m.rounded("darkwood", (0, -.237, .418), (4.10, .401, .579), .134)
    for i in range(-23, 24):
        m.box("birch" if i % 4 else "lightoak", (i * .081, -.442, .423), (.054, .041, .582))
    m.rounded("brass", (0, -.237, .129), (4.12, .43, .047), .126)
    m.rounded("snow", (0, 0, .764), (4.219, .972, .082), .148, .017)
    m.rounded("petrol", (-.46, -.243, .913), (3.198, .419, .218), .109, .032)
    m.rounded("brass", (-.46, -.261, 1.011), (3.231, .435, .038), .117)
    m.rounded("esche", (-.46, -.245, 1.053), (3.298, .481, .06), .124, .012)
    m.rounded("petrol", (0, -.477, .429), (1.862, .067, .533), .105, .018, True)
    for x in (-1.84, 1.84):
        for i in range(3):
            m.box("foam", (x, .389, .202 + i * .203), (.285, .03, .182))
            m.box("marine", (x, .413, .232 + i * .203), (.126, .025, .02))


def bildschirm(m):
    if m.lod == 2:
        m.box("ink", (0, 0, .293), (.563, .067, .372))
        m.box("gunmetal", (0, 0, .071), (.091, .065, .142))
        return
    m.box("gunmetal", (0, .051, .114), (.063, .056, .223))
    m.box("steel", (0, .019, .011), (.246, .182, .022))
    if m.lod:
        m.box("ink", (0, 0, .311), (.582, .056, .35))
        m.box("foam", (0, -.03, .311), (.536, .019, .308))
    else:
        m.rounded("ink", (0, 0, .311), (.583, .056, .351), .023, .008, True)
        m.print("anmeldung", (0, -.029, .314), .551, .31)
        m.rounded("gunmetal", (0, .029, .298), (.363, .033, .254), .026, .009, True)
        m.disc("aqua", (.25, -.03, .144), .0045, .006, 8, 1)
        for i in range(-7, 8):
            m.box("ink", (.02 * i, .046, .386), (.006, .004, .031))
        m.rod("black", (.105, .043, .193), (.078, .094, .023), .006)


def tastatur(m):
    m.box("gunmetal", (0, 0, .012), (.405, .147, .024))
    if m.lod == 2:
        return
    for j in range(4):
        y = -.045 + .03 * j
        if not m.lod and j:
            for i in range(-7, 8):
                m.box("ice" if i != 7 else "aqua", (i * .025, y, .026), (.022, .024, .012))
        else:
            m.box("ice", (0, y, .026), (.36 if j else .28, .021, .012))


def klingel(m):
    n = (20, 10, 6)[m.lod]
    m.disc("marine", (0, 0, .014), .064, .028, n)
    if m.lod:
        m.rod("gold", (0, 0, .021), (0, 0, .087), .056, n, .028)
        return
    for z, r, h, top, colour in ((.023, .058, .012, .062, "brass"), (.035, .06, .027, .049, "gold"),
                                   (.062, .049, .016, .027, "sun"), (.078, .027, .005, .012, "honey")):
        m.rod(colour, (0, 0, z), (0, 0, z + h), r, n, top)
    m.disc("marine", (0, 0, .088), .006, .027, 8)
    m.disc("gold", (0, 0, .102), .017, .009, 12)


def aufnahmemappe(m):
    """One folder with a blank intake form and a clip, stackable at a 34 mm pitch."""
    depth = .032 if m.lod == 2 else .026
    m.box("coral", (0, 0, depth / 2), (.246, .329, depth))
    if m.lod == 2:
        return
    m.box("linen", (.005, 0, .015), (.24, .33, .021))
    m.box("salmon", (0, 0, .029), (.247, .332, .006))
    m.box("gold", (.065, .172, .028), (.07, .023, .004))
    if not m.lod:
        m.box("petrol", (-.111, 0, .031), (.015, .331, .004))
        m.print("aufnahme", (.007, 0, .033), .196, .282, pitch=-pi / 2)
        m.box("steel", (-.085, .11, .034), (.012, .051, .003))


def klemmbrett(m):
    m.box("petrol", (0, 0, .008), (.243, .341, .016))
    if m.lod == 2:
        return
    m.box("snow", (0, -.006, .019), (.211, .294, .008))
    if not m.lod:
        m.box("steel", (0, .131, .028), (.102, .042, .014))
        m.box("marine", (-.038, .081, .024), (.093, .015, .002))
        for i in range(8):
            m.box("zinc", (0, .047 - i * .021, .024), (.169, .003, .002))
        m.rod("gold", (.086, -.124, .030), (.086, .004, .030), .006)
        m.rod("marine", (.086, .004, .030), (.086, .021, .030), .005, 8, .001)
