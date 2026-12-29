"""Original shop signs in a 4 x 4 sheet, including four existing opticians."""
from PIL import Image

from press import ASSETS, Print

IVORY = "fff0cf"


def leather(p, ink, gold):
    p.shape(ink, 104, 49, 187, 49, 176, 76, 128, 76, 128, 103, 172, 103, 160, 128,
            128, 128, 128, 171, 148, 171, 148, 193, 81, 193, 81, 171, 104, 171)
    for i in range(3):
        x, y = 28+i*14, 58+i*26
        p.shape(gold, x, y, 97, y, 97, y+18, x+12, y+18)
    p.rect(gold, 147, 161, 67, 8)
    p.rect(ink, 154, 185, 68, 8)


def coffee(p, ink, copper):
    p.oval(copper, 174, 143, 41, 38)
    p.oval(IVORY, 174, 143, 26, 21)
    p.oval(ink, 118, 126, 67, 64)
    p.rect(IVORY, 41, 39, 154, 65)
    p.rect(copper, 45, 193, 158, 10)
    p.line(IVORY, 6, 70, 120, 74, 139, 85, 154, 101, 162)
    for x in (93, 120, 147):
        p.shape(copper, x, 96, x-10, 78, x+2, 55, x-1, 35, x+12, 55, x, 79)


def ice(p, ink, rose):
    p.shape(ink, 74, 110, 179, 110, 127, 229)
    for x in (97, 122, 147):
        p.line(IVORY, 5, x, 121, x+20, 167)
    p.line(IVORY, 6, 161, 132, 112, 175)
    p.line(IVORY, 6, 141, 119, 106, 151)
    for x, y in ((126, 68), (97, 98), (157, 98)):
        p.oval(IVORY, x, y, 39)
        p.oval(rose, x, y, 33)
        p.oval(IVORY, x-12, y-13, 6)


def bakery(p, ink, gold):
    p.oval(ink, 128, 145, 98, 56)
    p.oval(gold, 128, 139, 93, 50)
    for x in (75, 120, 165):
        p.shape(IVORY, x, 70, x+30, 70, x+19, 122, x+31, 166, x+5, 135, x-1, 114)
    p.line(ink, 10, 116, 72, 128, 36, 140, 72)
    p.line(ink, 8, 118, 76, 88, 59, 106, 85)
    p.line(ink, 8, 138, 76, 168, 59, 150, 85)


def bike(p, ink, orange):
    for x in (66, 190):
        p.oval(ink, x, 153, 49)
        p.oval(IVORY, x, 153, 36)
    p.line(orange, 11, 66, 153, 122, 153, 158, 91, 94, 91, 66, 153)
    p.line(orange, 11, 122, 153, 84, 66)
    p.line(ink, 13, 66, 64, 106, 64)
    p.line(orange, 11, 190, 153, 147, 57, 178, 57)


def book(p, ink, sea):
    for u in (-1, 1):
        p.shape(ink, 128, 122, 165 if u == 1 else 91, 107, 128+94*u, 107,
                128+94*u, 189, 128+37*u, 189, 128, 202)
        p.line(IVORY, 7, 128, 180, 128+41*u, 165, 128+94*u, 165)
    p.line(IVORY, 8, 128, 125, 128, 198)
    p.shape(sea, 44, 99, 76, 84, 112, 54, 137, 45, 165, 51, 185, 72, 154, 64,
            143, 79, 159, 97, 127, 107, 89, 96)


def fish(p, ink, red):
    p.shape(red, 172, 127, 224, 82, 216, 127, 224, 182)
    p.shape(ink, 27, 128, 73, 86, 128, 80, 190, 127, 129, 173, 79, 170)
    p.line(IVORY, 9, 126, 78, 105, 127, 128, 177)
    p.oval(IVORY, 72, 121, 11)
    p.line(red, 9, 64, 188, 88, 199, 110, 188, 133, 199, 156, 188, 180, 199)


def spool(p, ink, green):
    p.rect(ink, 73, 72, 104, 117)
    for y in range(77, 188, 20):
        p.line(IVORY, 7, 71, y+10, 180, y-7)
    for y in (54, 184):
        p.rect(green, 56, y, 138, 16)
    p.line(green, 8, 53, 215, 187, 49)
    p.oval(green, 192, 49, 17)
    p.oval(IVORY, 192, 49, 7)


def apple(p, ink, red):
    p.line(ink, 12, 127, 92, 130, 66, 114, 35)
    p.oval(ink, 162, 51, 30, 13)
    for x in (100, 154):
        p.oval(red, x, 144, 52, 69)
    p.line(IVORY, 9, 69, 139, 74, 117, 90, 101)


def anchor(p, ink, gold):
    p.oval(ink, 128, 57, 33)
    p.oval(IVORY, 128, 57, 15)
    p.rect(ink, 117, 80, 22, 126)
    p.rect(ink, 66, 94, 124, 18)
    p.line(ink, 19, 56, 149, 78, 184, 128, 206, 178, 184, 200, 149)
    for side in (-1, 1):
        x = 128+side*72
        p.shape(gold, x-side*35, 155, x+side*16, 125, x+side*26, 178)


def petals(p, ink, red):
    for x, y in ((83, 87), (173, 87), (83, 169), (173, 169)):
        p.oval(red, x, y, 42)
    p.oval(IVORY, 128, 128, 38)
    p.oval(ink, 128, 128, 27)


def tent(p, ink, gold):
    p.shape(gold, 27, 161, 128, 84, 227, 161, 227, 201, 27, 201)
    p.shape(ink, 58, 201, 128, 84, 198, 201)
    p.shape(IVORY, 105, 201, 128, 106, 151, 201)
    p.line(ink, 7, 128, 35, 128, 91)
    p.shape(ink, 128, 35, 193, 54, 128, 71)


def bake():
    sheet = Image.new("RGB", (1024, 1024), "#" + IVORY)
    for i, name in enumerate(("kaimetrik", "bogenkoje", "flutlauf", "faltlicht")):
        art = Image.open(ASSETS / (name + ".png")).convert("RGBA")
        art.thumbnail((200, 200), Image.Resampling.LANCZOS)
        sheet.paste(art, (256*i+128-art.width//2, 128-art.height//2), art)
    marks = [
        (leather, "762d47", "b18a20"), (coffee, "183747", "bd5328"),
        (ice, "04706e", "d54c5e"), (bakery, "592b22", "db8429"),
        (bike, "103e46", "e65625"), (book, "183849", "008985"),
        (fish, "16394a", "db4726"), (spool, "852f3c", "204e45"),
        (apple, "315339", "bd3f2a"), (anchor, "1c3e55", "bf7f29"),
        (petals, "592a47", "d9555e"), (tent, "832839", "df972b"),
    ]
    for i, (draw, ink, accent) in enumerate(marks, start=4):
        p = Print(IVORY, (256, 256))
        draw(p, ink, accent)
        sheet.paste(p.finish(), (i % 4 * 256, i // 4 * 256))
    sheet.save(ASSETS / "emblems.png", optimize=True)


if __name__ == "__main__":
    bake()
