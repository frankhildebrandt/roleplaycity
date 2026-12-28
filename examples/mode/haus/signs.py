"""Street signs use the midpoint of the lower back edge as the mounting point."""

from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from examples.cladding import open_box
from examples.glow import sign
from finishes import BRASS, BRONZE, FUND, HAVN, INK, MILK, SEIDE, WIND
from lettering import atelier, outdoor, tailoring, text, thrift


def enamel(m):
    """An oversized salvaged button sewn onto a cream garment tag."""
    n = m.sides(18)
    rim = [(-2.805 + 0.412*cos(pi*i/n), 0.602 + 0.412*sin(pi*i/n)) for i in range(-n, n+1)]
    tip, edge = (-3.54, 0.576), rim[n][0]
    lower = [tip, (-2.85, 0), (edge, 0)] + rim[n::-1]
    upper = [tip] + rim[:n-1:-1] + [(edge, 1.21), (-2.85, 1.21)]
    for outline in (lower, upper):
        m.put(FUND.trim, gw.loft([outline], 0.114, axis="-y"))
    m.put(FUND.dark, gw.loft([rim[:-1]], 0.1385, axis="-y"))
    x, width = (edge + 3.33)/2, 3.33 - edge
    window = (width - 0.178, 1.058)
    m.put(FUND.trim, open_box((width, 0.114, 1.21), at=(x, -0.057, 0.605), window=(width - 0.118, 1.087)))
    m.put(MILK, open_box((width - 0.118, 0.023, 1.087), "+y", at=(x, -0.1255, 0.605), window=window))
    m.panel(sign(thrift), (x, -0.137, 0.605), *window)
    if m.near:
        m.disc(FUND.accent, (-2.805, -0.139, 0.602), 0.355, 0.014, "+y", 32)
        for i in (-1, 1):
            for j in (-1, 1):
                m.disc(FUND.dark, (-2.805 + 0.119 * i, -0.146, 0.602 + 0.119 * j), 0.049, 0.012, "+y", 12)
            if m.fine:
                m.box(MILK, (-2.805, -0.154, 0.602), (0.34, 0.011, 0.033), turn=(0, i * 45, 0))


def fascia(m, design):
    if design == FUND:
        enamel(m)
        return
    w, h, art = {WIND: (7.824, 1.282, outdoor), SEIDE: (7.738, 1.314, tailoring),
                 HAVN: (5.856, 1.769, atelier)}[design]
    window = (w - 0.31, h - 0.214)
    m.put(design.dark, open_box((w, 0.128, h), at=(0, -0.064, h / 2), window=window))
    m.panel(sign(art), (0, -0.128, h / 2), *window)
    if not m.near:
        return
    for side in (-1, 1):
        m.box(design.accent, (0, -0.132, h / 2 + side * (h / 2 - 0.047)), (w - 0.073, 0.026, 0.035))
        if design == WIND:
            m.box(design.trim, (side * (w / 2 - 0.078), -0.116, h / 2), (0.122, 0.08, h - 0.147))
            if m.fine:
                for z in (0.182, h - 0.182):
                    m.disc(design.dark, (side * (w / 2 - 0.078), -0.15, z), 0.034, 0.016, "+y", 10)
        elif design == SEIDE:
            m.box(BRASS, (side * (w / 2 - 0.048), -0.13, h / 2), (0.035, 0.026, h - 0.12))
            if m.fine:
                for z in (0.103, h - 0.103):
                    m.box(BRASS, (side * (w / 2 - 0.103), -0.14, z), (0.116, 0.026, 0.116), turn=(0, 45, 0))
        elif m.fine:
            m.box(BRONZE, (side * 2.98, -0.031, h / 2), (0.065, 0.056, h))


LABELS = {
    "kunden": "KUNDEN-WC", "team": "PERSONAL-WC", "buero": "BÜRO",
    **{f"kabine_{i}": f"UMKLEIDE  0{i}" for i in range(1, 4)},
}


def inscription(key):
    img = Image.new("RGB", (576, 120), INK)
    draw = ImageDraw.Draw(img)
    text(draw, (330, 60), LABELS[key], "sans", 54, MILK, 441)
    if key.startswith("kabine"):
        draw.arc((47, 21, 71, 45), 180, 453, BRASS, 6)
        draw.line([(58, 42), (58, 55), (19, 84), (97, 84), (58, 55)], BRASS, 6, "curve")
    elif key == "buero":
        draw.rounded_rectangle((19, 42, 97, 93), 7, outline=BRASS, width=6)
        draw.line([(42, 42), (42, 28), (74, 28), (74, 42)], BRASS, 6)
        draw.line((19, 62, 97, 62), BRASS, 6)
        draw.rectangle((52, 57, 64, 71), BRASS)
    else:
        for x in (38, 77):
            draw.ellipse((x - 8, 20, x + 8, 36), BRASS)
            draw.line((x, 42, x, 94), BRASS, 9)
            draw.line((x - 13, 69, x - 10, 47, x + 10, 47, x + 13, 69), BRASS, 5)
        draw.polygon([(76, 43), (61, 76), (92, 76)], BRASS)
    return img


def plaque(m, artwork):
    window = (1.661, 0.346)
    m.put(INK, open_box((1.744, 0.042, 0.368), at=(0, -0.021, 0.184), window=window))
    m.panel(artwork, (0, -0.042, 0.184), *window)
    if m.near:
        for z in (0.009, 0.359):
            m.box(BRASS, (0, -0.04825, z), (1.73, 0.0125, 0.018))
    if m.fine:
        for x in (-0.853, 0.853):
            m.disc(BRASS, (x, -0.043, 0.184), 0.014, 0.014, "+y", 8)
