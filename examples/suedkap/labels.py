"""Printed wraps around round bodies."""

from dataclasses import replace

import numpy as np


def wrap(model, part, middle, span, turn=0):
    """Run a print once around an upright body, from the top of its span to the bottom. Every face gets corners of its own."""
    corners = part.indices.ravel()
    positions = part.positions[corners]
    x, y = (positions[:, :2] - middle).T
    u = (np.arctan2(y, x)/(2*np.pi) + turn).reshape(-1, 3)
    u += (u.max(axis=1, keepdims=True) - u > .5)
    uv = np.column_stack((u.ravel(), 1 - (positions[:, 2] - span[0])/span[1]))
    label = replace(part, positions=positions, normals=part.normals[corners], uv0=uv,
                    indices=np.arange(len(corners)).reshape(-1, 3))
    at = next(i for i, (_, p) in enumerate(model.parts) if p is part)
    model.parts[at] = (model.parts[at][0], label)
