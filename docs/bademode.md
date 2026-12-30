# Bademode aus Lindenholm

Beide Grundkörper haben 13 Badetops, 13 Badehosen und sechs Einteiler zur Wahl.
Du kannst die [Wäscheschichten](schichten.md) einzeln mit Oberteilen und Jacken tragen.
Jeder Schnitt hat 16 Farben und 64 Muster. Die Schnürungen, Borten und
Kontrastbahnen bleiben auch bei einem gemusterten Stoff erkennbar. Spitze liegt
auf blickdichtem Stoff. Die beiden Wellen mit der aufgehenden Sonne kehren
als Stickerei auf mehreren Teilen wieder.

## Schnitte der ursprünglichen Auswahl

Die Nummern bleiben in bestehenden Profilen gültig. Die Teile der Zweiteiler
lassen sich in der Galerie auch mit anderen Schnitten kombinieren.

| ID | Auswahl | Erkennbar an |
| --- | --- | --- |
| 1 | Keine Bademode | Die übrige Kleidung bleibt ausgewählt. |
| 2 | Badeanzug | Tief gerundeter Rücken und geschwungener Doppelstreifen |
| 3 | Sportbadeanzug | Hoher Ausschnitt, seitliche Bahnen und langes Bein |
| 4 | Asymmetrischer Badeanzug | Ein Träger, Schulterring und schräge Schärpe |
| 5 | Triangel-Bikini | V-Ausschnitt, Nackenband und zweifarbiger Slip |
| 6 | Bandeau-Bikini | Trägerloses Oberteil mit Ring und kurze Hose mit V-Streifen |
| 7 | Taillenbikini | Karree-Ausschnitt mit Spitze, hoher Bund und zwei Knopfreihen |
| 8 | Sportbikini | Breites Unterbrustband, Winkelstreifen und enges Hosenbein |
| 9 | Retro-Bikini | Schleife am Oberteil, hoher Bund und abgesetzte Beinabschlüsse |
| 10 | Tankini | Langes Top mit Wellenstickerei und getrenntem Slip |
| 11 | Badekleid | V-Ausschnitt, Taillenschleife und offener Faltenrock mit eigener Badehose |
| 12 | Badehose mit Top | Kurzes ärmelloses Top und klassische Badehose mit Seitenbahnen |
| 13 | Badeboxer mit Top | Kurzarmtop mit Reißverschluss und eckige Beinabschlüsse |
| 14 | Boardshorts mit Top | Weites Bein, Zugband, Gesäßtasche und ärmelloses Schwimmtop |
| 15 | Rashguard | Lange Raglanärmel, kurzer Reißverschluss und Shorts mit schrägem Streifen |
| 16 | Neopren-Shorty | Kurze Ärmel und Beine, Halsabschluss und langer Frontreißverschluss |
| 17 | Surfanzug | Rückenreißverschluss, Knieverstärkungen und lange Bündchen |
| 18 | Schnürbikini | Normaler Schnitt, vorn gekreuzte Schnüre durch acht Ösen und zwei Hüftschleifen |
| 19 | Triangel-Bikini · Knapp | Schmale Träger, tiefes V, hoher Beinausschnitt und seitliche Bindebänder |
| 20 | Bandeau-Bikini · Knapp | Schmales trägerloses Band mit Schleife und tiefem V-Bund |

Für die knappe Variante des Triangel-Bikinis wählst du heute das **Triangel-Top · Knapp**
und den **Bindeslip · Knapp** einzeln.
Die Bänder, Ösen und Schleifen sind modelliert und bewegen sich mit ihrem
Ansatzpunkt. Die Schnürung ist ein festes Detail des Schnitts.

## Orientierung an Bademode

Die Produktseiten und ihre Bildbeschreibungen dienten als Orientierung für
einzelne Details. Alle Schnitte, Applikationen und Farbflächen wurden für
Lindenholm entworfen. Die Dateien enthalten keine Herstellerbilder oder
fremden Schnittmuster.

