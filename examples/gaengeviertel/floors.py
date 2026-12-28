"""Lay adjoining floor patches without doubling the surface below a tile or a threshold."""

from masonry import Wall, carpet
from surfaces import BEAM, BRASS, CREAM, PETROL, SOAP, ZINC, boards


def tiled(m, a, b, front, back):
    if not m.near:
        carpet(m, SOAP, a, b, front, back)
        return
    nx, ny = round((b-a)/.318), round((back-front)/.318)
    dx, dy = (b-a)/nx, (back-front)/ny
    gap = .008 if m.fine else 0
    for j in range(ny):
        y = front+j*dy
        if gap:
            carpet(m, ZINC, a, b, y, y+gap)
        for i in range(nx):
            x = a+i*dx
            if gap:
                carpet(m, ZINC, x, x+gap, y+gap, y+dy)
            border = min(i, j, nx-i-1, ny-j-1) == 1
            base = PETROL if border else SOAP if (i+j) % 2 else CREAM
            carpet(m, base, x+gap, x+dx, y+gap, y+dy)


def floor(m, paint, side, depth, wet):
    front, back, left = .3, depth-.3, .3-side
    for a, b, door in wet:
        if a > left:
            carpet(m, paint, left, a, front, back)
        carpet(m, paint, a, b, front, door)
        tiled(m, a, b, door, back)
        left = b
    if left < side-.3:
        carpet(m, paint, left, side-.3, front, back)


def panelling(m):
    """Oil-darkened boards and a worn brass rubbing strip behind the club banquettes."""
    if not m.near:
        return
    sections = (
        (Wall(m, 1, y=5.8), -7.846, -3.985, .866),
        (Wall(m, 1, x=-7.9, outside=1), .376, 5.724, .741),
        (Wall(m, 1, y=.3, outside=1), -7.859, -1.624, .753),
        (Wall(m, 1, x=-7.9, outside=1), 6.176, 9.422, .961),
        (Wall(m, 1, y=9.5), -7.854, -2.104, .968),
    )
    for wall, a, b, high in sections:
        wall.face(boards, a, b, .135, high, .019)
        wall.bar(BEAM, a, b, high, high+.042, .057, .032)
        if m.fine:
            wall.bar(BRASS, a+.014, b-.014, high+.018, high+.031, .022, .057)
            n = round((b-a)/.91)
            for i in range(n+1):
                u = a+i*(b-a)/n
                wall.bar(BEAM, u-.017, u+.017, .14, high, .027, .027)
