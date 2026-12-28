"""Emblems at dusk. Keep the unprinted portions of the shirt visible."""

from cmath import rect
from math import cos, sin, tau

from drawing import box, compass, heart, leaf, wave
from press import GOLD, INK, MID, PAPER, badge, crescent, plate, sparkle
from tile import curve


def north():
    tile = badge()
    for i in range(16):
        p = MID+rect(70, tau*i/16)
        tile.dot(p, 3.8, PAPER if i%2 else GOLD)
    compass(tile, MID, 77, PAPER, GOLD, INK)
    return tile


def orbit():
    tile = plate()
    tile.dot(MID, 53, INK)
    tile.dot(MID, 47, GOLD)
    path = [MID + rect(1, -.44)*complex(88*cos(t), 24*sin(t)) for t in (tau*k/96 for k in range(97))]
    for first, last in ((0, 35), (62, 97)):
        tile.stroke(path[first:last], INK, 12)
        tile.stroke(path[first:last], PAPER, 5)
    tile.dot(path[39], 11, PAPER)
    tile.dot(path[8], 7, GOLD)
    sparkle(tile, 55, 37, 17)
    sparkle(tile, 143, 143, 11)
    sparkle(tile, 111, 160, 8, GOLD)
    return tile


def butterfly():
    tile = plate()
    for sign in (-1, 1):
        def p(x,y):
            return MID+complex(x*sign, y)
        lobe = curve(p(3,5), p(58,-5), p(61,33))+curve(p(61,33), p(45,94), p(3,18))
        tile.fill(lobe, INK)
        top = curve(p(4,-11), p(99,-111), p(84,-31)) + curve(p(84,-31), p(83,18), p(4,8))
        tile.fill(top, INK)
        for a,b,color in [(p(66,-37),p(10,-6),GOLD), (p(69,-19),p(11,3),PAPER),
                          (p(37,44),p(9,12),GOLD), (p(50,22),p(16,9),PAPER)]:
            tile.fill(leaf(a,b,.61), color)
        for x,y in [(68,-46), (75,-37), (76,-26), (35,52), (46,45), (50,35)]:
            tile.dot(p(x,y), 3, PAPER)
        tile.stroke(curve(p(0,-12), p(1,-37), p(17,-48)), INK, 4)
        tile.dot(p(17,-48), 4, GOLD)
    tile.fill(leaf(MID-22j, MID+41j,.53), INK)
    return tile


def heartbolt():
    tile = plate()
    tile.fill(heart(MID, 85), INK)
    tile.fill(heart(MID, 76), GOLD)
    tile.stroke(curve(48+79j, 48+51j, 72+58j), PAPER, 6)
    bolt = [110+24j, 76+105j, 99+100j, 80+154j, 135+79j, 106+83j, 143+16j]
    tile.fill(bolt, PAPER)
    tile.stroke(bolt+bolt[:1], INK, 5)
    sparkle(tile, 33, 134, 13)
    sparkle(tile, 153, 145, 18)
    return tile


def cat():
    tile = plate()
    tile.dot(MID, 79, GOLD)
    tile.dot(MID, 71, PAPER)
    tile.fill([36+110j, 30+24j, 78+57j, 114+57j, 164+26j, 154+118j], INK)
    tile.dot(96+107j, 60, INK)
    for sign in (-1, 1):
        p = MID + sign*25
        tile.fill(leaf(p-sign*17+10j, p+sign*18-4j, 1.06), GOLD)
        tile.fill(leaf(p-12j, p+20j, .37), INK)
        for dy in (-9, 3, 17):
            tile.stroke([MID+sign*27+28j, MID+sign*80+1j*(27+dy)], INK, 5)
        tile.stroke(curve(MID+30j, MID+sign*5+42j,MID+sign*13+34j), PAPER, 3)
    tile.fill([88+119j, 104+119j, 96+130j], PAPER)
    sparkle(tile, 104, 71, 12)
    return tile


def rose():
    tile = plate()
    p = 94+73j
    tile.stroke(curve(p+29j, 111+140j, 84+178j), INK, 8)
    for tip in (30+115j, 158+108j):
        tile.fill(leaf(96+152j, tip, .97), INK)
        tile.stroke([96+152j, tip*.81+(96+152j)*.19], PAPER, 3)
    for k in range(9):
        r = 62-k*5
        a, b = p+rect(r,k*2), p+rect(r,k*2+2.55)
        petal = curve(a,p+rect(2.07*r,k*2+1.1),b)+curve(b,p+rect(r*.35,k*2-2),a)
        tile.fill(petal, GOLD)
        tile.stroke(petal, INK, 5)
    tile.dot(p, 11, INK)
    tile.dot(p-3j, 4, PAPER)
    sparkle(tile, 155, 32, 13, GOLD)
    return tile


def letter():
    tile = badge()
    v = rect(1,.51)
    def turn(path):
        return [MID+v*z for z in path]
    bottle = turn([-25+58j,-25-12j,-11-30j,-11-60j,11-60j,11-30j,25-12j,25+58j])
    tile.stroke(bottle+bottle[:1], PAPER, 6)
    tile.fill(turn(box(-14,-71,28,12)), GOLD)
    tile.stroke(turn([-15-51j, 15-51j]), PAPER, 6)
    tile.fill(turn(box(-17,-5,34,41)), GOLD)
    tile.stroke(turn([-17+1j,16+1j, -17+25j, 16+25j]), INK, 3)
    sparkle(tile, 49, 67, 13)
    sparkle(tile, 145, 91, 9)
    tile.stroke(wave(39+140j,113,5,3), PAPER, 5)
    return tile


def shift():
    tile = badge()
    crescent(tile, 75+62j, 35)
    for x,y,s in ((117,41,9),(139,71,13),(104,74,7),(50,104,8)):
        sparkle(tile, x,y,s,GOLD)
    for x,h in ((35,21),(56,36),(77,24),(98,43),(119,31),(140,17)):
        tile.fill(box(x,139-h,17,h), PAPER)
        for n in range(1, h//10):
            tile.fill(box(x+4,139-h+10*n,9,5), INK)
    for k in range(3):
        tile.stroke([complex(51+k*9,146+k*7), complex(141-k*9,146+k*7)], GOLD, 3.5)
    return tile


DESIGNS = (north, orbit, butterfly, heartbolt, cat, rose, letter, shift)
