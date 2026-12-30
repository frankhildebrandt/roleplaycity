# Kostüme für Lindenholm

Alle 23 Schnitte passen beiden erwachsenen Grundkörpern. Kombiniere die
[Stofffarben und Muster](stoffe.md). Das zweite Stoffteil bleibt einfarbig.
Ist seine Farbe dem Hauptstoff zu ähnlich, wechselt es zur zweiten Akzentfarbe des
Schnitts. Bei dunklen Stoffen, die beiden Farben ähneln, hebt sich Elfenbein ab.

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
| 20 | Deckwache · Bordoverall | Signalbänder und Reedereiwimpel am Rücken |
| 21 | Hubkolben · Werkoverall | Kurze Ärmel, Kniebesätze und Maulschlüssel |
| 22 | Zimmerklar · Serviceoverall | Geschwungene Knopfleiste und gefaltetes Tuch |
| 23 | Logenplatz · Smokingoverall | Überlappendes Revers und weites Bein |
| 36 | Abendebbe · Zipoverall | Tief geöffneter Reißverschluss, Hemdkragen, Taillennaht und schräge Hüfttaschen |

Die Nummern 24 bis 35 stehen bei ihren Herstellern: [Faltensteg](betriebsmode-schnitte.md),
[Revier](reviermode-schnitte.md) und [Backbord](herrenbackbord.md). Zum Zipoverall gehört
die feine Kette `neck=21` mit einer Goldperle. Beides trägt die Vorlage **Abendebbe**.

Beim Einhorn sitzen die Pailletten in versetzten Reihen auf dem ganzen Anzug,
dem Tierkopf samt Ohren, am Hals und auf den goldenen Hufen. Der Verlauf reicht
von Korallrot über Gold und Türkis bis Rosa. Die Stofffarbe und der Druck
scheinen zwischen den Plättchen durch. Pflaume betont den Glanz, auf Elfenbein
wirken die Farben pastellig.

## Tierköpfe einzeln tragen

Unter **Kopf** teilen sich klassische Hüte, Caps und Tierköpfe einen Platz.
Wenn du vom Tierkopf zu einer Cap wechselst, bleibt der Anzug an.
Im Tattoostudio blendet der gleiche Platz die Kopfbedeckung vorübergehend aus.

Wähle **Ohne Tierkopf**, um den Bären-, Giraffen- oder Einhornanzug mit der
eigenen Frisur und Brille zu tragen. Tatzen oder Hufe und der Schwanz bleiben
am Anzug. Mit **Kein Kostüm** und einem der drei Tierköpfe trägst du ihn zur
Alltagskleidung. Du kannst auch den Kopf eines anderen Tiers aufsetzen, etwa
den Giraffenkopf zum Bärenanzug.

| `mascotHead` | Auswahl | Wirkung |
| --- | --- | --- |
| 1 | Automatisch | Zum Tieranzug gehört der passende Kopf. Sonst bleibt der eigene Kopf sichtbar. |
| 2 | Ohne Tierkopf | Der Tieranzug bleibt an, das Gesicht wird sichtbar. |
| 3 | Bär | Bärenkopf mit runden Ohren |
| 4 | Giraffe | Giraffenkopf mit geflecktem Hals und Mähne |
| 5 | Pailletten-Einhorn | Einhornkopf mit Spiralhorn und Regenbogenmähne |

Die Kopffarbe `mascotColor` steht anfangs auf **Automatisch** (1). Sie folgt
der Farbe des getragenen Tieranzugs. Ohne Tieranzug trägt der Bär Kastanie,
die Giraffe Ocker und das Einhorn Elfenbein. Die Werte 2 bis 129 entsprechen
den 128 Stofffarben in ihrer bisherigen Reihenfolge. Der Druck bleibt auf dem
Anzug. Gespeicherte Looks ohne die beiden Felder verwenden jeweils Automatisch.

## Zusammenspiel mit der Garderobe

