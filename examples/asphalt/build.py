"""Build the five playable Osttor and Uferallee sets from their Greenware recipes."""

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.finish import Finish
from examples.restaurant.export import source
from examples.restaurant.model import Model
from objects.import_asset import import_asset

from boxing import bag, ring, score
from depot import depot
from paint import GOLD, LACQUER, TEAL, finishes, lacquer
from fixtures import floodlight, notice
from skate import court, funbox, grind, transition
from stands import seats, stand
from garage import backdrop, lot, seat
from inspection import canopy, cart, pit
from socket_art import chrome, insert, insert_finish, lid
from sockets import sockets
from gauge import engravings, gauge, guard
from rag import cotton, rag
from yard import gate, painted_wall, yard
from scaffold import bench, scaffold, spray
from trafo import hall, tower
from club import awning, partition, posters, stage
from utility import board, pendant, switchgear


RECIPES = {
    "asphalt_fluter": floodlight,
    "asphalt_remise": depot,
    "asphalt_gleishaken": notice("GLEISHAKEN", "BOXCLUB   /   BETRIEBSHOF  04", "#8F2B26", 6.4),
    "asphalt_ring": ring,
    "asphalt_boxsack": bag,
    "asphalt_gong": score,
    "asphalt_rollfeld": court,
    "asphalt_rampe": transition,
    "asphalt_funbox": funbox,
    "asphalt_rail": grind,
    "asphalt_tribuene": stand,
    "asphalt_sitzreihe": seats,
    "asphalt_treff": lot,
    "asphalt_fotowand": backdrop,
    "asphalt_grube": pit,
    "asphalt_schrauberdach": canopy,
    "asphalt_werkzeugwagen": cart,
    "asphalt_nusskasten": sockets,
    "asphalt_prueflehre": gauge,
    "asphalt_werkstattlappen": rag,
    "asphalt_reifensitz": seat,
    "asphalt_spruehhof": yard,
    "asphalt_werfttor": gate,
    "asphalt_krake": painted_wall,
    "asphalt_geruest": scaffold,
    "asphalt_spraydosen": spray,
    "asphalt_farbtisch": bench,
    "asphalt_trafohaus": hall,
    "asphalt_trafoturm": tower,
    "asphalt_reststrom": awning,
    "asphalt_plakate": posters,
    "asphalt_kulisse": partition,
    "asphalt_buehne": stage,
    "asphalt_schaltkasten": switchgear,
    "asphalt_werklicht": pendant,
    "asphalt_ablauf": board,
}


def finishes_for(recipe):
    """Keep the workshop enamels local to the tools that carry them."""
    if recipe is sockets:
        return finishes | {TEAL: LACQUER, chrome: Finish(.37, .72, .65),
                           lid: lacquer(lid()), insert: insert_finish()}
    if recipe is gauge:
        return finishes | {GOLD: LACQUER, guard: lacquer(guard()), engravings: Finish(.42, .65, .43)}
    if recipe is rag:
        return {cotton: Finish(1, depth=.96)}
    return finishes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ids", nargs="*", help="Full object IDs. Build all by default.")
    parser.add_argument("--work", type=Path, default=ROOT / "build/asphalt/work")
    parser.add_argument("--output", type=Path, default=ROOT / "assets/objects")
    args = parser.parse_args()
    if unknown := set(args.ids) - RECIPES.keys():
        parser.error(f"Unknown objects: {sorted(unknown)}")
    args.work.mkdir(exist_ok=True, parents=True)
    for name in args.ids or RECIPES:
        models = [Model(i) for i in range(3)]
        for model in models:
            RECIPES[name](model)
            for _, part in model.parts:
                part.positions[:] = part.positions.astype(float).round(5)
        path = args.work / f"{name}.glb"
        path.write_bytes(source(models, finishes_for(RECIPES[name])))
        asset = import_asset(path, name, args.output)
        tris = "/".join(str(level["triangles"]) for level in asset.levels)
        print(f"{name:25} {len(asset.model)/1024:7.1f} KiB  {len(asset.colliders):2} COL  {tris}")


if __name__ == "__main__":
    main()
