"""Loose hammer and turned zinc pipe offcuts on the bench top."""

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, profile_rounded_rect

from examples.restaurant.model import take_face
from surfaces import BEAM, IRON, OAK, STEEL, ZINC
from tool_atlas import SIZE, hardware, strip

TOP = .956


def pipe(m, x, height, rotation):
    """Continue the outside over two chamfers into the shaded, open bore."""
    if not m.near:
        tube = m.disc(ZINC, (x, .272, TOP+height/2), .144, height, sides=24)
        take_face(tube, 2, -1)
        m.top(tube, IRON)
        return
    profile = [(.144, 0, 202), (.144, height, 59), (.13, height, 40), (.13, 0, 5)]
    if m.fine:
        profile = [(.144, 0, 202), (.144, height-.004, 67), (.143, height-.0015, 61),
                   (.141, height, 57), (.133, height, 45), (.131, height-.0014, 40),
                   (.13, height-.004, 37), (.13, height-.053, 27), (.13, 0, 5)]
    section = np.array(profile)[:, :2]
    metal = gw.revolve(section, sides=m.sides(24), crease_deg=43, at=(x, .272, TOP),
                       turn=(0, 0, rotation))
    part = m.put(hardware, metal)
    take_face(part, 2, -1)
    length = np.linalg.norm(np.diff(section, axis=0, append=section[:1]), axis=1)
    along = np.r_[0, length.cumsum()/length.sum()]
    rows = [row for _, _, row in profile] + [202]
    part.uv0[:, 0] = (4+376*part.uv0[:, 0])/SIZE[0]
    part.uv0[:, 1] = np.interp(part.uv0[:, 1], along, rows)/SIZE[1]


def handle(m):
    """Oval hickory haft rising from its worn butt to the wedged eye in the head."""
    sections = [(671, 14, 17, 26), (682, 21, 25, 25), (724, 20, 26, 26),
                (890, 15, 20, 33), (1054, 16, 21, 39), (1109, 19, 23, 42), (1183, 15, 20, 42)]
    if m.fine:
        sections.insert(1, (674, 18, 22, 25))
        sections.insert(4, (752, 19, 25, 27))
    else:
        sections = [sections[i] for i in (1, 2, 3, 6)]
    oval = profile_circle(1, sides=12 if m.fine else 8)
    outlines = [(oval*[w, h]+[0, rise])/1000 for _, w, h, rise in sections]
    path = [(x/1000, .211, TOP) for x, *_ in sections]
    part = m.put(hardware, gw.loft(outlines, path=path, up=(0, 0, 1), crease_deg=45))
    part.uv0[:, 1] = part.uv0[:, 0]
    part.uv0[:, 0] = (part.positions[:, 0]-.671)/.512
    strip(part, 212, 276)


def hammer(m):
    """Forge a chamfered striking face and taper the opposite end into a cross peen."""
    if not m.near:
        m.box(OAK, (.91, .211, TOP+.024), (.48, .04, .048))
        m.box(STEEL, (1.146, .211, TOP+.042), (.072, .184, .084))
        return
    handle(m)
    sections = [(119, 62, 74), (124, 72, 84), (149, 72, 84), (173, 54, 65),
                (196, 72, 77), (226, 72, 77), (243, 57, 68), (300, 10, 58), (303, 6, 55)]
    if not m.fine:
        sections = [sections[i] for i in (1, 2, 5, 8)]
    outlines = [profile_rounded_rect(w/1000, h/1000, min(w*.00035, .009), corner_steps=1)
                for _, w, h in sections]
    path = [(1.146, y/1000, TOP+.042) for y, _, _ in sections]
    head = m.put(hardware, gw.loft(outlines, path=path, up=(0, 0, 1), crease_deg=36))
    strip(head, 284, 336)
    if m.fine:
        m.box(BEAM, (1.183, .211, TOP+.042), (.002, .005, .029), .0007)
