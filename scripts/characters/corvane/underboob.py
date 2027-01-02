"""Corvane underbust cuts. Each pack pairs a shirt with a matching bra."""

from corvane import sewing
from corvane.bras_details import finish
from corvane.bras_lines import OPEN, RACER, SIDE, Cut, crossed, over, seam, shape
from corvane.bras_outline import carve
from corvane.bras_thin import thin
from corvane.underboob_tops import TOPS, shirt
from underwear.panels import BAND, CLOTH, LACE, STITCH

SPORT = ((0, -80), (54, -76), (78, -26), (113, -26), (142, -96), *SIDE)
PLUNGE = ((0, -114), (18, -106), (78, -38), (96, -38), (141, -106), *SIDE)
ARCH = ((0, -134), (55, -123), (93, -122), (140, -184), (175, -196), (230, -196))

BRAS = {
    388: Cut(SPORT, over((96, -40), 93, (26, -76), 29), rear=RACER,
             hem=((0, -132), (106, -132), (153, -194), (230, -196)),
             wired=False, hooks=0, sliders=False, webbing=CLOTH, neck=(8, BAND), band=14,
             seams=(seam((129, -74), (127, -123), (104, -158)),)),
    389: Cut(PLUNGE, crossed((87, -50), 90, (100, -156), 11), rear=OPEN,
             wired=False, hem=ARCH, band=6, neck=(9, LACE),
             seams=(seam((35, -86), (71, -112), (93, -151)),)),
    390: Cut(((0, -92), (70, -74), (117, -82), (146, -114), *SIDE),
             rear=((0, -114), (92, -110), *SIDE), sliders=False, wired=False, hooks=3,
             neck=(6, STITCH), band=9,
             windows=(shape((18, -123), (76, -111), (129, -152), (112, -181), (30, -176)),)),
    391: Cut(PLUNGE, over((88, -48), 91, (102, -148), 13), wired=False,
             hem=((0, -252), (230, -238)), tail=((0, -238), (230, -238)), band=16,
             neck=(7, BAND), hooks=4,
             windows=(shape((-131, -201), (-96, -123), (0, -128), (96, -123), (131, -201),
                            (98, -209), (-98, -209), mirror=False),)),
    392: Cut(((0, -66), (40, -60), (71, -12), (104, -12), (128, -87), *SIDE),
             over((86, -27), 91, (95, -145), 23), rear=OPEN, wired=False,
             hem=((0, -150), (72, -111), (99, -114), (158, -196), (230, -196)),
             band=8, neck=(5, BAND), webbing=CLOTH,
             windows=(shape((0, -73), (30, -103), (0, -131), (-30, -103), mirror=False),)),
}

SLOTS = {"top": tuple(TOPS), "bra": tuple(BRAS)}


def bake(room, slot, index):
    def unpadded(piece, block):
        """Keep the front flush under a short hem, including the edges around the cutouts."""
        cut = BRAS[index]
        if block.model.gender == "female":
            if index == 389:
                cut = cut._replace(hem=((0, -138), (55, -131), (93, -130), *ARCH[3:]))
            elif index == 390:
                cut = cut._replace(windows=(shape((18, -132), (76, -124), (129, -155), (112, -181), (30, -176)),))
            elif index == 392:
                cut = cut._replace(hem=((0, -150), (72, -132), (99, -136), (158, -196), (230, -196)))
        carve(piece, block, cut)
        finish(piece, cut)
        thin(piece, 0.0045)

    if slot == "top":
        shirt(room, index)
    else:
        sewing.upper(room.block, index, unpadded)
