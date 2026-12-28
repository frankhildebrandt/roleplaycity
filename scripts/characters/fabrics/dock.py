"""Small coastal illustrations for the front panel of a shirt."""

from cmath import rect
from math import tau

from drawing import anchor, box, leaf, wave
from press import CLEAR, GOLD, INK, MID, PAPER, badge, plate, sky, sparkle
from tile import curve


def lighthouse():
    tile = badge()
    tile.fill([88+52j, 30+66j, 22+97j, 88+64j], GOLD)
    tile.fill([104+52j, 162+66j, 170+97j, 104+64j], GOLD)
    tile.fill([82+70j, 110+70j, 121+137j, 71+137j], PAPER)
    for n in range(2):
        p = complex(81-4*n, 78+n*27)
        width = 31+8*n
        tile.fill([p, p+16j-2, p+width+4j+2, p+width-10j], GOLD)
        tile.fill(box(92, p.imag+4, 8, 10), INK)
    tile.fill(box(73, 63, 46, 7), PAPER)
    tile.fill(box(85, 44, 22, 16), PAPER)
    tile.fill(box(90, 47, 12, 13), GOLD)
    tile.fill([76+41j, 96+26j, 116+41j], PAPER)
    for x, y, width in [(40, 139, 112), (56, 150, 80), (76, 161, 40)]:
        tile.stroke(wave(complex(x,y), width, 3, width/32), PAPER, 5)
    return tile


def swell():
    tile = plate()
    tile.dot(110+84j, 70, GOLD)
    cloud = curve(17+126j, 52+8j, 130+64j)+curve(130+64j, 153+81j, 118+96j)
    belly = curve(118+96j, 131+73j, 105+84j)+curve(105+84j, 72+128j, 175+126j)
    tile.fill(cloud+belly+curve(175+126j, 92+210j, 17+126j), INK)
    tile.stroke(cloud+belly, PAPER, 7)
    tile.stroke(curve(24+129j, 53+63j, 89+71j), PAPER, 5)
    tile.stroke(curve(43+137j, 69+122j, 77+95j), PAPER, 4)
    tile.stroke(curve(80+131j, 103+155j, 144+137j), GOLD, 5)
    for q,r in [(36+63j, 5), (48+43j, 7), (69+37j, 4), (158+98j, 6), (145+105j, 3)]:
        tile.dot(q, r, PAPER)
    return tile


def harbor():
    tile = badge()
    tile.dot(125+62j, 29, GOLD)
    for x, y, w in [(27, 105, 31), (59, 94, 31), (91, 106, 20), (112, 99, 23), (136, 108, 26)]:
        tile.fill([complex(x,133), complex(x,y), complex(x+w*.5,y-12),
                   complex(x+w,y), complex(x+w,133)], PAPER)
        for col in (x+5,x+w-9):
            tile.fill(box(col, y+4, 5, 9), INK)
        tile.fill(box(x+w*.5-4,120,8,14), INK)
    tile.stroke([46+105j, 60+43j, 75+92j], GOLD, 6)
    tile.stroke([36+54j, 112+45j], PAPER, 6)
    tile.stroke([36+54j, 60+33j, 111+45j, 111+70j], PAPER, 4)
    tile.fill(box(103,68,16,10), INK)
    tile.stroke(wave(44+142j, 104, 3, 3), GOLD, 4)
    tile.stroke(wave(67+152j, 58, 2, 2), PAPER, 4)
    return tile


def gull():
    tile = plate()
    sky(tile, MID, 72)
    wings = [15+46j, 45+55j, 93+90j, 128+52j, 180+42j, 155+65j,
             170+60j, 143+76j, 157+73j, 123+94j, 102+124j, 77+108j, 45+80j]
    tile.fill(wings, PAPER)
    tile.stroke(wings+[wings[0]], INK, 5)
    tile.fill([36+59j, 15+46j, 44+55j, 67+73j], INK)
    tile.fill([136+56j, 180+42j, 155+65j, 161+63j, 133+76j], INK)
    tile.fill(leaf(55+129j, 117+94j, .86), PAPER)
    tile.dot(113+96j, 12, PAPER)
    tile.dot(117+93j, 3, INK)
    tile.fill([124+92j, 140+99j, 122+99j], GOLD)
    tile.fill([78+124j, 48+137j, 68+118j, 53+117j, 80+110j], PAPER)
    return tile


def crab():
    tile = plate()
    for side in (-1, 1):
        for i in range(3):
            start = MID+side*(42-i*10)+(8+13*i)*1j
            joint = start+(24+3*i)*side+4j
            tile.stroke([start, joint, joint+side*7+22j], INK, 12)
            tile.stroke([start, joint, joint+side*7+22j], GOLD, 6)
        claw = MID+side*53-40j
        tile.stroke([claw+4j, claw+28j, MID+20*side+5j], INK, 15)
        tile.stroke([claw+4j, claw+28j, MID+20*side+5j], PAPER, 7)
        tile.dot(claw, 28, INK)
        tile.dot(claw, 23, GOLD)
        tile.fill([claw+4j, claw-33j-14*side, claw-18j+6*side], CLEAR)
    tile.fill(leaf(39+107j, 153+107j, 1.36), INK)
    tile.fill(leaf(46+107j, 146+107j, 1.30), GOLD)
    for side in (-1, 1):
        p = MID+side*19-19j
        tile.dot(p, 14, INK)
        tile.dot(p, 10, PAPER)
        tile.dot(p+side*2, 5, INK)
    tile.stroke(curve(73+109j, 96+136j, 119+109j), INK, 6)
    return tile


def berth():
    tile = badge()
    for k in range(24):
        d = rect(1,tau*k/24)
        tile.stroke([MID+71*d, MID+78*d], GOLD, 3)
    anchor(tile, MID+3j, 64, PAPER, INK)
    tile.stroke(curve(56+75j, 98+123j, 131+87j), GOLD, 6)
    return tile


def sunset():
    tile = plate()
    sky(tile, MID, 81)
    for i in range(4):
        width = 168-i*21
        p = complex((192-width)/2, 115+i*15)
        tile.stroke(wave(p, width, 5, 3), INK, 10)
        tile.stroke(wave(p-3j, width, 5, 3), PAPER, 5)
    for p,r in [(44+57j,17), (106+74j,30), (143+43j,12)]:
        tile.stroke(curve(p-r, p-6j, p+8j)+curve(p+8j,p+4-5j,p+r-6j),INK,5)
    return tile


def whale():
    tile = plate()
    tile.dot(90+100j, 70, GOLD)
    tile.fill(curve(12+117j, 17+60j, 85+89j)+curve(85+89j, 147+121j, 150+65j)
              +curve(150+65j, 167+159j, 59+147j)+curve(59+147j, 16+143j, 12+117j), INK)
    tile.fill(leaf(151+85j, 122+47j, 1.02), INK)
    tile.fill(leaf(147+78j, 179+40j, 1.03), INK)
    tile.dot(47+105j, 5, PAPER)
    tile.stroke(curve(16+120j, 33+129j, 54+121j), PAPER, 5)
    tile.fill(leaf(68+120j, 89+152j, .71), PAPER)
    for dx in (-1,1):
        tile.stroke(curve(64+82j, 65+19j, 64+dx*22+47j), PAPER, 6)
        tile.dot(64+dx*22+48j, 5, PAPER)
    sparkle(tile, 111, 63)
    return tile


DESIGNS = (lighthouse, swell, harbor, gull, crab, berth, sunset, whale)
