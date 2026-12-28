"""Three complete animal costumes. No skin, hair, human hands or shoes are needed."""

import numpy as np

from complexion import fade
from dresses.applique import Surface

from . import faces, giraffe, unicorn
from .fabric import ACCENT, PEARL, STITCH
from .onesie import coverall, limbs
from .plush import GOLD, MILK, PLUSH, ROSE, TAGS, Plush, cap


class Neck(Plush):
    def skin(self, points):
        """Keep the collar on the shoulders and carry the top of a long neck with the head."""
        values = super().skin(points)
        height = points[:, 1] - self.origin[1]
        lower, upper = fade(0, -0.10, height), fade(0.026, 0.162, height)
        values[:, 15:] *= 1 - (lower + upper)[:, None]
        for joint, factor in (("spine_03", lower), ("head", upper)):
            values[:, 15 + list(self.model.joints).index(joint)] = factor
        return values


def bib(shell, block):
    """Fit the bear's soft oval belly to the actual shape of the suit."""
    front = Surface(shell)
    angle = np.arange(28) * np.pi / 14
    path = np.column_stack((0.145 * np.cos(angle), -0.204 * np.sin(angle)))
    center = [0, block.waist + 0.061]
    rows = []
    for t in (0.25, 0.5, 0.75, 0.95, 1):
        row = front.pin(center + path * t, 0.005 + 0.019 * (1 - t**2))
        rows.append(shell.add(row))
    cap(shell, rows[0], front.pin([center], 0.025)[0], ACCENT)
    for a, b in zip(rows, rows[1:]):
        shell.band(b, a, ACCENT + STITCH if b is rows[-1] else ACCENT)


def bear(shell, block, neck):
    """Tie a berry scarf at one side, with a tucked knot and two stitched ends."""
    model = block.model
    bib(shell, block)
    neck.loft([(0, -0.103, -0.012, 0.100, 0.089), (0, -0.061, -0.014, 0.145, 0.136),
               (0, -0.045, -0.013, 0.150, 0.140), (0, -0.018, -0.011, 0.153, 0.144),
               (0, 0.018, -0.009, 0.133, 0.127)], [PLUSH, MILK, ROSE, ROSE], 22)
    front = Surface(shell)
    for dx, y in ((-0.046, 0.212), (0.039, 0.148)):
        path = np.linspace([0.081, block.shoulder + 0.031], [0.081 + dx, block.shoulder - y], 11)
        front.tape(path, 0.063, ROSE, 0.026)
        front.tape(path[-3:], 0.064, MILK, 0.029)
    neck.oval([0.085, -0.061, -0.135], [0.052, 0.054, 0.044], ROSE, 12, 8)
    neck.oval([0.084, -0.060, -0.174], [0.024, 0.024, 0.013], GOLD, 12, 6)
    neck.oval([0.084, -0.060, -0.186], [0.013, 0.013, 0.005], MILK + PEARL, 10, 5)
    tail = Plush(shell, model, "pelvis")
    tail.oval([0, -0.015, 0.182], [0.088, 0.087, 0.085], PLUSH, 14, 9)
    faces.bear(Plush(shell, model, "head", (0, 0.039, -0.007)))


def bake(block):
    """Append the mascots after the fifteen costumes with exposed cuffs."""
    for cut, decorate in ((17, bear), (18, giraffe.dress), (19, unicorn.dress)):
        shell = coverall(block, cut)
        neck = Neck(shell, block.model, "neck_01")
        decorate(shell, block, neck)
        limbs(shell, block.model, cut)
        shell.save(block.model, cut, TAGS if cut == 19 else TAGS[:7])
