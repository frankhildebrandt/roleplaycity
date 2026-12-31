# Wäscherei Wattfein am Osttor

Auf der [Inselkarte](insel.md) findest du **Wäscherei Wattfein** unter **Gebäude**.
Du kommst gegenüber dem Autohaus an. Vom abgesenkten Bordstein führt ein
gepflasterter Weg unter dem leuchtenden Hemd hindurch zur Doppeltür.
Sie öffnet sich beim Herantreten. Mit **E** bedienst du die Schiebetüren,
setzt dich und stehst wieder auf.

| Bereich | Vom Eingang aus |
| --- | --- |
| Annahme und Ausgabe | Links an der Theke. Die Bank am Fenster bietet zwei Warteplätze. |
| Büro | Hinter der Theke links, mit zwei Plätzen am Schreibtisch. |
| Toilette | Hinter der Theke rechts neben dem Abholregal. Auch das WC ist benutzbar. |
| Waschraum | Rechts hinter dem Innenfenster. Drei Frontlader, Sortiertafel und Spüle. |
| Trockenraum | Geradeaus oder direkt aus dem Waschraum. Drei Doppeltrockner, Bügeltisch und Kleiderstange. |

Schiebe die Verbindungstür mit **E** auf. Stelle dich vor einen beladenen
Wagen und nimm ihn mit **F** auf. Beim Tragen drehst du ihn mit **Q**.
Mit **F** stellst du ihn wieder ab. Die Ladung bleibt im Wagen.
Kasse, Abholscheine und Maschinen dienen dem Rollenspiel. Die Luken und
Anzeigen zeigen feste Betriebszustände. Es gibt keine Abbuchung und keinen
Waschauftrag im Spiel.

## Einbau

Der [Kartenpunkt](../games/linden/island/venues.lua) heißt `waescherei`.
Die Schwelle liegt bei X = 244 und Z = 23. Die Nordfassade blickt mit
180° Drehung auf die Querung am Osttor. Die Ankunft liegt 6,1 m davor.
Die beiden Türflügel schlagen 17 cm hinter der Schwelle nach innen auf.
Der [Grundriss](../examples/waescherei/house.py) misst die Tiefe ab der
Schwelle. Positive Tiefe entspricht im lokalen [Aufbau](../games/linden/placements/waescherei/init.lua)
negativem Z. Der Fußboden liegt 18 mm über dem Gelände.

Die fünf Schiebetüren fahren je 1,30 m in Wandtaschen.
[Laden und Nebenräume](../games/linden/placements/waescherei/public.lua)
sowie [Waschraum und Trockenraum](../games/linden/placements/waescherei/work.lua)
kombinieren die neuen Modelle mit Möbeln aus dem Bestand.
Für einen eigenen Wagen im Bauplan platzierst du die Ladung mit gleichem
Winkel und denselben X- und Z-Werten 0,239 m über dem Wagen. Der
[Objektkatalog](../games/linden/props/catalog/models.lua) verbindet beide Teile.

Die sieben losen Details haben keine eigenen Kollisionskörper. `put` rechnet
die 18 mm Fußboden bereits ein. Alle Höhen in der Tabelle gelten ab Fußboden.

| Arbeitsplatz | Platzierung |
| --- | --- |
| Annahme | Die gestopfte Fundsocke liegt neben der Glocke auf 1,04 m. Ein Messingblech fasst die gesprungene Eichenkante. |
| Waschraum | Karton, Pulverspur und Fleckbürste stehen für sich auf 0,92 m. Das Kantenblech sitzt mit der Rückseite an der Tischfront, Unterkante 0,877 m. |
| Trockenraum | Bügeltuch und Bügel liegen auf 0,92 m. Der Nullpunkt des Tuchs gehört an die Vorderkante, der Saum hängt gut 23 cm herunter. |

## Modelle und Tests

Der [Generator](../examples/waescherei/build.py) erzeugt 36 eigenständige
Modelle mit je drei Detailstufen. Er braucht Python ab 3.11, NumPy und die
[Pakete für den Ladenbau](../examples/shop/requirements.txt).

| Gruppe | Objekt-IDs |
| --- | --- |
| Haus | `waescherei_haus`, `waescherei_ausbau`, `waescherei_tuer` |
| Fassade | `waescherei_schild`, `waescherei_markise`, `waescherei_wappen`, `waescherei_ausleger` |
| Wegweiser | `waescherei_schild_buero`, `waescherei_schild_wc`, `waescherei_schild_waschen`, `waescherei_schild_trocknen` |
| Annahme | `waescherei_theke`, `waescherei_kasse`, `waescherei_fachregal`, `waescherei_paket`, `waescherei_tafel`, `waescherei_fundsocke` |
| Maschinen | `waescherei_waschmaschine`, `waescherei_beladung`, `waescherei_trockner` |
| Waschmittel | `waescherei_sortierung`, `waescherei_feinwaschmittel`, `waescherei_buntwaschmittel` |
| Arbeitstisch | `waescherei_waschpulver`, `waescherei_pulverspur`, `waescherei_fleckbuerste`, `waescherei_kantenblech` |
| Wagen | `waescherei_wagen`, `waescherei_ladung` |
| Textilpflege | `waescherei_stange`, `waescherei_hemd_blau`, `waescherei_hemd_rot`, `waescherei_buegeltisch`, `waescherei_buegeleisen` |
| Bügelplatz | `waescherei_buegeltuch`, `waescherei_kleiderbuegel` |

Der erste Aufruf erzeugt Quell-GLBs und importiert sie in ein separates
Verzeichnis. Einzelne IDs kannst du direkt hinter dem Skriptnamen angeben.
Der zweite Aufruf prüft die Modelle im Spielkatalog. Der
[Geometrietest](../tests/waescherei_assets.py) lädt die Platzierungen mit
LuaJIT und misst Abstände und Auflagen an den exportierten Dreiecken.
Der [Materialtest](../tests/waescherei_materials.py) prüft Metall und
Rauheit, das Geweberelief und die Texturdichte in beiden Hauptrichtungen.

```sh
python3 examples/waescherei/build.py --work build/waescherei-detail --output build/waescherei-detail/objects
python3 -m unittest discover -s tests -p 'waescherei_*.py' -v
```

Der [Spieltest](../tests/waescherei.lua) prüft Wege, Kollision, Sitzplätze,
Türen und den Transport eines Wagens. Der [Standorttest](../tests/waescherei_site.lua)
prüft auch Nachbarn, Pflaster, Regenschutz und Detailstufen. Der
[Grafiktest](../tests/waescherei_graphics.lua) speichert die Anreise,
Karte und Ansichten aus Augenhöhe bei Tageslicht und Regen. Anschließend
misst er für alle drei Detailstufen die gruppierten Zeichenaufrufe und
Dreiecke der Wäscherei einschließlich der Möbel aus dem Bestand.

```sh
./build/roleplaycity test waescherei
./build/roleplaycity check3d waescherei build/waescherei
```
