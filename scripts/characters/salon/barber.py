"""Short crops, scissor cuts, swept quiffs and crests."""

import numpy as np

from .geometry import PI, X, Y, Z, across, angles, curve, outline, radial, ramp, scalp, vector


def taper(g, length=7., fade=.55):
    g.cap(lambda a, p: length * ramp(1.38, .32, p), fade=fade)


def fringe(g, count, half, depth, sweep=0, roughness=3, lift=9, peak=0.):
    """Layer a cut fringe across the forehead without covering the eyes."""
    for a in np.linspace(-half, half, count):
        side = a / half
        size = depth + g.rng.uniform(-roughness, roughness) + peak * side**2
        end = scalp(a, 1.07 + .22 * side**2, 6)
        end[1] = 51 - size
        end[2] = -109 + 34*side**2
        path = curve([scalp(a-sweep*.93, .38, lift+3), scalp(a-sweep*.63, .80, lift+8),
                      scalp(a-sweep*.22, 1.1 + .18*side**2, lift+9), end], 9)
        t = np.linspace(0, 1, len(path))
        w = (215*half/count) * g.rng.uniform(.78, 1.56)
        g.card(path, w * (1.35 - .86*t), radial(a), twist=g.rng.uniform(-.6,.6))


def texture(g, count, length, height, *, lean=.1, back=.1, loose=2.):
    """Scatter short lifted tips on top of the continuous cut."""
    for i in range(count):
        u = (i + .5)/count
        a = i * 2.39996323
        phi = .98 * np.sqrt(u)
        root = scalp(a, phi, 4)
        n = radial(a) * np.sin(phi) + Y * np.cos(phi)
        top = root + n * (height * (.92 - .55*u)) + g.rng.uniform(-loose, loose, 3)
        tip = top + length * (X*(lean+g.rng.uniform(-.4,.4)) + Z*(back+g.rng.uniform(-.4,.4)))
        path = curve([root, top, tip], 5)
        facing = n*.3 - Z if abs(back) > .25 else radial(a)*.5 - Z*.8
        g.card(path, np.linspace(9,1.3,5) * g.rng.uniform(.7,1.2), facing)


def sweep(g, style):
    height, front, lean, back, width, fade = {
        "ivy": (15, 11, 25, .6, .84, .45),
        "fade": (17, 16, -16, -.16, .69, 1),
        "quiff": (27, 44, -15, .55, .81, .78),
        "pomp": (35, 40, 4, .94, .80, .65),
        "slick": (12, 12, 0, 1.62, .68, 1),
        "garcon": (13, 9, -38, .32, .94, .08),
    }[style]
    taper(g, height*.7, fade)
    for i in range(38):
        u = (i/37*2 - 1)
        x = width*u
        radius = np.sqrt(1-x*x)
        t = np.linspace(0, 1, 13)
        p = -1.04 + g.rng.uniform(-.041,.033) + t * (2.34 + back*.5 + g.rng.uniform(-.2,.2))
        envelope = (1 - .72*u*u) * np.sin(PI*t)**.52
        lift = (height + front * np.exp(-((t-.165)/.19)**2)) * envelope
        path = vector(x*78 + lean*envelope + g.rng.uniform(-2,2)*t,
                      (101*radius + lift)*np.cos(p) + lift*.28,
                      (107*radius + .50*lift)*np.sin(p) + 35*back*t**2)
        path += envelope[:, None]*g.rng.uniform(-4.3,4.3,3)
        path[:3] -= Y * g.rng.uniform(0.,6.)
        n = vector(x, np.cos(p), np.sin(p))
        g.card(path, g.rng.uniform(6,11)*(1-.5*t**3), n, arch=.44, twist=.13*u)
    if style == "garcon":
        fringe(g, 14, .93, 14, sweep=-.77, peak=8, lift=14)


