"""Line drawings of the fashion labels. They share the 1..10 grid of games/linden/klint/houses/marks.lua, y pointing up."""

from math import cos, pi, sin, tau

from PIL import Image, ImageDraw


def ring(x, y, r, n=16):
    return [c for i in range(n + 1) for c in (x + r*cos(tau*i/n), y + r*sin(tau*i/n))]


def track(r):
    """Return one lane line of a running track around the centre of the grid."""
    left = [c for i in range(9) for c in (4.7 - r*cos(pi/2 - pi*i/8), 5.5 + r*sin(pi/2 - pi*i/8))]
    right = [c for i in range(9) for c in (6.3 + r*cos(-pi/2 + pi*i/8), 5.5 + r*sin(-pi/2 + pi*i/8))]
    return left + right + left[:2]


MARKS = {
    "seradine": [[1,9.6, 2.4,7, 4,5.6, 5.5,5.2, 7,5.6, 8.6,7, 10,9.6],
                 [2.9,9.6, 4,8.2, 5.5,7.6, 7,8.2, 8.1,9.6], ring(5.5, 2.8, 1.75)],
    "strobelle": [[4.2,7.7, 6.8,10.3, 9.4,7.7, 4.2,7.7], [1,5.5, 2.4,6.7, 7,6.7, 8.4,5.5, 7,4.3, 2.4,4.3, 1,5.5],
                  [4.2,3.3, 6.8,.7, 9.4,3.3, 4.2,3.3]],
    "stoopline": [[1,9.6, 10,9.6, 1,6.4, 10,6.4, 1,3.2, 10,3.2],
                  [4.5,3.2, 4.5,.8], [6.5,3.2, 6.5,.8], [4.5,1.9, 6.5,1.9]],
    "plainfare": [ring(5.5, 5.5, 4.5), [3.9,7.1, 7.1,3.9], [3.9,3.9, 7.1,7.1]],
    "ironhook": [track(3.7), track(2.3), track(.9)],
    "kilnhand": [[3,1, 3,3.2, 1,6.2, 2.2,7, 3.6,5.4, 3.6,9.4, 5.2,9.4, 5.2,10, 6.8,10, 6.8,9.4, 8.4,9.4,
                  8.4,8.2, 9.8,8.2, 9.8,4.4, 8.4,3, 8.4,1, 3,1], [5.2,9.4, 5.2,6], [6.8,9.4, 6.8,6],
                 [8.4,8.2, 8.4,6], [3,2.4, 8.4,2.4]],
    "pennyloom": [ring(5.5, 5.5, 4.6), [4,8.3, 4,6.1], [4,4.9, 4,2.7], [7,8.3, 7,7.6], [7,6.4, 7,2.7],
                  [2.7,7, 3.4,7], [4.6,7, 8.3,7], [2.7,4, 6.4,4], [7.6,4, 8.3,4], [2.7,5.5, 8.3,5.5]],
    "offgrain": [[1,2.6, 1,10, 7.6,10, 1,2.6], [3.4,1, 10,1, 10,8.4, 3.4,1]],
}


def stamp(image, key, x, y, size, ink):
    """Draw a mark at four times its size, so its strokes stay smooth."""
    scale, pad = 4, size // 5
    side = (size + 2*pad) * scale
    mask = Image.new("L", (side, side))
    d, unit, r = ImageDraw.Draw(mask), size * scale / 10, size * scale * .035
    for line in MARKS[key]:
        points = [(pad*scale + (u-.5)*unit, pad*scale + (10.5-v)*unit) for u, v in zip(line[::2], line[1::2])]
        d.line(points, 255, round(2*r))
        for px, py in points:
            d.ellipse((px-r, py-r, px+r, py+r), 255)
    image.paste(ink, (x-pad, y-pad), mask.resize((size + 2*pad,)*2, Image.Resampling.LANCZOS))
