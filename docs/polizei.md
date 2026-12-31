# Die drei Wachen von Lindenholm

![Landwache, Stadtwache und Hafenposten der Lua-Demo, in Blender gerendert](polizei/miniatur.png)

## Auf Lindenholm

Öffne im normalen Spiel mit **Tab** die Karte. Unter **Gebäude** wähle **Stadtwache** und bestätige mit **Eingabe**. Vom Gehweg siehst du alle drei Geschosse. Gehe mit **W** zum Empfang. Die Kamera senkt sich beim Gehen zum Eingang, bis du selbst die Blickrichtung veränderst. Die Treppe liegt links. Landwache und Hafenposten haben eigene Ziele bei Mühlgrund und am Südhafen. Alle acht Bauflächen bleiben frei.

![Blick vom Kopfende des Besprechungstisches auf Lindenholm bei Regen](polizei/insel-konferenz.png)

## Separate Demo

Nach dem [Projekt-Build](../README.md#aus-dem-quellcode-starten) auf dem Mac [Polizeiwachen.command](../examples/polizei/Polizeiwachen.command) öffnen oder im Projektordner starten.

```sh
./build/roleplaycity play --game polizei --port 27283
```

Die [Demo](../games/polizei/init.lua) startet einen lokalen Server mit zwei Fenstern auf **B05 · Stadttor**. Geradeaus steht die [Stadtwache Am Lotsentor](polizei/stadt.png), links die [Landwache Deichwinkel](polizei/land_innen.png), rechts der [Hafenposten Möwenpier](polizei/posten_innen.png). Die feste Inselbelegung bleibt unverändert.

**WASD** bewegt die Figur. Mit rechter Maustaste oder Pfeiltasten umsehen, mit **C** die Kamera wechseln. **E** bedient Türen und Sitze. Zum Sprechen **V** halten, mit **R** die Reichweite wählen. Über **Tab** und **B05** zurück zum Platz.

## Rundgang durch die Stadtwache

Die [Treppe mit Etagenplan](polizei/treppe.png) liegt links neben dem Eingang. Rechts hinaufgehen, auf dem Podest umkehren und links weitergehen. Im ersten Stock den Weg für die zweite Etage wiederholen.

| Ebene und Grundriss | Räume | Sitzplätze |
| --- | --- | ---: |
| [EG · 0 m](polizei/schnitt_stadt.png) | [Empfang](polizei/empfang.png) und Beratung mit 6 Plätzen, **01** [Verhörzimmer](polizei/gespraech.png) mit 4, **02** [Dienstzimmer](polizei/schreibtisch.png) mit 2, **03** Gewahrsam mit 3 | 15 |
| [1. OG · 3,84 m](polizei/schnitt_personal.png) | **11** [Umkleide](polizei/umkleide.png) mit 15 Spinden und 4 Bankplätzen, **12** [Waffenausgabe](polizei/ausgabe.png), **13** [zwei Einzel-WCs](polizei/wc.png), **14** [Kaffeeküche](polizei/kaffeekueche.png) mit 4 Stühlen | 10 |
| [2. OG · 7,68 m](polizei/schnitt_leitung.png) | **21** [Besprechung](polizei/dienstbesprechung.png) mit 7 Stühlen pro Längsseite und einem am Kopfende, **22** [Leitungsbüro](polizei/sprechstunde.png) mit Drehstuhl und Besucherplatz | 17 |

![Besprechung mit 15 verbundenen Spielfiguren](polizei/dienstbesprechung.png)

Die Stadtwache hat **42 nutzbare Sitzplätze**, die Landwache fünf und der Mini-Posten drei. Bei voller Serverbelegung saßen **15 Spieler am [Besprechungstisch](polizei/konferenzblick.png)** und der sechzehnte im [Leitungsbüro](polizei/leitungsbuero.png).

Zum Umziehen mit **I** die [Garderobe](../README.md#deine-figur-gestalten) öffnen, eigene Stücke wählen und mit **Eingabe** speichern. Spinde und Waffenausgabe sind Kulisse.

Der lokale Sprachchat bleibt auf der jeweiligen Etage oder Treppe. Räume derselben Etage sind nicht schallisoliert. Mit **E** setzt du dich auf eines der beiden WCs und stehst wieder auf. Dabei bleiben der Sprachchat und die eingestellte Reichweite unverändert. Telefonate bleiben davon unabhängig.

## Direkter Weg zu den drei Zellen

Vom Vorplatz rechts dem Wegweiser **Gewahrsam** und dem Pflaster bis zum [überdachten Seiteneingang](polizei/aussentuer.png) folgen. Er führt [direkt in den Gang](polizei/aussenzugang.png). Der [innere Zugang](polizei/zugang.png) zwischen den Schreibtischen im Dienstzimmer bleibt erhalten.

![Drei Einzelzellen mit gemeinsamem Gang und äußerem Zugang rechts](polizei/schnitt_trakt.png)

* Für **E** mittig bis auf rund einen Meter an die Tür treten. Die Außentür, die [drei Gittertüren](polizei/zellentrakt.png) und beide WC-Türen starten geschlossen und lassen sich von beiden Seiten bedienen. Sie schließen nur bei freiem Durchgang.
* Jede Zelle hat ein Oberlicht, ein Fliesenbild, eine [Pritsche mit Sitzplatz](polizei/pritsche.png) und einen Sanitärbereich mit Sichtschutz. Der Spieltest zeigt den [Blick vom Gang](polizei/zellenblick.png) und die [Sitzperspektive im Verhörzimmer](polizei/sitzblick.png).

Die Demo hat keine Schlüssel, Haftzeiten oder Rollenrechte. Die Waffenausgabe dient dem Rollenspiel am Schalter und gibt nichts aus. [Waffen zum Mitnehmen](waffen.md) verkauft der Ausrüster Thornvane auf Klint. In der Stadtwache können eingetragene Mitglieder im ersten Obergeschoss ihre [Dienstkleidung](dienst.md) wechseln. Die übrigen Geräte und Schränke sind Requisiten.

## Als Bausatz verwenden

[polizei.lua](../games/linden/placements/polizei.lua) erhält den Objektbestand, die Variante und die Mitte der vorderen Wand am Boden. Das Beispiel lässt sich in eine eigene Platzierungsfunktion übernehmen.

```lua
local polizei = require("games.linden.placements.polizei")

return function(objects, x, z, yaw)
    return polizei(objects, "stadt", {x = x, z = z, yaw = yaw or 0})
end
```

Bei `yaw = 0` liegt der Vorplatz auf +Z, bei 90° auf +X. Eine ebene Fläche mit 4,1 m Platz vor der Fassade wählen. Maße ab Drehpunkt inklusive Dachüberstand, Anbau und Seitenweg.

| Variante | Links / rechts | Hinten | Haupteingang B × H | Türmitte X |
| --- | ---: | ---: | ---: | ---: |
| `stadt` | 8,3 / 10,4 m | 18,1 m | 2,38 × 2,60 m | 0 m |
| `land` | 6 / 6 m | 9 m | 2,08 × 2,45 m | −1,45 m |
| `posten` | 4 / 4 m | 6,2 m | 1,86 × 2,43 m | −1,38 m |

[Gewahrsam](../games/linden/placements/polizei/gewahrsam.lua), [Personaletage](../games/linden/placements/polizei/personal.lua) und [Leitungsetage](../games/linden/placements/polizei/leitung.lua) sind eigene Lua-Gruppen. Die Außentür liegt lokal bei `x = 8.165, z = -12.50`. Die Öffnung misst 1,60 × 2,38 m. Die Zellen stehen im Raster von 3,32 m.

**Lindenholm und Demo** nutzen dieselbe [Etagenlogik](../games/linden/levels.lua). Die sichtbaren Stufen haben eine kontinuierliche Steigung. Die Sitzflächen jeder Etage sind getrennt indiziert. Für bedienbare Türen einmal vor der ersten Platzierung `Doors.enable(objects, layout.extent)` aufrufen. Auf [Lindenholm](../games/linden/placements/venues.lua) ist das eingerichtet. [tueren.lua](../games/linden/placements/polizei/tueren.lua) registriert die Schiebetüren mit ihrer Höhe, dem Geschoss und dem Verschiebeweg. Die Aktion `use` und die Türsynchronisierung der Insel übernehmen den Rest. Server und Client brauchen dieselbe Platzierungsreihenfolge.

Vor einzelnen Sitzmöbeln [moebel.lua](../games/linden/placements/polizei/moebel.lua) mit `require("games.linden.placements.polizei.moebel").register(objects)` registrieren. Ganze Wachen erledigen das selbst. Sitzmöbel im Maßstab 1 lassen. Bettzeug steht auf 0,47 m, Tischzubehör auf 0,761 m, Schalterzubehör auf 1,04 m.

## Quellen und Nachprüfung

[recipes.py](../examples/polizei/recipes.py) listet 83 Greenware-Rezepte. Die stabile ID ist `polizei_` plus Funktionsname. [build.py](../examples/polizei/build.py) erzeugt je eine Quell-GLB in `build/polizei/source/` und verwendet den [Projektimporter](bauen.md). Jedes Verzeichnis `assets/objects/<id>/` enthält `model.glb` mit drei Detailstufen und eingebetteten Basistexturen sowie `manifest.lua` mit separaten Kollisionsboxen. Kleine Deko blockiert keine Spieler.

```sh
./build/roleplaycity test station
./build/roleplaycity check3d station
luajit tests/polizei.lua
python3 examples/polizei/render.py
blender -b --factory-startup --python-exit-code 1 -P examples/polizei/studio.py
```

[test station](../tests/station.lua) läuft auf der normalen Insel. Der Test prüft Ankunft, beide Treppen, Sitzplätze, Regenschutz und die Trennung von Interaktionen zwischen Etagen. `check3d station` startet dafür einen lokalen Testserver mit synthetischer Sprache und speichert fünf Spielansichten unter `build/stadtwache-*.png`. Nach dem Weg mit zwei Clients besetzt der Test mit 16 Verbindungen den Besprechungstisch und das Büro.

Der [Lua-Test](../tests/polizei.lua) prüft vier Drehungen, zwei Kopien, Eingänge, Kollision, Treppen, 50 Innenplätze und den Außenweg. Auf beiden WCs prüft er Flüstern, Sprechen und Rufen. Im [Spieltest](../tests/polizei_pair.lua) tauschen zwei lokale Clients vor, während und nach dem Sitzen synthetische Sprachpakete in beide Richtungen aus. Der Spieltest prüft außerdem Türen, Kamera, Detailstufen und die [volle Besprechung](../tests/polizei_briefing.lua). Er braucht den gebauten Client, lokales UDP, Symlinks und eine Grafiksitzung. Spiel und Blender 4.5 mit LuaJIT im Suchpfad schreiben nach `build/polizei/screens/`.

Für Modelländerungen in einer Python-3.12-Umgebung ausführen.

```sh
python3 -m pip install -r examples/polizei/requirements.txt
python3 tests/polizei_assets.py
python3 examples/polizei/build.py polizei_leitungsetage
```

Der [Asset-Test](../tests/polizei_assets.py) vergleicht Geometrie, Materialien und Manifeste. Ohne ID erneuert der letzte Befehl alle Modelle. Mit `--output build/polizei/probe` bleiben die ausgelieferten Dateien unverändert. Die Schilder nutzen eine lokale Schrift, bevorzugt DIN Alternate Bold. Das Schriftbild kann beim Neubau abweichen.

## Klint City Police Department

In Gilt Terrace führt eine breite Freitreppe in die KCPD-Zentrale. Die umzäunte Zufahrt rechts führt direkt zum Gewahrsam. Über die Rampe erreichst du die Tiefgarage mit dem Auto. Alle Bereiche sind zum Testen auch für Bürger zugänglich.

Im Aufzug öffnest du mit **E** die Etagenwahl. Wähle mit den Pfeiltasten und bestätige mit **Enter** oder klicke auf die Etage. Alternativ verbindet das Treppenhaus alle Ebenen. Beide Zugänge zur Tiefgarage lassen sich zum Testen von beiden Seiten mit **F** auf- und abschließen. Ein belegter Durchgang bleibt offen.

| Etage | Ziele |
| --- | --- |
| R | Dach mit Hubschrauberlandeplatz |
| 4 | Chief of Police, Deputy Chief und Dachterrasse |
| 3 | Forensik, Fotolabor, Asservatenkammer, Briefing, Einsatzplanung und WCs |
| 2 | Abteilungsleitungen, Besprechung, Aufenthaltsraum und umlaufende Terrasse |
| 1 | Großraumbüro, Aufenthaltsraum mit Küche, Waffenkammer, Spinde, Fitness und Boxen sowie zwei Unisex-Bereiche mit je einer WC- und Duschkabine |
| G | Empfang, Bürger-WCs, Presse, Aussagen, Verhöre mit Zuhörräumen, Gewahrsam mit zwei Anwaltszimmern und Anlieferung |
| B | Tiefgarage und Schießbahn |

### Gegensprechanlage am Verhörzimmer

Neben jedem der beiden Verhörzimmer liegt ein Beobachtungsraum mit einem Pult an der Spiegelscheibe. Von beiden Stühlen und im Stehen am Pult bedienst du die Anlage:

| Taste | Wirkung |
| --- | --- |
| **F** | Mithören an oder aus. Der Wandlautsprecher spielt das Gespräch aus dem Verhörzimmer, für alle im Raum. |
| **Umschalt+F** | Sprechen an oder aus. Wer am Pult normal spricht oder ruft, ist im Verhörzimmer über den Lautsprecher zu hören. |

Beides ist anfangs aus. Ein grünes Lämpchen am jeweiligen Lautsprecher zeigt, dass er läuft, auch im Verhörzimmer. Flüstern übertragen die Mikrofone nicht, ebenso wenig Stimmen aus dem hinteren Teil des Beobachtungsraums. Ist niemand mehr am Pult, schaltet sich das Sprechen ab. Bei offener Tür hört man die Lautsprecher auf dem Flur. Bedienen darf die Anlage, wer im Raum steht. Der Code liegt in [loudspeaker.lua](../games/linden/klint/kcpd/lobby/loudspeaker.lua).

Die [Klint-Varianten](../examples/polizei/kcpd.py) verwenden eigene Drucke und Wappen. Ihre IDs sind
`kcpd_mat`, `kcpd_clock`, `kcpd_counter`, `kcpd_safe`, `kcpd_board`, `kcpd_chief`, `kcpd_map`, `kcpd_notices`, `kcpd_radio`, `kcpd_laptop`, `kcpd_files`, `kcpd_report`, `kcpd_mirror` und `kcpd_watch`.
Der Neubau braucht zusätzlich LuaJIT für die Lagekarte. Die Modelle auf Lindenholm bleiben dabei unverändert.

```sh
python3 examples/polizei/build.py --kcpd
./build/local/roleplaycity test klint
./build/local/roleplaycity check3d klint build/klint-transit kfront,kmat,kmap,kchiefdesk,krange,kgarage,kterrace,kroof
```
