"""The Watch. A life-and-a-half size uniformed officer saluting the street."""
from math import cos, sin, tau

import numpy as np

from finishes import PAINT

PAINT.update(patina="#456057", foundry="#364b43", rubbed="#977a48",
             oxide="#283a34", highlight="#667564", cast="#756446")


def casting(m, finish, rows):
    """Loft horizontal oval sections with area-weighted normals."""
    n = (20, 12, 7)[m.lod]
    points, faces = [], []
    for x, y, z, w, d in rows:
        first = len(points)
        for j in range(n):
            angle = tau*j/n
            points.append((x+w*cos(angle), y+d*sin(angle), z))
            if first:
                a, b = first+j, first+(j+1)%n
                faces.extend(((a-n, b-n, a), (a, b-n, b)))
    end = len(points)-n
    for j in range(1, n-1):
        faces.extend(((0, j+1, j), (end, end+j, end+j+1)))
    vertices = np.array(points)
    normals = np.zeros_like(vertices)
    indices = np.array(faces)
    a, b, c = vertices[indices].transpose(1, 0, 2)
    cross = np.cross(b-a, c-a)
    for i in indices.T:
        np.add.at(normals, i, cross)
    normals /= np.linalg.norm(normals, axis=1, keepdims=True)
    m.parts.append((finish, (vertices, normals, np.zeros((len(points), 2)), indices)))


def officer(m):
    m.disc("oxide", (0, 0, .04), .68, .08, sides=48)
    for s in (-1, 1):
        x, y = s*.199, s*.104
        m.oval("oxide", (x, y-.09, .162), (.118, .249, .093), sides=16)
        m.box("foundry", (x, y-.075, .113), (.215, .415, .069), .03)
        casting(m, "foundry", [(x, y, .17, .124, .148), (x, y, .28, .127, .138),
                (x*.93, y, .54, .12, .128), (x*.88, y-.034, .79, .138, .149),
                (x*.83, y-.058, .88, .143, .143), (x*.8, y*.44, 1.18, .16, .19),
                (x*.69, 0, 1.54, .157, .2)])
    casting(m, "patina", [(0, 0, 1.28, .347, .24), (0, 0, 1.55, .316, .195),
            (0, 0, 1.7, .31, .196), (0, -.01, 2.013, .383, .222),
            (0, .004, 2.185, .404, .19), (0, 0, 2.263, .17, .145)])
    casting(m, "oxide", [(0, 0, 1.55, .335, .22), (0, 0, 1.645, .332, .216)])
    m.box("rubbed", (0, -.22, 1.6), (.129, .028, .079), .009)
    m.disc("foundry", (0, 0, 2.28), .134, .253)
    casting(m, "highlight", [(0, -.106, 2.315, .064, .074), (0, -.06, 2.37, .135, .148),
            (0, -.023, 2.488, .161, .188), (0, -.004, 2.587, .17, .191),
            (0, 0, 2.72, .154, .169)])
    m.oval("patina", (0, -.207, 2.488), (.035, .043, .063), (23, 0, 0))
    m.oval("oxide", (0, -.193, 2.409), (.057, .013, .01))
    for s in (-1, 1):
        m.oval("patina", (s*.161, -.006, 2.475), (.029, .042, .064))
        m.oval("oxide", (s*.072, -.189, 2.526), (.044, .017, .015))
        m.oval("foundry", (s*.075, -.186, 2.557), (.073, .027, .019), (0, s*9, 0))
    m.lathe("foundry", (0, 0, 2.61), [(.18, 0), (.19, .085), (.247, .135),
            (.236, .165), (.125, .183), (.002, .19)], 32)
    m.oval("oxide", (0, -.163, 2.615), (.196, .164, .027), (7, 0, 0), 22)
    m.disc("cast", (0, 0, 2.661), .193, .023, sides=32)
    m.oval("rubbed", (0, -.213, 2.709), (.038, .022, .051))
    m.pipe("patina", [(-.32, 0, 2.117), (-.711, -.06, 1.982)], .108, sides=12)
    m.oval("patina", (-.711, -.06, 1.982), (.108, .108, .108))
    m.pipe("patina", [(-.711, -.06, 1.982), (-.324, -.246, 2.496)], .096, sides=12)
    m.pipe("highlight", [(-.36, -.239, 2.455), (-.172, -.22, 2.61)], .065, sides=10)
    m.oval("patina", (-.331, 0, 2.115), (.135, .136, .126))
    m.pipe("patina", [(.328, 0, 2.143), (.445, .024, 1.748), (.415, -.103, 1.39)], .103, .23, 12)
    m.oval("patina", (.329, 0, 2.121), (.131, .131, .117))
    m.oval("highlight", (.41, -.109, 1.295), (.067, .09, .159))
    if m.lod == 2:
        return
    m.box("oxide", (0, -.234, 2.07), (.062, .021, .264), .008)
    for s in (-1, 1):
        m.box("foundry", (.167*s, -.212, 1.979), (.155, .04, .127), .008)
        m.box("highlight", (.167*s, -.231, 2.03), (.163, .031, .054), .008)
        m.box("cast", (.116*s, -.208, 2.139), (.091, .037, .269), .011, (0, s*31, 0))
        m.box("rubbed", (.263*s, 0, 2.222), (.217, .111, .028), .009, (0, s*18, 0))
        m.box("oxide", (.293*s, -.104, 1.59), (.132, .141, .181), .021)
        m.pipe("cast", [(.19*s, .099*s, .24), (.16*s, .052*s-.166, .81),
                        (.13*s, -.184, 1.3)], .008)
    m.oval("rubbed", (.192, -.214, 2.123), (.053, .023, .063))
    for i in range(4):
        m.disc("rubbed", (0, -.236, 1.704+.091*i), .014, .022, "-y", 10)
