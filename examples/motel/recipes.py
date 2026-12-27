"""Public asset IDs are independent of file and function names."""

from functools import partial

import bath
import bedroom
import building
import coast
import porch
import reception
import signs
import travel
from palette import CORAL, GOLD, MINT, PETROL

RECIPES = {
    "motel_kuebel": coast.tub,
    "motel_strandrose": coast.rose,
    "motel_rettungsring": coast.ring,
    "motel_namenszug": coast.nameplate,
    "motel_krug": coast.pitcher,
    "motel_strauss": coast.bouquet,
    "motel_empfang": reception.desk,
    "motel_schluesselbrett": reception.keys,
    "motel_schluessel": reception.key,
    "motel_glocke": reception.bell,
    "motel_gaestebuch": reception.book,
    "motel_pendelleuchte": reception.pendant,
    "motel_kofferablage": travel.rack,
    "motel_koffer": travel.case,
    "motel_vorhaenge": travel.curtains,
    "motel_badwand": bath.partition,
    "motel_waschtisch": bath.basin,
    "motel_spiegel": bath.mirror,
    "motel_wc": bath.wc,
    "motel_dusche": bath.shower,
    "motel_handtuchhalter": bath.towel_rail,
    "motel_doppelbett": partial(bedroom.bed, width=1.77, fabric=PETROL, accent=MINT),
    "motel_einzelbett": partial(bedroom.bed, width=1.035, fabric=CORAL, accent=GOLD),
    "motel_kissen": bedroom.pillow,
    "motel_zierkissen": bedroom.throw_pillow,
    "motel_nachttisch": bedroom.nightstand,
    "motel_tischlampe": bedroom.lamp,
    "motel_teppich": bedroom.rug,
    "motel_sessel": bedroom.chair,
    "motel_beistelltisch": bedroom.table,
    "motel_aussengang": porch.gallery,
    "motel_stuetze": porch.column,
    "motel_tuer": porch.door,
    "motel_fussmatte": porch.mat,
    "motel_wandleuchte": porch.lantern,
    "motel_bank": porch.bench,
    "motel_zimmer": building.room,
    "motel_rezeption": building.lobby,
    "motel_leuchtschild": signs.road_sign,
    "motel_wappen": signs.emblem,
    "motel_rezeptionsschild": signs.entrance,
    "motel_kuestenbild": signs.coast_print,
}
for i in range(1, 7):
    RECIPES[f"motel_nummer_{i:02}"] = partial(signs.room_number, index=i)
