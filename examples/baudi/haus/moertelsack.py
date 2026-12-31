"""Twenty-eight mortar sacks settle on a used Euro pallet below two packing bands."""

import numpy as np

from frachtatlas import Region
from frachtform import Patches, band, bar, block, hoop, quad, section
from frachtpapier import BAND, BLOCK, BOARD, LONG, ROWS, RUNNER, SEAL, SHORT, TOPS, paper
from sacklage import sack, surface

DECK, TOP, LAYERS = .144, 1.0248, 7
BANDS = -.3, .3
SIDE = .3995


def turned(region):
    """The same print upside down."""
    return Region(region.x + region.w, region.y + region.h, -region.w, -region.h)


def heights():
    """The weight above presses the lowest sacks thinner than those on top."""
    share = np.linspace(.94, 1.06, LAYERS)
    return DECK + (TOP-DECK)*np.concatenate(((0,), np.cumsum(share)/share.sum()))


def row(layer):
    """Rows run downwards from the top layer. The printed one appears once per long side."""
    below = LAYERS-1-layer
    return below if below < ROWS else below-ROWS+1


def sacks(patches, rng):
    planes = heights()
    for layer in range(LAYERS):
        r = row(layer)
        for i, x in enumerate((-.298, .298)):
            for j, y in enumerate((-.196, .196)):
                at = x + rng.uniform(-.003, .003), y + rng.uniform(-.0015, .0015)
                rings = surface((.584, .38), planes[layer:layer+2], rng.uniform(-.6, .6), at, rng)
                skins = (LONG.part(i, r, 2, ROWS), SHORT.part(j, r, 2, ROWS),
                         LONG.part(1-i, r, 2, ROWS), SHORT.part(1-j, r, 2, ROWS))
                top = TOPS.part(i ^ j, 0, 2, 1)
                sack(patches, rings, skins, turned(top) if j else top, TOPS.part(1, 0, 2, 1))


def board(patches, low, high, region, u):
    outline = section(low[1:], high[1:], [.003]*4)
    bar(patches, (low[0], high[0]), (outline, outline), (region,)*4, (BLOCK, BLOCK), (u, u + .74*(high[0]-low[0])))


def pallet(m, patches):
    """Nine blocks, three runners, three cross boards and five deck boards, all in contact."""
    for i, y in enumerate((-.329, 0, .329)):
        board(patches, (-.6, y-.071, 0), (.6, y+.071, .022), RUNNER, .31*i)
        for x in (-.527, 0, .527):
            look = BLOCK, (0, 1), (0, 1)
            block(patches, (x-.0715, y-.071, .022), (x+.0715, y+.071, .1), (look,)*4)
    cross = Patches()
    for i, x in enumerate((-.526, 0, .526)):
        board(cross, (-.3975, x-.0725, .1), (.3975, x+.0725, .122), RUNNER, .17+.4*i)
    m.add("ladung", cross.shape(), None, (0, 0, 90))
    for i, y in enumerate((-.3255, -.164, 0, .164, .3255)):
        board(patches, (-.6, y-.072, .122), (.6, y+.072, DECK), BOARD, .23*i)


def cushions(patches):
    """One pinched belt per layer keeps the grooves of the stack at medium distance."""
    planes, corners = heights(), np.array(((-1, -1), (1, -1), (1, 1), (-1, 1)))
    for layer, (z0, z1) in enumerate(zip(planes, planes[1:])):
        rings = np.array([np.column_stack((corners*(np.array((.591, .388))-inset), np.full(4, z)))
                          for z, inset in ((z0, .02), ((z0+z1)/2, 0), (z1, .02))])
        for k in range(4):
            out = np.array(((0, -1), (1, 0), (0, 1), (-1, 0))[k])
            normals = np.array([(*out*.92, tilt) for tilt in (-.39, 0, .39)])[:, None]
            normals = normals/np.linalg.norm(normals, axis=2, keepdims=True)
            region = (SHORT if k % 2 else LONG).part(0, row(layer), 1, ROWS)
            patches.grid(rings[:, (k, (k+1) % 4)], np.repeat(normals, 2, 1), [[0, 1]], [[1], [.5], [0]], region)


