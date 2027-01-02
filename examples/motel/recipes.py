"""Public asset IDs are independent of file and function names."""

from functools import partial

import arcade
import bath
import bedroom
import building
import chart
import coast
import counter
import directions
import english
import guestbook
import guide
import kitchen
import locker
import porch
import reception
import signs
import spectacles
import stairs
import tables
import travel
import wardrobe
from palette import CORAL, GOLD, MINT, PETROL

RECIPES = {
    "motel_wegweiser_west": partial(directions.wing, west=True),
    "motel_wegweiser_ost": partial(directions.wing, west=False),
    "motel_treppenschild": directions.upstairs,
    "motel_kuechenschild": directions.kitchen,
    "motel_blumenkasten": coast.flowerbox,
    "motel_schale": kitchen.bowl,
    "motel_kuebel": coast.tub,
    "motel_strandrose": coast.rose,
    "motel_rettungsring": coast.ring,
    "motel_namenszug": coast.nameplate,
    "motel_krug": coast.pitcher,
    "motel_strauss": coast.bouquet,
    "motel_empfang": reception.desk,
    "motel_schluesselbrett": reception.keys,
    "motel_schluessel": counter.room_key,
    "motel_glocke": counter.bell,
    "motel_gaestebuch": guestbook.book,
    "motel_fachschluessel": locker.key,
    "motel_inselkarte": chart.folded,
    "motel_brillenetui": spectacles.case,
    "motel_vogelfuehrer": guide.field_guide,
    "motel_pendelleuchte": reception.pendant,
    "motel_kleiderschrank": wardrobe.wardrobe,
    "motel_kleiderbuegel": wardrobe.hanger,
    "motel_waeschestapel": wardrobe.linen,
    "motel_spuele": kitchen.basin,
    "motel_kochfeld": kitchen.stove,
    "motel_kuehlschrank": kitchen.fridge,
    "motel_haengeschrank": kitchen.cupboard,
    "motel_becher": kitchen.mug,
    "motel_wasserkessel": kitchen.kettle,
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
    "motel_nachttisch": tables.nightstand,
    "motel_tischlampe": bedroom.lamp,
    "motel_teppich": bedroom.rug,
    "motel_sessel": bedroom.chair,
    "motel_beistelltisch": tables.side_table,
    "motel_aussengang": porch.gallery,
    "motel_stuetze": porch.column,
    "motel_tuer": porch.door,
    "motel_fussmatte": porch.mat,
    "motel_wandleuchte": porch.lantern,
    "motel_bank": porch.bench,
    "motel_zimmermodul": building.module,
    "motel_zimmerdach": arcade.eaves,
    "motel_halle": partial(building.lobby, gable=False),
    "motel_turm": arcade.tower,
    "motel_gesims": arcade.cornice,
    "motel_hallengesims": partial(arcade.cornice, width=6),
    "motel_laubengang": arcade.walk,
    "motel_vorhalle": partial(arcade.walk, width=6),
    "motel_pfeiler": arcade.post,
    "motel_gelaender": arcade.rail,
    "motel_bruestung": partial(arcade.rail, width=3.375),
    "motel_freitreppe": stairs.flight,
    "motel_zimmer": building.room,
    "motel_rezeption": building.lobby,
    "motel_leuchtschild": signs.road_sign,
    "motel_wappen": signs.emblem,
    "motel_rezeptionsschild": signs.entrance,
    "motel_kuestenbild": signs.coast_print,
}
RECIPES |= english.RECIPES
for i in range(1, 21):
    RECIPES[f"motel_nummer_{i:02}"] = partial(signs.room_number, index=i)
