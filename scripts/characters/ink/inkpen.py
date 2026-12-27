"""Draw absolute SVG paths into a supersampled coverage mask. Requires Pillow 11.3+."""

from cmath import phase, rect
from math import degrees, radians
import re

from PIL import Image, ImageDraw

CELL = 256
SCALE = 8


def curves(data):
    """Flatten lines and quadratic or cubic Béziers, keeping subpaths separate."""
    tokens = iter(re.findall(r"[A-Za-z]|-?\d+(?:\.\d+)?", data))
    points = []
    for token in tokens:
        if token.isalpha():
            command = token
            if token == "Z":
                points.append(points[0])
            continue
        point = complex(float(token), float(next(tokens)))
        if command == "M":
            if points:
                yield points
            points = [point]
            command = "L"
        elif command == "L":
            points.append(point)
        else:
            start = points[-1]
            end = complex(float(next(tokens)), float(next(tokens)))
            if command == "C":
                control, end = end, complex(float(next(tokens)), float(next(tokens)))
            elif command != "Q":
                raise ValueError(f"Unknown path command {command}")
            for step in range(1, 33):
                t = step / 32
                s = 1 - t
                if command == "Q":
                    points.append(s*s*start + 2*s*t*point + t*t*end)
                else:
                    points.append(s**3*start + 3*s*s*t*point + 3*s*t*t*control + t**3*end)
    yield points


class Pen:
    """Share the mask across local coordinate systems. Zero ink cuts through every layer."""

    def __init__(self, mask, origin=0j, axis=1+0j, flip=False):
        self.draw = ImageDraw.Draw(mask)
        self.mask = mask
        self.origin = origin
        self.axis = axis
        self.flip = flip
        self.scale = abs(axis) * SCALE

    def project(self, point):
        """Transform a local coordinate into the shared 256-unit drawing space."""
        return self.origin + self.axis * (-point.conjugate() if self.flip else point)

    def at(self, x, y, angle=0, scale=1, flip=False):
        """Move the origin, rotate clockwise, and optionally reflect the local x axis."""
        axis = self.axis * rect(scale, radians(-angle if self.flip else angle))
        return Pen(self.mask, self.project(complex(x, y)), axis, self.flip != flip)

    def sides(self):
        """Draw the same half twice, reflected about the vertical centre line."""
        return self, self.at(CELL, 0, flip=True)

    def along(self, data, spacing, offset=0):
        """Place evenly spaced details with the local x axis tangent to a curve."""
        for points in curves(data):
            step = offset
            for start, end in zip(points, points[1:]):
                length = abs(end-start)
                while step < length:
                    point = start + (end-start) * (step/length)
                    yield self.at(point.real, point.imag, degrees(phase(end-start)))
                    step += spacing
                step -= length

    def pixel(self, point):
        """Round only after projecting into the supersampled mask."""
        point = self.project(point) * SCALE
        return round(point.real), round(point.imag)

    def dot(self, x, y, radius, ink=255):
        """Place a filled disc or punch a round hole."""
        a, b = self.pixel(complex(x, y))
        r = round(self.scale * radius)
        self.draw.ellipse((a-r, b-r, a+r-1, b+r-1), ink)

    def ring(self, x, y, radius, width=3, ink=255):
        """Centre the stroke on the specified radius, keeping the inside intact."""
        a, b = self.pixel(complex(x, y))
        r = round(self.scale * (radius + width/2))
        self.draw.ellipse((a-r, b-r, a+r-1, b+r-1), outline=ink, width=round(width*self.scale))

    def solid(self, data, ink=255):
        """Fill each closed shape independently."""
        for points in curves(data):
            self.draw.polygon([self.pixel(p) for p in points], ink)

    def line(self, data, width=3, ink=255):
        """Round the ends of open strokes, including at the smallest scale."""
        for points in curves(data):
            pixels = [self.pixel(p) for p in points]
            self.draw.line(pixels, ink, round(width*self.scale), joint="curve")
            for p in (points[0], points[-1]):
                self.dot(p.real, p.imag, width/2, ink)

    def outline(self, data, width=4):
        """Knock out the interior before tracing the boundary."""
        self.solid(data, 0)
        self.line(data + "Z", width)

    def spark(self, x, y, radius, ink=255):
        """Draw a four-point glint with curved sides."""
        self.at(x, y, scale=radius/10).solid(
            "M0 -12 Q1 -1 9 0 Q1 1 0 12 Q-1 1 -9 0 Q-1 -1 0 -12", ink)


def render(motif):
    """Resolve coverage within a single cell, without sampling a neighbouring design."""
    mask = Image.new("L", (CELL*SCALE, CELL*SCALE))
    motif(Pen(mask))
    return mask.resize((CELL, CELL), Image.Resampling.BOX)
