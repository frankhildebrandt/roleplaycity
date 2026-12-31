"""Casework and hardware share one small atlas. Screen and channel artwork keep their own UVs."""

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from examples.finish import Finish, dress, normals
from examples.gaengeviertel.surfaces import grain
from examples.restaurant.export import palette, source, swatch_maps
from objects.glb import Source
from objects.output import Output

from .finishes import BLACK, BLUE, BRASS, GOLD, IVORY, MINT, RUBBER, SILVER, SLATE, STEEL

BACK, CASE = (0, 0, 192, 288), (192, 0, 368, 288)
PLATE, CONE = (368, 0, 512, 144), (376, 200, 456, 280)
BOARD, RAIL, PAD = (0, 288, 512, 384), (0, 384, 512, 416), (0, 416, 512, 464)
HARDWARE = {
    STEEL: Finish(.4, .71), SILVER: Finish(.33, .85), BRASS: Finish(.36, .8),
    BLACK: Finish(.61), SLATE: Finish(.52, .22), BLUE: Finish(.52), MINT: Finish(.29),
    RUBBER: Finish(.91), IVORY: Finish(.51),
}


def pixels(data):
    return Image.fromarray(np.rint(data).clip(0, 255).astype("uint8"))


def screw(rgb, height, finish, x, y):
    """Seat the head in a dark countersink and turn its slot off the axes."""
    box = x-4, y-4, x+4, y+4
    head = Image.new("RGBA", (36, 36))
    draw = ImageDraw.Draw(head)
    draw.ellipse((0, 0, 35, 35), "#636769", "#0E1115", 5)
    angle = 6 if x < 96 or x > 440 else -6
    draw.line((7, 18+angle, 28, 18-angle), "#13171B", 6)
    head = head.resize((9, 9), Image.Resampling.LANCZOS)
    rgb.paste(head, (x-4, y-4), head)
    height.ellipse(box, 150, 39)
    finish.ellipse(box, HARDWARE[STEEL].packed, (147, 205, 0))


def fittings(rgb, orm, relief):
    """Rebate the removable back. Keep the port and amplifier visible after their geometry drops out."""
    ink, finish, bump = map(ImageDraw.Draw, (rgb, orm, relief))
    for pen, dark, light in ((ink, "#13191F", "#474C50"), (bump, 30, 147)):
        pen.rounded_rectangle((24, 24, 167, 263), 9, outline=light)
        pen.rounded_rectangle((25, 25, 166, 262), 8, outline=dark, width=2)
    finish.rounded_rectangle((25, 25, 166, 262), 8, outline=(171, 210, 0), width=2)
    for xs, ys in (((35, 156), (35, 252)), ((383, 496), (16, 127))):
        for x in xs:
            for y in ys:
                screw(rgb, bump, finish, x, y)
    ink.ellipse((62, 58, 129, 125), "#0C1116", SLATE, 6)
    ink.rounded_rectangle((51, 168, 140, 248), 4, "#424C54", BLACK, 2)
    for x in (74, 117):
        ink.ellipse((x-9, 188, x+9, 206), RUBBER, STEEL, 4)
    for x in (407, 473):
        ink.ellipse((x-19, 36, x+19, 74), "#191F25", "#858A87", 2)
    ink.rounded_rectangle((394, 88, 444, 116), 4, "#11151B", "#919491", 2)
    bump.rounded_rectangle((394, 88, 444, 116), 4, 43)
    finish.rounded_rectangle((396, 90, 442, 114), 3, (142, 189, 0))
    for x, y in ((407, 104), (419, 98), (431, 104)):
        ink.rectangle((x-1, y-4, x+1, y+4), "#B1A58A")
        finish.rectangle((x-1, y-4, x+1, y+4), HARDWARE[BRASS].packed)
    ink.rounded_rectangle((462, 87, 484, 116), 3, "#2B2F32", RUBBER, 3)
    finish.rounded_rectangle((462, 87, 484, 116), 3, HARDWARE[BLACK].packed, (163, 205, 0), 3)
    ink.line((466, 91, 480, 91), "#989D9C", 2)
    bump.rectangle((466, 91, 480, 112), 189)


