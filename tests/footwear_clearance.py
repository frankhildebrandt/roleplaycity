"""Check sock and trouser clearance at the ankle of the new pairs."""

import numpy as np

from stockings_fit import shape
from underwear_assets import SHAPES
from underwear_waist import outside, section
from wardrobe_assets import Library


def covered(outer, inner, heights, case):
    """Adding a hidden layer must not enlarge the silhouette on any radial sample."""
    assert len(heights) and inner[:, :, 1].min() < heights[0] < inner[:, :, 1].max(), case
    for height in heights:
        inside = section(inner, height)
        if not len(inside):
            continue
        cloth = section(outer, height)
        excess = outside(np.vstack((cloth, inside))) - outside(cloth)
        assert excess.max() < 1e-6, (case, height, excess.max())


def clearance(lib, body, pairs):
    """Test the thick sock cuff inside boots and tall trim inside fitted leggings."""
    shoes = {i: pair for i, pair in pairs.items() if 39 <= i <= 46 or 149 <= i <= 258}
    if not shoes:
        return
    origin = -lib.bind[lib.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    leggings = Library("bottoms-" + body).garment("bottom5")
    socks = {i: lib.garment(f"shoeFeet{i}Sock") for i in shoes}
    rims = {39: 0.211, 40: 0.211, 41: 0.211, 149: 0.211, 150: 0.183, 153: 0.163, 157: 0.203,
            158: 0.211, 159: 0.167, 160: 0.211, 161: 0.184, 163: 0.211,
            167: 0.211, 170: 0.211, 171: 0.183, 173: 0.211, 174: 0.211, 176: 0.184,
            180: 0.211, 181: 0.173, 182: 0.211, 183: 0.211, 186: 0.155, 189: 0.211, 190: 0.211,
            207: 0.211, 209: 0.211, 210: 0.201, 211: 0.211, 212: 0.191, 213: 0.211, 217: 0.173,
            221: 0.163, 225: 0.201, 226: 0.211, 229: 0.211, 233: 0.211, 235: 0.211, 237: 0.211,
            238: 0.186, 240: 0.181, 243: 0.211, 252: 0.211, 254: 0.211, 256: 0.211, 258: 0.186}
    cuffs = {i: np.arange(0.152, top, 0.005) * (1 if body == "male" else 0.903) for i, top in rims.items()}
    hem = np.arange(leggings[0][:, 1].min() + 0.004, 0.19, 0.004)

    for build, fitness in SHAPES:
        def shin(item, tucked=False):
            points = shape(item, build, fitness)
            if tucked:
                points += item[2].get("tucked", 0)
            faces = item[1]
            y = points[faces, 1]
            use = (points[faces[:, 0], 0] > 0) & (y.max(axis=1) > 0.125) & (y.min(axis=1) < 0.215)
            return points[faces[use]] - origin

        leg = shin(leggings)
        for cut, shoe in shoes.items():
            case = body, cut, build, fitness
            tucked = np.vstack((shin(shoe, True), shin(socks[cut], True)))
            covered(leg, tucked, hem, ("hem", case))
            if cut in cuffs:
                covered(shin(shoe), shin(socks[cut]), cuffs[cut], ("sock", case))
