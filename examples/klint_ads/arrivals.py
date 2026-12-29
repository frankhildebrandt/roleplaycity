"""Travel prints for passengers arriving at Ironhook Field."""

from examples.klint_ads.press import DIN, stock, type_at


def transit():
    navy, blue, gold, cream = "#193342", "#355569", "#ffbb4e", "#ffedca"
    image, d = stock(navy)
    d.circle((395, 332), 223, gold)
    for x, height in [(0, 340), (66, 244), (117, 289), (178, 186), (248, 312),
                      (325, 360), (412, 293), (465, 333), (515, 216), (605, 292)]:
        d.rectangle((x, height, x+80, 570), blue)
        d.rectangle((x+13, height-28, x+49, height), blue)
        for y in range(height+9, 512, 16):
            d.line((x+6, y, x+42, y), navy, 5)
    d.polygon([(0, 347), (640, 522), (640, 960), (0, 960)], navy)
    for x in range(-10, 650, 73):
        d.line((x, 430+x*.26, x, 646), cream, 3)
    d.line([(0, 408), (320, 551), (640, 513)], cream, 8)
    d.polygon([(0, 570), (640, 635), (640, 669), (0, 604)], gold)
    for x, y in [(80, 600), (313, 622), (551, 647)]:
        d.circle((x, y), 28, navy, gold, 8)
    type_at(d, (320, 69), "I R O N H O O K    F I E L D", 29, cream)
    type_at(d, (320, 754), "KLINT TRANSIT", 114, cream, DIN)
    type_at(d, (320, 867), "01     /     KLINT CENTRAL", 41, gold)
    return image


def motel():
    night, rust, red, bone = "#24212a", "#803b2f", "#e6603e", "#ffdfa7"
    image, d = stock(night)
    d.polygon([(0, 475), (640, 258), (640, 546), (0, 794)], rust)
    d.polygon([(0, 547), (640, 316), (640, 534), (0, 776)], night)
    for x in range(0, 640, 98):
        y = 571 - x*.36
        d.polygon([(x, y), (x+67, y-24), (x+67, y+88), (x, y+112)], bone if x%3 else red)
        d.line((x+29, y-10, x+29, y+110), night, 5)
    d.line((0, 481, 640, 264), red, 12)
    d.rectangle((106, 283, 135, 821), night)
    d.rounded_rectangle((62, 87, 332, 400), 36, night, rust, 15)
    for width, ink in ((35, rust), (17, red), (6, bone)):
        d.line([(111, 343), (111, 146), (197, 271), (283, 146), (283, 343)], ink, width, joint="curve")
    type_at(d, (320, 796), "MARSH MOTEL", 114, bone, DIN)
    type_at(d, (320, 894), "R O O M S    /    I R O N H O O K", 24, red)
    return image
