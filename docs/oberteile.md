# Oberteile

Beide erwachsenen Grundkörper haben dieselben 25 Schnitte. Neben 16 Farben und 64 Mustern
kannst du einen [Aufdruck](stoffe.md) auswählen. Nummer 1 lässt das klassische Shirt sichtbar.
Ein offenes Sakko sitzt als [eigene Schicht](schichten.md) darüber.

| Nr. | Schnitt | Erkennbares Detail | Stoffvorschlag |
| --- | --- | --- | --- |
| 2 | Schnürkorsage | Herzlinie, 14 Ösen und gekreuzte Bänder über geschlossenem Stoff | Bordeaux, Uni |
| 3 | Miederkorsage | Eckiger Ausschnitt, Träger und sieben Knöpfe | Tanne, Blütenranken |
| 4 | Goth-Korsage | Hohe Schulterpartie, sternförmige Brosche und vorn spitz zulaufende Borte | Schwarz, Spinnennetz |
| 5 | Matrosen-Crop | Gefalteter V-Kragen mit zwei Bindebändern | Marine, Ringel |
| 6 | Wickel-Crop | Überlappende Vorderbahn, seitliche Schließe und Dreiviertelärmel | Petrol, Tupfen |
| 7 | One-Shoulder-Crop | Einseitiger Träger mit Fächerbändern und schrägem Saum | Pflaume, Fledermäuse |
| 8 | Bandeau | Trägerloses Band mit geraffter Mitte und Ringschließe | Mohnrot, Spitze |
| 9 | Loop-Top | Geschlossene Nackenschlaufe und zwei lose Bögen auf der Vorderseite | Kornblume, Mondphasen |
| 10 | Muskelshirt | Weite Armlöcher, geschwungener Saum und kleines Segel | Schiefer, Fischgrat |
| 11 | Racerback | Schmaler Rückensteg, Brustwinkel und Ring am Ausschnitt | Ocker, Sportstreifen |
| 12 | Fischerhemd | Kurzer Stehkragen, Knopfleiste und Segeltasche | Marine, Nadelstreifen |
| 13 | Kapuzenweste | Gefaltete Kapuze, Zugbänder und Kängurutasche | Petrol, Schottenkaro |
| 14 | Puffärmelbluse | Ausgestellte Ärmel, Spitzenbesatz und Schleife | Altrosa, Wiesenblumen |
| 15 | Schößchentop | Taillenband mit Rosette und zwölf ausgestellten Falten | Bordeaux, Vichykaro |
| 16 | Glockenärmel | Rollkragen, schräge Knopfreihe und weite Spitzenmanschetten | Schwarz, Spitzbögen |
| 17 | Trikot | Raglanstreifen, Segelwappen und aufgesetzte Rückennummer 17 | Mohnrot, Kreidestreifen |
| 18 | Laufshirt | Kurze Ärmel, seitliche Strickeinsätze, Doppelpaspel und kurzer Reißverschluss | Eisblau, Fischgrat |
| 19 | Trainingsjacke | Hoher Kragen, durchgehender Reißverschluss und zwei schräge Taschen | Tanne, Sportstreifen |
| 20 | V-Ausschnitt-Shirt | Flaches V mit doppelter Einfassung und kurzen Ärmeln | Marine, Ringel |
| 21 | U-Ausschnitt-Shirt | Tiefer, breiter Rundbogen mit drei Knöpfen und Ärmeln bis vor den Ellenbogen | Petrol, Tupfen |
| 22 | Herzausschnitt-Top | Spitzenkante, ausgestellte kurze Ärmel und zwei Faltenpaare an der Blütenbrosche | Bordeaux, Spitze |
| 23 | Wickelbluse | Überlappende Vorderbahn, seitliche Schleife und weite Ärmel mit schmalen Bündchen | Tanne, Blütenranken |
| 24 | Offenes Hemd | Bis zur Brust geöffneter Spitzkragen, Knopfleiste, Brusttasche und gerundeter Saum | Eisblau, Nadelstreifen |
| 25 | Reversbluse | Gekerbtes Revers, zwei Knopfreihen und seitlich versetzte Vordernaht | Pflaume, Fischgrat |
| 26 | Arbeitsshirt | Brusttasche und eigenständiger Schnitt ohne Latz | Marine, Uni |

## Vorbilder für die Ausschnitte

Die sechs hüftlangen Schnitte reichen vom dezenten V bis zum weiten Herzausschnitt.
Für die Proportionen und Details dienten öffentliche Produktseiten und ihre Bildbeschreibungen
als Orientierung. Schnittlinien, Stoffbahnen und Beschläge entstehen im eigenen Generator.
Produktbilder und fremde Schnittmuster sind nicht Bestandteil der Modelle.

