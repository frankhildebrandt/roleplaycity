"""Timber cladding and stage boards, with a consistent scale on narrow returns."""

import numpy as np
from PIL import Image

from examples.gaengeviertel.surfaces import grain


def board_field(rng, size, pitch, colour):
    """Run long fibres past knots in individual planks, with a planed lip next to each joint."""
    length, width = size
    along, across = np.indices(size)
    board, edge = divmod(across, pitch)
    count = width//pitch
    fibres = grain(rng, (length//8, width), 2).astype("float32")
    fibres = np.asarray(Image.fromarray(fibres).resize((width, length)))
    knot = np.hypot(edge-rng.uniform(3, pitch-3, count)[board],
                    .53*(along-rng.integers(10, length-10, count)[board]))
    shade = rng.normal(0, 9, count)[board] + 7*fibres + 4*grain(rng, size, 4)
    shade += (21*np.sin(1.63*knot)-16)*np.exp(-knot/4)
    shade[edge == 0] -= 51
    shade[edge == 1] += 14
    return colour + shade[..., None]*[1, .84, .68]


def siding(rng, size, colour, row, spacing):
    """Drive paired nails through the boards into the rails and stain the bottom edge."""
    length, width = size
    boards = board_field(rng, size, 12, colour)
    z, x = np.indices(size)
    boards -= (26*np.exp(-z/16)+9*np.exp((z-length+1)/19))[..., None]
    nails = rng.integers(row, row+3, width//12)[x//12]
    boards[(z % spacing == nails) & ((x % 12 == 3) | (x % 12 == 9))] *= .49
    return boards


def wall(m, paint, at, size, span=None, offset=0):
    """Keep the original wall collider and crop the same timber print on both returns."""
    m.solid(f"wall_{len(m.boxes)}", at, size)
    part = m.box(paint, at, size)
    axis = 0 if size[0] > size[1] else 1
    length, width, height = (part.positions-at)[:, (axis, 1-axis, 2)].T
    u = np.where(abs(part.normals[:, axis]) > .5, width, length)
    v = np.where(abs(part.normals[:, 2]) > .5, width, height)
    part.uv0[:] = .5+np.column_stack((u+offset, v))/(span or (size[axis], size[2]))
