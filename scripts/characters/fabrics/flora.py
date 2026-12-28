"""Plant and fruit silhouettes in petal, blossom and foliage inks."""

from cmath import rect
from math import sin, tau

from drawing import arc, grid, heart, leaf, star
from flowers import GROUND, LEAF, PETAL, THREAD
from tile import Tile, curve


def tulips():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(3, 2)):
        stem = curve(p-8j, p+16+13j, p+35j)
        tile.stroke(stem, LEAF, 3)
        tile.fill(leaf(p+35j, p-22-5j, .37), LEAF)
        tile.fill(leaf(p+30j, p+25-12j, .26), LEAF)
        petal = [p-21-31j, p-10-24j, p-38j, p+10-24j, p+21-31j]
        tile.fill(petal+curve(petal[-1], p+23j, petal[0]), THREAD if i%3 else PETAL)
        tile.fill(leaf(p-25j, p-5j, .95), PETAL if i%3 else THREAD)
    return tile


def cherry_blossoms():
    tile = Tile(GROUND)
    for p in (12+64j, 108+160j):
        branch = curve(p+60j, p-11-3j, p+80-35j)
        tile.stroke(branch, LEAF, 3.3)
        for i, size in [(4, 17), (10, 23), (17, 15)]:
            center = branch[i]+(13-8j if i == 4 else -12-18j if i == 10 else 12-10j)
            tile.stroke([branch[i], center], LEAF, 2.4)
            tile.fill(leaf(branch[i], branch[i]+21+12j, .54), LEAF)
            for k in range(5):
                v = rect(size, k*tau/5+i)
                a, b = center+v*(.94+.23j), center+v*(.94-.23j)
                shape = curve(center, center+v*(.69+.75j), a)
                tile.fill(shape+[center+v*.78]+curve(b, center+v*(.69-.75j), center), THREAD)
                tile.stroke([center, center+v*.47], PETAL, 1.7)
            tile.dot(center, size*.22, PETAL)
        for q in (p+65-12j, p+40+21j, p+51+41j):
            tile.fill(leaf(q, q+9-7j, .7), THREAD)
            tile.fill(leaf(q+14j, q+4+5j, .76), PETAL)
    return tile


def poppies():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(2, 2)):
        stalk = curve(p, p+46+20j, p+67j)
        tile.stroke(stalk, LEAF, 2.3)
        tile.fill(leaf(stalk[16], p+42+36j, .38), LEAF)
        tile.fill(leaf(stalk[14], p-14+34j, .42), LEAF)
        for k in range(4):
            arm = rect(34, i+k*tau/4)
            a, b = p+arm*(.66-.62j), p+arm*(.66+.62j)
            edge = curve(p, p+arm*(.2-1.11j), a)+curve(a, p+1.48*arm, b)
            tile.fill(edge+curve(b, p+arm*(.26+.93j), p), PETAL if k%2 else (44, 174, 0))
            for t in (-.38, -.17, .11, .33):
                tile.stroke([p, p+arm*(.62+1j*t)], (0, 130, 0), 1.4)
        tile.dot(p, 12, GROUND)
        for z in arc(p, 10.5, steps=14):
            tile.dot(z, 1.6, THREAD)
        tile.dot(p, 5, LEAF)
    return tile


def strawberries():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(3, 4)):
        spin = rect(1, .4 if i%2 else -.3)
        tile.fill([p+spin*(z.real+.91j*z.imag) for z in heart(0, 21)], PETAL)
        for row in range(4):
            for col in range(4-row):
                q = p+spin*complex((col-1.5+row*.5)*7, row*6-7)
                tile.fill(leaf(q, q+3j*spin, .85), THREAD)
        for k in range(5):
            arm = spin*rect(11, k*tau/5)
            tile.fill(leaf(p-13j*spin, p-13j*spin+arm, .73), LEAF)
        tile.fill(star(p+30+14j, 7, 5, .47), THREAD)
        tile.dot(p+30+14j, 2.3, PETAL)
    return tile


def monstera():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(2, 2)):
        arm = rect(45, -.94 if i%2 else -2.22)
        stem = p-arm*.65
        tile.stroke([stem-arm*.49, p+arm*.92], LEAF, 4)
        for sign in (-1, 1):
            side = arm*1j*sign
            for k in range(5):
                root = stem+arm*(.26*k)
                tip = root + arm*(-.31+.25*k) + side*(.54+.34*sin(k*.84))
                shape = curve(root, tip-.32*arm, tip) + curve(tip, root+arm*.39, root)
                tile.fill(shape, LEAF)
                tile.stroke([root, .5*(root+tip)], (53, 0, 133), 1.7)
                if k in (1, 2, 3):
                    tile.fill(leaf(root+side*.14, root+side*.37+arm*.07, .53), GROUND)
        tile.fill(leaf(p, p+arm*1.14, .55), LEAF)
        tile.stroke([stem, p+arm*.56], THREAD, 1.7)
    return tile


def palms():
    tile = Tile(GROUND)
    for p in grid(2, 2):
        tile.dot(p-18+16j, 21, PETAL)
        crown = p+9-15j
        tile.stroke(curve(p-6+34j, p-11-8j, crown), THREAD, 4)
        for arm in (-45+6j, -32+34j, -33-19j, 12-28j, 35-5j, 29+30j):
            path = curve(crown, crown+arm*.6-19j, crown+arm, 12)
            tile.stroke(path, LEAF, 3)
            for i in range(2, 12):
                tile.stroke([path[i], path[i]+(6 if arm.real>0 else -6)+9j], LEAF, 2.7)
        for i in range(3):
            start = p-32+1j*(36+5*i)+i*9
            tile.stroke([start, start+61-16*i], THREAD, 2.3)
    return tile


def lilies():
    tile = Tile(GROUND)
    for p in grid(2, 2):
        for center in (p-18+12j, p+27-28j):
            tile.stroke([center+complex(z.real, z.imag*.59) for z in arc(0, 40, .1, .29)], THREAD, 1.5)
            tile.fill([center]+[center+complex(z.real, z.imag*.59) for z in arc(0, 34, .15, .89)], LEAF)
        for radius, ink in ((37, THREAD), (25, PETAL), (14, THREAD)):
            for k in range(8):
                arm = rect(radius, k*tau/8+radius)
                tile.fill(leaf(p, p+complex(arm.real, arm.imag*.66), .53), ink)
        tile.dot(p, 4, PETAL)
    return tile


def cherries():
    tile = Tile(GROUND)
    for i, p in enumerate(grid(3, 3, False)):
        stem = p+(9 if i%2 else -9)-25j
        tile.fill(leaf(stem, stem+22+10j, .67), LEAF)
        for side in (-1, 1):
            fruit = p+side*12+(11-3*side)*1j
            tile.stroke(curve(stem, p+side*8-14j, fruit), LEAF, 2.6)
            tile.dot(fruit, 11.6, PETAL)
            tile.stroke(arc(fruit, 7, .52, .19), THREAD, 2.9)
    return tile


DESIGNS = (tulips, cherry_blossoms, poppies, strawberries, monstera, palms, lilies, cherries)
