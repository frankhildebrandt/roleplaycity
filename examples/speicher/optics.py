"""Coated studio cans, machined aluminium and four lightly luminous optical filters."""

import numpy as np
from PIL import Image, ImageDraw

from examples.glow import Glow
from examples.studio_props import Sheet, pixels

FILTERS = ((255, 120, 85), (137, 219, 245), (255, 199, 104), (102, 206, 209))


def gels():
    """Mould broad Fresnel prisms into tinted glass, retaining a generous mip gutter."""
    glass = Image.new("RGB", (320, 320))
    y, x = (np.indices((160, 160)) - 79.5)/72
    radius = np.hypot(x, y)
    angle = np.arctan2(y, x)
    prism = (radius*7.7+.55*radius**2) % 1
    flute = np.sin(34*angle+radius)*np.sin(3*np.pi*radius)
    light = .975-.31*radius**2+.064*(prism-.5)+.028*flute
    light -= .068*np.exp(-((prism-.11)/.11)**2)
    light += .12*np.exp(-((radius-.897)/.023)**2)
    light += (.064*np.cos(4*angle)+.033*np.sin(13*angle))*radius
    light *= 1-.46*np.clip((radius-.93)/.065, 0, 1)
    light = np.where(radius > 1, .40, np.where(radius < .05, 1, light))
    frost = 29*np.exp(-((radius-.17)/.29)**2)*np.clip((radius-.05)*10, 0, 1)
    for i, colour in enumerate(FILTERS):
        rgb = np.rint(48*light[..., None])/48*colour+np.rint(frost[..., None])
        glass.paste(pixels(rgb), (160*(i % 2), 160*(i//2)))
    return glass


GLASS = Glow(gels, .65)


def rig_sheet():
    """Unroll the vented housing, retaining collar and three long brushed truss chords."""
    sheet = Sheet(328, 240, 7)
    y, x = np.indices((512, 512))
    wave = x*np.pi/256
    grain = np.rint(1.3*np.sin(1.67*y+np.cos(wave))+.95*np.cos(2.2*y+np.sin(4*wave)))
    metal = ((y >= 176) & (y < 214)) | (y >= 376)
    colour = np.where(metal[..., None], [154, 164, 167], [36, 41, 47])
    sheet.rgb = pixels(colour+grain[..., None])
    sheet.orm = pixels(np.stack((255+0*y, np.where(metal, 97, 157)+grain*3, np.where(metal, 210, 26)), -1))
    sheet.height = pixels(128+grain)
    ink, orm, relief = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))

    def recess(box, radius):
        ink.rounded_rectangle(box, radius, "#12171c", "#565d62")
        orm.rounded_rectangle(box, radius, (116, 196, 16))
        relief.rounded_rectangle(box, radius, 38, 169)

    def stud(u, v):
        ink.ellipse((u-3, v-3, u+3, v+3), "#888885", "#171a1f")
        ink.line((u-1, v+1, u+1, v-1), "#282829")
        orm.ellipse((u-3, v-3, u+3, v+3), (246, 94, 171))
        relief.ellipse((u-3, v-3, u+3, v+3), 166, 68)

    for i in range(8):
        u = 8+62*i
        for offset in (10, 19, 28, 37, 46):
            for v in (26, 124):
                recess((u+offset, v, u+offset+6, v+23), 3)
        stud(u+31, 16)
        stud(u+31, 156)
        stud(u+31, 195)
    for u in (132, 380):
        recess((u-24, 72, u+24, 100), 5)
        stud(u-17, 86)
        stud(u+17, 86)
        ink.ellipse((u-10, 76, u+10, 96), "#161b1f", "#686d71", 2)
        relief.ellipse((u-10, 76, u+10, 96), 49, 184, 2)
    for v in (189, 201):
        ink.line((0, v, 511, v), "#616970")
        relief.line((0, v, 511, v), 70)
    for r in (45, 54, 63):
        ink.ellipse((84-r, 294-r, 84+r, 294+r), outline="#14191d", width=2)
        relief.ellipse((84-r, 294-r, 84+r, 294+r), outline=51, width=2)
    for j in range(-4, 5):
        d = round(np.sqrt(40**2-(8*j)**2))
        recess((84-d, 292+8*j, 84+d, 296+8*j), 2)
    for dx in (-43, 43):
        for dy in (-43, 43):
            stud(84+dx, 294+dy)
    # Rolled ribs stiffen the inner faces of the black flags.
    for u in (205, 255):
        recess((u-2, 255, u+2, 307), 2)
    for u in (218, 242):
        stud(u, 243)
    return sheet
