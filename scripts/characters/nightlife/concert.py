"""The original EBBE / FLUT tour mark, sewn onto the oversized shirt."""

import numpy as np

from underwear.panels import BAND, BUTTON


LETTERS = {
    "E": ("0040", "0004", "0232", "0444"),
    "B": ("0004", "0030", "3041", "4132", "0232", "3243", "4334", "0434"),
    "F": ("0040", "0004", "0232"),
    "L": ("0004", "0444"),
    "U": ("0004", "4044", "0444"),
    "T": ("0040", "2024"),
}


def title(front, text, top):
    """Lay out condensed, slanted capitals in camera order across the front."""
    for index, letter in enumerate(text):
        for stroke in LETTERS[letter]:
            xy = np.array(list(map(int, stroke)), float).reshape(2, 2)
            xy[:, 0] = 0.103 - 0.057 * index - 0.009 * xy[:, 0] + 0.0025 * xy[:, 1]
            xy[:, 1] = top - 0.014 * xy[:, 1]
            front.tape(np.linspace(*xy, 4), 0.011, BAND, 0.005)


def mark(front, back, shoulder):
    """Break a vinyl disc with a lightning flash. Repeat its rhythm on the back."""
    title(front, "EBBE", shoulder - 0.082)
    title(front, "FLUT", shoulder - 0.336)
    middle = shoulder - 0.236
    for side in (-1, 1):
        for radius in (0.056, 0.079):
            t = np.linspace(-1.18, 1.18, 15)
            path = np.column_stack((side * radius * np.cos(t), middle + radius * np.sin(t)))
            front.tape(path, 0.010, BAND)
    bolt = np.array([[-0.022, 0.083], [0.021, 0.001], [-0.020, 0.001], [0.018, -0.083]])
    for a, b in zip(bolt, bolt[1:]):
        front.tape(np.linspace(a, b, 6) + [0, middle], 0.016, BUTTON, 0.008)
    for i, height in enumerate((2, 5, 3, 7, 4, 8, 6, 3, 5, 2, 4)):
        x, y = 0.016 * (i - 5), shoulder - 0.120
        back.tape(np.linspace([x, y - height * 0.006], [x, y + height * 0.006], 5), 0.010, BAND)
