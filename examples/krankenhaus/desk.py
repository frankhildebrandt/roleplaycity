"""Freestanding reception counter with a low writing surface and a staff worktop."""

from math import pi

from lathe import revolve


def empfang(m):
    m.finishes = {"lack": "beschlag", "ablage": "politur"}
    m.smooth_rounds = True
    m.collision("Counter", (0, 0, .408), (4.11, .911, .816))
    m.collision("Top", (-.464, -.208, .951), (3.18, .472, .269))
    if m.lod == 2:
        m.box("petrol", (0, -.0185, .4025), (4.17, .987, .805))
        m.box("birch", (-.46, -.245, .944), (3.22, .481, .278))
        return
    m.box("marine", (0, -.289, .38), (3.99, .195, .76))
    for x in (-1.84, 1.84):
        m.box("petrol", (x, 0, .379), (.325, .753, .744))
    if m.lod:
        m.box("birch", (0, -.386, .418), (4.06, .09, .676))
        m.box("petrol", (0, -.471, .429), (1.862, .082, .533))
        m.box("chalk", (0, 0, .76), (4.18, .95, .09))
        m.box("petrol", (-.46, -.28, .91), (3.21, .415, .213))
        m.box("birch", (-.46, -.28, 1.049), (3.25, .48, .068))
        return
    m.rounded("marine", (0, -.244, .119), (4.06, .369, .164), .114)
    m.rounded("darkwood", (0, -.237, .418), (4.10, .401, .579), .134)
    for i in range(-23, 24):
        m.box("ablage" if i % 4 else "lightoak", (i * .081, -.442, .423), (.054, .041, .582))
    m.rounded("brass", (0, -.237, .129), (4.12, .43, .047), .126)
    m.rounded("snow", (0, 0, .764), (4.219, .972, .082), .148, .017)
    m.rounded("petrol", (-.46, -.243, .913), (3.198, .419, .218), .109, .032)
    m.rounded("brass", (-.46, -.261, 1.011), (3.231, .435, .038), .117)
    m.rounded("ablage", (-.46, -.245, 1.053), (3.298, .481, .06), .124, .012, artwork="ablage")
    m.rounded("petrol", (0, -.477, .429), (1.862, .07, .533), .105, .018, True)
    for x in (-1.84, 1.84):
        for i in range(3):
            m.box("foam", (x, .389, .202 + i * .203), (.285, .03, .182))
            m.box("marine", (x, .413, .232 + i * .203), (.126, .025, .02))


def bildschirm(m, artwork="anmeldung"):
    m.smooth_rounds = True
    if m.lod == 2:
        m.box("ink", (0, 0, .293), (.563, .067, .372))
        m.box("gunmetal", (0, 0, .071), (.091, .065, .142))
        return
    m.box("gunmetal", (0, .051, .114), (.063, .056, .223))
    if m.lod:
        m.box("steel", (0, .019, .011), (.246, .182, .022))
        m.box("ink", (0, 0, .311), (.582, .056, .35))
        m.box("foam", (0, -.03, .311), (.536, .019, .308))
    else:
        m.rounded("edelstahl", (0, .019, .011), (.246, .182, .022), .035, .006)
        m.rounded("ink", (0, 0, .311), (.583, .056, .351), .023, .008, True)
        m.print(artwork, (0, -.029, .314), .551, .31)
        m.rounded("gunmetal", (0, .029, .298), (.363, .033, .254), .026, .009, True)
        m.disc("aqua", (.25, -.03, .144), .0045, .006, 8, 1)
        for i in range(-7, 8):
            m.box("ink", (.02 * i, .046, .386), (.006, .004, .031))
        m.rod("black", (.105, .043, .193), (.078, .094, .023), .006)


def tastatur(m, artwork="tasten"):
    m.smooth_rounds = True
    if not m.lod:
        m.rounded("gunmetal", (0, 0, .012), (.405, .147, .024), .017, .005)
        m.rounded("rubber", (0, 0, .026), (.389, .133, .011), .008, .003)
        m.print(artwork, (0, 0, .032), .376, .124, pitch=-pi / 2)
        return
    m.box("gunmetal", (0, 0, .012), (.405, .147, .024))
    if m.lod == 2:
        return
    for j in range(4):
        y = -.045 + .03 * j
        m.box("ice", (0, y, .026), (.36 if j else .28, .021, .012))


def klingel(m):
    """Seat the rolled skirt above a coved enamel foot, with a separate sprung plunger."""
    m.finishes = {"glocke": "messing"}
    if m.lod == 2:
        revolve(m, "glocke", [(0, 63, 115), (26, 58, 76), (83, 22, 30)], 7)
        return
    if m.lod == 1:
        revolve(m, "glocke", [(0, 64, 115), (17, 63, 94), (53, 47, 55), (77, 10, 29)], 8)
        revolve(m, "glocke", [(76, 7, 23), (107, 16, 6)], 4)
        return
    revolve(m, "glocke", [(0, 57, 125), (2.5, 59, 120), (4, 64, 116), (11, 64, 107),
                          (15, 60, 102), (15.8, 54, 97), (19, 52, 94)], 16)
    revolve(m, "glocke", [(18.8, 48, 89), (22, 50, 84), (23.5, 56, 80), (27, 56.5, 75),
                          (43, 53.6, 63), (57.5, 46, 52), (70, 33, 40), (77, 18, 33),
                          (78.6, 8.3, 27)], 20)
    revolve(m, "glocke", [(78, 4.2, 24), (93, 4.2, 20), (96.5, 14.4, 16), (99, 17.4, 12),
                          (104.5, 16.9, 8), (107, 12.5, 4)], 12)


def aufnahmemappe(m, artwork="aufnahme"):
    """One folder with a blank intake form and a clip, stackable at a 34 mm pitch."""
    m.smooth_rounds = True
    depth = .032 if m.lod == 2 else .026
    m.box("coral", (0, 0, depth / 2), (.246, .329, depth))
    if m.lod == 2:
        return
    m.box("linen", (.005, 0, .015), (.24, .33, .021))
    if m.lod:
        m.box("salmon", (0, 0, .029), (.247, .332, .006))
    else:
        m.rounded("salmon", (0, 0, .029), (.247, .332, .006), .011, .0015)
    m.box("gold", (.065, .172, .027), (.07, .023, .004))
    if not m.lod:
        m.box("petrol", (-.111, 0, .031), (.015, .331, .004))
        m.print(artwork, (.007, 0, .033), .196, .282, pitch=-pi / 2)
        m.box("steel", (-.099, .11, .0325), (.012, .051, .002))


def klemmbrett(m, artwork="kurve"):
    m.smooth_rounds = True
    if m.lod:
        m.box("petrol", (0, 0, .008), (.243, .341, .016))
    else:
        m.rounded("petrol", (0, 0, .008), (.243, .341, .016), .014, .004)
    if m.lod == 2:
        return
    m.box("snow", (0, -.006, .019), (.211, .294, .008))
    if not m.lod:
        m.print(artwork, (0, -.006, .0235), .204, .288, pitch=-pi / 2)
        m.rounded("steel", (0, .131, .028), (.102, .042, .014), .01, .003)
        for x in (-.036, .036):
            m.disc("gunmetal", (x, .136, .035), .0045, .003, 8)
        m.rod("gold", (.086, -.124, .030), (.086, .004, .030), .006)
        m.rod("marine", (.086, .004, .030), (.086, .021, .030), .005, 8, .001)
