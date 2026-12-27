"""A raised sectional steel shutter, complete with drum, guides, controls and tell-tale lights."""

from functools import lru_cache

from PIL import Image, ImageDraw

from grafik import text


@lru_cache
def chevrons():
    image = Image.new("RGB", (96, 192), "#ffba32")
    d = ImageDraw.Draw(image)
    for y in range(-192, 384, 192):
        d.polygon(((0, y), (96, y+96), (96, y+192), (0, y+96)), "#26373e")
    return image


@lru_cache
def receiving():
    image = Image.new("RGB", (1024, 144), "#144148")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 163, 143), "#ffbd40")
    text(d, 81, 72, "01", 100, "#143642")
    text(d, 590, 72, "ANLIEFERUNG", 88, width=742)
    return image


def guide(m, s):
    x = s*3.124
    m.box("navy", (x, .186, 2.661), (.216, .501, 5.322))
    m.box("gold", (x, .182, .81), (.232, .532, 1.62))
    if m.lod == 2:
        return
    for y, yaw in ((-.091, 0), (.456, 180)):
        m.panel("warnung", (x, y, .825), .232, 1.566, (0, 0, yaw), repeat=(1, 3.47))
        m.box("silver", (x, y, 3.229), (.119, .038, 3.207))
    m.box("graphite", (x, .434, 5.32), (.212, .652, .839))
    if m.lod == 0:
        m.box("ink", (s*3.408, .356, 1.246), (.261, .183, .513), .025)
        for i, paint in enumerate(("poppy", "gold", "turquoise")):
            m.disc(paint, (s*3.408, .463, 1.105+.14*i), .048, .052, "+y", 12)
        m.box("navy", (s*3.443, -.042, 3.814), (.362, .136, .717))
        for z, paint in ((3.66, "lime"), (3.97, "wine")):
            m.disc("black", (s*3.443, -.131, z), .138, .093, "-y", 14)
            m.disc(paint, (s*3.443, -.186, z), .115, .022, "-y", 14)


def rolltor(m):
    """The 6 m opening starts at the outer edge. All lifting gear sits inside the store."""
    m.images.update(warnung=chevrons(), tor=receiving())
    for s in (-1, 1):
        guide(m, s)
    m.box("silver", (0, -.015, 4.928), (6.012, .094, .536))
    m.box("rubber", (0, -.025, 4.666), (6.01, .138, .071))
    m.box("navy", (0, -.021, 5.539), (6.53, .163, .798))
    m.panel("tor", (0, -.118, 5.541), 5.224, .73)
    if m.lod == 2:
        return
    m.disc("slate", (0, .56, 5.326), .398, 6.051, "+x", 20)
    m.box("steel", (0, .4, 4.952), (6.016, .141, .582))
    m.box("gold", (0, .385, 4.687), (6.019, .223, .065))
    if m.lod == 0:
        for j in range(6):
            for y in (-.069, .478):
                m.box("slate", (0, y, 4.744+j*.069), (6.002, .025, .019))
        for x in (-2.62, -1.32, 0, 1.32, 2.62):
            m.disc("silver", (x, .562, 5.326), .42, .103, "+x", 20)
