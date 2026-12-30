"""Generate placement, camouflage and two small textile masks for the Streetwear cuts."""

from cmath import rect
from pathlib import Path
from random import Random

from PIL import Image, ImageChops

from lettering import GLYPHS
from tile import Tile, curve


def lettering():
    """Trace two rows of condensed slab capitals with a shallow arch."""
    tile = Tile()
    ink = (255, 0, 0)
    alphabet = {**GLYPHS, "F": ((0, 6j), (0, 4), (3j, 3+3j)), "Y": ((0, 2+3j, 4), (2+3j, 2+6j))}
    lines = (("OFF", 55, 144, 71), ("DUTY", 140, 180, 71))
    for text, y, width, height in lines:
        step = width / len(text)
        x = (192 - width) / 2
        for i, char in enumerate(text):
            x += step * 0.5
            tilt = (0.036, -0.02, 0.054, -0.041)[i % 4]
            origin = x + 1j * (y - 2.2 * (1 - ((x - 96) / 91)**2))
            sx, sy = step / 7.4, height / 7.3
            pen = min(1.63 * sx, 1.53 * sy)
            for stroke in alphabet.get(char, ()):
                path = [origin + rect(1, tilt) * ((z.real - 2) * sx + 1j * (z.imag - 3) * sy) for z in stroke]
                tile.stroke(path, ink, pen)
                for tip in path:
                    tile.dot(tip, pen * 0.49, ink)
                if char not in "ODSG":
                    for tip in (path[0], path[-1]):
                        tile.stroke((tip - pen * 0.83, tip + pen * 0.83), ink, pen * 0.65)
            x += step * 0.5
    return tile.image.getchannel(0)


def camouflage():
    """Threshold a seamless, multiscale field into four broad, irregular patches."""
    rng = Random(413)
    size = 768
    values = Image.new("L", (size, size), 128)
    for n, weight in ((5, 1.0), (11, 0.73), (22, 0.34), (45, 0.15), (90, 0.06)):
        noise = Image.new("L", (n, n))
        noise.putdata([round(rng.gauss(128, 40 * weight)) for _ in range(n*n)])
        padded = Image.new("L", (3 * n, 3 * n))
        for i in range(3):
            for j in range(3):
                padded.paste(noise, (i*n, j*n))
        field = padded.resize((3 * size, 3 * size), Image.Resampling.BICUBIC)
        values = ImageChops.add(values, field.crop((size, size, 2 * size, 2 * size)), offset=-128)
    return values.point(lambda v: 0 if v < 86 else 86 if v < 120 else 167 if v < 156 else 255)


def repeat(banana):
    """Stagger and rotate little silk-screen motifs along two rows of the waistband."""
    tile = Tile()
    ink, clear = (255, 0, 0), (0, 0, 0)
    for i, origin in enumerate((28+46j, 124+46j, 76+142j, 172+142j)):
        turn = rect(1, (0.32, -0.29, -0.43, 0.50)[i])
        def path(*points):
            return [origin + turn * z for z in points]
        if banana:
            a = curve(*path(-31-3j, 5+25j, 25-18j))
            b = curve(*path(25-18j, 13+39j, -31-3j))
            tile.fill(a + b, ink)
            tile.stroke(path(24-14j, 25-22j, 22-24j), ink, 4)
            tile.stroke(curve(*path(-19+6j, 2+18j, 19-1j)), clear, 1.6)
        else:
            top = path(-31-2j, -12-15j, -5-15j, 0-11j, 9-16j, 17-11j, 31-2j, 8+0j, -5+1j)
            bottom = curve(*path(-30, 2+34j, 30))
            tile.fill(top, ink)
            tile.fill(bottom + path(0+5j), ink)
            tile.stroke(path(-15+4j, -9+8j, -4+9j), clear, 1.5)
    return tile.image.getchannel(0)


def build():
    """Use a separate plane per design to keep every repeat isolated through the mip chain."""
    masks = (lettering(), camouflage(), repeat(False), repeat(True))
    channels = [mask.resize((512, 512), Image.Resampling.LANCZOS) for mask in masks]
    return Image.merge("RGBA", channels)


if __name__ == "__main__":
    build().save(Path(__file__).resolve().parents[3] / "assets/characters/street-prints.png", optimize=True)
