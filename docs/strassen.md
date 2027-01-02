# Straßen auf Lindenholm

Vom Lindenkai führen die beiden Überwege bei X = −24 und +24 direkt auf die Kanalbrücken. Am Alten Markt und auf einem Stück des Fischerwegs im Westhafen liegt Klinker zwischen den Rinnen. Die Altstadt hat Lindenreihen, der Kaiweg Erlen und die Seestraße Birken. Am Westbogen erkennt man die Zufahrten zum Baumarkt an hellen Platten und abgesenkten Bordsteinen.

## Wo Platz bleiben muss

Die [Straßenachsen](../games/linden/island/roads.lua) und die [Stellplätze](../games/linden/vehicles/parking.lua) bestimmen die Geometrie. X wächst nach Osten, Z nach Süden. Im [Straßenplan](../games/linden/island/streets/plan.lua) bezeichnet die Station den absoluten X- oder Z-Wert entlang der Straße. Die Seite +1 liegt südlich oder östlich der Achse. Eine Einfahrt enthält Seite, Station und halbe lichte Breite in Metern.

| Abschnitt | Unverbreiterte Fahrbahn | Besonderheit |
| --- | ---: | --- |
| Hauptstraße | 8,60 m | Je eine einseitige Aufweitung am Stadtring West und am Fährkai |
| Ortsstraße | 7,00 m | Am Kanal liegt der nördliche Bord 3,10 m von der Achse |
| Nebenstraße | 6,40 m | Gehwege nur auf ausgewählten geraden Ortsabschnitten |

Die [22 geschwungenen Ortsstraßen](../games/linden/island/streets/bends.lua) sind zwischen 5,2 und 6,4 m breit. Dort schließen kurze gepflasterte Wege die Häuserzeilen an. An den Kreuzungen der älteren Straßen läuft der Bord an den Einmündungen aus.

Ein Gehweg reicht im Regelprofil 1,92 m ab dem Fahrbahnrand. Die Rinne liegt 24 cm auf der Fahrbahnseite. Der Bord ist 11,5 cm hoch und sinkt an Durchgängen und Zufahrten über einen Meter auf 1,5 cm ab. Die Rückseite läuft zum Vorplatz aus. Engstellen am Kanal, am Restaurant und neben der Schneiderei haben eigene [Querschnitte](../games/linden/island/streets/sections.lua). Die [Baumreihen](../games/linden/island/streets/avenues.lua) stehen im Regelprofil 91 cm hinter dem Bord. Für zusätzliche Ausstattung bleiben die Gehwege, Querungen und Ankunftswege frei.

Beide [Verkehrsinseln](../games/linden/island/streets/refuges.lua) haben einen 3,90 m breiten Durchlass. Die Mitte der Querung liegt am Stadtring West bei X/Z = −108/−143 und am Fährkai bei 420/3500. Die Köpfe liegen 2,15 m östlich der Achse und sind 1,54 m breit. Die Ostseite weitet sich über 22 m vor und hinter der Querung um bis zu 2,25 m auf. Zwischen Insel und östlichem Bord bleiben 3,63 m. Mit Gehweg reicht der Straßenraum dort bis 8,93 m östlich der Achse. Die ursprüngliche Straßenmitte bleibt für die [Hauptstreckenfahrt](../tests/vehicle_route.lua) frei.

## Einbau und Laufebene

Der [Zellaufbau](../games/linden/island/streets/init.lua) stellt jeden Stamm und Inselkopf in alle berührten Kollisionszellen. Der Renderer baut jedes [Straßenstück](../games/linden/scenery/streets/init.lua) einmal pro geladener Zelle und Detailstufe auf. Nur Stämme und Inselköpfe bilden feste Hindernisse. Die Bordsteine bleiben überfahrbar.

Das [Höhenprofil](../games/linden/island/streets/surface.lua) folgt denselben Bögen und Dreiecken wie das sichtbare Pflaster. `Terrain.height` und `Terrain.sampler()` enthalten die Auflage für Füße, Räder und Regen. `Terrain.sampler(true)` liefert den Untergrund für den Aufbau der Geometrie. Für die wiederkehrenden Rad- und Kollisionsproben hält das Gelände höchstens 64 unveränderliche Rasterpunkte vor. Die Gehweghöhen werden separat aus einem räumlichen Index gelesen.

