# Die drei Wachen von Lindenholm

![Landwache, Stadtwache und Hafenposten aus der Lua-Demo, in Blender gerendert](polizei/miniatur.png)

## Lokal spielen

Im Projektordner nach dem [normalen Build](../README.md#aus-dem-quellcode-starten) starten.

```sh
./build/roleplaycity play --game polizei
```

Die [Demo](../games/polizei/init.lua) startet einen lokalen Server und zwei Fenster vor der Stadtwache auf **B05 · Stadttor**. Links steht die Landwache, rechts der Mini-Posten. **WASD** zum Gehen, **C** für die Kamera, **E** zum Hinsetzen und Aufstehen. Zum Sprechen **V** halten, mit **R** die Reichweite wählen. Über **Tab** und **B05** geht es zurück.

Geh am [Empfang](polizei/empfang.png) links durch **01 Gespräch**. Setz beide Figuren [einander gegenüber](polizei/gespraech.png) und wechsle zur [Ich-Perspektive](polizei/sitzblick.png). Hinter **02 Dienstzimmer** stehen zwei [Arbeitsplätze](polizei/schreibtisch.png), ein Aktenregal und sechs Schließfächer.

| Variante | Hülle | Eingang B × H | Sitze innen | Nutzung |
| --- | --- | ---: | ---: | --- |
| `stadt` · Am Lotsentor | `polizei_stadtwache` + `polizei_zellentrakt` | 2,38 × 2,60 m | 15 | [Doppelschalter, Beratung, Gespräch, Dienstzimmer und drei Einzelzellen](polizei/schnitt_stadt.png) |
| `land` · Deichwinkel | `polizei_landwache` | 2,08 × 2,45 m | 5 | [Offene Wache mit Gesprächstisch](polizei/land_innen.png) |
| `posten` · Möwenpier | `polizei_miniposten` | 1,86 × 2,43 m | 3 | [Hafenposten mit Kurzberatung und Wartebank](polizei/posten_innen.png) |

## Gewahrsam in der Stadtwache

Geh rechts am Schalter vorbei durch **02 Dienstzimmer**. Zwischen den beiden Schreibtischen führt [03 Gewahrsam](polizei/zugang.png) in den [Zellengang](polizei/zellentrakt.png). Jede Zelle hat ein hoch liegendes Fenster, eine [Pritsche mit Sitzplatz](polizei/pritsche.png), ein Fliesenbild und ein WC mit Waschbecken hinter dem Sichtschutz.

![Zellentrakt im Schnitt, mittlere Schiebetür geöffnet](polizei/schnitt_trakt.png)

* **E** vor der jeweiligen Gittertür öffnet und schließt sie von beiden Seiten. Tritt dafür mittig bis auf rund einen Meter an die Tür. Steht jemand in der Öffnung, bleibt sie offen.
* **E** neben der Pritsche setzt die Figur auf die Bettkante. Noch einmal **E** lässt sie aufstehen. Die zweite Spielfigur kann derweil [vom Gang aus in die Zelle sehen](polizei/zellenblick.png).
* Alle drei Türen starten in der Demo geschlossen. Beide Spieler sehen denselben Zustand. Die Demo hat keine Schlüssel, Rollenrechte oder Haftzeiten. Nach dem Serverneustart sind alle Türen wieder zu.

## In eigene Gruppen einbauen

[polizei.lua](../games/linden/placements/polizei.lua) erhält den Objektbestand, die Variante und den Ursprung. Dieses Beispiel passt in eine eigene Platzierungsfunktion mit freiem, ebenem Bauplatz.

```lua
local polizei = require("games.linden.placements.polizei")

return function(objects, x, z)
    return polizei(objects, "stadt", {x = x, z = z, yaw = 25})
end
```

Drehpunkt ist die Mitte der vorderen Wand am Boden. Bei `yaw = 0` liegt der Vorplatz auf +Z, bei 90° im Osten. Alle Teile beziehen ihre Höhe einzeln vom Gelände. Plane vor jeder Wache 4,1 m für das Pflaster ein. Die weiteren Maße gelten ab dem Drehpunkt, inklusive Dachüberstand.

| Variante | Zu jeder Seite | Nach hinten | Türmitte auf X |
| --- | ---: | ---: | ---: |
| Stadtwache mit Anbau | 8,3 m | 18,1 m | 0 m |
| Landwache | 6 m | 9 m | −1,45 m |
| Mini-Posten | 4 m | 6,2 m | −1,38 m |

[gewahrsam.lua](../games/linden/placements/polizei/gewahrsam.lua) setzt die offene Anschlussseite des Anbaus bei `x = 2.84, z = -11.32` an die Rückwand. Der Durchgang ins Dienstzimmer ist 1,76 × 2,42 m groß. Die drei Zellen stehen im Raster von 3,32 m. Jede Gitterfront lässt 1,32 × 2,32 m frei.

**Einbau ohne Steuerung** lässt die Türblätter hinter den festen Gitterfeldern stehen. Für bedienbare Türen einmal vor der ersten Platzierung `Doors.enable(objects, layout.extent)` aufrufen. Auf [Lindenholm](../games/linden/placements/venues.lua) ist das bereits eingerichtet. [tueren.lua](../games/linden/placements/polizei/tueren.lua) registriert die Kollisionsboxen als Türen. Die vorhandene Aktion `use` und die Synchronisierung der Türen greifen damit auch hier. Der [Client](../games/linden/scenery/init.lua) versetzt die Türblätter vor dem Zeichnen. Server und Client brauchen dieselbe Platzierungsreihenfolge.

[moebel.lua](../games/linden/placements/polizei/moebel.lua) setzt Gruppen aus einzelnen Instanzen zusammen. Für einzelne Sitzmöbel vor der ersten Platzierung `require("games.linden.placements.polizei.moebel").register(objects)` aufrufen. Ganze Wachen erledigen das selbst. Sitzmöbel bei Maßstab 1 belassen. Bettzeug steht auf 0,47 m, Tischzubehör auf 0,761 m, Schalterzubehör auf 1,04 m. Wandstücke beginnen hinten unten, Hängelampen 0,64 m unter der Decke.

## Quellen und Prüfungen

[recipes.py](../examples/polizei/recipes.py) listet alle 51 Greenware-Rezepte. Die ID ist `polizei_` plus Funktionsname. Zur [Stadtwache](../examples/polizei/city.py) gehören [Anbau](../examples/polizei/wing.py), [Gitter und Schilder](../examples/polizei/grilles.py), [Zelleneinrichtung](../examples/polizei/custody.py) und [Fliesenbild](../examples/polizei/tiles.py). Die [beiden kleineren Wachen](../examples/polizei/coast.py) nutzen dieselben [Büromöbel](../examples/polizei/joinery.py).

[build.py](../examples/polizei/build.py) schreibt pro ID eine Quell-GLB nach `build/polizei/source/` und ruft den [Projektimporter](bauen.md) auf. Unter `assets/objects/<id>/` liegen `model.glb` mit drei Detailstufen und eingebetteten Farbtexturen sowie `manifest.lua` mit den separaten Kollisionsboxen. Kleine Deko bleibt durchlässig.

```sh
luajit tests/polizei.lua
python3 examples/polizei/render.py
blender -b --factory-startup --python-exit-code 1 -P examples/polizei/studio.py
```

Der Lua-Test prüft je vier Drehungen, Wände, Schalter, Schließfächer und alle 23 Sitzplätze. Der [Zellentest](../tests/polizei_custody.lua) prüft beide Türrichtungen, blockierte Durchgänge und die Wege hinter den Sichtschutz. Der zweite Befehl prüft mit [zwei Spielern](../tests/polizei_pair.lua) Eintritt, Sitzen und Verlassen der Zelle, Sprachübertragung und alle Detailstufen. Er braucht den gebauten Client, lokales UDP, Symlinks und eine Grafiksitzung. Blender 4.5 mit LuaJIT im Suchpfad rendert optional die Gesamtansicht, drei Grundrisse und den offenen Zellentrakt. Beide schreiben nach `build/polizei/screens/`.

Für Änderungen an den Modellen in einer Python-3.12-Umgebung ausführen. Die Schilder verwenden eine lokale Schrift, bevorzugt DIN Alternate Bold. Beim Neubau kann das Schriftbild je nach System variieren.

```sh
python3 -m pip install -r examples/polizei/requirements.txt
python3 tests/polizei_assets.py
python3 examples/polizei/build.py polizei_funkgeraet
```

Der Python-Test baut im Speicher nach und vergleicht Geometrie, Materialien und Manifeste. Ohne ID erneuert der letzte Befehl alle Assets. Mit `--output build/polizei/probe` bleiben die ausgelieferten Dateien unverändert.

**Grenzen.** Begehbar ist das Erdgeschoss. Außer den Zellentüren bleiben die Durchgänge offen. Der Gesprächsraum hat keine eigene Schalldämmung. Funkgerät, Akten, Notebook, Uhren, Sanitäreinheiten und Schließfächer sind statische Requisiten. Auf der [Insel](insel.md#gebäude-auf-lindenholm) stehen die Wachen in der Altstadt, in Mühlgrund und am Südhafen. B05 bleibt dort frei.
