"""Dense black silhouettes with unprinted cutouts that reveal the previous layer."""

INK = "#050509"


def block(p):
    p.solid("M14 14 L242 14 242 242 14 242", INK)


def disc(p):
    p.dot(128, 128, 114, INK)


def bands(p):
    p.line("M37 118 L219 118", 56, INK)
    p.line("M15 161 L241 161", 9, INK)
    p.line("M18 180 L238 180", 16, INK)


def peaks(p):
    p.solid("M14 62 L128 127 242 62 242 147 128 212 14 147", INK)
    p.line("M15 39 L128 104 241 39", 9, INK)
    p.line("M15 126 L128 191 241 126", 5, 0)


def corona(p):
    for i in range(16):
        p.at(128, 128, i*22.5).solid("M-16 -57 L0 -114 16 -57", INK)
    p.dot(128, 128, 71, INK)
    p.ring(128, 128, 59, 6, 0)


def scythe(p):
    for q in p.sides():
        q.solid("M128 208 Q21 167 15 42 Q60 132 128 112", INK)
        q.solid("M128 228 Q49 190 27 132 Q82 189 128 212", INK)
        q.solid("M128 130 L128 46 89 97", INK)
        q.solid("M128 185 L63 135 128 158", 0)


def eclipse(p):
    disc(p)
    p.dot(153, 94, 72, 0)
    p.spark(138, 106, 36, INK)
    p.spark(184, 67, 16, INK)


def split(p):
    p.solid("M17 33 L239 33 239 223 17 223", INK)
    for i in range(4):
        p.at(0, 60+i*43).line("M17 0 Q70 -39 128 0 Q186 39 239 0", 3+i*3, 0)


SHEET = [("Vollfläche", block), ("Obsidian", disc), ("Trauerflor", bands), ("Kerbschnitt", peaks),
         ("Korona", corona), ("Schwingen", scythe), ("Finsternis", eclipse), ("Brandung", split)]
