"""Architectural contact sheets, a wet lens and three mineral pigment studies."""

from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from film import CLOUD, NIGHT, develop, negative, noise

BRONZE = "101b20 183338 31615e 916249 b8764a d7b984 f1e5c4"
STONE = "181d22 384550 687579 ada697 d4cbbc f9efd6"
TIDE = "132635 18485a 42797a 99aba1 c8ba91 e3cc9b f0e6ca"


def facade(size, rng):
    """Two glass curtain walls meet at a vanishing point beyond the frame."""
    w, h = size
    y, x = np.indices((h, w))
    u, v = x/w, y/h
    angle = u-.48-.17*v
    depth = 1+.43*np.abs(angle)
    column, row = angle*31/depth/(.62+v), (v+.14)/depth*21/(.62+v)
    light = 106-54*(angle>0)+63*np.sin(2.8*row+column*.09)
    light += noise(rng, size, 45, 3)*24
    light += 53*np.cos(column//1*24.4+row//1*2.52)
    glass = np.where(row%1<.14, 33, light)
    glass = np.where(column%1<.085, 23, glass)
    glass = np.where(column%1<.03, 176, glass)
    glass = np.where(row%1<.04, 219-115*(angle>0), glass)
    return negative(np.where(v<.096+.44*np.abs(angle), 216+32*u, glass))


def brutalism(size, rng):
    """Sunlight crosses concrete galleries and the sloping stair underneath."""
    w, h = size
    y, x = np.indices((h, w))
    u, v = x/w, y/h
    deck = v+.31*u
    bay = np.where((u*7)%1 < .17, 114, 28+69*u)
    tone = np.where(deck% .29<.077, 237-41*u, bay)
    tone = np.where(deck<.29, 171+49*v, tone)
    tone = np.where((deck>.29)&(v>.58*u+.07), tone*.52, tone)
    slope = v-u*.49
    tone = np.where(slope>.36, 27, tone)
    tone = np.where((slope>.349)&(slope<.36), 214, tone)
    tone = np.where(slope>.44, 178-126*(slope>.61), tone)
    tone = np.where((u<.21)&(deck>.29), 210-177*(v>.69+u), tone)
    texture = noise(rng, size, 3)*7+noise(rng, size, 31)*6
    return negative(tone+texture)


def rain(size, rng):
    """Out-of-focus tail lights seen through a tram window."""
    w, h = size
    rand = Random(23)
    image = Image.new("L", size, 19)
    d = ImageDraw.Draw(image)
    for i in range(165):
        t = rand.random()**2
        side = rand.choice((-1, 1))
        x = w*(.45+side*(.04+.83*t))+rand.randrange(-34, 34)
        y = h*(.63+t*rand.choice((.31, -.75)))+rand.randrange(-35, 35)
        r = 5+37*t+rand.random()*10
        ink = rand.randint(57, 245)
        d.ellipse((x-r, y-r, x+r, y+r), ink, min(ink+40, 255), 3)
        if y>h*.59:
            d.line((x, y+r, x, h), ink//2, int(.9*r))
    data = np.asarray(image.filter(ImageFilter.GaussianBlur(10)), float)
    droplets = noise(rng, size, 7) + .28*noise(rng, size, 16, .25)
    wet = np.clip(droplets-1.11, 0, .8)
    dy, dx = np.gradient(wet)
    y, x = np.indices((h, w))
    refraction = data[np.clip((y-280*dy).astype(int), 0, h-1), np.clip((x-255*dx).astype(int), 0, w-1)]
    return negative(data+(refraction-data)*wet+dy*360+21*wet)


def pigments(name, size, rng):
    w, h = size
    y, x = np.indices((h, w))
    u, v = x/w, y/h
    fleck = sum(noise(rng, size, n)*n**.42 for n in (2, 5, 13, 31, 82))
    if name == "gezeiten":
        tide = v+.12*np.sin(8*u+.64)+.11*np.sin(6*u-1)+.003*fleck
        field = np.interp(tide, [0, .31, .49, .53, .58, .62, .83, 1], [29, 44, 102, 213, 227, 152, 119, 190])
        field += 26*np.sin(67*tide)*np.exp(-45*(tide-.58)**2)
    elif name == "kupfer":
        radius = np.hypot(u-.45, (v-.42)*1.41)+.0031*fleck
        field = np.where(radius<.407, 185+48*u, 48+41*u)
        field = np.where((radius>.414)&(radius<.422), 209, field)
        field -= 74*(v>.59+.0017*fleck)
        field += 72*(v>.83+.0006*fleck)
        field += 41*noise(rng, size, 117, .022)*(v>.6)
    else:
        edge = u+.103*np.sin(v*4)+.003*fleck
        field = np.interp(edge, [0, .19, .23, .47, .63, .67, .7, 1], [209, 195, 91, 28, 72, 203, 121, 190])
        field += noise(rng, size, 65, .025)*22
        field += np.where(v<.25, 45, -19)
        field += np.where(v>.81, 65, 0)
    return negative(field+2.7*fleck+noise(rng, size, 2)*12)


def expose(name, size):
    tones = dict(fassade=CLOUD, regen=NIGHT, kupfer=BRONZE, beton=STONE,
                 kaskade="151c20 313536 995035 b7886a d4c9ac f5ecd5", gezeiten=TIDE)
    rng = np.random.default_rng(sum(name.encode()))
    full = tuple(x*2 for x in size)
    study = dict(fassade=facade, beton=brutalism, regen=rain).get(name)
    plate = study(full, rng) if study else pigments(name, full, rng)
    return develop(plate, size, rng, tones[name])
