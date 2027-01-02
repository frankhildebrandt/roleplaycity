"""Fitted kitchen runs. The sink faces the side window and the oven is below the hob."""

from functools import cache
from math import cos, pi, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from examples.finish import Finish
from finishes import BRASS, CHALK, CLAY, FOG, GOLD, GREEN, INK, LINEN, OAK, ONYX, SAGE, WALNUT, ZINC, oak

STEEL, SILVER, GLASS = "#A4AFB3", "#DFE6E7", "#14191D"
SINK = -.545


def surface(base, variation):
    pixels = base + variation[..., None]*[1, .92, .82]
    return Image.fromarray(pixels.clip(0, 255).astype("uint8"))


@cache
def quartz():
    """Branching mineral veins on one slab, including both waterfall returns."""
    rng = np.random.default_rng(17)
    y, x = np.indices((128, 512))
    wave = x + .93*y + 8*np.sin(.08*y+.055*x) + 2*np.cos(.27*y-.13*x)
    grain = rng.normal(0, 2.4, x.shape)
    shade = grain + 5*np.sin(.061*wave) + 3*np.cos(.15*wave+.07*y)
    for offset in (68, 153, 318, 364, 505):
        vein = wave-offset + grain*.4
        shade -= 34*np.exp(-abs(vein)*.66) + 12*np.exp(-abs(vein-.19*y+8)*.49)
    return surface([226, 218, 202], shade).quantize(48, method=Image.Quantize.MEDIANCUT)


