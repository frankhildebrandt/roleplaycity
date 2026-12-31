"""Twenty-one layers of sawn spruce boards rest on three skids below two webbing straps."""

import numpy as np

from frachtform import Patches, band, bar, block, hoop, section
from frachtholz import (CLAMP, COLUMNS, EDGES, ENDS, FACES, HEART, LENGTH, ROWS, SKID, STRAP, timber)

END, SIDE, REAR = 1.307, .4195, .4215
BASE, TOP = .14, 1.1155
LAYERS = 3*ROWS
PITCH = (TOP-BASE)/LAYERS
STRAPS = -.84, .84
ALONG = 0, 2*END/LENGTH


def boards(patches, rng):
    """Every board touches the one below. Lengths, widths and single torn corners differ."""
    near, far = rng.uniform(0, .007, (LAYERS, COLUMNS)), rng.uniform(0, .024, (LAYERS, COLUMNS))
    near[rng.integers(LAYERS), 1] = far[rng.integers(LAYERS), 2] = 0
    for layer in range(LAYERS):
        cuts = np.linspace(-SIDE, SIDE, COLUMNS+1) + rng.uniform(-.004, .004, COLUMNS+1)
        cuts[[0, -1]] = -SIDE + rng.uniform(0, .003), SIDE - rng.uniform(0, .003)
        row, z = (LAYERS-1-layer) % ROWS, BASE + layer*PITCH
        for k in range(COLUMNS):
            low, high = (cuts[k], z), (cuts[k+1], z + PITCH)
            x = [near[layer, k] - END, END - far[layer, k]]
            edges = rng.uniform(.0028, .0046, 4)
            sections = [section(low, high, edges)]*2
            if rng.random() < .17:
                x.insert(1, x[1] - rng.uniform(.05, .16))
                torn = edges + rng.uniform(.004, .013)*np.eye(4)[rng.integers(4)]
                sections = [*sections, section(low, high, torn)]
            edge, face = EDGES.part(0, row, 1, ROWS), FACES.part(0, COLUMNS-1-k, 1, COLUMNS)
            ends = [ENDS.part(*rng.integers((COLUMNS, ROWS)), COLUMNS, ROWS) for _ in range(2)]
            start = rng.random()
            bar(patches, x, sections, (face, edge, face, edge), ends, (start, start + ALONG[1]))


def buckle(patches, x, z):
    """A clamp with two cheeks, the webbing around its roller, a lever and the loose tail."""
    def plate(low, high):
        look = (CLAMP, (0, 1), (0, 1))
        block(patches, (x+low[0], low[1], z+low[2]), (x+high[0], high[1], z+high[2]), (look,)*4, look, look)

    plate((-.0235, -.4245, -.046), (.0235, -REAR, .036))
    for side in (-1, 1):
        plate((side*.0235-.0015, -.4365, -.026), (side*.0235+.0015, -.424, .024))
    plate((-.0185, -.4362, .009), (.0185, -.434, .058))
    for y, radius, half, region in ((-.4302, .0052, .021, STRAP), (-.4302, .003, .0262, CLAMP)):
        roll = section((y-radius, z-radius), (y+radius, z+radius), [.58*radius]*4)
        bar(patches, (x-half, x+half), (roll, roll), (region,)*4, (CLAMP, CLAMP), (0, .04))
    hang = np.array(((-.4346, 0), (-.4352, -.04), (-.4331, -.085), (-.4296, -.128)))
    for sign in (1, -1):
        rows = [np.column_stack((np.full(4, x + sign*side*.0165), hang[:, 0], z + hang[:, 1])) for side in (-1, 1)]
        patches.grid(np.stack(rows, 1)[::-1], (0, -sign, 0), hang[::-1, 1:], [[0, 1]], STRAP)


def skid(m, x):
    """The load has rounded and darkened the upper edges of the bearer."""
    patches = Patches()
    outline = section((-.0835, 0), (.0835, BASE), (.005, .005, .011, .011))
    bar(patches, (-.417, .417), (outline, outline), (SKID,)*4, (HEART, HEART), (x, x + .52))
    m.add("ladung", patches.shape(), (x, 0, 0), (0, 0, 90))


def distant(patches, lod):
    """The same rows of edges and ends on flat sides."""
    height = ROWS*PITCH
    for i in range(3):
        side, end = (EDGES, ALONG, (0, 1)), (ENDS, (0, 1), (0, 1))
        z = BASE + i*height
        block(patches, (-END, -SIDE, z), (END, SIDE, z + height), (side, end, side, end),
              top=(FACES, ALONG, (0, 1)) if i == 2 else None,
              floor=(FACES, ALONG, (0, 1)) if i == 0 and lod == 1 else None)
    look, end = (SKID, (0, .5), (0, 1)), (HEART, (0, 1), (0, 1))
    for x in (-.967, 0, .967):
        long = look if lod == 1 or x else None
        block(patches, (x-.0835, -.417, 0), (x+.0835, .417, BASE), (end, long, end, long),
              floor=look if lod == 1 else None)


def bundle(m):
    m.images["ladung"] = timber().print()
    patches = Patches()
    if m.lod:
        distant(patches, m.lod)
    else:
        boards(patches, np.random.default_rng(73))
        for x in (-.967, 0, .967):
            skid(m, x)
    if m.lod < 2:
        outline, normals = hoop((-REAR, BASE-.002), (REAR, 1.116), .006, 2 - m.lod)
        for x in STRAPS:
            band(patches, x, .036, outline, normals, .002, STRAP, edges=not m.lod)
    if m.lod == 0:
        for x, z in zip(STRAPS, (.684, .713)):
            buckle(patches, x, z)
    elif m.lod == 1:
        for x, z in zip(STRAPS, (.684, .713)):
            look = CLAMP, (0, 1), (0, 1)
            block(patches, (x-.025, -.4365, z-.046), (x+.025, -REAR, z+.058), (look, look, None, look), look)
    m.add("ladung", patches.shape())
