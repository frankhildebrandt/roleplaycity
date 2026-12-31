"""Freestanding reception desk with a lower shelf. Accessories have their own pivots."""

from PIL import Image, ImageDraw

from grafik import CREAM, GOLD, INK, SEA, header, text
from oberflaechen import cladding, worktop


def verkaufstheke(m):
    """Include the oak veneer's thickness in the simplified shelf at every distance."""
    m.solid("tresen", (-.573, 0, .54), (2.718, .869, 1.08))
    m.solid("ablage", (1.344, 0, .402), (1.128, .795, .804))
    if m.lod == 2:
        m.box("oak", (-.58, 0, .51), (2.729, .826, 1.02))
        m.box("cream", (-.58, 0, 1.047), (2.812, .941, .066))
        m.box("petrol", (1.351, 0, .403), (1.133, .78, .806))
        return
    m.slab("navy", (-.58, 0, .076), (2.616, .766, .152), .117)
    m.slab("ash", (-.58, 0, .573), (2.69, .805, .886), .114)
    m.slab("gold", (-.58, 0, .988), (2.713, .841, .048), .133)
    m.slab("white", (-.58, 0, 1.044), (2.793, .959, .072), .126, bevel=.006)
    m.box("petrol", (1.294, .179, .396), (1.097, .152, .722))
    m.box("navy", (1.812, -.015, .373), (.145, .716, .746), .019)
    m.slab("ash", (1.377, 0, .760 if m.lod else .758), (1.226, .839, .092), .088, bevel=.005)
    m.images["empfang"] = header("EMPFANG")
    m.box("navy", (-.58, -.438, .601), (1.918, .066, .378), .022)
    m.panel("empfang", (-.58, -.486, .601), 1.881, .3135)
    if m.lod == 0:
        worktop(m)
        m.images["leisten"] = cladding()
        m.panel("leisten", (-.58, -.414, .594), 2.46, .736, repeat=(4, 1))
        m.panel("eiche", (1.375, 0, .806), 1.101, .715, (-90, 0, 0))
        m.slab("petrol", (-.58, 0, .174), (2.708, .829, .103), .117)
        for x in (-1.391, -.58, .231):
            for z in (.341, .592, .84):
                m.box("cedar", (x, .414, z), (.795, .031, .236), .012)
                m.box("oak", (x, .434, z), (.766, .019, .218))
                m.box("gold", (x, .456, z+.052), (.261, .039, .026), .006)
        for x in (-1.624, .464):
            m.disc("gold", (x, -.425, .594), .036, .054, "-y", 12)


def schedule():
    """A weekly planner shared by the offices, shops and service counters."""
    image = Image.new("RGB", (480, 270), "#deebe9")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 479, 43), INK)
    text(d, 88, 21, "Wochenplan", 24)
    for i, day in enumerate(("Mo", "Di", "Mi", "Do", "Fr", "Sa")):
        x = i*78+7
        text(d, x+37, 62, day, 19, INK)
        for j in range(5):
            y = 81+j*37
            d.rectangle((x, y, x+73, y+32), CREAM)
            if (i*3+j*2) % 7 < 3:
                d.rounded_rectangle((x+1, y+1, x+72, y+31), 4, (SEA, GOLD, "#dd6944")[(i+j)%3])
                text(d, x+37, y+16, f"{8+j*2:02}:00", 16, INK if (i+j)%3 == 1 else CREAM)
    return image


def keys():
    image = Image.new("RGB", (416, 128), "#3b4a57")
    d = ImageDraw.Draw(image)
    for i, row in enumerate(("1234567890ß", "QWERTZUIOPÜ", "ASDFGHJKLÖÄ", "YXCVBNM,.-")):
        for j, key in enumerate(row):
            x, y = 5+i*10+32*j, 2+i*25
            d.rounded_rectangle((x, y, x+28, y+21), 3, "#536a75")
            text(d, x+14, y+11, key, 13)
    d.rounded_rectangle((381, 27, 412, 73), 3, GOLD)
    d.rounded_rectangle((92, 102, 310, 124), 3, "#536a75")
    return image


def terminal(m):
    m.slab("ink", (0, 0, .017), (.359, .216, .034), .039)
    m.box("slate", (0, 0, .139), (.068, .059, .233), .012)
    m.box("navy", (0, 0, .309), (.546, .053, .337), .021)
    if m.lod < 2:
        m.box("glass", (0, .03, .31), (.509, .012, .289))
        m.box("foam", (-.025, -.029, .329), (.119, .009, .019))
        m.box("gold", (.025, -.029, .289), (.119, .009, .019))
        m.box("graphite", (0, .248, .012), (.428, .146, .024), .009)
    if not m.lod:
        for s in (-1, 1):
            for i in range(7):
                m.panel("ink", (s*(.113+i*.018), -.0275, .398), .007, .046)
        m.disc("turquoise", (.231, .027, .154), .005, .005, "+y", 10)
        m.images["woche"] = schedule()
        m.images["tasten"] = keys()
        m.panel("woche", (0, .037, .31), .494, .278, (0, 0, 180))
        m.panel("tasten", (0, .248, .025), .406, .126, (-90, 0, 180))


def schluessel(m):
    m.slab("navy", (0, 0, .012), (.264, .167, .024), .036)
    if m.lod == 2:
        return
    m.slab("oak", (0, 0, .021), (.241, .14, .011), .031)
    m.slab("ink", (-.043, 0, .037), (.097, .056, .021), .025)
    m.box("silver", (.047, 0, .033), (.106, .016, .009))
    if not m.lod:
        m.ring("gold", (-.091, 0, .039), .023, .019, sides=28)
        for x in (-.058, -.033):
            m.box("chrome", (x, 0, .048), (.014, .029, .004), .001)
        for x in (.067, .076, .092):
            m.box("silver", (x, .01, .033), (.007, .01, .009))