- Die Shirts orientieren sich am [kurzärmeligen V-Shirt](https://www.uniqlo.com/au/en/products/E467044-000/00)
  und am [U-Shirt mit längeren Ärmeln](https://www.uniqlo.com/jp/ja/products/E414444-000/00) von UNIQLO.
- Der doppelte Bogen greift die Form des [Herzausschnitts bei bonprix](https://www.bonprix.de/produkt/top-mit-herzfoermigem-ausschnitt-taupe-929931/) auf.
- Bei der [Wickelbluse](https://www.seidensticker.com/de/de/wickelbluse-uni-weiss-456-2650)
  und der [Hemdbluse](https://www.seidensticker.com/de/de/klassische-bluse-uni-hellblau-102-3348)
  von Seidensticker standen die überlappende Vorderbahn und die Kragenform im Vordergrund.
- Die Kerbe zwischen Kragen und Revers orientiert sich an einer [Bluse von Mango](https://shop.mango.com/pe/es/p/mujer/camisas-y-blusas/camisas/camisa-satinada-manga-corta/67007129/88/00).

## Einbindung

[`Tops.fit(look, add, parts, targets, animated, lowerSkin)`](../games/linden/character/tops.lua) liest
`look.top`, `look.topColor` und `look.topPrint`. Bei Nummer 1 oder unbekanntem Schnitt fügt der Aufruf
nichts hinzu. Bei 2 bis 26 ersetzt das Oberteil das klassische Shirt. Wäsche und Unterhemd bleiben darunter erhalten.
Die Garderobe entscheidet, ob ein Kleid, Kostüm, eine geschlossene Jacke oder Dienstkleidung Vorrang hat.
Die Trainingsjacke auf Platz 19 ist ein eigener Oberteilschnitt.

Pro Schnitt lädt die Garderobe `topN` mit Stoffoberfläche 15 und `topTrimN` mit Hautoberfläche 1.
Letztere enthält Hals, freie Arme und Bauch bis unter den Bund. `lowerSkin()` liefert die passende
Hautkarte samt Tätowierungen. Ergänzte Flächen des Anpassungsmodells nutzen unbemalte Hautfarbproben.
Hosen, Unterwäsche und Beine bleiben separat. Beim bisherigen Outfit ist dafür die einzelne Hose
`trousersN` vorgesehen. Ein kompletter Anzug würde das gewählte Oberteil verdecken.

Bei den Schnitten 2 bis 9, 11, 14 und 16 liegt der Bauch über dem Hosenbund frei.
Hier wählt `Underwear.waist(look)` die passende Form für die ursprünglichen Hosen.
Die Nummern 2, 4, 5 und 6 teilen sich `waistDenim`. Für 1, 3 und 7 gelten
`waistJeans`, `waistSuit` und `waistWork`. Die ursprünglichen Shorts auf Platz 8 haben
mit `waistShorts` einen tieferen Bund. Die Form ergänzt den Namen der Hautfläche,
etwa `topTrim8_waistDenim`. Bei separat gewählter Beinkleidung oder Unterwäsche bleibt
es bei `topTrim8`. Damit kommen pro Oberteil weiterhin nur zwei Teile zum Einsatz.
`Torso.key` berücksichtigt die Hautfläche und die Einstellungen für beide Körperseiten.

## Herstellung und Prüfung

Die Schnitte und Verzierungen entstehen im [Generator](../scripts/characters/tops/build.py).
Grundkörper, Anpassungsmodell, Gewichte und 56 Gelenke stammen aus den lokalen
[CC0-Quelldaten der Spielfiguren](../assets/characters/README.md). Der Generator nutzt die gemeinsamen
Schnittwerkzeuge für Unterwäsche und Kleider. Er schreibt `tops-male.glb` und `tops-female.glb`
nach `assets/characters/`. Mit `--output` lässt sich ein anderes Ziel wählen.

`TEXCOORD_0` enthält Umfang und Höhe. Für den Druck nutzt der gemeinsame Stoffshader die Ruhepose.
`TEXCOORD_1.x` trennt Grundstoff (0), Kontrastband (1), Naht (2), Spitze (3) und Beschläge (4).
`TEXCOORD_1.y` verläuft bei Spitze von der freien Kante bis zur Naht. Auch unter den Schnürungen und
an den Strickeinsätzen bleibt der Stoff geschlossen. Alle Materialien sind blickdicht.

```sh
build/characters/venv/bin/python -B scripts/characters/tops/build.py
luajit tests/tops.lua
build/characters/venv/bin/python -B tests/tops_fit.py
./build-public/roleplaycity check3d tops
```

Der Lua-Test wechselt Farbe und Druck bei jedem Schnitt und jeder Statur. Er prüft auch den Wechsel
von Denim zu anderen Hosen und zurück bei asymmetrischem Oberkörper. Der Geometrietest liest
die fertigen GLBs und prüft 63 Körperformen pro Grundkörper, die Anschlüsse an Hals und Händen,
die Dreiecksrichtung und geschlossene Querschnitte an Brust und Taille. Bei allen 55 Kombinationen
aus kurzem Oberteil und Bundform misst er den seitlichen Übergang und den Abstand zu den
Hosentaschen. Bei 20 bis 25 prüft er
zusätzlich Breite und Tiefe der Ausschnitte sowie die Stoffabdeckung bis zur Hüfte.

Der versteckte Grafiktest schreibt je Grundkörper sechs Übersichtstafeln nach `build/tops-*.png`.
Die 24 Schnitte laufen von links nach rechts in vier Reihen, beginnend mit der Schnürkorsage.
Die Nahaufnahmen `build/tops-ausschnitte-1.png` und `build/tops-ausschnitte-2.png` zeigen oben
die Nummern 20 bis 22 und darunter 23 bis 25 in einfarbigem Stoff.
Die beiden Tafeln `build/tops-bund-1.png` und `build/tops-bund-2.png` zeigen das Bandeau
mit der bisherigen Jeans bei schmalem Körperbau im Stand, beim Winken, Laufen und Sitzen.
