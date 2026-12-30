"""Read which dress sleeves must be open and how they may move."""

import numpy as np

from cloth_edges import cuff_motion
import tattoo_layers  # noqa: F401
from dresses.cuffs import free_arms, snug


def limb(library, cut):
    """Return the two joints of the right arm around the cuff."""
    segment = int(cut.sleeve >= 1)
    return [-library.bind[library.joints.index(f"{joint}_r"), 12:15]
            for joint in ("upperarm", "lowerarm", "hand")[segment:segment + 2]]


def tucked(library, skin, cut):
    """The covered end of an arm in a short sleeve stays well inside the cloth, clear of the armpit."""
    if not 0 < cut.sleeve < 1:
        return
    start, end = limb(library, cut)
    axis = (end - start) / np.linalg.norm(end - start)
    offset = skin.points[skin.points[:, 0] > 0] - start - cut.sleeve * (end - start)
    along = offset @ axis
    radius = np.linalg.norm(offset - along[:, None] * axis, axis=1)
    arm = radius < 0.11
    covered, bare = (radius[arm & (along > a) & (along < b)].max() for a, b in ((-0.09, -0.045), (0, 0.05)))
    assert covered < 0.8 * bare, (covered, bare)


def sleeve(library, name, cloth, cut):
    """Return the arm axis and open sides of a dress sleeve. Loose ones hang, gathered and tight ones rest.
    A tight cuff may be a little narrower than the elbow it covers."""
    sides = [2 * i - 3 for i in free_arms(cut)]
    if not sides:
        return None
    start, end = limb(library, cut)
    if snug(cut):
        travel = library.meshes[name]["primitives"][0]["attributes"].get("_DRAPE")
        x, y, _ = cloth.points.T
        arms = (abs(x) > 0.2) & (y > -library.bind[library.joints.index("thigh_r"), 13])
        assert travel is None or not library.read(travel).reshape(-1, 3)[arms].any(), name
    else:
        cuff_motion(library, name, cloth, sides=sides, start=0.17)
    return end - start, sides, -0.004 if snug(cut) else 0.008