def tops(patches, z, w, d):
    for y0, y1, region in ((-d, 0, TOPS), (0, d, turned(TOPS))):
        patches.grid([[(-w, y0, z), (w, y0, z)], [(-w, y1, z), (w, y1, z)]], (0, 0, 1), [[0, 1]], [[1], [0]], region)


def upright(patches, start, end, out):
    """One side of a block between runner and deck. It is lit like the straight side facing that axis."""
    (x0, y0), (x1, y1) = start, end
    if (y1-y0)*out[0] < (x1-x0)*out[1]:
        start, end = end, start
    rows = [[(*start, z), (*end, z)] for z in (.022, .1)]
    patches.grid(rows, (*out, 0), [[0, 1]], [[1], [0]], BLOCK)


def blocks(patches):
    """Corner blocks are complete. Diagonals behind the front and back block save a side at full width.

    The outer ends belong to the runners. The block in the middle is a wall that shows both ways.
    """
    for i in (-1, 1):
        outer, inner, half = i*.6, i*.4555, i*.0715
        for j in (-1, 1):
            edge, back = j*.4, j*.258
            upright(patches, (outer, edge), (inner, edge), (0, j))
            upright(patches, (outer, back), (inner, back), (0, -j))
            upright(patches, (inner, edge), (inner, back), (-i, 0))
            upright(patches, (half, edge), (-half, back), (i, 0))
    for j in (-1, 1):
        for y in (j*.4, 0):
            upright(patches, (-.0715, y), (.0715, y), (0, j))


def open_pallet(patches):
    """Runners along X and separate blocks keep the fork openings on all four sides."""
    end, long = (BLOCK, (0, 1), (0, 1)), (BOARD, (0, .9), (0, 1))
    for y in (-.329, 0, .329):
        block(patches, (-.6, y-.071, 0), (.6, y+.071, .022), (long, None, long, None), long)
        for side in (-1, 1):
            quad(patches, [(side*.6, y+side*v, z) for v, z in ((-.071, 0), (.071, 0), (.071, .1), (-.071, .1))], *end)
    blocks(patches)
    block(patches, (-.6, -.3975, .1), (.6, .3975, DECK), (long,)*4, long, long)


def medium(patches):
    cushions(patches)
    tops(patches, TOP, .571, .368)
    open_pallet(patches)


def far(patches):
    """Two printed quads per long side continue the rows of the nearer models."""
    w, d = .59, .388
    middle = heights()[LAYERS-ROWS]
    for z0, z1, first in ((DECK, middle, 1), (middle, TOP, 0)):
        look = LONG, (0, 1), (first/ROWS, 1)
        block(patches, (-w, -d, z0), (w, d, z1), (look, None, look, None))
    end, deck = (SHORT, (0, 1), (0, 1)), (BOARD, (0, .9), (0, 1))
    block(patches, (-w, -d, DECK), (w, d, TOP), (None, end, None, end))
    tops(patches, TOP, w, d)
    block(patches, (-.6, -.4, 0), (.6, .4, DECK), (deck,)*4)


def bracket():
    """Two sides and the top of a band from the lower edge of the deck, with plain corners."""
    top = SIDE-.01, 1.026
    half = np.array(((SIDE, .1), top, top)), np.array(((1, 0), (1, 0), (0, 1)))
    return [np.concatenate((line, line[::-1]*(-1, 1))) for line in half]


def straps(patches, lod):
    """Close to the player the bands run around the deck. Further away they end at its lower edge."""
    outline, normals = bracket() if lod else hoop((-SIDE, .1195), (SIDE, 1.026), .03, 3)
    for x in BANDS:
        band(patches, x, .019, outline, normals, .0012, BAND, edges=False, closed=not lod)


def stack(m):
    m.images["ladung"] = paper().print()
    patches = Patches()
    if m.lod == 0:
        pallet(m, patches)
        sacks(patches, np.random.default_rng(409))
    else:
        (medium if m.lod == 1 else far)(patches)
    if m.lod < 2:
        straps(patches, m.lod)
    if m.lod == 0:
        look = SEAL, (0, 1), (0, 1)
        for x, z in zip(BANDS, (.58, .63)):
            block(patches, (x-.012, -.4, z-.022), (x+.012, -.398, z+.022), (look, look, None, look), look, look)
    m.add("ladung", patches.shape())
