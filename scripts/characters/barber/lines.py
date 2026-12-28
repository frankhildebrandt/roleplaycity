"""Outlines on the chart of the face, from the middle over the right half."""

from .trim import both

# The upper edge of a full beard passes the lower lip and the corner of the mouth, climbs over the cheek and meets the sideburn before the ear.
CHEEK = both([(0, 29.5), (13, 30), (26, 30), (35, 32.5), (39, 40), (46, 45), (60, 37), (84, 24), (107, 21), (120, 30), (133, 31)])
JAW = both([(0, 4), (10, 4), (20, 4), (27, 4), (33, 5), (39, 6), (51, 2), (72, -4), (93, -4), (110, 3), (128, 8)])
NECK = both([(0, -44), (8, -44), (16, -43), (23, -43), (30, -42), (38, -41), (50, -39), (68, -36), (86, -32), (102, -27), (118, -13)])

# A moustache runs from below the nose to the edge of the upper lip.
NOSE = [(-.5, 57.5), (10, 57.5), (20, 56), (30, 53), (38, 48)]
LIP = [(1, 46), (13, 45), (26, 41), (36, 36), (43, 30)]
# With a beard it ends lower, beside the mouth.
FLOW = [(1, 45), (15, 42), (28, 36), (39, 28), (48, 19)]
