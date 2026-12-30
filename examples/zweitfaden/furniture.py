"""Refitted shop furniture, with clear worktops for independently placed merchandise."""

import greenware as gw
from greenware.geom import profile_rounded_rect
from PIL import Image, ImageDraw

from identity import badge, text
from materials import CORAL, FIR, GOLD, HONEY, INK, IVORY, JADE, MINT, OAK, PAPER, WALNUT, WINE, boards
from textiles import rug, shade, swatch


def door(m):
    """Keep both recessed pulls inside the 22 cm pocket in the divider."""
    m.solid("panel", (0, 0, 1.214), (1.32, .088, 2.428))
    m.box(FIR, (0, 0, 1.214), (1.32, .088, 2.428))
    for face in (0, 180):
        with m.frame((0, 0, 0), face):
            m.box(HONEY, (0, -.048, 1.214), (1.168, .011, 2.27))
            if not m.near:
                continue
            for i in range(-4, 5):
                m.box(OAK if i % 2 else HONEY, (i*.126, -.055, 1.214), (.121, .012, 2.234))
            m.box(INK, (0, -.064, 1.214), (1.172, .017, .121))
            x = -.513 if not face else .513
            m.box(GOLD, (x, -.077, 1.103), (.098, .021, .44), .009)
            m.box(INK, (x, -.09, 1.103), (.061, .008, .387))
            if m.fine:
                m.disc(GOLD, (0, -.066, 1.74), .153, .017, "+y", 24)
                m.panel(badge(), (0, -.077, 1.74), .289, .289, circle=True)
                m.box(GOLD, (0, -.064, .14), (1.16, .014, .072))


def counter(m):
    """The drawer front faces the till queue. The rear knee space faces the stockroom."""
    m.box(FIR, (0, -.284, .494), (3.18, .211, .866))
    m.box(INK, (0, -.283, .065), (3.185, .241, .13))
    m.slab(WALNUT, (0, 0, .978), (3.39, .923, .112), .086)
    m.solid("till", (0, 0, .517), (3.37, .912, 1.034))
    for s in (-1, 1):
        m.box(FIR, (s*1.516, 0, .461), (.148, .78, .922))
        m.box(OAK, (s*1.202, .095, .469), (.482, .544, .912))
    if not m.near:
        return
    m.box(GOLD, (0, -.46, .971), (3.195, .012, .038))
    art = Image.new("RGB", (432, 132), INK)
    text(ImageDraw.Draw(art), 216, 66, "K A S S E", 64, IVORY)
    m.framed(GOLD, (0, -.427, .52), (1.158, .078, .371), art, (1.103, .325), .009)
    for s in (-1, 1):
        for i in range(3):
            z = .248+i*.267
            m.box((JADE, MINT, CORAL)[(i+s) % 3], (s*1.072, -.411, z), (.844, .054, .236), .012)
            m.box(GOLD, (s*1.072, -.456, z), (.214, .059, .038), .012)
            if m.fine:
                m.box(WALNUT, (s*1.2, .38, z), (.438, .048, .23), .01)
                m.disc(GOLD, (s*1.2, .422, z), .034, .047, "+y", 12)


def worktop(m, colour, at, size, radius):
    """Run the reclaimed boards along the long axis, including the rounded corners."""
    m.slab(colour, at, size, radius)
    if m.fine:
        grain = boards().transpose(Image.Transpose.ROTATE_90).resize((256, 128))
        m.top(m.parts[-1][1], grain)


def table(m):
    worktop(m, OAK, (0, 0, .787), (2.43, 1.24, .106), .132)
    m.solid("table", (0, 0, .42), (2.4, 1.21, .84))
    for s in (-1, 1):
        for t in (-1, 1):
            at = (.995*s, .415*t, 0)
            if m.near:
                m.lathe(FIR, at, [(.091, 0), (.091, .065), (.068, .111), (.047, .383),
                        (.11, .511), (.11, .56), (.067, .619), (.112, .73), (.111, .74)], 16 if m.fine else 12)
            else:
                m.box(FIR, (*at[:2], .37), (.14, .14, .74))
        if m.near:
            m.box(FIR, (0, s*.446, .683), (2.01, .083, .108))
            m.box(GOLD, (0, s*.496, .701), (2.09, .022, .017))
    if m.fine:
        for s in (-1, 1):
            m.box(GOLD, (0, .617*s, .787), (2.114, .012, .014), .004)


def podium(m):
    m.box(FIR, (0, 0, .192), (4.72, 1.124, .384))
    worktop(m, HONEY, (0, 0, .418), (4.81, 1.188, .076), .083)
    m.solid("podium", (0, 0, .228), (4.81, 1.188, .456))
    if m.near:
        for i in range(-4, 5):
            m.box(INK, (i*.513, .567, .203), (.465, .016, .237))
            if m.fine:
                m.box(JADE, (i*.513, .583, .203), (.423, .019, .193), .008)
                m.disc(GOLD, (i*.513, .606, .201), .026, .035, "+y", 16)


def runner(m):
    m.box(WINE, (0, 0, .003), (2.31, 4.12, .006))
    if m.near:
        m.panel(rug(), (0, 0, .007), 2.308, 4.118, (-90, 0, 0))
    if m.fine:
        for s in (-1, 1):
            for i in range(-22, 23):
                m.panel(PAPER, (i*.051, s*2.087, .004), .028, .057, (-90, 0, 0))


def knit_fold(m, colour):
    """Wrap ribbing over the curved fold and keep the patterned top for the visible chest."""
    rib = Image.new("RGB", (128, 32), colour)
    d = ImageDraw.Draw(rib)
    for x in range(0, 128, 4):
        d.line((x, 0, x, 32), shade(colour, .8))
        d.line((x+1, 0, x+1, 32), shade(colour, 1.09))
    d.line((0, 11, 128, 11), shade(colour, .67), 2)
    d.line((0, 20, 128, 20), shade(colour, .67), 2)
    fold = profile_rounded_rect(.375, .085, .036, corner_steps=3)
    cloth = m.put(rib, gw.loft([fold], .442, axis="+x", at=(-.221, 0, .0425), crease_deg=50))
    cloth.uv0[:] = (cloth.positions[:, (0, 2)] + (.221, 0)) / (.442, .085)
    m.top(cloth, swatch("strick", colour))


def stack(m):
    for i, colour in enumerate((FIR, CORAL, PAPER, WINE)):
        with m.frame(((i % 3-1)*.025, 0, i*.085), 3*i-7):
            if m.fine:
                knit_fold(m, colour)
            else:
                m.box(colour, (0, 0, .0425), (.442, .375, .085))
            if m.near:
                m.box(IVORY, (.113, -.19, .042), (.046, .009, .024))
                if m.fine:
                    m.panel(INK, (.113, -.195, .042), .03, .007)
    if m.near:
        with m.frame((.079, 0, .349), -13):
            m.box(WINE, (0, 0, 0), (.176, .302, .027), .012)
            if m.fine:
                m.box(CORAL, (0, -.118, .003), (.174, .061, .031), .009)
                for x in range(-6, 7):
                    m.panel(IVORY, (.012*x, -.118, .019), .004, .041, (-90, 0, 0))
    if m.fine:
        for i in range(8):
            m.box(PAPER, (-.164+i*.018, -.146, .342), (.011, .005, .006))