[Costumes.fit](../games/linden/character/costumes.lua) erhält dieselben Argumente
wie `Dresses.fit`. `look.costume` bestimmt den Schnitt, `costumeColor` die Farbe und
`costumePrint` den Druck. Ein Kostüm ersetzt Oberteil, Hose,
Kleid, Jacke und Unterwäsche, solange es getragen wird.
Frühere vollständige Badeoutfits haben Vorrang vor dem gespeicherten Kostüm.
Dienstkleidung und die Vorschau im Tätowierstudio blenden auch Tierköpfe aus.

Jeder Schnitt hat eine blickdichte Hose, auch unter einem Rock.
Die Stoffteile verwenden Material 15. Die zweite UV-Koordinate trennt Druck,
Band, Naht, Spitze, Perlmutt und Pailletten. Beim Paillettenwert 5 stellt die
zweite Komponente den Farbverlauf ein. Das Licht reagiert auf die Blickrichtung.

Bei den Schnitten 2 bis 16 nutzen Hals, Arme und Beine die vorhandene
Hauttextur mit den ursprünglichen UV-Inseln für Tätowierungen. Die sichtbaren
Beine gehen als Rückgabewert an `Stockings.fit`. Fußteile schließen mit
`tucked = 0` an. Handschuhe und Schuhe bleiben separat wählbar.

Beim Matrosenanzug, bei Korallenriff und Nordlicht fallen die ausgestellten
Hosenbeine frei um die Waden. Bei Sternwarte umschließen die Glockenärmel
den Unterarm. Die [1,6 mm schmalen Umschläge](../scripts/characters/dresses/cuffs.py)
liegen innen am Stoff. Arme und Beine reichen über den sichtbaren Rand hinaus,
damit beim Beugen keine Lücke entsteht.

Die [Schöße und Überröcke](../scripts/characters/costumes/tails.py) der
Schnitte 7–9, 11–14 und 16 hängen vom Gürtel herab. Hauptstoff und Besatz
nutzen wie bei den Kleidern die Hüft- und Kniehöhe des jeweiligen Körpers
in der ersten UV-Koordinate. So kann beim Gehen das vordere Bein den Stoff
anheben, während er im Sitzen auf beiden Oberschenkeln aufliegt.
`Costumes.tails` koppelt die beiden Farben an dieselbe Absatzhöhe und
Saumbewegung. Die Hose darunter folgt weiterhin jedem Bein einzeln.

Die langen Overalls aus [Werksiel](rollenmode-werkstatt.md),
[Faltensteg](betriebsmode-schnitte.md), [Revier](reviermode-schnitte.md)
und [Backbord](herrenbackbord.md) haben offene Hosenbeine. Am Knöchel
folgt der 3 mm starke Umschlag den letzten 12 mm der jeweiligen Stoffbahn.
Die Weite über der Wade bestimmt, wie weit er beim Schritt nachgeben kann.
Das feste Arbeitsgewebe bewegt sich dabei halb so weit wie ein gleich
weit geschnittener dünner Stoff. Die Fußteile reichen mit `tucked = 1`
hinein. Die kurzen Schnitte 32 und 34 behalten eigene Beine für Strümpfe.

Beim Eulenball folgt die Maske dem Kopfgelenk. Ein Tierkopf verdeckt sie,
bis du ihn abnimmst. `Costumes.masked(look)` signalisiert bei beiden Varianten,
dass Brille und Gesichtsmaske vorübergehend ausgeblendet werden.

`Costumes.mascot(look)` erkennt den getragenen Tieranzug. `Costumes.head(look)`
liefert unabhängig davon die Kostümnummer des Tierkopfs (17 bis 19) oder `nil`.