def finishes(large, colours):
    """Keep paint stipple, edge rub and brushed lines independent of the direction of light."""
    rgb = Image.new("RGB", (512, 464), BLACK)
    orm = Image.new("RGB", rgb.size, Finish(.7).packed)
    relief = Image.new("L", rgb.size, 128)
    rng = np.random.default_rng(411)
    paper, points = palette(colours)
    origin = (376, 152)
    assert len(points) <= 24, "Leave the lower palette rows for the speaker cone"
    rgb.paste(paper, origin)
    hardware, = swatch_maps(colours, HARDWARE)
    orm.paste(hardware, origin)
    swatches = {paint: origin+np.array(uv)*paper.size for paint, uv in points.items()}

    def patch(rect, colour, finish, tone, height, polish=0):
        base = np.array(ImageColor.getrgb(colour))
        rgb.paste(pixels(base+tone[..., None]), rect)
        relief.paste(pixels(128+height), rect)
        values = np.broadcast_to(finish.packed, (*tone.shape, 3)).copy()
        values[:, :, 1] -= np.rint(polish).astype(int)
        orm.paste(pixels(values), rect)

    for rect in (BACK, CASE, PAD):
        a, b, u, v = rect
        y, x = np.indices((v-b, u-a))
        edge = np.minimum.reduce((x, y, u-a-1-x, v-b-1-y))
        grit = rng.normal(size=x.shape)
        rub = np.exp(-abs(edge-6)/3)*np.clip(grain(rng, x.shape, 8)+.4*grit, 0, 1)
        tone = 2*np.rint(1.6*grit + .86*grain(rng, x.shape, 4) + .58*grain(rng, x.shape, 16))
        pad = rect == PAD
        patch(rect, "#1C2228" if pad else "#2B323A", Finish(.86 if pad else .69),
              tone + 15*rub, 23*grit - 18*rub, 30*rub)

    y, x = np.indices((80, 80))
    radius = np.hypot(x-39.5, y-39.5)/34
    pulp = 3*rng.normal(size=x.shape) + 2*np.cos(66*radius)
    shadow = np.clip(np.maximum(radius-.68, .41-radius)*11, 0, 1)
    patch(CONE, GOLD if large else IVORY, Finish(.87), pulp-26*shadow, pulp*3)
    rubber = (radius < .31) | (radius > .79)
    rgb.paste(ImageColor.getrgb(RUBBER), CONE, pixels(255*rubber))

    for rect, colour, finish in ((BOARD, "#824E35" if large else BLUE, Finish(.51)),
                                 (RAIL, "#CC905D" if large else SILVER, Finish(.43) if large else HARDWARE[SILVER]),
                                 (PLATE, "#525D65", HARDWARE[STEEL])):
        a, b, u, v = rect
        y, x = np.indices((v-b, u-a))
        if large and rect != PLATE:
            line = y + 2.4*np.sin(.018*x+.052*y) + .58*np.sin(.071*x-.12*y)
            tone = 7*np.sin(.56*line)+4*np.sin(1.29*line)-12*np.maximum(0, np.cos(2.6*line))**6
        else:
            tone = 2*np.sin(2.24*y+.013*x)+1.4*np.sin(1.32*y-.032*x)
        patch(rect, colour, finish, tone, tone*1.6, tone)
    fittings(rgb, orm, relief)
    return rgb, orm, relief, swatches


def desk_source(levels, large):
    """Keep the original single hardware batch, with half-size finish and tangent maps."""
    colours = dict.fromkeys(p for m in levels for p, _ in m.parts if isinstance(p, str))
    rgb, orm, relief, swatches = finishes(large, colours)

    def skin():
        return rgb

    for m in levels:
        for i, (paint, part) in enumerate(m.parts):
            if isinstance(paint, str):
                uv = swatches[paint]
            elif isinstance(paint, tuple):
                a, b, u, v = paint
                uv = (a+6, b+6) + part.uv0*(u-a-12, v-b-12)
            else:
                continue
            part.uv0[:] = uv/rgb.size
            m.parts[i] = skin, part
    raw, out = Source(source(levels)), Output()
    out.doc, out.data = raw.doc, bytearray(raw.binary)
    index = out.doc["meshes"][0]["primitives"][0]["material"]
    size = rgb.width//2, rgb.height//2
    slopes = normals(relief.resize(size, Image.Resampling.BOX), Finish(.7, depth=1.1))
    dress(out, out.doc["materials"][index], orm.resize(size, Image.Resampling.BOX), slopes)
    return out.encode()
