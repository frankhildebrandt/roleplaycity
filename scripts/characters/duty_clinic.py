"""Clinical tunics and coats with a private pulse motif and clipped service badges."""

from duty_badges import back, bars, pulse
from duty_cloth import Cloth, INK, STEEL, WHITE, shade

FABRICS = [
    ("#83d6d3", "#146876", "#f0ffff"),
    ("#087f83", "#064858", "#a4f6dd"),
    ("#244879", "#132d54", "#69e1de"),
    ("#e7eeed", "#097875", "#c4fff2"),
    ("#f6f2ec", "#53416b", "#fcd495"),
]


def card(c, x, y, role, count, trim, thread):
    """The clip, enamel fascia and rank marks stay on the same panel."""
    c.panel(x-54, y+3, 108, 76, INK, 6)
    c.panel(x-54, y, 108, 76, WHITE, 5, STEEL, 2)
    c.panel(x-51, y+3, 102, 27, trim, 3)
    c.label(x, y+17, 83, 17, "KLINIK")
    c.label(x, y+42, 98, 12, role, INK)
    for i in range(count):
        c.panel(x-9*count+i*18+2, y+54, 14, 14, trim, 1)
    c.panel(x-11, y-24, 22, 27, INK, 3, STEEL)
    c.snap(x, y-14, thread, 4)


def pocket(c, x, y, base, trim, piping):
    c.panel(x-56, y, 112, 134, shade(base, .95), 6, shade(base, .69), 1.2)
    c.panel(x-52, y+4, 104, 126, None, 4, shade(base, 1.09))
    c.panel(x-56, y, 112, 17, trim)
    if piping:
        c.panel(x-55, y+11, 110, 5, piping)
    c.seam(x-50, y+21, 100, base)


def scrub(c, rank, title, base, trim, thread):
    """Contrast the second rank's yoke and the third rank's piped seams and pockets."""
    piping = thread if rank == 3 else None
    if rank == 2:
        c.panel(1024, 0, 387, 180, trim)
        for x, depth in ((256, 128), (768, 174)):
            c.panel(x-251, 0, 502, depth, trim)
            c.seam(x-245, depth, 490, trim)
    c.polygon([(170, 45), (342, 45), (256, 200)], shade(trim, .75))
    c.line([(171, 45), (256, 200), (342, 45)], trim, 22)
    c.line([(169, 50), (256, 209), (344, 50)], thread, 3)
    c.line([(256, 201), (342, 45)], shade(trim, 1.28), 16)
    c.line([(256, 191), (338, 42)], thread, 2)
    for x in (256, 768):
        for sign in (-1, 1):
            line = [(x+sign*181, 250), (x+sign*128, 415), (x+sign*153, 640)]
            if piping:
                c.line(line, piping, 12)
            c.line(line, trim, 7)
        c.seam(x-210, 649, 420, base)
    for x, y in ((181, 461), (331, 461), (339, 235)):
        pocket(c, x, y, base, trim, piping)
    for i, color in enumerate((INK, "#df833a", WHITE)):
        x = 349+12*i
        c.panel(x, 202+i*6, 9, 33-i*6, color, 3, INK)
        c.panel(x+3, 216+i*4, 3, 34-i*4, STEEL, 1)
    logo = trim if rank == 1 else WHITE
    pulse(c, 339, 294, logo)
    c.label(339, 332, 78, 17, "KLINIK", logo)
    card(c, 175, 206, title, rank, trim, thread)
    c.panel(1024, 351, 512, 60, trim)
    for i in range(rank):
        c.panel(1024, 336-i*13, 512, 8, thread)
    pulse(c, 1280, 291, logo)


def coat(c, rank, title, base, trim, thread):
    c.panel(1418, 0, 118, 178, trim)
    c.panel(1320, 0, 90, 177, shade(base, .91))
    for sign in (-1, 1):
        x = 256 + sign*114
        for y in (278, 509):
            c.panel(x-65, y, 130, 48, shade(base, .93), 5, shade(base, .68))
            c.panel(x-65, y+34, 130, 10, trim)
            c.snap(x, y+20, STEEL)
    card(c, 145, 342, title, rank, trim, thread)
    c.panel(339, 202, 90, 63, trim, 6, STEEL)
    pulse(c, 384, 221, thread)
    c.label(384, 246, 78, 16, "KLINIK")
    c.panel(1234, 285, 92, 163, trim, 18, thread, 3)
    pulse(c, 1280, 323, thread)
    c.label(1280, 356, 77, 16, "KLINIK")
    bars(c, 1280, 379, rank, thread)
    c.panel(1024, 666, 512, 90, trim)
    for i in range(rank):
        c.panel(1024, 653-i*12, 512, 6, trim)
    for i, color in enumerate((INK, STEEL, thread)):
        c.panel(10+64*i, 721, 60, 46, color)


def clinic(rank, title):
    base, trim, thread = FABRICS[rank-1]
    c = Cloth(base)
    if rank <= 3:
        scrub(c, rank, title, base, trim, thread)
    else:
        coat(c, rank, title, base, trim, thread)
    back(c, "KLINIK", title, rank, thread, trim, trim if rank in (1, 4, 5) else thread)
    c.save(5+rank)
