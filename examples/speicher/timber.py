"""Planed oak, oiled end grain and dyed linen for the two acoustic panels."""

import numpy as np
from PIL import Image, ImageDraw

from examples.studio_props import Sheet, pixels


def stamp(sheet, xy, colour, rough, height, shade=255):
    """The same pores scatter the light and break up the reflection of the oil."""
    sheet.rgb.paste(pixels(colour), xy)
    sheet.orm.paste(pixels(np.stack(np.broadcast_arrays(shade, rough, 0), -1)), xy)
    sheet.height.paste(pixels(height), xy)


def stock():
    """Cut long strips parallel to the fibres. The timber repeats vertically every 1 m."""
    sheet = Sheet(232, 0, 1)
    y, x = np.indices((512, 232))
    v = y*np.pi/256
    u = x+2.6*np.sin(v+.043*x)+.8*np.sin(3*v+.13*x)+.35*np.cos(7*v-.05*x)
    knot = np.hypot((u-74)*.94, (y-336)*.22)
    u += 7*np.tanh((u-74)/4)*np.exp(-knot**2/162)
    growth = 1.16*u+1.6*np.sin(.29*u)+.42*np.sin(.035*x+5*v)
    pores = (1+np.cos(growth))**4
    fibre = np.rint(3*np.sin(2.85*u+.7*np.sin(15*v)) + 2*np.cos(1.71*u+8*v))
    fleck = np.sin(2.23*u+np.sin(8*v))+.75*np.cos(1.3*u-11*v)
    fibre += 8*(fleck > 1.53)-12*(fleck < -1.61)
    tone = 10*np.sin(.079*u)+6*np.sin(.37*u)+fibre-pores-30*np.exp(-knot**2/15)
    tone = 2*np.rint(tone/2)
    base = np.where((x < 160)[..., None], [179, 126, 78], [114, 71, 45])
    stamp(sheet, (0, 0), base+tone[..., None], 146-.85*tone, 131+fibre-1.6*pores)
    # A recessed slot in each small brass frame screw.
    for layer, rim, slot in ((sheet.rgb, "#b89461", "#392e24"), (sheet.orm, (248, 92, 206), (135, 174, 56)),
                             (sheet.height, 190, 62)):
        draw = ImageDraw.Draw(layer)
        draw.ellipse((233, 121, 255, 143), rim)
        draw.line((237, 135, 251, 129), slot, 3)
    return sheet


def end_grain(sheet, xy, size, seed):
    """A crosscut shows latewood rings, radial rays and occasional small open pores."""
    rng = np.random.default_rng(seed)
    y, x = np.indices((size, size))
    a, b = rng.uniform(-60, size+60, 2)
    u = (x-a)*rng.uniform(.83, 1.12)+1.4*np.sin(.13*y)+.72*np.cos(.24*x+.08*y)
    v = y-b+1.8*np.sin(.08*x)+.38*np.sin(.33*y+.14*x)
    r, angle = np.hypot(u, v), np.arctan2(v, u)
    # Ring spacing varies from year to year. Neighbouring rays share the same history.
    years = np.cumsum(rng.uniform(2.65, 5.3, 104))
    growth = np.interp(r, years, np.arange(len(years))*2*np.pi)
    growth += .9*np.cos(6*angle)+.52*np.sin(11*angle)+rng.normal(0, .13, r.shape)
    rays = np.maximum(0, np.cos(99*angle+.045*r))**6
    pores = (1+np.cos(growth))**3*(1.4+rng.integers(0, 3, x.shape))
    tone = rng.integers(-14, 17)+9*np.cos(.09*r)+4*np.cos(.29*r)+7*rays-pores
    tone -= 18*(rng.random(r.shape) < .024)
    fade = np.clip(np.minimum.reduce((x, y, size-1-x, size-1-y))-1, 0, 4)/4
    colour = [177, 127, 83]+(2*np.rint(tone/2))[..., None]
    stamp(sheet, xy, colour*(.46+.54*fade[..., None]), 168-.63*tone, 132-1.65*pores+6*rays, 182+73*fade)


def section(i, j):
    """Turn neighbouring cuts independently, as when assembling the quadratic grid."""
    code = (7*i+3*j+i//3+j//2) % 12
    return (300+84*(code % 3), 44+84*(code//3)), (i*j+2*i+j//2) % 4


def depth(i, j):
    return .115+((i*i+j*j) % 7)*.029


def far_cut(sheet, i, j):
    """Estimate the enclosed sky from the neighbouring wells before flattening the last LOD."""
    (x, y), turns = section(i, j)
    pos = (272+14*i, 384+14*(7-j))
    v, u = (np.indices((13, 13))+.5)*(.15/13)
    z = depth(i, j)
    shade = np.ones_like(u)
    for a, b, d in ((i-1, j, u), (i+1, j, .15-u), (i, j+1, v), (i, j-1, .15-v)):
        if 0 <= a < 16 and 0 <= b < 8:
            h = max(0, depth(a, b)-z)
            shade -= .16*h*h/(h*h+d*d)
    for layer in (sheet.rgb, sheet.orm, sheet.height):
        tile = layer.crop((x-36, y-36, x+36, y+36)).rotate(90*turns)
        data = np.array(tile.resize((13, 13), Image.Resampling.BOX), dtype=float)
        if layer is sheet.orm:
            data[:, :, 0] *= shade
        elif layer is sheet.height:
            data += (z-.202)*475
        layer.paste(pixels(data), pos)


def diffuser_sheet():
    sheet = stock()
    for i in range(12):
        end_grain(sheet, (258+84*(i % 3), 2+84*(i//3)), 84, 106+i)
    # From the last distance keep all 128 wells in the print, with mip-safe margins.
    for layer, ground in ((sheet.rgb, "#53402c"), (sheet.orm, (146, 202, 0)), (sheet.height, 72)):
        layer.paste(ground, (256, 364, 512, 512))
    for i in range(16):
        for j in range(8):
            far_cut(sheet, i, j)
    return sheet


def absorber_sheet():
    sheet = stock()
    end_grain(sheet, (110, 4), 48, 73)
    y, x = np.indices((512, 256))
    # Four repeats of the fin spacing, including a contact shadow behind every slat.
    u = (x-16) % 56-28
    shadow = np.clip((abs(u)-11)/15, 0, 1)
    warp = np.sin(np.pi*x/2+.24*np.sin(y*np.pi/32))
    weft = np.sin(np.pi*y/2+.29*np.cos(x*.16))
    slub = np.cos(.61*x+2*np.sin(np.pi*y/128)) + np.sin(.23*x+np.pi*y/32)
    thread = np.rint(3*warp+3*weft+5*warp*weft+1.9*slub)
    rgb = [56, 76, 82]+(thread-8+8*shadow)[..., None]
    stamp(sheet, (256, 0), rgb, 229-thread, 129+3.1*thread, 135+120*shadow)
    # At a distance each narrow strip carries both the slat and the exposed cloth.
    for layer in (sheet.rgb, sheet.orm, sheet.height):
        strip = layer.crop((272, 60, 328, 508)).resize((44, 448), Image.Resampling.BOX)
        layer.paste(strip, (112, 60))
        layer.paste(layer.crop((44, 60, 68, 508)), (122, 60))
    return sheet
