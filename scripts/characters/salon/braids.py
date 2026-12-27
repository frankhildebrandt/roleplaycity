"""Work close to the scalp for rows and weave real overlapping locks in longer plaits."""

import numpy as np

from .geometry import PI, X, Y, Z, across, angles, curve, frame, radial, ramp, scalp


def plait(g, path, width, waves, axis=X):
    """Three bundles exchange sides, going over and under a different neighbour."""
    u, v = frame(path, axis)
    t = np.linspace(0, 1, len(path))
    size = width*(.74 + .26*ramp(0, .13, t)-.36*t*t)*ramp(1.02, .91, t)
    for offset in angles(3):
        a = waves*PI*t+offset
        crossing = u*np.sin(a[:, None]) + v*.46*np.sin(2*a[:, None])
        g.rope(path+crossing*size[:, None]*.86, size*.67, 6, axis=axis, flat=.82)


def rows(g):
    """Arc over the skull from a narrow edge parting to the nape."""
    for side in (-1, 1):
        for i in range(5):
            f = (i+.5)/5
            t = np.linspace(0, 1, 41)
            x = np.sin(f*1.35)
            a = np.linspace(-1.03+.09*f, 2.44-.53*f, 41)
            path = np.column_stack((x+.034*np.sin(a*4), np.cos(a)*np.sqrt(1-x*x),
                                    np.sin(a)*np.sqrt(1-x*x))) * [side*84,109,113]
            for k in (-1, 1):
                lock = path + k*X*3.1*np.sin(t*46)[:,None]
                lock += path*(k*.026*np.cos(t*46))[:,None]
                g.rope(lock,5.6*(1.-t**8),4,twist=k*3)


def locks(g, style):
    twist = style == "twists"
    t = np.linspace(0,1,17)
    for i in range(34):
        a = i * 2.39996323 if twist else .89 + (i*13%34)/33*(2*PI-1.78)
        p = .14+(i%7)*.127
        if twist:
            end = scalp(a, p+.37, 45) - Y*g.rng.uniform(10,41)
            end[1] = max(31 if np.cos(a)>.58 else -10,end[1])
            guide = [scalp(a,p,3),scalp(a,p+.15,42),end]
        else:
            long = style=="box"
            length = g.rng.uniform(280,421) if long else g.rng.uniform(118,152)
            top = scalp(a, 1.36, 16+(i%3)*7)
            end = top + radial(a)*g.rng.uniform(-7.,22.)
            end[1] = -length
            end[2] = max(148 + 12*np.sin(i*3), end[2]+28) if long else end[2]-3
            guide = [scalp(a,p,4),scalp(a,1.05,22),top,(top+end)/2 + radial(a)*9,end]
            if long:
                guide.insert(3, [top[0]*1.18, -140, max(113.,top[2])])
        path = curve(guide,len(t))
        size = g.rng.uniform(6.,9.)
        for k in (-1,1):
            spin = (6 if twist else 10)*PI*t
            turn = np.sin(spin[:,None])*radial(a)+np.cos(spin[:,None])*across(a)
            g.rope(path+k*size*.43*turn, size*(.88-.29*t-.52*t**12),4,twist=PI*5,axis=across(a))


def braided(g, style):
    g.cap(lambda a,p: (4. if style=="rows" else 9.)*ramp(1.75,.3,p))
    if style == "rows":
        rows(g)
    elif style in ("twists","box","braidbob"):
        locks(g,style)
    elif style == "crown":
        a = np.linspace(-PI,PI,155)
        path = scalp(a,.99 - .24*np.cos(a),13)
        plait(g,path,13,26,Y)
    elif style == "twinbraids":
        for side in (-1,1):
            knots = [[53,18,70],[74,-30,65],[84,-94,87],[94,-166,118],[110,-255,155],[106,-329,161]]
            plait(g, curve(knots,85)*[side,1,1],18,12)
    else:
        path = curve([[28,11,101],[57,-53,93],[84,-91,42],[95,-124,-62],
                      [92,-176,-125],[64,-289,-151],[56,-369,-152]],105)
        plait(g,path,23,14)
