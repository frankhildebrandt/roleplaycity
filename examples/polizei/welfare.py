"""Small staff washrooms and the changing-room fixtures."""

from functools import lru_cache

from PIL import Image, ImageDraw

from printshop import MINT, NAVY, SNOW, label


def wc(m):
    """Porcelain fixture with a 47 cm seat and an integrated cistern."""
    m.solid("wc", (0, 0, .445), (.505, .764, .89))
    m.box("cloud", (0, .265, .441), (.48, .234, .882), .047)
    if m.lod == 2:
        m.box("white", (0, -.119, .23), (.454, .52, .46))
        return
    m.lathe("white", (0, -.116, 0), [(.18, .008), (.17, .082), (.136, .208),
                                     (.229, .349), (.238, .425), (.18, .434)], 24)
    m.disc("frost", (0, -.116, .42), .204, .021)
    m.lathe("spruce", (0, -.116, 0), [(.237, .426), (.238, .449), (.221, .47),
                                       (.173, .47), (.168, .431)], 24)
    m.box("white", (0, .264, .874), (.506, .248, .045), .019)
    if not m.lod:
        m.disc("steel", (0, .275, .898), .045, .008)
        m.disc("silver", (0, .275, .905), .032, .01)
        m.box("silver", (0, .137, .452), (.331, .099, .052), .014)


def tap(m):
    m.disc("steel", (0, 0, .076), .026, .152)
    if m.lod == 2:
        return
    m.pipe("silver", [(0, 0, .086), (0, 0, .181), (0, -.143, .181), (0, -.143, .145)],
           .018, bend=.03)
    if not m.lod:
        m.box("silver", (0, .016, .197), (.047, .104, .019), .008)
        m.disc("blue", (.016, -.025, .208), .006, .004, sides=8)


def waschbecken(m):
    m.solid("basin", (0, 0, .447), (.656, .53, .894))
    m.box("spruce", (0, .035, .398), (.563, .447, .773), .037)
    m.box("white", (0, 0, .812), (.656, .53, .164), .043)
    m.oval("steel", (0, -.059, .895), (.258, .169, .014), sides=20)
    with m.frame((0, .188, .894)):
        tap(m)
    if m.lod < 2:
        m.oval("frost", (0, -.059, .902), (.237, .147, .015), sides=20)
        m.box("maple", (0, -.195, .409), (.502, .03, .551), .013)
        if not m.lod:
            m.disc("silver", (0, -.036, .917), .032, .004)
            m.box("brass", (0, -.217, .573), (.237, .033, .027), .007)


@lru_cache
def glass():
    image = Image.new("RGB", (192, 256), "#add1d7")
    d = ImageDraw.Draw(image)
    for x, w in ((43, 13), (66, 42), (189, 26), (229, 8)):
        d.polygon([(x, 0), (x+w, 0), (x+w-128, 256), (x-128, 256)], "#d2e8e4")
    return image


def spiegel(m):
    m.box("oak", (0, -.032, .471), (.723, .064, .942), .025)
    if m.lod < 2:
        m.box("spruce", (0, -.057, .471), (.682, .03, .891), .011)
        m.panel(glass(), (0, -.074, .471), .64, .85)
    if not m.lod:
        m.box("white", (0, -.084, .942), (.622, .146, .063), .025)
        m.box("sun", (0, -.118, .912), (.561, .074, .019), .008)


def papierhalter(m):
    m.box("slate", (0, -.023, .079), (.183, .046, .158), .012)
    m.disc("paper", (0, -.104, .082), .071, .129, "+x")
    if m.lod < 2:
        m.disc("oak", (0, -.104, .082), .024, .158, "+x")
        m.box("cloud", (0, -.175, .058), (.12, .005, .102))
    if not m.lod:
        for x in (-.084, .084):
            m.box("silver", (x, -.082, .082), (.017, .127, .035), .006)


@lru_cache
def washroom():
    image = Image.new("RGB", (384, 208), NAVY)
    d = ImageDraw.Draw(image)
    label(d, (192, 95), "WC", 142)
    d.rectangle((0, 185, 383, 208), MINT)
    return image


def wc_tuer(m):
    m.solid("leaf", (0, 0, 1.21), (1.216, .10, 2.42))
    m.box("spruce", (0, 0, 1.217), (1.216, .10, 2.397), .022)
    m.box("sage", (0, 0, 1.232), (1.043, .115, 2.135), .022)
    if m.lod == 2:
        return
    m.box("steel", (0, 0, .174), (1.106, .126, .175))
    for face in (-1, 1):
        m.panel(washroom(), (0, .062*face, 1.684), .389, .213, (0, 0, 90+90*face))
        m.box("brass", (-.484, .087*face, 1.118), (.043, .052, .364), .016)
        if not m.lod:
            for z in (.958, 1.278):
                m.disc("gold", (-.484, .071*face, z), .037, .058, "+y", 12)
            m.disc("navy", (-.387, .058*face, 1.117), .052, .033, "+y")
            m.disc("silver", (-.387, .077*face, 1.117), .036, .012, "+y")


def umkleidebank(m):
    m.solid("bench", (0, 0, .235), (1.948, .52, .47))
    if m.lod == 2:
        m.box("oak", (0, 0, .412), (1.947, .52, .112))
        m.box("spruce", (0, 0, .184), (1.436, .283, .368))
        return
    for i in range(-1, 2):
        m.box("maple", (0, i*.178, .437), (1.947, .161, .066), .014)
    for x in (-.726, .726):
        m.box("spruce", (x, 0, .218), (.071, .429, .385), .012)
        m.box("ink", (x, 0, .032), (.149, .472, .064), .017)
        if not m.lod:
            for y in (-.18, 0, .18):
                m.disc("brass", (x, y, .47), .013, .004, sides=8)
    m.box("navy", (0, 0, .29), (1.52, .051, .059))
