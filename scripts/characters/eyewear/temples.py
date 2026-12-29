"""Hinged temples with a maker's inlay and a tapered hook behind the ear."""

import numpy as np


def ornament(front, line, width, heights):
    """Pin, twin dots, running chevron or four-point flash on the outside of each arm."""
    maker, part = front.maker, front.lens
    x, y, z = np.asarray(line).T
    extent = (3.4, 4.5, 6, 4.6)[maker]
    top = min(heights[0]*.37, 3.4)

    def point(u, v):
        distance = z[0] - 13 + extent*u
        outside = np.interp(distance, z[::-1], x[::-1]) + width*.48
        height = np.interp(distance, z[::-1], y[::-1]) + top*v
        return [outside, height, distance]

    if maker == 1:
        for i in (-.7, .7):
            part.stud(point(i, 0), (.76, 1.35, 1.35), "gold")
        return
    if maker == 0:
        marks = [[(-1, 0), (1, 0)], [(.15, -1), (.15, 1)]]
    elif maker == 2:
        marks = [[(-1.6, -.65), (-.8, .65), (.8, .65)], [(-.45, -.65), (.3, .04), (1.45, .04)]]
    else:
        marks = [[(-1.3, 0), (0, 0), (1.3, 0)], [(0, -1.3), (0, 0), (0, 1.3)]]
    for mark in marks:
        size = [.36, 1.85, .36] if maker == 3 else 1.15
        part.sweep([point(*p) for p in mark], size, 1, front.metal, axis=(1, 0, 0), sides=6)


def temples(front):
    cut = front.cut
    x, y = front.upper[-1]
    z = front.depth(x)
    reach = max(74, x + 3.2)
    height = (3.8, 8.2, 10.1, 6.4)[front.maker]
    if front.number in (4, 16, 20, 21, 30, 36):
        height = 3.2
    if front.number in (9, 22, 24, 27, 32):
        height = 11
    if front.number == 37:
        height = 15
    width = max(2, min(4.4, height*.47))
    if cut.rim == "bare":
        front.mount(x, y, -1)
    lug = [(x, y, z), (reach-2, y, z-1.6), (reach, y, z-4), (reach, y, z-7)]
    front.frame.sweep(lug, width, [height*.7, height*.83, height, height], cut.finish,
                      axis=(0, 1, 0), flat=True)
    front.lens.sweep([(reach, y, z-7), (reach, y, z-9.2)], width+.4, height+.25,
                     front.metal, axis=(0, 1, 0), flat=True)
    if cut.rim != "bare":
        front.lens.stud((reach-2, y, z-1.5+width/2), (1.55, .91, .54), front.metal)
    arm = [(reach, y, z-9), (reach, .85*y+1.9, z-19), (75, .48*y+6.5, 104), (75.5, .15*y+10.6, 81),
           (76.1, 12.5, 62), (76.2, 12.5, 53)]
    heights = np.array([height, height, max(2.5, height*.61), 3.2, 3.5, 3.7])
    front.frame.sweep(arm, [width, width, width, 2.5, 2.4, 2.5], heights, cut.finish,
                      flat=height > 6, axis=(0, 1, 0))
    ornament(front, arm, width, heights)
    bend = [(76.15, 12.5, 54), (76.2, 12, 49), (76, 10.5, 45), (75.8, 7.5, 41),
            (75.4, 2, 38), (74.7, -6, 35), (73.8, -11.5, 34), (73.2, -12.4, 34)]
    grip = front.lens if front.maker in (0, 2) else front.frame
    grip.sweep(bend, [4, 4, 4, 4.5, 5, 5.2, 4.7, 1.9], [3, 3, 3, 3.2, 3.6, 3.8, 3.4, 1.4],
               "grip" if grip is front.lens else cut.finish, axis=(1, 0, 0))
