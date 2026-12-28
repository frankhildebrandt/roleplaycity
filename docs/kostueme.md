# Kostüme für Lindenholm

Alle 18 Schnitte passen beiden erwachsenen Grundkörpern. Kombiniere die
[16 Stofffarben und 64 Muster](stoffe.md). Das zweite Stoffteil bleibt einfarbig.
Ist seine Farbe dem Hauptstoff zu ähnlich, wechselt es zur zweiten Akzentfarbe des
Schnitts. So bleiben etwa die Rauten des Harlekins auch auf dunklem Grund sichtbar.

| ID | Kostüm | Erkennungsmerkmale |
| --- | --- | --- |
| 1 | Kein Kostüm | Die übrige Kleidung wird wieder sichtbar |
| 2 | Matrosenanzug | Kurze Ärmel, gebundenes Halstuch, eckiger Rückenkragen und weite Hosenbeine |
| 3 | Freibeuter | Schnürweste, bauschige Ärmel und seitlich gebundene Schärpe |
| 4 | Harlekin | Versetzte Farbfelder, aufgesetzte Rauten und gefaltete Halskrause |
| 5 | Kürbisfest | Runde Kürbisschale mit Laternenlächeln und Blattkragen |
| 6 | Uhrwerk | Gekreuzte Hosenträger, Zahnräder und Zifferblatt mit Zeigern |
| 7 | Fjordfest | Nordischer Strickstern, Schulterpasse und spitz zulaufende Tunika |
| 8 | Rabenfrack | Aufgestellter Kragen, dreistufiges Spitzenjabot und geteilte Schöße |
| 9 | Waldgeist | Ärmellose Blatttunika, gezackter Saum und aufgenähte Ranke |
| 10 | Korallenriff | Schräger Ausschnitt, Muschelfächer, Perlen und Wadenflossen |
| 11 | Sternwarte | Mondsichel, Sternenbesatz und vorn offener Überrock |
| 12 | Eulenball | Augenmaske mit Schnabel, Federkragen und gewellter Spitzensaum |
| 13 | Blütentanz | Zwölfteilige Brustblüte, Puffärmel und ausgestellter Blütenrock |
| 14 | Nordlicht | Asymmetrische Stoffwellen und ein Fächer aus Eiskristallen |
| 15 | Nachtfalter | Vier gerundete Flügel mit Augenflecken und feinen Rippen |
| 16 | Drachenflug | Schuppenbrust, gezackter Hüftsaum und gespannte Drachenflügel |
| 17 | Bär | Runde Plüschohren, helle Schnauze, Baucheinsatz, Schal, Tatzen und Stummelschwanz |
| 18 | Giraffe | Langer gefleckter Hals, zwei Hörnchen, kleine Mähne, Hufe und Quastenschwanz |
| 19 | Pailletten-Einhorn | Spiralhorn, Sternwangen, schillernde Hufe, Regenbogenmähne und fünfteiliger Schweif |

Beim Einhorn sitzen die Pailletten in versetzten Reihen auf dem ganzen Anzug,
dem Tierkopf samt Ohren, am Hals und auf den goldenen Hufen. Der Verlauf reicht
von Korallrot über Gold und Türkis bis Rosa. Die Stofffarbe und der Druck
scheinen zwischen den Plättchen durch. Pflaume betont den Glanz, auf Elfenbein
wirken die Farben pastellig.

## Zusammenspiel mit der Garderobe

[Costumes.fit](../games/linden/character/costumes.lua) erhält dieselben Argumente
wie `Dresses.fit`. `look.costume` bestimmt den Schnitt, `costumeColor` die Farbe und
`costumePrint` den Druck. Ein Kostüm ersetzt Oberteil, Hose,
Kleid, Jacke und Unterwäsche, solange es getragen wird.
Bademode, Dienstkleidung und die Vorschau im Tätowierstudio haben Vorrang.

Jeder Schnitt hat eine geschlossene, blickdichte Hose, auch unter einem Rock.
Die Stoffteile verwenden Material 15. Die zweite UV-Koordinate trennt Druck,
Band, Naht, Spitze, Perlmutt und Pailletten. Beim Paillettenwert 5 stellt die
zweite Komponente den Farbverlauf ein. Das Licht reagiert auf die Blickrichtung.

Bei den Schnitten 2 bis 16 nutzen Hals, Arme und Beine die vorhandene
Hauttextur mit den ursprünglichen UV-Inseln für Tätowierungen. Die sichtbaren
Beine gehen als Rückgabewert an `Stockings.fit`. Fußteile schließen mit
`tucked = 0` an. Handschuhe und Schuhe bleiben separat wählbar.

Beim Eulenball folgt die Maske dem Kopfgelenk. `Costumes.masked(look)` signalisiert
der Garderobe und dem Zubehör, Brille und Gesichtsmaske vorübergehend auszublenden.
Die gespeicherte Auswahl bleibt erhalten.

Bei den Nummern 17 bis 19 meldet `Costumes.mascot(look)` ein vollständiges
Tierkostüm. Die Garderobe zeigt nur dessen geschlossene Teile. Die gewählte
Frisur, Brille, Maske, Schmuck, Handschuhe, Strümpfe und Schuhe kehren beim
Ausziehen zurück. Der Kopf folgt dem Kopfgelenk, der Schwanz bewegt sich mit
dem Becken. An einer Sitzlehne können sich Schwanz oder Flügel mit der Lehne
überschneiden.

## Modelle erzeugen und prüfen

Der [Generator](../scripts/characters/costumes/build.py) verwendet die lokal
eingerichteten [CC0-Grunddaten](../assets/characters/README.md), NumPy sowie
die Schnitt- und Nahtfunktionen der Kleider und Unterwäsche. Die Motive entstehen
aus eigenen Schnittmustern. Der erste Befehl erzeugt nur die beiden Dateien
`assets/characters/costumes-{male,female}.glb`. Mit `--output` lässt sich ein
separates Ziel angeben.

```sh
build/characters/venv/bin/python -B scripts/characters/costumes/build.py
build/characters/venv/bin/python -B tests/costumes_fit.py
luajit tests/costumes.lua
./build-public/roleplaycity check3d costumes
```

Der [Geometrietest](../tests/costumes_fit.py) prüft 2.268 Passformen aus zwei
Grundkörpern, 18 Schnitten, neun Staturen und sieben Muskelstufen. Er kontrolliert
Nähte, Formgewichte, Druckmasken, Augenöffnungen, die geschlossene Hülle der
Tieranzüge und die Deckung im Stehen und Sitzen.
Der [Lua-Test](../tests/costumes.lua) prüft 36.864 Kombinationen aus Grundkörper,
Schnitt, Farbe und Druck samt Speichern und Laden. Der
[Grafiktest](../tests/costumes_graphics.lua) wechselt zwischen Kostümen und
erzeugt in einem verdeckten Fenster 25 Bildtafeln unter `build/costumes-*.png`.
`costumes-animals.png` zeigt alle drei Tiere auf beiden Grundkörpern.
`costumes-unicorn.png` zeigt die Pailletten im Detail.
