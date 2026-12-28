"""Record sleeves, track gear and other three-ink shirt graphics."""

from math import sin, tau

from drawing import arc, box, star
from press import CLEAR, GOLD, INK, MID, PAPER, badge, plate, rounded, sparkle
from tile import curve


def tape():
    tile = plate()
    rounded(tile, 10, 39, 172, 115, 11, PAPER)
    rounded(tile, 15, 44, 162, 105, 8, INK)
    rounded(tile, 22, 52, 148, 73, 7, GOLD)
    for y, h in ((58, 12), (111, 6)):
        tile.fill(box(22,y,148,h), PAPER)
    rounded(tile, 39, 74, 114, 35, 17, INK)
    for x in (57, 134):
        tile.dot(x+91j, 13, PAPER)
        tile.fill(star(x+91j, 11, 6, .61), INK)
    tile.fill(box(78, 82, 35, 19), GOLD)
    tile.fill(box(87, 82, 22, 19), CLEAR)
    tile.fill([39+149j, 46+130j, 146+130j, 153+149j], PAPER)
    for x in (56, 76, 116, 136):
        tile.dot(x+140j, 4, INK)
    for i in range(5):
        tile.stroke([110+10*i+70j,117+10*i+58j], INK, 4)
    return tile


def vinyl():
    tile = badge()
    for r in (38, 45, 59, 66, 73):
        for start in (.04, .54):
            tile.stroke(arc(MID, r, start, .29), PAPER, 2.4)
    tile.dot(MID, 32, GOLD)
    tile.dot(MID, 9, INK)
    tile.dot(MID, 5, CLEAR)
    tile.stroke([130+20j, 157+33j, 148+97j, 129+123j], PAPER, 6)
    tile.stroke([134+115j, 122+133j], GOLD, 13)
    sparkle(tile, 49, 56, 14)
    return tile


def headphones():
    tile = plate()
    for r, color in [(71, INK), (62, PAPER), (54, INK)]:
        tile.stroke(arc(96+95j, r, .5, .5), color, 10)
    for side in (-1, 1):
        p = MID+side*64+25j
        tile.dot(p, 26, INK)
        tile.dot(p, 19, GOLD)
        x = p.real - 16*side
        rounded(tile, x-14, 86, 28, 73, 11, INK)
        rounded(tile, x-9, 91, 18, 63, 8, PAPER)
    tile.stroke(curve(34+136j, 27+172j, 75+172j), INK, 6)
    tile.stroke([68+172j, 96+172j], GOLD, 11)
    tile.stroke([96+172j, 110+172j], INK, 6)
    tile.fill([99+66j, 74+112j, 94+111j, 86+140j, 118+94j, 98+95j], GOLD)
    return tile


def equalizer():
    tile = plate()
    rounded(tile, 9, 24, 174, 144, 9, INK)
    for i,h in enumerate((3,4,8,6,9,10,5,7,9,5,4)):
        x = 17 + 14.5*i
        for k in range(h):
            tile.fill(box(x, 139-k*10, 11, 7), PAPER if k < 6 else GOLD)
        tile.fill(box(x, 128-h*10, 11, 4), GOLD)
    tile.stroke([17+155j, 174+155j], PAPER, 3)
    return tile


def lightning():
    tile = plate()
    for k in range(3):
        q = complex(16+28*k, 139+12*k)
        tile.stroke([q,q+55-92j], PAPER if k == 1 else INK, 13)
    bolt = [116+15j, 165+15j, 116+78j, 163+78j, 66+179j, 94+107j, 53+107j]
    tile.fill(bolt, GOLD)
    tile.stroke(bolt+bolt[:1], INK, 6)
    tile.stroke([120+28j, 72+97j, 103+97j], PAPER, 5)
    sparkle(tile, 166, 115, 14, GOLD)
    return tile


def skate():
    tile = plate()
    a, b = 33+114j, 159+73j
    deck = arc(a, 21, .202, .5)+arc(b,21,.702,.5)
    tile.fill(deck, GOLD)
    tile.stroke(deck+deck[:1], INK, 6)
    for p in (a+19-6j, b-19+6j):
        tile.stroke([p-(2+7j), p+(2+7j)], INK, 12)
        for side in (-1, 1):
            q = p+side*(6+20j)
            tile.dot(q,10,INK)
            tile.dot(q,5,PAPER)
    for k in range(3):
        q = MID+(k-1)*(16-5j)
        tile.fill([q-10-10j, q+3-14j, q+12+7j, q-2+11j], PAPER if k%2 else INK)
    for k in range(3):
        p = 13+59j + k*(19-16j)
        tile.stroke([p, p+31-9j], INK, 5)
        tile.stroke([2*MID-p, 2*MID-p-31+9j], PAPER, 5)
    return tile


def number():
    tile = plate()
    for x in (19,102):
        def patch(dx, y, w, h, color):
            rounded(tile, x+dx, y, w, h, 11, color)
        patch(0, 31, 70, 130, PAPER)
        patch(5, 36, 60, 120, INK)
        patch(10, 41, 50, 110, GOLD)
        for y, h in ([(53, 86)] if x==19 else [(53, 36), (103, 36)]):
            patch(22, y, 26, h, INK)
        for y in (18, 174):
            tile.fill(box(x,y-3,70,6), INK)
    return tile


def flag():
    tile = plate()
    for i in range(4):
        p = complex(18+i*19,157-i*5)
        tile.stroke([p, p+77], PAPER if i%2 else GOLD, 6)
    def point(col, row):
        return complex(56+20*col-7*row, 47+20*row+11*sin(tau*col/6))
    for row in range(4):
        for col in range(6):
            tile.fill([point(col,row),point(col+1,row),point(col+1,row+1),point(col,row+1)],
                      PAPER if ((col+row)%2) else INK)
    tile.stroke([point(0,0),point(0,4),16+162j], INK, 7)
    return tile


DESIGNS = (tape, vinyl, headphones, equalizer, lightning, skate, number, flag)
