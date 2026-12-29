# Westhafen und Fischerküste

Die fünf Anreisepunkte stehen in `games/linden/places/fishery.lua`. Der Standort
liegt jeweils acht Meter in Blickrichtung. Das Ziel verwendet Radiant, die lokale
Platzierung Grad. Die Türen zeigen bei 0° nach +Z. Standort, Möblierung und
Lampen gehören zusammen. Die Wege, Geländeübergänge und Schilder liegen in
`games/linden/places/fishery/shore.lua`.

| Ziel | Zugang | Sitze | Neue Modelle |
| --- | --- | ---: | --- |
| Losflut | Reusenhof über den Markt | 24 | `fishery_halle`, `fishery_losflut`, `fishery_rang`, `fishery_waage`, `fishery_fangkiste`, `fishery_los` |
| Wache Westgrund | Fischmarkt und Wachweg | 4 | `fishery_wache`, `fishery_westgrund`, `fishery_slip`, `fishery_uebungsboot`, `fishery_westen`, `fishery_wachweg` |
| Kielrauch | Fischerweg | 4 | `fishery_raeucherhof`, `fishery_kielrauch`, `fishery_buecklinge`, `fishery_verkauf`, `fishery_buchenholz` |
| Radio Nullwelle | Abzweig am Wachweg | 5 | `fishery_batterie`, `fishery_nullwelle`, `fishery_geschuetz`, `fishery_sendemast`, `fishery_sendelicht`, `fishery_batteriepfad` |
| Kielbruch | Reusenhof und Wrackgang | 3 | `fishery_kutter`, `fishery_spanten`, `fishery_beiboot`, `fishery_segeldach`, `fishery_kielbruch`, `fishery_fassofen`, `fishery_wrackgang` |

Alle Modelle sind einzeln im Baukatalog verfügbar. Die fünf Gruppen sind fest
platziert. Beim Versetzen der Auktionshalle oder der Wache müssen die Ränge
und die Sliprampe wieder mit dem Zwei-Meter-Raster des Geländes übereinstimmen.
Die Sitzreihen steigen jeweils um 28 cm, die Rampe fällt um 1 m je 8 m.

## Neu bauen und prüfen

Vom Projektstamm aus mit Python ab 3.11 und den Paketen aus
`examples/shop/requirements.txt` sowie NumPy ausführen.

```sh
python3 examples/fishery/build.py --output build/fishery/probe
python3 examples/fishery/build.py
cmake --build build --target roleplaycity
build/roleplaycity test fishery
build/roleplaycity check3d fishery
```

Der Builder nimmt optional einzelne Modell-IDs entgegen. Er schreibt
Quell-GLBs mit drei Detailstufen und aufrechten Kollisionsboxen nach
`build/fishery/source`. Das Spiel lädt je Modell `manifest.lua` und
`model.glb` aus `assets/objects/<id>/`.

Der Spieltest prüft die Anreise mit voller Serverbelegung, die Zugänge ab der
Straße, die Rampenhöhen, Beleuchtung und Kollision. Er sucht die Sitzplätze
vom Eingang aus und prüft Platznehmen, Belegung und Aufstehen. Der verdeckte
3D-Test braucht eine Grafiksitzung. Er schreibt die Spielansichten nach
`build/fishery/views` und prüft die drei tatsächlich gewählten Detailstufen
der fünf Hauptgebäude.
