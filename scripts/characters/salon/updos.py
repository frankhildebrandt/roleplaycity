"""Gather the hair into knots or ponytails with small wisps around the temples."""

import numpy as np

from .geometry import PI, X, Y, Z, across, angles, curve, frame, radial, ramp, scalp
from .loose import loose


def knot(g, center, size, normal, turns=3.1, messy=False):
    """Wrap a hank around an axis and tuck the end into the roll."""
    axis = np.cross(normal, X if abs(normal[0])<.9 else Z)
    axis /= np.linalg.norm(axis)
    lateral = np.cross(normal,axis)
    t = np.linspace(0,1,39)
    a = t[:,None]*2*PI*turns
    orbit = axis*np.cos(a) + lateral*np.sin(a)
    h = np.sin((t-.5)*PI)
    r = np.sqrt(1.-(h*.94)**2)
    u = center+size*(orbit*.79*r[:,None]+.75*normal*h[:,None])
    g.rope(u,np.minimum(1,.15+(1.-t)*9)*size*.48,8,axis=normal)
    for i in range(10 if messy else 4):
        offset = g.rng.uniform(.23,.71 if messy else .35)
        g.card(u+size*(orbit*offset + normal*g.rng.uniform(-.25,.25)),
               size*g.rng.uniform(.07,.17),orbit,twist=.51,solid=i==0)


def ponytail(g, style):
    t = np.linspace(0,1,23)
    twin = style=="ponies"
    for side in (-1,1) if twin else (1,):
        if twin:
            knots = [[59,41,38],[91,53,62],[116,33,84],[111,-58,88],[124,-188,97],[152,-264,80]]
        elif style in ("lowpony","bubble"):
            knots = [[0,-37,72],[0,-60,115],[0,-138,147],[10,-249,161],[-19,-342,139]]
        else:
            knots = [[0,83,56],[0,106,108],[0,66,156],[0,-112,169],[25,-242,135]]
        axis = curve(knots,len(t))*[side,1,1]
        radius = (17 if twin else 24) + 10*np.sin(PI*t)
        if style=="bubble":
            t = np.linspace(0,1,57)
            axis = curve(knots,len(t))
            radius = 9+25*np.abs(np.sin(np.clip((t-.14)*4.6,0,4)*PI))**.61
        core = radius*(1.-t**9)
        g.rope(axis,core,9)
        u,v = frame(axis,X)
        for a in angles(19 if not twin else 13):
            turn = a+1.4*t if style!="bubble" else a+.23*t
            normal = np.cos(turn[:,None])*u + np.sin(turn[:,None])*v
            path = axis + normal*core[:,None]*g.rng.uniform(1.,1.4)
            path -= Y*(g.rng.uniform(-22,30)*t*t)[:,None]
            g.card(path,core*.5+1,normal,twist=.39)


def tied(g, style):
    messy = style=="messybun"
    if style=="halfbun":
        loose(g,style)
    else:
        g.cap(lambda a,p: 8*ramp(2.1,.3,p)+.8*np.cos(a*22),fade=.07)
    if style in ("lowpony","highpony","bubble","ponies"):
        ponytail(g,style)
    elif style=="bantu":
        for height,count in ((.42,4),(.92,7),(1.44,6)):
            for a in angles(count)+height:
                if height > 1 and np.cos(a)>.52:
                    continue
                n = np.sin(height)*radial(a)+Y*np.cos(height)
                center = scalp(a,height,19)
                t = np.linspace(0,1,19)
                phase = t[:,None]*5*PI
                path = center + n*((t-.5)*37)[:,None]
                path += 12*(across(a)*np.sin(phase)+np.cross(n,across(a))*np.cos(phase))
                g.rope(path,11*(1.-t**7),5)
    elif style=="buns":
        for k in (-1,1):
            knot(g,np.array([k*68,87,16]),37.,(X*k*.6+Y*.8))
    elif style=="roll":
        for a in angles(19):
            path = curve([[23*np.sin(a),-64,81], [-8+39*np.sin(a),-18,96+26*np.cos(a)],
                          [47*np.sin(a),53,101+20*np.cos(a)], [24*np.sin(a),92,69],
                          [17,82,42]],16)
            g.card(path,16,radial(a),arch=.38,twist=1.1,solid=True)
    elif style=="chignon":
        knot(g,np.array([0.,-37.,103.]),47.,Z)
    else:
        center = {"topknot":[0,98,36],"halfbun":[0,83,93],"highbun":[0,111,42]}.get(style,[-24,106,49])
        knot(g,np.array(center),31 if style in ("topknot","halfbun") else 43,Y*.8+Z*.6,messy=messy)
    if messy or style in ("chignon","roll","highpony"):
        for side in (-1,1):
            for i in range(6):
                a = .89+i*.024
                curl = curve([scalp(a,.88,6), scalp(a,1.3,15), [87,0,-49],
                              [77,-43,-58], [91,-98+6*i,-65]], 13)
                g.card(curl*[side,1,1],np.linspace(5,.4,13),-Z+X*side,twist=.5)