@cache
def veneer():
    """Vertical walnut veneer with cathedral grain and fine open pores."""
    rng = np.random.default_rng(84)
    y, x = np.indices((128, 256))
    wave = x + 1.6*np.sin(x*.13+y*.047) + .55*np.cos(.31*x-.09*y)
    rings = np.hypot((wave+16)%32-16, (y-27-48*np.sin(x//32*4))*.105)
    grain = 11*np.sin(.32*wave) + 6*np.cos(.88*wave) + 7*np.sin(rings*2.7)
    return surface([122, 79, 53], grain + rng.normal(0, 3.5, x.shape)).quantize(64, method=Image.Quantize.MEDIANCUT)


def hob_print(d):
    """Broken induction rings leave room for the power slider at the front."""
    for y in range(288):
        tone = int(10*sin(.009*y)+3*cos(.046*y))
        d.line((0, y, 383, y), (15+tone, 19+tone, 24+tone))
    for x, y, r in ((97, 71, 46), (287, 71, 60), (97, 202, 60), (287, 202, 48)):
        for angle in range(0, 360, 90):
            d.arc((x-r, y-r, x+r, y+r), angle+3, angle+87, "#A6B0B5", 2)
        d.line((x-6, y, x+6, y), STEEL)
        d.line((x, y-6, x, y+6), STEEL)
    d.arc((186, 233, 198, 245), -54, 234, SILVER, 2)
    d.line((192, 230, 192, 238), SILVER, 2)
    for x in range(155, 232, 6):
        d.line((x, 259, x, 264), STEEL, 2)
    d.line((142, 261, 149, 261), SILVER, 2)
    d.line((237, 261, 244, 261), SILVER, 2)
    d.line((240, 258, 240, 265), SILVER, 2)


def oven_print(sheet, d):
    """Tint the racks behind the reflection on the opaque glass."""
    d.rounded_rectangle((13, 304, 243, 430), 14, "#273038", "#505B60", 2)
    d.rounded_rectangle((26, 317, 230, 418), 7, "#161C22")
    for r in (5, 23, 26, 29):
        d.ellipse((128-r, 365-r, 128+r, 365+r), outline="#3B454A")
    for y in (344, 381, 404):
        for x in range(27, 232, 11):
            d.line((x, y, x*1.1-13, y+7), "#444D54")
        d.line((17, y+7, 239, y+7), "#68737A", 2)
    reflection = ImageDraw.Draw(sheet, "RGBA")
    for x, width in ((69, 58), (134, 11), (218, 22)):
        reflection.polygon(((x, 302), (x+width, 302), (x+width-49, 433), (x-49, 433)), (177, 205, 223, 25))
    for x in (34, 222):
        for angle in np.linspace(-2.3, 2.3, 13):
            dx, dy = sin(angle), -cos(angle)
            d.line((x+17*dx, 478+17*dy, x+21*dx, 478+21*dy), SILVER, 2)
    d.rounded_rectangle((91, 464, 165, 491), 3, "#070D10", ZINC)
    d.text((128, 477), "12:08", "#E4FDFB", anchor="mm", font_size=16)
    for x in (73, 183):
        d.ellipse((x-3, 475, x+3, 481), outline=STEEL)


@cache
def appliances():
    """Share one atlas across the hob, oven, temperature display and steel fittings."""
    sheet = Image.new("RGB", (384, 512), GLASS)
    d = ImageDraw.Draw(sheet)
    hob_print(d)
    oven_print(sheet, d)
    rng = np.random.default_rng(6)
    y, x = np.indices((216, 120))
    sheen = np.interp(x, [0, 14, 33, 72, 93, 119], [-41, 12, 42, -18, 19, -36])
    brushed = sheen + rng.normal(0, 3, (216, 1)) + rng.normal(0, 2, x.shape)
    sheet.paste(surface([133, 144, 151], brushed), (264, 296))
    for x, tone in enumerate(np.interp(np.arange(120), [0, 15, 40, 54, 60, 75, 96, 119],
                                       [75, 152, 238, 117, 52, 127, 224, 85])):
        d.line((264+x, 296, 264+x, 310), (int(tone)-5, int(tone), int(tone)+7))
    d.rounded_rectangle((267, 323, 302, 457), 4, "#10171D")
    for y, value in ((350, "4°"), (392, "-18°")):
        d.text((285, y), value, "#C2EBFA", anchor="mm", font_size=14)
        d.line((274, y+14, 296, y+14), ZINC)
    for x in (277, 292):
        d.ellipse((x-5, 426, x+5, 436), outline=STEEL)
    return sheet.quantize(192, method=Image.Quantize.MEDIANCUT)


def kitchen_finishes():
    """Separate steel, chrome and glass even where they share one draw call."""
    steel, chrome, glass = Finish(.32, .91), Finish(.11, 1), Finish(.19)
    sheet = Image.new("RGB", appliances().size, glass.packed)
    sheet.paste(steel.packed, (264, 296, 384, 512))
    sheet.paste(chrome.packed, (264, 296, 384, 311))
    sheet.paste(glass.packed, (266, 322, 304, 459))
    return {appliances: sheet, STEEL: steel, SILVER: chrome, ZINC: Finish(.42, .76),
            BRASS: Finish(.30, .86), GLASS: glass, quartz: Finish(.39, depth=.025),
            veneer: Finish(.61, depth=.10)}


def printed(part, u, v, rect):
    x, y, w, h = rect
    part.uv0[:] = np.column_stack(np.broadcast_arrays(x+w*u, y+h*v))/appliances().size


def steel(part):
    """Wrap a polished highlight around the tubing."""
    nx, ny, nz = part.normals.T
    printed(part, .5 + .34*nx + .05*ny + .34*nz, 0, (266, 303, 115, 0))


def tube(m, path, radius, sides):
    section = profile_circle(radius, sides=m.sides(sides))
    steel(m.put(appliances, gw.sweep(section, path, crease_deg=80)))


def worktop(m, villa):
    """Four coplanar pieces share a continuous UV projection around the sink cutout."""
    for x0, x1, y0, y1 in ((-1.869, SINK-.33, -.367, .367), (SINK+.33, 1.075, -.367, .367),
                           (SINK-.33, SINK+.33, -.367, -.26), (SINK-.33, SINK+.33, .18, .367)):
        part = m.box(quartz if villa else oak, ((x0+x1)/2, (y0+y1)/2, .887), (x1-x0, y1-y0, .058))
        x, y, z = part.positions.T
        part.uv0[:] = np.column_stack(((x+1.91+.45*(z-.9))/3.04, .5-y+.7*(z-.9)))
    m.box(LINEN if villa else OAK, (-.397, .347, .956), (2.944, .036, .08), .004)


def sink(m):
    """Roll the lip over the cutout, then draw the bowl down to the basket strainer."""
    steps = (5, 2, 1)[m.lod]
    rings = [(.36, .25, .053, .916), (.355, .245, .048, .922), (.325, .215, .042, .922),
             (.315, .205, .038, .911), (.298, .188, .048, .767), (.279, .169, .042, .746)]
    if not m.fine:
        rings = [rings[i] for i in (0, 2, 5)]
    points, faces = [], []
    count = 4*(steps+1)
    for w, d, r, z in rings:
        for i, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for j in range(steps+1):
                a = (i+j/steps)*pi/2
                points.append((sx*(w-r)+r*cos(a), sy*(d-r)+r*sin(a), z))
    for i in range(count):
        a = (i+.5)*tau/count
        points.append((.045*cos(a), .062+.045*sin(a), .733))
    for i in range(len(points)-count):
        j = i+1 if (i+1)%count else i+1-count
        faces.extend(((i, j, j+count), (i, j+count, i+count)))
    bowl = m.put(appliances, gw.mesh(points, faces, crease_deg=42, at=(SINK, -.04, 0)))
    x, _, z = bowl.positions.T
    printed(bowl, .5+1.26*(x-SINK), .94-4.8*(z-.733), (307, 315, 74, 193))
    m.disc(ONYX, (SINK, .022, .73), .047, .007, sides=28)
    if m.near:
        m.lathe(SILVER, (SINK, .022, .733), [(.048, 0), (.047, .003), (.035, .003), (.034, 0)], 28)
        m.disc(STEEL, (SINK, .022, .734), .018, .006, sides=16)
        if m.fine:
            for a in range(0, 180, 18):
                m.box(STEEL, (SINK, .022, .735), (.074, .004, .0015), turn=(0, 0, a))


def tap(m):
    """A continuous round swan neck with aerator, swivel collar and side mixer."""
    n = (16, 8, 4)[m.lod]
    path = [(SINK, .236, .916)]
    for i in range(n+1):
        a = i*pi/n
        path.append((SINK, .112+.124*cos(a), 1.191+.124*sin(a)))
    path.append((SINK, -.012, 1.158))
    tube(m, path, .014, 16)
    if not m.near:
        return
    steel(m.lathe(appliances, (SINK, .236, .916), [(0, 0), (.043, 0), (.043, .008), (.032, .012),
                  (.032, .125), (.027, .131), (.019, .131), (.019, .151), (0, .151)], 20))
    steel(m.disc(appliances, (SINK, -.012, 1.157), .019, .043, sides=18))
    m.disc(ONYX, (SINK, -.012, 1.135), .014, .004, sides=14)
    steel(m.disc(appliances, (SINK+.04, .236, 1.002), .024, .053, "+x", 18))
    tube(m, [(SINK+.058, .236, 1.002), (SINK+.058, .199, 1.106)], .008, 12)
    if m.fine:
        m.disc(ZINC, (SINK+.048, .236, 1.002), .0245, .003, "+x", 18)
        m.disc(ZINC, (SINK, .236, 1.05), .02, .003, sides=20)


def pull(m, x, y, z, width, colour=BRASS, vertical=False):
    """Stand the bar off the door on two short posts."""
    if not m.near and not vertical:
        return
    radius = .013 if width > .4 else .009
    if not m.fine:
        size = (.021, .04, width) if vertical else (width, .04, .021)
        m.box(STEEL if colour == appliances else colour, (x, y-.02, z), size)
        return
    bar = m.disc(colour, (x, y-.039, z), radius, width, "+z" if vertical else "+x", 10)
    if colour == appliances:
        steel(bar)
    for sign in (-1, 1):
        offset = sign*(width/2-.022)
        at = (x if vertical else x+offset, y-.019, z+offset if vertical else z)
        m.box(ZINC if colour == appliances else colour, at, (.016, .04, .016))


def cooking(m):
    """Flush ceramic hob, a recessed oven door and two rotary selectors."""
    hob = m.box(appliances, (.49, -.014, .921), (.78, .59, .01), .003)
    x, y, _ = hob.positions.T
    printed(hob, .5+(x-.49)/.78, .5-(y+.014)/.59, (2, 2, 380, 284))
    m.box(GLASS, (.49, -.334, .487), (.776, .046, .73), .008)
    door = m.box(appliances, (.49, -.364, .406), (.755, .018, .542), .006)
    x, _, z = door.positions.T
    printed(door, .5+(x-.49)/.755, .5-(z-.406)/.542, (2, 291, 252, 151))
    panel = m.box(appliances, (.49, -.364, .782), (.755, .018, .135), .004)
    x, _, z = panel.positions.T
    printed(panel, .5+(x-.49)/.755, .5-(z-.782)/.135, (2, 451, 252, 54))
    if m.near:
        pull(m, .49, -.373, .635, .676, appliances)
        for x in (.208, .772):
            steel(m.disc(appliances, (x, -.39, .782), .037, .035, "+y", 24))
            if m.fine:
                m.disc(ONYX, (x, -.408, .782), .031, .003, "+y", 24)
                m.box(SILVER, (x, -.411, .803), (.004, .003, .015))
        for z in (.141, .69, .705, .846):
            m.box(STEEL, (.49, -.374, z), (.753, .006, .006))


def fridge(m, villa):
    """Two separate gasketed doors, a vented toe kick and full-length pulls."""
    m.box(ONYX if villa else GREEN, (1.486, .011, 1.1), (.774, .668, 2.2), .016)
    for z, h in ((.394, .64), (1.45, 1.435)):
        if m.fine:
            m.box(GLASS, (1.486, -.328, z), (.733, .014, h-.011))
        door = m.box(appliances if villa else FOG, (1.486, -.352, z), (.756, .046, h), .016)
        if villa:
            x, _, height = door.positions.T
            printed(door, .5+(x-1.486)/.77, .98-.44*height, (307, 315, 74, 193))
        pull(m, 1.192, -.375, z if z < 1 else 1.274, .43 if z < 1 else .862,
             appliances if villa else BRASS, vertical=True)
    if m.fine:
        for i in range(4):
            m.box(ZINC, (1.486, -.327, .017+i*.013), (.693, .013, .005))
        if not villa:
            for i, colour in enumerate((GOLD, CLAY, SAGE)):
                x, z = 1.417+i*.129, 1.724-i*.113
                m.box(colour, (x, -.378, z), (.086, .006, .104), turn=(0, 17-11*i, 0))
                m.disc(BRASS, (x, -.386, z+.032), .011, .012, "+y", 12)
    if villa and m.near:
        panel = m.box(appliances, (1.486, -.377, 1.687), (.074, .008, .22), .003)
        x, _, z = panel.positions.T
        printed(panel, .5+(x-1.486)/.074, .5-(z-1.687)/.22, (268, 324, 33, 132))


def front(m, x, y, z, w, h, villa):
    """Match the grain across drawers and frame the painted cottage doors."""
    door = m.box(veneer if villa else SAGE, (x, y+.019, z), (w-.008, .038, h-.008), .004)
    if villa:
        u, v, t = door.positions.T
        door.uv0[:] = np.column_stack((.5+.262*u, 1-t-.25*(v-y)))
    elif m.fine and h > .25:
        for sign in (-1, 1):
            m.box("#8DB09C", (x+sign*(w/2-.032), y-.006, z), (.054, .012, h-.012))
            m.box("#8DB09C", (x, y-.006, z+sign*(h/2-.034)), (w-.118, .012, .056))
    pull(m, x, y, z+max(0, h/2-.078), min(.234, w*.53))


def kitchen(m, villa):
    paint = INK if villa else GREEN
    m.solid("base", (-.397, 0, .46), (2.94, .7, .92))
    m.solid("pantry", (1.486, 0, 1.10), (.775, .7, 2.2))
    m.box(ONYX, (-.397, .01, .064), (2.81, .557, .128))
    m.box(paint, (-.397, .012, .406), (2.882, .645, .592))
    for x, w in ((-1.369, .938), (.422, 1.244)):
        m.box(paint, (x, .012, .78), (w, .645, .156))
    m.box(paint, (-.55, -.288, .78), (.70, .045, .156))
    m.box(paint, (-.55, .307, .78), (.70, .055, .156))
    worktop(m, villa)
    sink(m)
    tap(m)
    cooking(m)
    fridge(m, villa)
    drawers = ((.258, .276), (.528, .264), (.756, .192)) if m.near else ((.486, .732),)
    for z, h in drawers:
        front(m, -1.527, -.348, z, .61, h, villa)
    for x, w in ((-1.005, .434), (-.571, .434), (-.127, .454), (.957, .158)):
        front(m, x, -.348, .486, w, .732, villa)
    if not villa:
        m.box(CHALK, (.47, .12, 1.85), (.761, .425, .135), .022)
        m.box(GREEN, (.47, .221, 2.175), (.344, .221, .515))
        if m.near:
            m.box(BRASS, (.47, -.11, 1.837), (.714, .035, .059))
            m.box(ZINC, (.47, .12, 1.78), (.628, .332, .008))
            for i in range(4):
                m.disc(ONYX, (.641+.043*i, -.13, 1.837), .01, .008, "+y", 12)


def island(m):
    """Fold the same quartz pattern over both ends. Timber ribs line the public face."""
    m.solid("island", (0, 0, .46), (2.801, 1.05, .92))
    m.box(ONYX, (0, 0, .06), (2.565, .846, .12))
    m.box(INK, (0, .017, .492), (2.671, .936, .744))
    slab = m.box(quartz, (0, 0, .892), (2.817, 1.091, .056), .007)
    x, y, z = slab.positions.T
    slab.uv0[:] = np.column_stack((.5+x/4.7, .5-y*.8+(z-.92)*.8))
    for side in (-1, 1):
        end = m.box(quartz, (side*1.374, 0, .432), (.066, 1.067, .864), .007)
        x, y, z = end.positions.T
        end.uv0[:] = np.column_stack((.5+(x+side*(.864-z))/4.7, .5-y*.8))
    for i in range(4):
        x = -.996+i*.664
        if m.near:
            for z, h in ((.282, .306), (.56, .25), (.769, .168)):
                front(m, x, -.489, z, .664, h, True)
        else:
            front(m, x, -.489, .491, .664, .724, True)
    m.box(WALNUT, (0, .494, .492), (2.671, .018, .744))
    if m.near:
        for i in range(-15, 16):
            m.box(OAK, (i*.086, .518, .495), (.054, .032, .728), .004)


@cache
def orchard():
    """Freckled skins and a ripening blush for each fruit."""
    rng = np.random.default_rng(16)
    y, x = np.indices((64, 64))
    picture = Image.new("RGB", (192, 128))
    for i, base in enumerate(((163, 37, 26), (154, 166, 62), (190, 53, 35),
                              (205, 151, 59), (139, 169, 41), (188, 54, 22))):
        blush = np.sin(tau*x/63+i+.26*np.sin(.4*y)) + np.cos(.057*y+i)
        skin = base + (blush+.25)[..., None]*[26, 17, 5]
        flecks = rng.normal(0, 3, x.shape) + rng.choice((0, -26, 46), x.shape, p=(.944, .021, .035))
        picture.paste(surface(skin, flecks + .71*y-28), (i%3*64, i//3*64))
    return picture.quantize(192, method=Image.Quantize.MEDIANCUT)


@cache
def pottery():
    rng = np.random.default_rng(91)
    y, x = np.indices((64, 96))
    clay = surface([154, 79, 56], 4*np.sin(y*.95) + rng.normal(0, 6, x.shape))
    draw = ImageDraw.Draw(clay)
    for y, shade, width in ((5, LINEN, 4), (10, LINEN, 1), (12, INK, 2), (48, LINEN, 1)):
        draw.line((0, y, 95, y), shade, width)
    return clay.quantize(64, method=Image.Quantize.MEDIANCUT)


def fruit(m):
    """Tilt the pears away from the crown apple so that the stems clear its skin."""
    profile = [(0, 0), (.088, 0), (.091, .009), (.115, .01), (.198, .049),
               (.223, .103), (.22, .111), (.211, .112), (.154, .045), (0, .027)]
    if not m.fine:
        profile = [profile[i] for i in (0, 1, 5, 7, 9)]
    bowl = m.lathe(pottery, (0, 0, 0), profile, 44)
    bowl.uv0[:, 1] = .98-8.5*bowl.positions[:, 2]
    apple = [(0, -.048), (.024, -.057), (.044, -.05), (.06, -.021), (.067, .015),
             (.061, .041), (.047, .057), (.024, .061), (0, .048)]
    pear = [(0, -.061), (.035, -.055), (.056, -.039), (.059, -.013), (.052, .011),
            (.031, .046), (.023, .074), (.016, .083), (0, .08)]
    for i in range(6):
        a = i*tau/5
        x, y, z = (.112*sin(a), .112*cos(a), .107) if i < 5 else (0, 0, .184)
        long = i in (1, 3)
        tilt = (6, 25, -9, -19, 12, -14)[i]
        profile = pear if long else apple
        if not m.fine:
            profile = profile[::2]
        piece = m.lathe(orchard, (x, y, z), profile, 16, (0, tilt, 0))
        piece.uv0[:] = (.04 + .92*piece.uv0 + (i%3, i//3))/(3, 2)
        if m.fine:
            angle = tilt*pi/180
            height = .08 if long else .048
            root = (x+height*sin(angle), y, z+height*cos(angle))
            tip = (root[0]+.013, y-.004, root[2]+.028)
            m.rail(WALNUT, [(root[0], y, root[2]-.005), tip], .0035, sides=6)
            if i in (0, 3, 5):
                leaf = [(0, 0, 0), (.027, -.015, .006), (.062, 0, -.012),
                        (.033, .013, .005), (.029, 0, .011)]
                faces = [(j, (j+1)%4, 4) for j in range(4)]
                m.put("#57712F", gw.mesh(leaf, faces, at=tip, turn=(0, 0, 37+97*i), two_sided=True))