- Die schmale Einfassung und der offene Rücken des
  [Speedo Endurance+ Thinstrap](https://speedo.com/products/womens-endurance-thinstrap-swimsuit-black-8135390001)
  zeigen eine mögliche Linienführung für den klassischen Badeanzug.
- Bei Seafolly veranschaulichen [Sea Dive](https://uk.seafolly.com/products/sea-dive-slide-tri-31298-861-black)
  die Nackenbindung, [Beach Bound](https://uk.seafolly.com/products/beach-bound-ring-front-bandeau-bikini-top-31283-072-black)
  den Ring im Bandeau und [Collective](https://us.seafolly.com/products/seafolly-collective-high-waisted-pant-40304-942-black)
  den hohen Taillenbund.
- Die Frontschnürung des [Lace Up Bikini Top](https://www.swimsuitsforall.com/products/lace-up-bikini-top/1044185.html)
  und die seitlichen Bänder von [Roxy What A Whirl](https://www.roxy.com/products/roxy-what-a-whirl-adjustable-tie-side-cheeky-bikini-bottom-blue-brown)
  waren die Bezugspunkte für die gebundenen Varianten.
- Bei den [Patagonia Hydropeak](https://www.patagonia.com/product/mens-hydropeak-boardshorts-21-inch/86480.html?cgid=mens-board-shorts)
  waren Zugband und Tasche interessant, beim [O’Neill Epic](https://us.oneill.com/products/wmn-epic-3-2mm-bz-full-blk-blk?variant=45798105546950)
  der Rückenverschluss und die Kniepartien.

## Einbindung

Die [Zuordnung](../games/linden/character/separates.lua) zerlegt ältere Zweiteiler
beim Umziehen in `swimTop` und `swimBottom`. Jede Hälfte hat eine eigene Farbe
und ein eigenes [Muster](stoffe.md). `Swimwear.half` verwendet dafür die
getrennten Stoff-, Borten- und Hautflächen aus `separates`.

Einteiler bleiben unter `swim` gespeichert. Die Nummern 21 bis 23 entsprechen
den Badeanzügen 2 bis 4, tragen darüber jedoch weitere Kleidung. `Swimwear.tuck`
passt den Übergang an die Hose an. Ohne Hose verwendet die [Garderobe](../games/linden/character/outfit.lua)
bei verdecktem Oberkörper die Fläche `swimLayerN`. Für unveränderte Altstände
lädt [Swimwear.fit](../games/linden/character/swimwear.lua) die ursprünglichen vier Teile.

- `swimN` und `swimEdgeN` verwenden Material 15 und denselben externen
  Stoffatlas. Der erste Teil trägt den Druck, der zweite eine einfarbige
  Einfassung in Elfenbein, Marine oder Eisblau.
- `swimTrimN` und `swimLegsN` teilen sich Hautfarbe und tätowierte Textur.
  Die Funktion gibt `swimLegsN` zurück. Die Garderobe ergänzt die gewählten
  Füße oder Schuhe und übergibt bei aktiven Strümpfen die Hautteile der Beine
  und Füße an `Stockings.fit`.
- Die Grenzen an Hals, Handgelenken und Knöcheln entsprechen der Grundfigur.
  Neue Hautflächen übernehmen die Koordinaten der benachbarten Haut.
  So bleiben Motive beim Wechsel zwischen Badeanzug und Bikini an ihrem Platz.
- Das Badekleid nutzt den [beweglichen Saum](kleider.md) der Kleider.
  Die einfarbige Badehose folgt den Beinen unabhängig vom Faltenrock.
- Bei 13–15 und den einzeln tragbaren Hosen 9–11 liegen die [offenen
  Beinabschlüsse](../scripts/characters/swimwear/hems.py) über der Haut.
  Die 2 mm dicken Umschläge und die Kontraststreifen bewegen sich mit
  dem Hauptstoff. Der schräge Saum von 15 hat innen einen breiteren Umschlag.

## Erzeugen und prüfen

Der [Generator](../scripts/characters/swimwear/build.py) nutzt die lokalen
CC0-Grunddaten und dieselben Werkzeuge wie Wäsche, Oberteile und Kleider.
Mit `--output` lässt sich ein separates Zielverzeichnis angeben.

```sh
build/characters/venv/bin/python -B scripts/characters/swimwear/build.py
luajit tests/swimwear.lua
build/characters/venv/bin/python -B tests/swimwear_fit.py
./build-gl/roleplaycity check3d swimwear
```

Der Lua-Test prüft die Farb- und Musterwahl sowie die Wiederverwendung der
Geometrie. Der Passformtest prüft je Schnitt und Grundform 63 Kombinationen
von Körperbau und Fitness, die Stoffabdeckung, die Gelenke und die Sitzpose.
Der Grafiktest öffnet selbst ein unsichtbares Fenster. Unter `build/` entstehen
fünf Standansichten mit den ersten IDs 2, 6, 10, 14 und 18 im Dateinamen
sowie Rückansichten und Proben beim Laufen, Winken und Sitzen. Der Test lädt
jede Frisur mit jedem Schnitt auf beiden Grundformen. Die sichtbaren Beispiele
verteilen sich über die vier Ansichten jeder Grundform.