| Sichtbar | Aufruf | Haut und Hals |
| --- | --- | --- |
| Tieranzug mit eigenem Gesicht | `Costumes.fit(…)` | `skinHead` mit der bisherigen Mimik. Der Einhornkragen klappt unter das Kinn. |
| Tierkopf über Kleidung | `Costumes.fitHead(look, add, targets)` | `skinHands` lässt die Hände frei. Der Stoffeinsatz schließt an die 42 Punkte der Halsnaht an. |
| Tieranzug mit Tierkopf | `Costumes.fitMascot(look, add)` | Die Kombination braucht keine Haut. Bei gleichem Tier und gleicher Farbe werden die ursprünglichen Gesamtmodelle verwendet. |

Die Garderobe behält die Auswahl für Haare, Schmuck, Handschuhe, Strümpfe
und Schuhe. Der Kopf folgt dem Kopfgelenk, der Schwanz bewegt sich mit dem
Becken. An einer Sitzlehne können sich Schwanz oder Flügel mit der Lehne
überschneiden.

## Modelle erzeugen und prüfen

Der [Generator](../scripts/characters/costumes/build.py) verwendet die lokal
eingerichteten [CC0-Grunddaten](../assets/characters/README.md), NumPy sowie
die Schnitt- und Nahtfunktionen der Kleider und Unterwäsche. Die Motive entstehen
aus eigenen Schnittmustern. Der [Kleidungsgenerator](../scripts/characters/garments.py)
ergänzt die beiden Grundmodelle um getrennte Indexlisten für Kopf und Hände.
Der Kostümgenerator schreibt `assets/characters/costumes-{male,female}.glb`.
Mit `--output` lässt sich für die Kostüme ein separates Ziel angeben.

Die ursprünglichen Modelle, ihre Namen und die Reihenfolge der Teile bleiben
erhalten. Zusätzliche Indexlisten verweisen auf die vorhandenen Punkte, Textur-
und Formdaten. Nur der Halsabschluss erhält eigene Geometrie. Die Form
`mascotSolo` passt den unteren Giraffenhals und den oberen Einhornkragen bei
getrennt getragenen Teilen an.

```sh
build/characters/venv/bin/python -B scripts/characters/garments.py
build/characters/venv/bin/python -B scripts/characters/costumes/build.py
build/characters/venv/bin/python -B scripts/characters/street/overall.py
build/characters/venv/bin/python -B tests/wardrobe_assets.py
build/characters/venv/bin/python -B tests/costumes_fit.py
build/characters/venv/bin/python -B tests/street_overall.py
LUA_PATH='./?.lua;./?/init.lua;;' luajit tests/costumes.lua
./build-public/roleplaycity check3d costumes
```

Der [Geometrietest](../tests/costumes_fit.py) prüft 2.268 Passformen aus zwei
Grundkörpern, 18 Schnitten, neun Staturen und sieben Muskelstufen. Er kontrolliert
Nähte, Formgewichte, Druckmasken, offene Säume, Augenöffnungen, die geschlossene
Hülle der Tieranzüge und die Deckung im Stehen und Sitzen.
Der [Halstest](../tests/costumes_heads.py) setzt die getrennten Dreiecke zu
den Originalen zusammen und prüft die Halsnaht bei sechs Kopfhaltungen und
neun Körperformen. Die [Lua-Tests](../tests/costumes.lua) kombinieren alle
Farben und Drucke mit beiden Grundkörpern und prüfen die
[Tierköpfe](../tests/mascots.lua) auch einzeln und über Kreuz.

Der [Grafiktest](../tests/costumes_graphics.lua) erzeugt in einem verdeckten
Fenster die bisherigen Bildtafeln unter `build/costumes-*.png` und acht weitere
[Ansichten](../tests/mascots_graphics.lua) unter `build/mascots-*.png`.
`mascots-open.png` zeigt die Tieranzüge mit freiem Gesicht,
`mascots-shirt.png` die Köpfe zum Hemd und `mascots-run.png` die laufenden
Figuren. `mascots-mix-1.png` und `mascots-mix-2.png` zeigen alle sechs
Kombinationen aus einem Anzug und dem Kopf eines anderen Tiers.
