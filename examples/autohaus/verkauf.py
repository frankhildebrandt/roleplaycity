"""Freestanding reception desk with a lower shelf. Accessories have their own pivots."""

from grafik import header
from oberflaechen import cladding, oak


def verkaufstheke(m):
    m.solid("tresen", (-.573, 0, .54), (2.718, .869, 1.08))
    m.solid("ablage", (1.344, 0, .402), (1.128, .795, .804))
    if m.lod == 2:
        m.box("oak", (-.58, 0, .51), (2.729, .826, 1.02))
        m.box("cream", (-.58, 0, 1.047), (2.812, .941, .066))
        m.box("petrol", (1.346, 0, .399), (1.143, .78, .798))
        return
    m.slab("navy", (-.58, 0, .076), (2.616, .766, .152), .117)
    m.slab("ash", (-.58, 0, .573), (2.69, .805, .886), .114)
    m.slab("gold", (-.58, 0, .988), (2.713, .841, .048), .133)
    m.slab("white", (-.58, 0, 1.044), (2.793, .959, .072), .126)
    m.box("petrol", (1.294, .179, .396), (1.097, .152, .722))
    m.box("navy", (1.812, -.015, .373), (.145, .716, .746), .019)
    m.slab("ash", (1.377, 0, .758), (1.226, .839, .092), .088)
    m.images["empfang"] = header("EMPFANG")
    m.box("navy", (-.58, -.438, .601), (1.918, .066, .378), .022)
    m.panel("empfang", (-.58, -.486, .601), 1.881, .3135)
    if m.lod == 0:
        m.images["eiche"] = oak()
        m.images["leisten"] = cladding()
        m.panel("leisten", (-.58, -.414, .594), 2.46, .736, repeat=(4, 1))
        m.panel("eiche", (1.375, 0, .806), 1.101, .715, (-90, 0, 0))
        m.slab("petrol", (-.58, 0, .174), (2.708, .829, .103), .117)
        for x in (-1.391, -.58, .231):
            for z in (.341, .592, .84):
                m.box("cedar", (x, .414, z), (.795, .031, .236), .012)
                m.box("oak", (x, .434, z), (.766, .019, .218))
                m.box("gold", (x, .456, z+.052), (.261, .039, .026))
        for x in (-1.624, .464):
            m.disc("gold", (x, -.425, .594), .036, .054, "-y", 12)


def terminal(m):
    m.slab("ink", (0, 0, .017), (.359, .216, .034), .039)
    m.box("slate", (0, 0, .139), (.068, .059, .233))
    m.box("navy", (0, 0, .309), (.546, .053, .337), .021)
    if m.lod < 2:
        m.box("glass", (0, .03, .31), (.509, .012, .289))
        m.box("foam", (-.025, -.029, .329), (.119, .009, .019))
        m.box("gold", (.025, -.029, .289), (.119, .009, .019))
        m.box("graphite", (0, .248, .012), (.428, .146, .024), .009)
    if not m.lod:
        for i in range(4):
            for j in range(12):
                m.panel("slate" if j != 11 else "gold", ((j-5.5)*.032, .205+i*.03, .026),
                        .028, .023, turn=(-90, 0, 0))
        m.box("mist", (.091, .037, .29), (.277, .006, .195))
        for i, width in enumerate((.174, .128, .218, .139)):
            m.box("navy", (.206-width/2, .041, .344-i*.039), (width, .004, .011))
        for i, paint in enumerate(("coral", "gold", "turquoise")):
            m.box(paint, (-.149, .037, .396-.082*i), (.123, .009, .051))


def schluessel(m):
    m.slab("navy", (0, 0, .012), (.264, .167, .024), .036)
    if m.lod == 2:
        return
    m.slab("oak", (0, 0, .021), (.241, .14, .011), .031)
    m.slab("ink", (-.043, 0, .037), (.097, .056, .021), .025)
    m.box("silver", (.047, 0, .033), (.106, .016, .009))
    if not m.lod:
        m.ring("gold", (-.091, 0, .039), .023, .019, sides=18)
        for x in (-.058, -.033):
            m.box("chrome", (x, 0, .048), (.014, .029, .004))
        for x in (.067, .076, .092):
            m.box("silver", (x, .01, .033), (.007, .01, .009))