def crest(g, full):
    taper(g, 6, 1.)
    for a in np.linspace(-1.04, 2.13 if full else 1.20, 34):
        k = np.sin((a+1.05)*PI/(3.2 if full else 2.3))**.45
        n = np.cos(a) * Y + np.sin(a) * Z
        for sign in (-1, 1):
            height = k * g.rng.uniform(49, 77) if full else k*g.rng.uniform(23, 45)
            width = 25 if full else 54
            path = curve([n*(102-width*.43) + X*sign*width*.9,
                          n*(109+height*.56) + X*sign*width*.42,
                          n*(108+height) + X*g.rng.uniform(-6,6) + Z*(20 if full else -14)], 7)
            g.card(path, np.linspace(14,3,7), X*sign, twist=.45*sign)


def crop(g, style):
    length, thickness, fringe_depth, slope, mess, fade = {
        "buzz": (2, 3, 0, 0, .8, .42),
        "crew": (10, 15, 0, 0, 2, .82),
        "crop": (16, 20, 25, .10, 5, .82),
        "caesar": (7, 9, 14, .0, 1, .34),
        "messy": (18, 30, 30, -.15, 13, .25),
        "pixie": (10, 11, 28, .63, 5, .16),
        "bixie": (17, 19, 28, -.66, 6, .02),
    }[style]
    taper(g, max(length, thickness*.94), fade)
    if style != "buzz":
        texture(g, 94, .78*thickness, thickness, lean=slope, back=-.6 if fringe_depth else -.05, loose=mess*.7)
    if fringe_depth:
        fringe(g, 22, .82, fringe_depth, slope, mess, length, 12 if style=="bixie" else 0)
    if style in ("bixie", "pixie"):
        for a in np.linspace(1.,2*PI-1,39):
            end = scalp(a, outline(a), 12) - Y*(62 if style=="bixie" else 23)
            path = curve([scalp(a-.37,.32,16),scalp(a-.21,1.22,20),end+Y*38,end+X*6],9)
            g.card(path, np.linspace(17,4,9), radial(a), twist=.36)


def flat(g, high):
    """Raise a curved taper to a single clipped plane with a slightly broken edge."""
    taper(g, 9, .92)
    h = 146 if high else 115
    a, t = np.meshgrid(np.linspace(-PI,PI,59),np.linspace(0,1,24))
    wobble = np.sin(a*19)*np.cos(t*9)+np.sin(a*27+t*20)*1.3
    r = np.interp(t, [0,.16,.28,.53,.62,.7,.74,1.], [.62,.81,.88,.90,.89,.82,.72,.001])
    profile = ramp(.01,.76,t)**.71
    y0 = 34 + 14*np.cos(a) + 7*np.sin(a*2)
    y = y0+(h-y0)*profile + wobble * ramp(0,.35,t) * ramp(1,.93,t)
    n = radial(a)
    out = n * (r[...,None]*[83,0,103]+wobble[...,None]) + Y*y[...,None]
    direction = n + Y*(ramp(.5,.8,t)*7)[...,None]
    g.surface(out, direction, True)
    for i,theta in enumerate(angles(86)):
        index = (i*37)%86
        t = np.linspace(0,1,6)
        root = out[8+i%7, int(index*58/86)]
        n = radial(a[0,int(index*58/86)])
        path = curve([root,n*[76,0,95]+Y*(h-18),n*[70,0,86]+Y*(h-3),
                      n*[54,0,62]+Y*(h+g.rng.uniform(1,5))],len(t))
        g.card(path, 8-5*t, n+Y*.42, arch=.51, twist=g.rng.uniform(-.41,.63))


def barber(g, style):
    if style in ("ivy", "fade", "quiff", "pomp", "slick", "garcon"):
        sweep(g, style)
    elif style in ("hawk", "mohawk"):
        crest(g, style == "mohawk")
    elif style in ("flat","hightop"):
        flat(g,style=="hightop")
    elif style=="waves":
        g.cap(lambda a,p: 4.2 + 2.8*np.cos(p*38 + np.sin(a)*1.6), fade=.79)
    else:
        crop(g,style)
