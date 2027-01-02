"""Retail fixtures. Only the large samples wall and raised stage block movement."""

from math import cos, radians, sin

from grafik import header, labels, offer
from kueste import brochure
from oberflaechen import wheel_tracks
from raeder import rim


def fahrzeugpodest(m):
    m.slab("navy", (0, 0, .066), (2.782, 5.178, .132), .461)
    m.slab("cream", (0, 0, .157), (2.899, 5.312, .046), .513)
    m.solid("stufe", (0, 0, .09), (2.788, 5.154, .18))
    if m.lod < 2:
        m.slab("lagoon", (0, 0, .092), (2.863, 5.25, .088), .47)
        m.slab("gold", (0, 0, .105), (2.887, 5.287, .031), .479)
        m.slab("mist", (0, 0, .18), (2.648, 5.06, .005), .43)
    if not m.lod:
        m.images["spur"] = wheel_tracks()
        m.panel("spur", (0, 0, .184), 2.13, 4.322, (-90, 0, 0))
        for s in (-1, 1):
            m.box("turquoise", (s*1.221, 0, .184), (.026, 4.051, .002))
            m.box("petrol", (s*1.171, 0, .184), (.019, 4.048, .002))
            for i in range(-2, 3):
                m.panel("white", (s*1.435, i*.734, .103), .405, .034, turn=(0, 0, 90*s))


def preisaufsteller(m, artwork=offer):
    m.slab("navy", (0, 0, .029), (.401, .374, .058), .068)
    m.box("petrol", (0, 0, .5), (.114, .088, .938), .014)
    z, a = 1.126, radians(29)
    m.slab("navy", (0, 0, z), (.469, .591, .058), .036, turn=(61, 0, 0))
    if m.lod < 2:
        m.images["preis"] = artwork()
        m.panel("preis", (0, -.041*cos(a), z+.041*sin(a)), .429, .55, turn=(-29, 0, 0))
    if not m.lod:
        m.slab("gold", (0, 0, .065), (.356, .316, .015), .051)
        m.box("gold", (0, -.048, .454), (.033, .018, .704))
        m.box("slate", (0, .026, .932), (.18, .155, .157), .032)
        m.disc("silver", (0, .026, .932), .038, .197, "+x", 20)


def prospekt(m, artwork=brochure):
    m.box("cream", (0, 0, .145), (.201, .027, .29), .002)
    if m.lod == 0:
        m.box("navy", (-.098, 0, .145), (.011, .031, .282), .003)
        for y in (-.009, -.003, .005, .01):
            m.box("stone", (.1, y, .145), (.002, .001, .281))
    if m.lod < 2:
        m.images["titel"] = artwork()
        m.panel("titel", (0, -.018, .145), .201, .29)


def prospektstaender(m, title="PROSPEKTE"):
    m.slab("navy", (0, 0, .037), (.632, .406, .074), .062)
    m.box("petrol", (0, .015, .909), (.528, .069, 1.693), .017)
    if m.lod == 2:
        return
    m.images["titel"] = header(title)
    m.box("navy", (0, -.026, 1.654), (.538, .032, .151))
    m.panel("titel", (0, -.054, 1.659), .512, .085)
    for z in (.506, .861, 1.216):
        m.box("cream", (0, -.068, z-.012), (.493, .129, .024))
        m.box("oak", (0, -.129, z+.029), (.495, .022, .081), .005)
        if not m.lod:
            for s in (-1, 1):
                m.box("gold", (.239*s, -.07, z+.051), (.016, .118, .124))
            m.box("gold", (0, -.131, z+.079), (.492, .021, .016))
    if not m.lod:
        for s in (-1, 1):
            m.box("ash", (s*.276, .007, .897), (.033, .096, 1.649), .008)
        m.box("gold", (0, -.032, .266), (.044, .034, .256))


def felgendisplay(m, title="FELGEN", names=("Mole", "Sund", "Deich")):
    m.solid("gestell", (0, 0, 1.004), (2.20, .484, 2.008))
    m.box("navy", (0, .09, 1.04), (2.175, .124, 1.923), .055)
    m.slab("petrol", (0, 0, .101), (2.256, .546, .202), .061)
    if m.lod < 2:
        m.images["titel"] = header(title)
        m.panel("titel", (0, .007, 1.74), 1.457, .243)
        m.box("ash", (0, -.01, .507), (2.131, .131, .486), .014)
        for s in (-1, 1):
            m.box("turquoise", (s*1.055, -.003, 1.108), (.038, .064, 1.667))
    if not m.lod:
        m.images["typen"] = labels(names)
    for j, (spokes, finish) in enumerate(((5, "chrome"), (9, "gold"), (6, "steel"))):
        x = (j-1)*.674
        if m.lod < 2:
            m.disc("slate", (x, -.054, 1.202), .216, .168, "-y", 24)
            m.box(finish, (x, -.033, .864), (.383, .133, .107), .011)
        rim(m, (x, -.151 if m.lod < 2 else .021, 1.202), spokes=spokes, paint=finish)
        if not m.lod:
            m.panel("typen", (x, -.108, .864), .35, .0875, row=(j, 3))
            m.box("cedar", (x, -.083, .49), (.625, .033, .343), .012)
            m.box("gold", (x, -.124, .569), (.243, .066, .023))
    if not m.lod:
        m.box("gold", (0, .043, 1.993), (2.057, .144, .06))
