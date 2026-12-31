# Baudi – Gebäude und Nebenräume

## Erzeugen und prüfen

Die Werkzeuge laufen ab Python 3.11 mit den Abhängigkeiten aus `examples/shop/requirements.txt`.
Greenware liefert die Geometrie, Pillow zeichnet die Oberflächen. Der Export benutzt
die vorhandenen Modell- und UV-Helfer aus `examples/autohaus` sowie den Importer aus
`scripts/objects`. Alle Maße sind Meter. Die Handskizze des Gartenhauses, das Signet und
die extrudierte Wortmarke entstehen aus eigenen Konturen.

Vom Projektstamm aus erzeugt ein Probelauf sämtliche Quellen und Spielobjekte unter `build`.

```sh
python3 examples/baudi/haus/build.py --output build/baudi/haus/probe
```

Der normale Lauf schreibt die Quellen mit `LOD0`, `LOD1`, `LOD2` und `COL_*` nach
`build/baudi/haus/quellen` und die kompilierten Paare nach `assets/objects/baudi_haus_*`.
Mit `--work` lässt sich das Quellverzeichnis ändern. Einzelne vollständige IDs am
Befehlsende begrenzen den Lauf, etwa `baudi_haus_rolltor`.

```sh
python3 examples/baudi/haus/build.py
python3 -m unittest discover -s examples/baudi/haus
luajit tests/baudi_haus.lua
luajit tests/baudi_fracht.lua
luajit tests/baudi_loescher.lua
```

Die Drucktexte nutzen den lokalen Schriftbestand über `grafik.font` aus dem Autohaus.
Für bytegleiche Ausgaben auf demselben System die gleichen Bibliotheken und Schriften
verwenden. Auf macOS wurde mit Avenir Next gebaut. Die GLBs enthalten alle Texturen als RGB-PNGs.

Der Python-Test baut die Manifeste neu und prüft Flächen, Normalen, UVs, Texturen,
Kollision und LOD-Budgets. Der Lua-Test stellt das Gebäude auf eine ebene Testfläche,
dreht es durch alle ganzzahligen Winkel und prüft Wege, Sichtlinien, Türen, Sitze,
Leuchten und Kollisionen. Beide Tests laufen lokal ohne Client oder Server.

## Platzierung

```lua
local site, lights = require("games.linden.placements.baudi.haus")(objects, origin)
```

`origin` ist die Mitte der vorderen Türschwelle mit `x`, `z` und optional `yaw` in Grad.
Die Gruppe steht auf einer ebenen Fläche. Lokal zeigt +X nach rechts und +Z zum Parkplatz.
Der Generator zeichnet mit +Z nach oben und +Y in den Markt. Der Export übernimmt die
Umrechnung. Die begehbare Ebene liegt auf Geländehöhe, die Bodenoberfläche 12 mm darüber.
Niedrige Brüstungen halten Spieler an den Fenstern auf. Klare Scheiben und Oberlichter
lassen echte Durchblicke zwischen den Profilen und Reflexstreifen.

| Teil | Position im Spiel | Öffnung und Funktion |
| --- | --- | --- |
| Eingang | x = 0, z = 0 | 5 m, zweiflügelig und automatisch |
| Garten | x = 28, z = −12 | 4 m, zweiflügelig und automatisch |
| Lager | x = 0, z = −33 | 4,8 m, offener Warengang |
| Tor 01 | x = −28, z = −41 | 6 m breit, 4,63 m hoch, dauerhaft hochgezogen |
| Flur | x = 15, z = −33 | Links Kunden- und Mitarbeiter-WC, rechts Büro |
| Personalraum | x = 16,5, z = −46,23 | Offener Zugang vom Büro |

Der Markt behält die Fläche von x = −27 bis 27 und z = −32 bis −1. Die niedrigste
Lichtschiene über dieser Fläche beginnt bei rund 5,26 m. Das Eingangsschild bildet
mit 1,948 m die Vorderkante. Die Oberlichtfirste erreichen 8,69 m.

Die drei blickdichten Innentüren und 14 Sitzplätze werden bei der Platzierung registriert.
Die beiden Automatikportale hängen am Eintrag `baudi_haus_halle` in `eingangstueren`.
Linden setzt `objects.venues` und ruft nach allen Gebäuden einmal `haustueren.register(objects)`
auf. Die lose Werkstattvorschau enthält daher die Öffnungen ohne Automatikflügel.
Der zweite Rückgabewert `lights(renderer)` meldet pro Bild alle Lampen des Hauses an.

## Modellgruppen

Alle folgenden IDs tragen das Präfix `baudi_haus_`.

- Hülle und Technik – `halle`, `dach`, `binder`, `oberlicht`, `lichtband`, `deckenfeld`, `luefter`, `loescher`
- Fassade und Innenwände – `schriftzug`, `werkzeug`, `gartenbild`, `bauzeichnung`
- Wareneingang – `lager`, `rolltor`, `hochregal`, `kartons`, `saecke`, `holzpaket`, `hubwagen`
- Verwaltung und Sanitär – `nebenraum`, `schiebetuer`, `monitor`, `lieferschein`, `raumplan`
- Wegweiser – `eingang`, `ausgang`, `garten`, `lagerweg`, `flur`, `kunden_wc`, `team_wc`, `buero`, `personal`

Regale, Ladungen, Hubwagen, Türblätter und Schilder sind eigene Objekte. Tische, Stühle,
Sanitärkeramik und weitere neutrale Einrichtungsstücke kommen aus dem Linden-Bestand.

## Holzpaket und Sackpalette

`holzpaket` und `saecke` haben je einen eigenen Texturatlas mit Farbe, Relief, Rauheit, Metall
und Verschattung. Alle drei Stufen lesen denselben Atlas und bleiben bei einer Materialgruppe.

- [schnittholz.py](schnittholz.py) legt 21 Lagen Fichtenbretter auf drei Unterzüge. [frachtholz.py](frachtholz.py) schneidet Hirnholz, Kanten und Brettflächen aus denselben simulierten Jahresringen.
- [moertelsack.py](moertelsack.py) stapelt 28 Papiersäcke in sieben Lagen. Unten sind die Säcke flacher als oben. [frachtpapier.py](frachtpapier.py) zeichnet Kraftpapier, Falten, Nähte und Staub. Den Aufdruck tragen ein Sack je Längsseite und zwei auf der Oberseite. In der mittleren Stufe bleiben die Eckklötze der Palette vollständig. Den Endklötzen der mittleren Kufe fehlen die Innenseiten, damit das Modell unter 212 Dreiecken bleibt.
- [frachtfinish.py](frachtfinish.py) ergänzt nach dem gemeinsamen Export nur bei diesen beiden Modellen die Materialkarten.

Die Hüllmaße bestimmen Detaildistanzen und Stapelhöhe. Ändere sie nicht nebenbei. Das Holzpaket
ist 1,116 m hoch. Im Sägewerk liegt es bei Maßstab 1,37 doppelt. Das obere steht neben den Bändern
direkt auf den Brettern, die bei 1,1155 m enden. In den Regalen bleiben 0,1 mm, weil die Bauansicht
sich berührende Kollisionsboxen sonst als Überlappung melden kann.
`test_fracht.py` prüft Hülle, Kollision, Kontakt der Lagen, Doppelstapel, Palettenklötze, Faserrichtung und Karten.
