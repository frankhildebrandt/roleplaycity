"""A sculpted measuring form on a brass tabletop stand, with waistcoat and tape."""

from cloth import fabric
from houses import ATELIER, COAL, CREAM, GOLD, LEATHER


def bust(m):
    m.lathe(LEATHER, (0, 0, 0), [(.201, 0), (.201, .028), (.156, .046), (.072, .057), (.041, .083)])
    m.disc(GOLD, (0, 0, .134), .032, .177)
    m.drape("#d7b583", [(.168, .18, .119), (.353, .142, .107), (.628, .211, .131),
                         (.744, .229, .119), (.824, .077, .076), (.901, .069, .067)], 20)
    m.disc(ATELIER.panel, (0, 0, .903), .079, .032, sides=28 if m.fine else 20)
    if not m.near:
        return
    m.drape(fabric("anzug", "#594454"), [(.19, .192, .126), (.373, .161, .119),
            (.632, .216, .138), (.745, .238, .129), (.819, .103, .096)], 32 if m.fine else 24)
    m.oval(GOLD, (0, 0, .949), (.044, .044, .045), sides=12)
    for side in (-1, 1):
        m.rail(CREAM, [(side*.05, .067, .848), (side*.108, -.03, .834),
                       (side*.117, -.126, .717), (side*.093, -.149, .302)], .013, sides=6)
        if m.fine:
            for i in range(12):
                m.box(COAL, (side*(.095+i*.0018), -.161+i*.0018, .332+i*.031), (.019, .008, .005))


def bench(m, shop):
    """Keep the left half clear for the separately placed tailor's form."""
    m.box(shop.ink, (.39, 0, .009), (1.14, .837, .018), .006)
    if not m.near:
        return
    for i in range(5):
        m.box(shop.cloth[i+1], (.156+i*.036, .081-i*.03, .026+i*.009),
              (.399, .384, .009), turn=(0, 0, 9*i-24))
    for i, colour in enumerate((CREAM, GOLD, "#853e47", COAL)):
        x = .41 + i*.143
        m.disc(LEATHER, (x, .235, .116), .044, .191, sides=10)
        m.disc(colour, (x, .235, .113), .057, .144, sides=20 if m.fine else 12)
        if m.fine:
            for z in (.037, .189):
                m.disc(LEATHER, (x, .235, z), .062, .009, sides=12)
    if m.fine:
        for s in (-1, 1):
            m.box("#adc1bb", (.683, -.095+s*.038, .034), (.297, .029, .023), turn=(0, 0, -s*12))
            m.panel(GOLD, (.511, -.095+s*.063, .052), .107, .087, (-90, 0, 0), circle=True)
            m.panel(shop.ink, (.511, -.095+s*.063, .054), .069, .051, (-90, 0, 0), circle=True)
        m.disc(GOLD, (.802, -.095, .045), .021, .017, sides=10)
