"""Oiled walnut, brushed faceplate and fittings for the record player."""

import numpy as np
from PIL import ImageDraw

from examples.moewenhof.pressing import centre, grip, grooves
from examples.studio_props import Sheet, pixels


def walnut(sheet):
    """Bend alternating earlywood and latewood fibres around a small pin knot."""
    y, x = np.indices((104, 384))
    distance = np.hypot((x-99)/3.2, y-29)
    grain = y + 2.8*np.sin(.018*x+.043*y) + .64*np.sin(.065*x-.21*y)
    grain += 5.2*np.exp(-distance**2/124)*np.sign(y-29)
    ring = .81*grain + .31*np.sin(.047*x) + .22*np.sin(.47*grain)
    pore = np.maximum(0, np.sin(2.84*grain+.3*np.sin(.14*x)))**6
    shade = 9*np.sin(ring)+6*np.sin(.28*grain)+3*np.sin(1.75*grain)-16*pore
    shade -= 28*np.exp(-distance**2/12)
    colour = [119, 72, 49]+np.rint(shade)[..., None]*[1, .74, .55]
    sheet.rgb.paste(pixels(colour), (0, 300))
    sheet.height.paste(pixels(128+np.rint(shade/4)-6*pore), (0, 300))
    sheet.orm.paste(pixels(np.stack([255-10*pore, 115+13*pore-3*np.rint(shade/6), x*0], -1)), (0, 300))

    # Polished scars in the varnish and a recessed, unlabelled rear connector plate.
    ink, finish, bump = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    for x, y, length in ((65, 310, 9), (227, 341, 7), (247, 344, 3), (329, 398, 11)):
        line = x, y, x+length, y+1
        ink.line(line, "#a7744e")
        finish.line(line, (229, 153, 0))
        bump.line(line, 88)
    plate = 65, 368, 164, 394
    ink.rounded_rectangle(plate, 4, "#31373b", "#1a1e20")
    finish.rounded_rectangle(plate, 4, (242, 123, 140))
    bump.rounded_rectangle(plate, 4, 85)
    for u, colour in ((102, "#e4d7ba"), (121, "#bb5143"), (144, "#ae9766")):
        for r, tone in ((7, "#15171c"), (6, colour), (4, "#c8bda2"), (2, "#17161a")):
            ink.ellipse((u-r, 381-r, u+r, 381+r), tone)
        bump.ellipse((u-6, 375, u+6, 387), 187, 63)
    for u in (70, 159):
        ink.ellipse((u-1, 379, u+1, 381), "#979b99")
    ink.rounded_rectangle((76, 376, 89, 386), 2, "#121418", "#5d6568")
    bump.rectangle((76, 376, 89, 386), 36)


def faceplate(sheet):
    """Mask contact shadows and hand wear separately from the height of the metal."""
    y, x = np.indices((300, 384))
    u, v = (x+.5-192)/.752, (150-y-.5)/.752
    distance = np.hypot(u+44, v)
    shadow = np.clip((176-distance)/10, 0, 1)
    brushed = np.rint(1.7*np.sin(y*2.39+x*.013)+1.4*np.sin(y*1.3-x*.024))
    wear = np.exp(-((u+195)**2+(v+142)**2)/1160)+np.exp(-((u-221)**2+(v+75)**2)/1880)
    tone = brushed-8*shadow+8*np.rint(wear*4)/4
    sheet.rgb.paste(pixels([83, 92, 96]+tone[..., None]))
    sheet.orm.paste(pixels(np.stack([255-88*shadow, 110+2*brushed-29*wear, 169+0*x], -1)))
    sheet.height.paste(pixels(128+brushed))

    ink, finish, bump = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    for x in (16, 367):
        for y in (16, 283):
            ink.ellipse((x-4, y-4, x+4, y+4), "#a7aba7", "#30363a")
            ink.line((x-2, y+1, x+2, y-1), "#323739")
            bump.ellipse((x-4, y-4, x+4, y+4), 144, 84)
    for x, y, radius in ((45, 257, 19), (321, 64, 31), (335, 173, 9)):
        rim = x-radius, y-radius, x+radius, y+radius
        ink.ellipse(rim, "#22262b", "#a3a494")
        finish.ellipse(rim, (197, 154, 48))
        bump.ellipse(rim, 76)
    # A graduated pitch slot, speed indicators and worn ticks around the start button.
    for i in range(-10, 11):
        y = 205 + 5*i
        ink.line((352-(8 if i % 5 == 0 else 4), y, 352, y), "#c1c2b9")
    slot = (355, 152, 361, 258)
    ink.rounded_rectangle(slot, 3, "#17191d", "#303639")
    bump.rounded_rectangle(slot, 3, 42)
    finish.rounded_rectangle(slot, 3, (146, 175, 0))
    ink.ellipse((363, 203, 366, 206), "#e8ac45")
    for x in (81, 102):
        ink.rounded_rectangle((x-10, 266, x+10, 280), 2, "#242a2d")
        ink.line((x-4, 262, x+4, 262), "#e4b465" if x == 81 else "#23292b", 2)
    ink.arc((22, 234, 68, 280), 185, 302, "#dfb377", 2)
    for x, y, length in ((22, 279, 9), (31, 282, 5), (363, 260, 3), (137, 291, 7)):
        ink.line((x, y, x+length, y-1), "#9c9d93")
        bump.line((x, y, x+length, y-1), 103)


def deck_sheet():
    # Keep every sample across the grooves, halve only the angular resolution.
    sheet = Sheet(0, 488, 16, map_size=(256, 512))
    faceplate(sheet)
    walnut(sheet)
    grip(sheet)
    grooves(sheet)
    centre(sheet)
    return sheet
