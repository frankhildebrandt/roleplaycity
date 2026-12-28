"""A scalloped garden fence and two promenade benches with a common seat height."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.mode.salon.forms import Display
from examples.tontechnik.finishes import front, label, mount

from .finishes import BRASS, CREAM, IRON, NAVY, OAK, TEAL, WHITE, ZINC, wood


def fence(m):
    """The two slim end posts meet in pairs when modules are repeated every 2.4 m."""
    m.solid("fence", (0, 0, .396), (2.394, .103, .792))
    for x in (-1.162, 1.162):
        shoe = .096 if m.near else 0
        m.box(wood(WHITE, 2, True), (x, 0, .426+shoe/2), (.069, .103, .852-shoe), .005)
        if m.near:
            m.box(WHITE, (x, 0, .846), (.074, .121, .035), .004)
            base = [(-.037, -.057), (.037, -.057), (.037, .057), (-.037, .057)]
            tip = [(-.014, -.023), (.014, -.023), (.014, .023), (-.014, .023)]
            m.put(WHITE, gw.loft([base, tip], .037, at=(x, 0, .8635)))
            m.box("#DFE3DC", (x, 0, .056), (.074, .11, .112), .004)
    for z in (.183, .607):
        m.box(wood("#DFE3DC"), (0, .012, z), (2.256, .044, .079), .004)
    for i in range(-7, 8):
        x = i*.149
        top = .762 + .074*(i/7)**2
        if not m.near:
            m.box(WHITE, (x, -.026, (top+.042)/2), (.102, .032, top-.042))
            continue
        tip = [(-.05, top-.061), (-.016, top-.006), (0, top), (.016, top-.006), (.05, top-.061)]
        outline = [(-.05, .042), (.05, .042), *reversed(tip if m.fine else tip[::2])]
        m.put(wood(WHITE, i%3, True), gw.loft([outline], .033, axis="-y", at=(x, -.01, 0)))
        if m.fine:
            for z in (.183, .607):
                m.disc(ZINC, (x, -.044, z), .005, .004, "+y", 8)


@cache
def dedication(white):
    ink, ground = (CREAM, NAVY) if white else (TEAL, "#E4BC77")
    image = Image.new("RGB", (352, 72), ground)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 347, 67), 10, outline=ink, width=2)
    for x in (16, 335):
        d.ellipse((x-3, 32, x+3, 38), ink)
    d.polygon(((38, 40), (58, 16), (58, 40)), ink)
    d.polygon(((62, 22), (75, 40), (62, 40)), ink)
    d.polygon(((34, 44), (81, 44), (72, 53), (45, 53)), ink)
    label(d, 197, 36, "LINDENHOLM", 32, ink)
    return image


def backrest(m, white):
    back = Display(m.lod)
    w = 1.756 if white else 1.88
    if white:
        back.box(wood(WHITE), (0, 0, .061), (w, .037, .069), .006)
        for i in range(-7, 8):
            x = i*.113
            back.box(wood(WHITE, i%3, True), (x, .003, .202), (.074, .032, .224), .005)
        back.box(wood(NAVY), (0, 0, .368), (w, .046, .124), .009)
        back.box(WHITE, (0, 0, .435), (w+.003, .052, .017), .006)
    else:
        for i in range(3):
            back.box(wood((OAK, "#C7894C", "#BD7644")[i], i), (0, 0, .093+i*.137),
                     (w, .044, .113), .008)
    plaque = back.box(BRASS, (0, -.024, .367), (.338, .012, .069), .004)
    front(back, plaque, dedication(white))
    if m.fine:
        for x in (-.805, .805):
            for z in (.061, .368) if white else (.093, .23, .367):
                back.disc(BRASS, (x, -.023, z), .009, .008, "+y", 10)
    mount(m, back, (0, .193, .51), tilt=-12)


def wood_frame(m, side):
    x = side*.895
    for y in (-.224, .198):
        m.box(wood(WHITE, 2, True), (x, y, .331), (.078, .079, .66), .006)
        m.box(NAVY, (x, y, .035), (.085, .086, .07), .005)
    m.box(wood(WHITE), (x, -.013, .675), (.133, .586, .052), .01)
    m.box(wood(WHITE), (x, 0, .161), (.064, .374, .069), .005)
    m.box(wood(WHITE, 3, True), (x, .246, .783), (.082, .076, .364), .006, (-12, 0, 0))
    if m.fine:
        for y in (-.224, .198):
            for z in (.161, .414):
                m.disc(BRASS, (x+side*.04, y, z), .01, .01, "+x", 10)


def iron_frame(m, side):
    x = side*.805
    for s in (-1, 1):
        m.rail(TEAL, [(x, s*.24, .025), (x, s*.157, .205),
                      (x, s*.201, .394)], .03, .099)
        m.box(IRON, (x, s*.241, .019), (.123, .127, .038), .008)
        if m.fine:
            for t in (-1, 1):
                m.disc(BRASS, (x+t*.046, s*.241, .042), .009, .009, sides=6)
    m.rail(TEAL, [(x, -.092, .391), (x, .21, .399), (x, .316, .913)], .027, .063)
    u = side*.934
    m.rail(TEAL, [(x, -.19, .40), (u, -.21, .40), (u, -.25, .671), (u, .227, .674),
                  (u, .235, .416), (x, .213, .408)], .022, .058)
    m.box(wood(OAK), (u, -.014, .69), (.072, .469, .037), .011)
    if m.fine:
        for t in (-1, 1):
            path = []
            for i in range(18):
                a, r = tau*1.35*i/17, .093-.069*i/17
                path.append((u, t*(.119+r*cos(a)), .562+r*sin(a)))
            m.rail(TEAL, path, .009, sides=6)
            m.disc(BRASS, path[-1], .016, .025, "+x", 10)


def bench(m, white=False):
    m.solid("bench", (0, .004, .462), (1.91, .582, .924))
    paint = WHITE if white else OAK
    frame = NAVY if white else TEAL
    if not m.near:
        m.box(paint, (0, -.041, .448), (1.838, .492, .064))
        m.box(paint, (0, .231, .712), (1.842, .053, .39), turn=(-12, 0, 0))
        if white:
            m.box(NAVY, (0, .27, .863), (1.85, .061, .121), turn=(-12, 0, 0))
        for x in (-.817, .817):
            m.box(frame, (x, .223, .49), (.075, .076, .202))
            for y in (-.21, .21):
                m.box(frame, (x, y, .218), (.086, .084, .436))
        return
    backrest(m, white)
    for side in (-1, 1):
        (wood_frame if white else iron_frame)(m, side)
        m.box(frame, (side*.802, -.036, .399), (.136, .509, .073), .006)
    m.box(frame, (0, .128, .368), (1.605, .071, .078), .006)
    for i in range(5):
        y = -.244+i*.101
        finish = WHITE if white else (OAK, "#BF8048", "#AF6C3D")[i%3]
        m.box(wood(finish, i%3), (0, y, .457), (1.713 if white else 1.794, .092, .046), .007)
        if m.fine:
            for x in (-.802, .802):
                m.disc(BRASS, (x, y, .481), .008, .005, sides=8)
