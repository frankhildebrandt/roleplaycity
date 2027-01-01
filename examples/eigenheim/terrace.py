"""Teak lounge chair with two welted outdoor cushions. One atlas covers all three levels."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle
import numpy as np
from PIL import Image


@cache
def upholstery():
    """Quarter-sawn teak, two basket weaves, piping and recessed brass pins."""
    rng = np.random.default_rng(128)
    y, x = np.indices((96, 256))
    grain = y + 1.65*np.sin(x*.027+y*.12) + .64*np.sin(x*.068-y*.17)
    shade = 9*np.sin(grain*.46) + 5*np.sin(grain*1.78) + rng.normal(0, 3, x.shape)
    timber = [143, 91, 56] + shade[..., None]*[1, .84, .57]
    weave = ((x//2+y//2) % 2)*2-1
    yarn = 8*weave*((x % 2)-(y % 2)) + rng.normal(0, 6, x.shape)
    yarn += rng.normal(0, 3, (96, 1)) + rng.normal(0, 3, (1, 256))
    flax = [198, 187, 165] + yarn[..., None]
    sea = [51, 82, 84] + yarn[..., None]
    trim = np.repeat([[201, 188, 156], [100, 89, 72], [175, 130, 73], [58, 45, 37]], 8, axis=0)
    atlas = np.vstack((timber, flax, sea, np.broadcast_to(trim[:, None], (32, 256, 3))))
    return Image.fromarray(atlas.astype("uint8"))


def timber(m, at, size, rake=0, taper=0):
    """Align the grain with each rail before raking the legs and back."""
    part = m.box(upholstery, (0, 0, 0), size, .005)
    along = np.argmax(size)
    u, v, w = np.roll(part.positions, -along, axis=1).T
    part.uv0[:, 0] = .5 + u + .3*v
    part.uv0[:, 1] = .15 + (v+w)*min(1, .2/(np.ptp(v)+np.ptp(w))) + .1*at[0]
    x, y, z = part.positions.T
    x *= 1 + taper*(z/size[2]-.5)
    y += rake*z
    part.normals[:, 2] -= rake*part.normals[:, 1]
    part.normals /= np.linalg.norm(part.normals, axis=1, keepdims=True)
    part.positions += at
    return part


def trim(part, swatch):
    part.uv0[:] = .5, (292+8*swatch)/320


def cushion(m, center, half, back=False, tilt=76):
    """Loft shallow domes into softly boxed corners, then set the welt into the rolled edge."""
    a, b, h = half
    profile = [(.88, -.92), (.98, -.73), (1, -.4), (1, .36), (.986, .67),
               (.95, .82), (.8, .96), (.55, 1)]
    if not m.fine:
        profile = [(.92, -.9), (1, -.55), (1, .49), (.91, .92)]
    if not m.near:
        profile = [(1, -.92), (1, 1)]
    arc = (4, 2, 1)[m.lod]
    count = 4*(arc+1)
    turn = (tilt if back else 0, 0, 0)
    points, uv, faces = [], [], []
    for row, (scale, height) in enumerate(profile):
        for i in range(count):
            corner, step = divmod(i, arc+1)
            angle = tau/4*(corner+step/arc)
            x = scale*(.83*(1 if corner in (0, 3) else -1)+.17*cos(angle))
            y = scale*(.83*(1 if corner < 2 else -1)+.17*sin(angle))
            points.append((x*a, y*b, height*h))
            uv.append((.5+.43*x+.04*height, (.45 if not back else .75)+.123*y+.014*height))
            if row:
                p, q = (row-1)*count+i, (row-1)*count+(i+1)%count
                faces.extend(((p, q, q+count), (p, q+count, p+count)))
    top = len(points)-count
    for i in range(1, count-1):
        faces.extend(((0, i+1, i), (top, top+i, top+i+1)))
    m.put(upholstery, gw.mesh(points, faces, uv0=uv, at=center, turn=turn))
    if m.fine:
        rim = points[4*count:5*count]
        welt = gw.sweep(profile_circle(.0038, sides=5), rim+[rim[0]], crease_deg=80, at=center, turn=turn)
        trim(m.put(upholstery, welt), 0 if back else 1)


def terrace_chair(m):
    """Keep the original footprint and the top of the seat at 47 cm."""
    m.solid("chair", (0, 0, .483), (.809, .847, .966))
    cushion(m, (0, -.057, .404), (.33, .332, .066))
    cushion(m, (0, .235, .731), (.332, .31, .088), back=True)
    for side in (-1, 1):
        x = .355*side
        timber(m, (x, -.043, .629), (.085, .722, .037))
        timber(m, (x, -.03, .306), (.049, .612, .071))
        timber(m, (x, -.279, .308), (.05, .057, .616), .17, .32)
        timber(m, (x, .304, .158), (.05, .064, .316), -.58, .24)
        timber(m, (x, .288, .631), (.05, .055, .683), .25)
        timber(m, (0, -.045+side*.281, .298), (.684, .047, .076))
        if m.fine:
            for y in (-.279, .207):
                trim(m.disc(upholstery, (side*.38, y, .305), .012, .004, "+x", 10), 3)
                trim(m.disc(upholstery, (side*.382, y, .305), .0075, .003, "+x", 10), 2)
    timber(m, (0, .381, .964), (.673, .033, .071), .25)
    timber(m, (0, .263, .488), (.674, .036, .064), .25)
    if m.near:
        for i in range(-3, 4):
            timber(m, (.088*i, .329, .729), (.046, .022, .454), .25)
    if m.fine:
        for i in range(-2, 3):
            timber(m, (0, -.04+.096*i, .325), (.673, .078, .04))
    else:
        timber(m, (0, -.04, .325), (.673, .458, .04))
