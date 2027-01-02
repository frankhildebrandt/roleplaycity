"""The corded box of Bulkhead Freight. A wooden grip on the cord closes in the hand."""

import greenware as gw

from examples.taschen.materials import CORD, KRAFT, MAROON, PAPER, WOOD, bulkhead
from examples.taschen.shapes import cord

W, D, H = .30, .20, .21


def paket(m):
    box = gw.box(W, D, H, at=(0, 0, H / 2))
    m.put(PAPER, gw.bevel(box, .006, segments=2), 0)
    m.put(PAPER, box, 2, 1)
    m.box(MAROON, (0, 0, H), (W + .002, .046, .002), last=1)
    for side in (-1, 1):
        m.box(MAROON, (side * W / 2, 0, H - .03), (.002, .046, .062), last=1)
        m.box(CORD, (side * .07, 0, H / 2), (.005, D + .008, H + .008), last=1)
        m.tube(CORD, [(side * .07, 0, H + .002), (side * .064, 0, H + .05), (side * .05, 0, H + .07)], .0028, 1, sides=6)
    m.box(CORD, (0, 0, H / 2), (W + .008, .005, H + .009), last=0)
    cord(m, WOOD, [(-.055, 0, H + .07), (.055, 0, H + .07)], .0095, 0, 10)
    m.box("#efe7d6", (-.005, -D / 2, .088), (.13, .002, .086), last=1)
    for row, width in enumerate((.052, .064, .04)):
        m.box("#4b4740", (.032 - (.064 - width) / 2, -D / 2 - .0011, .108 - row * .018), (width, .0012, .005), last=0)
    m.print(bulkhead, (-.042, -D / 2 - .0014, .088), .044, .07, last=0)
    m.box(KRAFT, (0, D / 2, H - .03), (W * .99, .0015, .004), last=0)
