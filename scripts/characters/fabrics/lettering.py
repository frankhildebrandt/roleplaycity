"""Hand-drawn block capitals for the island's screen printers, in four-by-six units."""

from cmath import rect


GLYPHS = {
    "A": ((6j, 2j, 1, 3, 4+2j, 4+6j), (4j, 4+4j)),
    "B": ((0, 3, 4+1j, 4+2j, 3+3j, 3j, 3+3j, 4+4j, 4+5j, 3+6j, 6j, 0),),
    "C": ((4+1j, 3, 1, 1j, 5j, 1+6j, 3+6j, 4+5j),),
    "D": ((0, 2, 4+2j, 4+4j, 2+6j, 6j, 0),),
    "E": ((4, 0, 6j, 4+6j), (3j, 3+3j)),
    "F": ((4, 0, 6j), (3j, 3+3j)),
    "G": ((4+1j, 3, 1, 1j, 5j, 1+6j, 4+6j, 4+3j, 2+3j),),
    "H": ((0, 6j), (3j, 4+3j), (4, 4+6j)),
    "I": ((1, 3), (2, 2+6j), (1+6j, 3+6j)),
    "J": ((1, 4, 4+5j, 3+6j, 1+6j, 5j),),
    "K": ((0, 6j), (4, 4j), (1.6+2.4j, 4+6j)),
    "L": ((0, 6j, 4+6j),),
    "M": ((6j, 0, 2+3j, 4, 4+6j),),
    "N": ((6j, 0, 4+6j, 4),),
    "O": ((1, 3, 4+1j, 4+5j, 3+6j, 1+6j, 5j, 1j, 1),),
    "P": ((6j, 0, 3, 4+1j, 4+2j, 3+3j, 3j),),
    "R": ((6j, 0, 3, 4+1j, 4+2j, 3+3j, 3j), (1+3j, 4+6j)),
    "S": ((4, 1, 1j, 2j, 1+3j, 3+3j, 4+4j, 4+5j, 3+6j, 6j),),
    "T": ((0, 4), (2, 2+6j)),
    "U": ((0, 5j, 1+6j, 3+6j, 4+5j, 4),),
    "W": ((0, 6j, 2+3j, 4+6j, 4),),
}


def word(tile, text, p, width, color, tilt=0, arch=0):
    """Align the cap centres along a straight or curved signboard."""
    step = width/len(text)
    scale = step/6.6
    pen = 1.28*scale
    for i, char in enumerate(text):
        dx = (i+.5-len(text)/2)*step
        angle = tilt+8*arch*dx/width**2
        origin = p + dx*rect(1, tilt) + 1j*arch*(2*dx/width)**2
        unit = rect(scale, angle)
        if char == "Ö":
            for dot in (1, 3):
                tile.dot(origin + (dot-2-5j)*unit, pen*.54, color)
            char = "O"
        for stroke in GLYPHS[char]:
            path = [origin+(z-2-3j)*unit for z in stroke]
            tile.stroke(path, color, pen)
            for tip in (path[0], path[-1]):
                tile.dot(tip, pen*.5, color)