## Gehwegecken in Klint

An den Rasterkreuzungen fällt der Streifen hinter dem [Gehweg](../games/linden/klint/sidewalk.lua) von 15 cm auf 1,2 cm zur Hauswand ab. Die Streifen beider Straßen treffen sich an der Hausecke auf Gehrung. Steht dahinter bis zu 2 m zurück eine Wand, füllt ebenes Pflaster die Lücke. Die [Suche nach diesen Wänden](../games/linden/klint/flanks.lua) nutzt die Kollisionskörper der fertigen Kachel. Bild, Laufhöhe und Schrittklang lesen dieselben Streifen. `test klint_apron` prüft alle 228 Ecken, `check3d klint build/ecken cornerpress,cornerpress_night` zeichnet ein Beispiel.

## Fahrbahnen in Klint

Die Rasterstraßen tragen keine Texturkoordinaten. [avenue.glsl](../shaders/avenue.glsl) erkennt sie an der Farbe `Walk.asphalt` aus [sidewalk.lua](../games/linden/klint/sidewalk.lua) und berechnet ihren Querschnitt aus dem Straßenraster: helle Radspuren, Ölstreifen, Nähte und Risse mit und ohne Bitumen, Aufgrabungen, Reifenspuren vor der Haltelinie und Schmutz am Bord. Der Querschnitt beginnt an der Haltelinie. Die Kreuzung selbst bleibt eine ruhige Fläche mit höchstens einem eigenen Flicken, und jede Aufgrabung endet in ihrem Abschnitt. Brücken liegen im Raster über Stellen, an denen sich sonst Straßen kreuzen würden, und haben deshalb eine eigene Farbe. Wer die Farbe, das Raster oder [profile.lua](../games/linden/klint/lanes/profile.lua) ändert, passt beide Stellen an. Gekrümmte Straßen haben nur den grauen Belag ohne Querschnitt. Hochstraßen und Rampen folgen keinem Raster. Dort schreibt [asphalt.lua](../games/linden/klint/expressway/asphalt.lua) den Abstand zur Mitte in die Farbe der Ecken, und [highway.glsl](../shaders/highway.glsl) zeichnet daraus Radspuren, Naht und Randschmutz. Bei Nässe dunkelt der helle Belag nach.

Linien sind schmaler als ein Bildpunkt, sobald man einige Meter entfernt steht. Als eigene Flächen zerfallen sie dann in Striche. [line.lua](../games/linden/klint/lanes/line.lua) legt deshalb einen breiteren Streifen und schreibt den Abstand zur Linienmitte in die Farbe der Ecken. [road_paint.glsl](../shaders/road_paint.glsl) zeichnet daraus Linie und Straße daneben, in der Ferne wird die Linie blasser. Gelbe Linien bleiben länger sichtbar, damit man die Straßenmitte auch aus großer Höhe erkennt.

## Lokal prüfen

Aus dem Ressourcenverzeichnis mit dem passenden Pfad zum Programm ausführen.

```sh
./build-public/roleplaycity test streets
./build-public/roleplaycity test island
./build-public/roleplaycity test venues
./build-public/roleplaycity test vehicles
luajit tests/vehicle_route.lua
./build-public/roleplaycity check3d streets build/strassen
```

Der [Straßentest](../tests/streets.lua) geht mit allen zehn geparkten Wagen auf drei parallelen Bahnen über jede markierte Querung. Er prüft Bordhöhen, [Dreiecke und Grundstücksgrenzen](../tests/street_geometry.lua) sowie [Fahrten](../tests/street_drive.lua) in beiden Richtungen mit vier Zielgeschwindigkeiten. Die Fahrzeuge erhalten nur Lenk- und Gaseingaben.

Der [unsichtbare Bildtest](../tests/street_graphics.lua) rendert echte Inselzellen ohne Spielverbindung. Als letztes Argument wählt beispielsweise `insel`, `kreuzung`, `markt`, `abend` oder `oststrand` eine einzelne Ansicht. Die [Bildprüfung](../tests/street_images.lua) zählt die Streifen beider Fahrtrichtungen und sucht bei kleinen Kameraverschiebungen nach wiederholten Helligkeitssprüngen. Der Straßenbereich hat einen eigenen, engeren Grenzwert.
