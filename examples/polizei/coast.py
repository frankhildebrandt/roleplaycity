"""Deichwinkel's timber porch and Möwenpier's low, rounded harbour kiosk."""

from roofs import pitched, prism, visor
from walls import shell


def gable(m):
    prism(m, "ivory", ((-5.3, 3.27), (5.3, 3.27), (0, 5.86)), -.13, 8.48)
    with m.frame((0, -.54, 0)):
        pitched(m, 11.74, 9.43, 3.1, 2.92)
    for y, side in ((-.205, -1), (8.555, 1)):
        m.box("spruce", (0, y, 3.417), (10.72, .167, .22))
        if m.lod < 2:
            m.box("spruce", (0, y, 4.586), (.18, .16, 2.39))
            for s in (-1, 1):
                m.box("sage", (s*2.08, y, 4.05), (.149, .115, 1.31))
                m.box("spruce", (s*2.04, y, 4.105), (.143, .164, 3.353), turn=(0, -s*69, 0))
            m.disc("spruce", (0, y+side*.08, 4.7), .716, .14, "+y", 32)
            m.disc("ivory", (0, y+side*.163, 4.7), .624, .08, "+y", 32)
            m.disc("glass", (0, y+side*.206, 4.7), .521, .065, "+y", 32)
            if not m.lod:
                for w, h in ((.068, 1.07), (1.07, .068)):
                    m.box("white", (0, y+side*.246, 4.7), (w, .066, h))
    m.box("brick", (3.295, 6.69, 5.202), (.772, .704, 2.518))
    m.box("sand", (3.295, 6.69, 6.394), (.941, .882, .196))
    if not m.lod:
        for i in range(7):
            m.box("rust", (3.295, 6.69, 5.08+i*.173), (.789, .718, .032))
        m.box("slate", (3.295, 6.69, 6.506), (.855, .793, .068))


def porch(m):
    with m.frame((-1.45, 0, 0)):
        m.box("spruce", (0, -.898, 2.569), (4.38, 1.938, .151))
        m.solid("porch", (0, -.898, 2.569), (4.38, 1.938, .151))
        m.box("navy", (0, -1.754, 2.973), (4.246, .241, .819))
        if m.lod < 2:
            m.box("zinc", (0, -.946, 3.293), (4.476, 2.008, .121), turn=(4, 0, 0))
            m.box("spruce", (0, -.971, 3.422), (4.53, 2.075, .096), turn=(4, 0, 0))
        for side in (-1, 1):
            x = side*1.873
            m.box("spruce", (x, -1.565, 1.267), (.17, .17, 2.534))
            m.solid(f"post{side}", (x, -1.565, 1.267), (.224, .224, 2.534))
            if m.lod < 2:
                m.box("spruce", (x, -.897, 2.98), (.14, 1.727, .68))
                m.box("slate", (x, -1.565, .179), (.251, .251, .358))
                m.box("oak", (x, -1.27, 2.136), (.106, .123, 1.027), turn=(-45, 0, 0))
                m.box("oak", (x-side*.276, -1.565, 2.229), (.123, .123, .857), turn=(0, -side*45, 0))
                if not m.lod:
                    for z in (.38, 1.836, 2.41):
                        m.box("maple", (x, -1.565, z), (.216, .216, .082))


def landwache(m):
    shell(m, 10.6, 8.35, 3.24, (-1.45, 2.08, 2.45),
          ((-3.881, 1.691), (2.53, 3.43)), ((-2.021, 2.056), (2.11, 2.17)),
          ((-2.984, 2.73), (2.531, 2.262)), "cloud", "sage", "spruce", east=((-1.03, 1.28),))
    gable(m)
    porch(m)
    if not m.lod:
        for x in (-5.279, 5.279):
            m.disc("slate", (x, -.279, 1.62), .063, 3.23, sides=8)
        for x in (-2.67, 0, 2.67):
            m.box("oak", (x, 4.175, 3.152), (.189, 8.13, .177))
        for x in (.438, 4.632):
            m.box("sage", (x, -.19, 1.795), (.489, .086, 1.826))
            for k in range(10):
                m.box("spruce", (x, -.234, 1.055+k*.16), (.402, .084, .113), turn=(-17, 0, 0))
            for z in (1.04, 2.519):
                m.box("ink", (x, -.283, z), (.49, .03, .043))


def harbour_roof(m):
    with m.frame((0, -1.289, 0)):
        visor(m, "navy", 7.228, 7.355, 3.006, .793)
        visor(m, "sea", 7.369, 7.46, 3.794, .164)
        if m.lod < 2:
            with m.frame((0, -.018, 0)):
                visor(m, "white", 7.295, 7.393, 2.929, .084)
            with m.frame((0, -.036, 0)):
                visor(m, "gold", 7.313, 7.405, 3.008, .069)
        if not m.lod:
            for x in (-2.15, -1.45, -.75):
                m.disc("sun", (x, .56, 2.922), .131, .04)
            for x in (-3.612, 3.612):
                for i in range(5):
                    m.box("teal", (x, 2+i*.288, 3.413), (.043, .156, .435), turn=(26, 0, 0))
    m.solid("visor", (0, 2.389, 3.454), (7.21, 7.341, 1.05))


def miniposten(m):
    shell(m, 6.4, 5.7, 3.04, (-1.38, 1.86, 2.43),
          ((1.419, 2.296),), ((-1.157, 2.55),), ((-1.38, 2.309),),
          "dune", "teal", "navy")
    harbour_roof(m)
    for side in (-1, 1):
        m.box("blue", (side*3.085, 2.847, .472), (.334, 5.49, .77))
        if m.lod < 2:
            m.disc("navy", (side*3.201, 4.551, 1.977), .589, .187, "+x", 28)
            m.disc("white", (side*3.293, 4.551, 1.977), .499, .082, "+x", 28)
            m.disc("glass", (side*3.338, 4.551, 1.977), .429, .043, "+x", 28)
            m.box("teal", (side*3.12, 2.854, .809), (.305, 5.52, .083))
            if not m.lod:
                m.box("white", (side*3.36, 4.551, 1.977), (.061, .898, .058))
                for i in range(5):
                    m.box("blue", (side*3.204, 4.024+i*.263, .514), (.13, .059, .586))
    if not m.lod:
        for x in (-2.931, 2.921):
            m.box("navy", (x, -.16, 2.612), (.094, .111, 1.062), turn=(44, 0, 0))
