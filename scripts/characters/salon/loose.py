"""Construct straight, layered and wavy silhouettes from parted sweeps and overlapping ends."""

import numpy as np

from .barber import fringe
from .geometry import PI, X, Y, Z, across, curve, radial, ramp, scalp

# Drop below the crown centre, side flare, forward length, part offset, wave amplitude, layers.
CUTS = {
    "curtains": (62, 16, -24, 0, 7, 20),
    "mullet": (252, 22, -124, -13, 6, 74),
    "page": (112, 16, 0, 0, 0, 3),
    "micro": (73, 8, 2, -13, 1, 3),
    "french": (99, 18, -9, 3, 5, 14),
    "blunt": (149, 6, 1, -8, 0, 4),
    "aline": (103, 13, 100, -29, 0, 10),
    "stacked": (87, 30, 45, 28, 1, 36),
    "lob": (198, 9, 5, 0, 2, 10),
    "wavy": (166, 25, -13, 24, 12, 35),
    "shag": (213, 29, -70, -5, 10, 87),
    "wolf": (349, 22, -177, 0, 12, 110),
    "butterfly": (435, 29, -155, 0, 13, 130),
    "fringe": (389, 15, -20, 1, 1, 19),
    "beach": (460, 28, -65, -12, 13, 78),
    "sleek": (538, -1, 3, 0, 0, 13),
    "side": (393, 25, -51, 35, 18, 54),
    "halfbun": (343, 10, -70, 0, 6, 38),
}


def lock(g, angle, style, layer):
    drop, flare, angle_cut, part, wave, layers = CUTS[style]
    face = ramp(1.98, .72, abs(angle))
    sign = np.sign(angle)
    n = radial(angle)
    side = across(angle)
    length = max(31., drop + angle_cut*face - layers*(layer*.69 + g.rng.uniform(-.12,.24)))
    if style == "mullet":
        length = max(22., length - 143*ramp(2.24, 1.67, abs(angle)))
    lift = 9 + 12*layer + g.rng.uniform(-3.,4.)
    temple = scalp(angle, 1.39, lift)
    start = scalp(angle, .28, 7)
    start[0] = part + 1.8*sign
    start[2] = n[2]*72
    start[1] = 109*np.sqrt(max(.15, 1-(part/79)**2 - (start[2]/110)**2))
    peak = scalp(angle, .73, lift+2) + X*part*.41
    peak[1] -= abs(part)*.19 + max(0.,float(peak[0])*sign - 50)*.32
    if abs(angle) < 1.10:
        peak[2] = min(peak[2], -87 + 11*abs(angle))
        temple[0] = sign*max(71,abs(temple[0]))
        temple[2] = min(temple[2], -79 + 23*abs(angle))
    mid = n * [86 + .58*flare, 0, 114+.75*flare] + n*lift*.74
    mid[1] = -min(67, length*.60)
    tip = n * [88+flare, 0, 115+flare] - length*Y + side*g.rng.uniform(-4,4)
    if style in ("page", "curtains", "french", "stacked"):
        tip -= n * (26 if style == "page" else 10)
    if style in ("butterfly", "shag", "wolf"):
        tip += X*sign*face*29 + n*17
    if style=="side":
        tip += X*71 + Z*42
    if style=="curtains":
        temple = temple + X*sign*6 - Z*16*face
    parting = .49*start+.51*peak+Y*(11+layer*2)
    path = curve([start,parting,peak,temple,mid,tip], 16 if drop < 220 else 23)
    t = np.linspace(0,1,len(path))
    depth = ramp(-65,-215,path[:,1])
    path[:,2] += depth * (63 + face*46)
    path[:,0] += sign*28*face*depth
    if wave:
        phase = angle*4. + g.rng.uniform(-.58,.58)
        wave_t = path[:,1] / (30 if style in ("side","beach") else 17)
        path += (np.sin(wave_t + phase)[:,None]*n + np.cos(wave_t*.89 + phase)[:,None]*side*.70) * (
            wave * ramp(.22,.62,t))[:,None]
    facing = n + Y*ramp(.69,.09,t)[:,None]*2
    if face:
        # Keep the outline outside glasses and the cheeks, then behind the shoulders.
        catch = ramp(64,22,path[:,1])*ramp(-190,-128,path[:,1]) * face
        path[:,0] += sign * np.maximum(0,92 - abs(path[:,0])) * catch
    path[:,2] += ramp(-90,-175,path[:,1])*np.maximum(0,119 - path[:,2])*ramp(-260,-193,path[:,1])
    width = g.rng.uniform(14,22)*(1-.41*layer) * (.65 + .52*ramp(0,.35,t)) * (1.-.33*t**5)
    g.card(path, width, facing, twist=g.rng.uniform(-.63,.63) if wave else .14*sign, arch=.31)


def loose(g, style):
    _, _, _, part, _, _ = CUTS[style]
    g.cap(lambda a,p: 12*ramp(1.94,.39,p), part=part*.23)
    half = .60 if style in ("curtains","butterfly","side","wolf") else .83
    for layer,count in enumerate((28,20)):
        for s in (-1,1):
            for a in np.linspace(half + .069*layer, PI + .07, count):
                lock(g,s*(a + g.rng.uniform(-.031,.031)),style,layer)
    if style in ("fringe","page","micro","french","shag","wolf","mullet"):
        depth = {"fringe":37,"micro":9,"mullet":21,"wolf":32}.get(style,28)
        angle = -.22 if style in ("wolf","shag") else .02
        fringe(g,20,.82,depth,angle,roughness=7 if angle<0 else 1.2,lift=14,peak=7)
    if style in ("side","stacked","curtains","butterfly","aline"):
        for i in range(13):
            d = i/12
            sign = 1 if part >= 0 else -1
            if style in ("curtains","butterfly"):
                sign = (1 if i%2 else -1)
            p = curve([[part,78,-52], [part-sign*25,81+12*d,-85], [-sign*61,34+26*d,-101],
                       [-sign*93,6+22*d,-67], [-sign*(82+16*d),-42,-34]], 12)
            g.card(p,np.linspace(10,4,12) * np.linspace(.35,1.18,12),-Z-X*sign*.64,twist=.6*sign)
