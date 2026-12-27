"""Shape curls from groups of interlocking spirals over an opaque foundation."""

import numpy as np

from .geometry import PI, X, Y, Z, across, angles, curve, radial, ramp, scalp


def puff(g, center, size, count, trim=False):
    """Fill the core and break its silhouette with small overlapping coils."""
    a, p = np.meshgrid(np.linspace(-PI, PI, 27), np.linspace(.001, PI-.001, 16))
    direction = np.sin(p)[..., None]*radial(a) + np.cos(p)[..., None]*Y
    r = np.sin(7*a+p*4)*np.sin(9*p) + .5*np.cos(11*a-5*p)
    g.surface(center + direction * size * (.97+.035*r[..., None]), direction, True)
    t = np.linspace(0, 1, 10)
    for i in range(count):
        theta = i * 2.39996323
        pitch = np.arccos(1. - 2*(i+.5)/count)
        n = radial(theta)*np.sin(pitch) + Y*np.cos(pitch)
        point = center + n*size
        if trim and point[2] < -47 and point[1] < 43:
            continue
        spin = t*6.2 + g.rng.uniform(-PI, PI)
        radius = np.mean(size)*g.rng.uniform(.09,.17)
        u = across(theta)
        direction = np.sin(spin[:, None])*u + np.cos(spin[:, None])*np.cross(u,n)
        path = point + radius*(direction + n*(1.15*np.sin(t*PI)-.62)[:, None])
        g.card(path, radius*(.9-.48*t), n, arch=.55, twist=.84, solid=i%3==0)


def coil(g, a, arc, length, turns, width):
    """Turn a root guide into a spiral. Unwind the tip as gravity straightens it."""
    u, r = across(a), radial(a)
    root = scalp(a, arc, 6)
    temple = scalp(a, 1.31, 26)
    distance = 56 if length > 190 else 38
    end = temple + r*distance - Y*(length + temple[1])
    end[2] += 33*ramp(135,300,length) + 35*ramp(.68,.05,abs(r[2]))
    knots = [root, scalp(a,arc+.2,28), temple, .45*temple+.55*end + 17*r, end]
    t = np.linspace(0, 1, 24)
    helix = (1. - (1.-t)**1.17) * turns*2*PI + g.rng.uniform(-1.3,1.3)
    path = curve(knots,len(t))
    radius = width*ramp(.02,.31,t)*ramp(1.09,.86,t)
    path += radius[:,None]*(np.cos(helix[:,None])*u + np.sin(helix[:,None])*r)
    g.card(path,width*(1.4-t*.66),r,twist=.88,arch=.52)
    if g.rng.random() > .38:
        g.rope(path, width*(.74-.48*t), 4, axis=u)


def curled(g, style):
    if style == "puff":
        g.cap(lambda a,p: 8*ramp(1.9,.1,p))
        puff(g, np.array([0,107,44]), [83,65,84], 92)
    elif style == "puffs":
        g.cap(lambda a,p: 6*ramp(1.8,.4,p))
        for side in (-1, 1):
            puff(g, np.array([side*80,63,38]), [60,58,66], 54)
    elif style == "afro":
        g.cap()
        puff(g, np.array([0,58,26]), [140,132,147], 154, True)
    elif style == "curlyfade":
        g.cap(lambda a,p: 15*ramp(1.25,.78,p), fade=.94)
        t = np.linspace(0,1,11)
        for i in range(66):
            a = i * 2.39996323
            p = np.sqrt((i+.5)/66)*.98
            spin = t*PI*2.7 + g.rng.uniform(0, PI)
            n = radial(a)*np.sin(p) + Y*np.cos(p)
            side = across(a)
            root = scalp(a,p,9)
            path = root + n*(29*np.sin(t*PI*.91))[:, None]
            path += 11*(np.sin(spin[:,None])*side + np.cos(spin[:,None])*np.cross(side,n))
            g.rope(path,10.-5*t,4,axis=side)
    else:
        g.cap(lambda a,p: 18*ramp(1.62, .96, p))
        long = style == "curls"
        for a in np.linspace(.82,2*PI-.82,31):
            length = g.rng.uniform(274,378) if long else g.rng.uniform(105,158)
            coil(g,a,g.rng.uniform(.06,.73),length,3.8 if long else 2.8,g.rng.uniform(11,17))
