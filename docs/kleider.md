# Kleider für Linden

Beide erwachsenen Grundkörper haben dieselben 23 Schnitte. Die gespeicherte
Nummer 1 bedeutet „Kein Kleid“. Die Reihenfolge im [Lua-Katalog](../games/linden/character/dresses.lua)
und die Nummern in der [Schnitttabelle](../scripts/characters/dresses/cuts.py)
gehören zusammen. Farbe und Stoffmuster sind unabhängig vom Schnitt wählbar.

Die Saumhöhe bezeichnet den Abstand vom Schuhboden in Prozent der Höhe des
Hüftgelenks. Das Gelenk liegt in der Grundgröße bei rund 98 cm für Körper 1
und 88 cm für Körper 2. Die Tabelle gibt die Grundlinie vor Falten und
schrägen Säumen an.

| Nr. | Schnitt | Saumhöhe | Ausführung |
| ---: | --- | ---: | --- |
| 2 | A-Linie | 52,5 % | Rundhals, kurze Ärmel, ausgestellter Rock und seitliche Taillenschleife |
| 3 | Etuikleid | 54,8 % | U-Boot-Ausschnitt, geschwungene Teilungsnähte und schmaler Rock |
| 4 | Wickelkleid | 40,2 % | Überkreuzte Blenden, seitliche Bindung und schräger Überschlag |
| 5 | Sommerträger | 45,5 % | Schmale Träger, kleine Schleife und Spitze am schwingenden Saum |
| 6 | Hemdblusenkleid | 53,4 % | Kragen, Brusttasche, durchgehende Knopfleiste und gerundete Seiten |
| 7 | Tennismini | 70,5 % | Ärmellos, 16 Falten und zwei eingelegte Saumstreifen |
| 8 | Stufenkleid | 21,8 % | Puffärmel und drei lange, gegeneinander versetzte Faltenstufen |
| 9 | Abendrobe | 16,5 % | Schmale Hüfte, tief angesetzte Weite, Brosche und Rückenknöpfe |
| 10 | Strickkleid | 38,3 % | Hoher Hals, lange Ärmel, Schulterknöpfe und breites Bündchen |
| 11 | Matrosenkleid | 61 % | V-Kragen mit Schleife, eckiger Rückenkragen und Doppelborte |
| 12 | Cocktailkleid | 63,1 % | Diagonaler Ausschnitt, drei schräg geführte Bänder und ungleicher Saum |
| 13 | Schürzenkleid | 51,1 % | Latz mit Trägerknöpfen und aufgesetzter Tasche |
| 14 | Kaftan | 25,1 % | Weite Ärmel, lange V-Blende und mehrteiliger Saum |
| 15 | Ballkleid | 13,8 % | Weiter Glockenrock, Rückenschleife und eine 68 mm breite Spitzenborte |
| 16 | Polokleid | 65,5 % | Kragen mit drei Knöpfen und seitlich angehobenem Sportrock |
| 17 | Gothic-Schnürkleid | 27,8 % | Hoher Hals, Ösen mit Kreuzschnürung, Glockenärmel und langer Spitzenrücken |
| 18 | Punk-Mini | 66,8 % | Ein Ärmel, schräger Reißverschluss, Nietengürtel und zwei Hüftketten |
| 19 | Trachtenkleid | 42,6 % | Zweifarbige Puffärmel, geschnürtes Mieder, Schürze und Schleife |
| 20 | Fächerrobe | 38,2 % | Gefalteter Schulterfächer, Brosche und diagonale Strahlen über einem asymmetrischen Rock |
| 21 | Herzrobe | 15,3 % | Herzbögen mit Trägern, Prinzessnähte, tiefe Taillenspitze und eingesetzte Stoffkeile |
| 22 | Karree-Mini | 64,8 % | Breites Karree, kurze Puffärmel, Gürtelschnalle, Taschenklappen und Rückenschleife |
| 23 | Raffkleid | 33,4 % | Weiches U, breite Träger, mittig geknöpfte Raffung und schräger Spitzensaum |
| 24 | Reverskleid | 48,3 % | Tiefes V mit gekerbtem Revers, zwei Knopfreihen und seitlich gerundeter Saum |

Für die Anprobe passen beispielsweise Schwarz mit Spitzbögen zum Schnürkleid,
Schottenkaro zum Punk-Mini, Tanne mit Vichykaro zur Tracht und einfarbiges
Mohnrot zur Fächerrobe. Die Namen stehen im [Stoffkatalog](../games/linden/character/fabrics.lua).

## Ausschnitte und Referenzen

Die Auswahl reicht vom geschlossenen Kragen über Boot, Rundhals und kurze
V-Form bis zu den vier offeneren Vorderteilen 21 bis 24. Ihre Konturen werden
in die Geometrie geschnitten und mit der sichtbaren Haut vernäht. Die
Schulterbreite steuert die Ausschnittweite. Rücken und Ärmel bleiben separat
formbar. Die Kleider sind blickdicht, auch am Futter und unter der Spitze.

Die Herzrobe erhält ihre endgültige Naht erst nach dem Formen der Bögen.
An den Trägern folgt die Stoffkante dem neuen Verlauf. Der Test in
[tests/dresses.py](../tests/dresses.py) prüft die Blickrichtung der
angrenzenden Dreiecke beider Stoff- und Hautkanten in allen 63 Kombinationen
aus Statur und Muskulatur je Körper. Am Raffkleid laufen die Stoffbänder
flach zur Knopfleiste und zur Seite aus.

Der Stoff folgt im Stand dem Körper. Die [Kontur](../scripts/characters/dresses/contour.py)
misst je Höhe die weiteste Stelle der darüberliegenden Hüften und Beine.
Nur was dichter als 9 mm daran liegt, rückt nach außen. Den Raum für den
Schritt schafft erst die [Bewegung](roecke.md#passform-und-bewegung). Ballröcke
stehen als Kreis, schmalere Schnitte bleiben vorn und hinten flacher.

Halsausschnitt und ärmellose Armausschnitte haben eine flache Einfassung,
die höchstens 3 mm aufträgt. Bündchen an Ärmeln behalten ihre Höhe.
Ösen und Schnüre liegen auf dem Stoff.

Jeder Rock ist unten offen. Die Kante schlägt
nur die letzten Millimeter nach innen um. Unter dem Rock liegen die Beine
und eine eigene blickdichte Shorts in der Grundfarbe des Kleids.

Als gestalterische Orientierung für die vier offenen Ausschnitte dienten
öffentliche Produktseiten und deren Bildbeschreibungen. Sämtliche Schnitte
und Verzierungen sind im Projekt konstruiert. Fotos, Musterdateien und
Schnittvorlagen der Hersteller sind in den Spieldaten nicht enthalten.

- [House of CB, Giselle](https://app.houseofcb.com/giselle-ivory-satin-strapless-bridal-gown) für die Herzlinie und die ausgestellten Godets.
- [Reformation, Evianna](https://www.thereformation.com/products/evianna-linen-dress/1312296.html) für Karree, kurze Puffärmel und Rückenbindung.
- [Reformation, Hendrix](https://www.thereformation.com/products/hendrix-silk-dress/1311442.html) für die weiche U-Linie und den fallenden Midirock.
- [Ralph Lauren, Pleated-Bodice Shirtdress](https://www.ralphlauren.com/women-clothing-dresses/pleated-bodice-shirtdress/100112689.html) für das gekerbte Revers und die Knopfleiste.

## Anschluss an die Garderobe

Die Garderobe ruft `Dresses.fit(look, add, parts, targets, animated, lowerSkin)`
nach der gemeinsamen Haut und vor Schuhen und Handschuhen auf. Bei aktivem
Kleid entfallen das Shirt, die Hose und die Standardbeine. Eine offene Jacke oder
ein Sakko lässt sich als [eigene Schicht](schichten.md) darüber tragen.
Der Aufrufer wählt für Dienstkleidung und Sportvorschauen den jeweiligen
anderen Pfad. Die Kleiderbibliothek lädt pro Grundkörper bei der ersten
Nutzung ein GLB und verwendet angepasste Meshes für neue Farben erneut.
Beim Wechsel von Statur oder Oberkörperform wählt `Torso.key` für Stoff
und Haut die zur neuen Form gehörenden Meshes. Das gilt auch für getrennte
Anpassungen der linken und rechten Seite.

| Mesh mit Schnittnummer | Material | Aufgabe |
| --- | --- | --- |
| `dressN` | 15 | Oberteil, offener Rock und Besatz. `dressColor` wählt die Palette, `dressPrint` die Variante. |
| `dressTrimN` | 1 | Hals, Ausschnitt und sichtbare Armflächen bis zu den Händen |
| `danceShorts` | 15 | Gemeinsame, ungemusterte Shorts für alle Längen. |
| `dressLegs` | 1, mit Strümpfen 16 | Beine bis zu den Knöcheln. Rückgabewert von `fit` für die Strumpfschicht. |

Beide Hautteile übernehmen Hautton und `lowerSkin()`. Sie sind eigene
Materialinstanzen, sodass Strümpfe den Ausschnitt und die Arme unangetastet
lassen. Die UV-Ecken folgen den vorhandenen Hautinseln. An den vier tieferen
Ausschnitten verwendet der Generator für die zusätzliche obere Brustfläche
dieselbe [Hautkarte](../scripts/characters/underwear/atlas.py) wie die Unterwäsche.
Hals, Handgelenke und Knöchel teilen sich Positionen, Formänderungen und
Gewichte mit den Anschlüssen der Grundfigur.

Die Glockenärmel von Kaftan und Gothic-Schnürkleid haben eigene,
1,6 mm starke Umschläge. Der [Schnitt](../scripts/characters/dresses/cuffs.py)
richtet beide Öffnungen am Unterarm aus. Die Haut mit ihren ursprünglichen
Tätowierungskoordinaten reicht mehrere Zentimeter in die Ärmel hinein.
So bleibt beim Winken Platz zwischen Haut und Stoff.

Das Gewebe richtet sich nach der Ruheposition. In `TEXCOORD_1.x` steht 0
für Grundstoff, 1 für Kontrast oder Saum, 2 für Naht, 3 für Spitze und 4
für Metall oder Knöpfe. Rolle 6 kennzeichnet die Shorts, Rolle 7 den Umschlag.
Bei Spitze läuft `y` einmal von 1 an der Ansatznaht
bis 0 an der freien Kante. Die beiden Streifen am Tennismini und am
Matrosenkleid sind getrennte Kontrastbahnen.

## Lokaler Bau und Prüfung

Der [Generator](../scripts/characters/dresses/build.py) benötigt die
[vorbereiteten MakeHuman-Daten](../assets/characters/README.md) unter
`build/characters`. Die Grundkörper sind 181 und 170 cm groß. Die neun
Größen skalieren die Figur in 4-cm-Schritten. Vier Formziele bilden die neun
Stufen für Körperbau und sieben für Fitness ab. Jeder Punkt verwendet bis zu
vier der 56 Gelenke. Identische Datenblöcke teilen sich den Speicherplatz
im GLB, die Attribute behalten eigene Buffer-Views. Die beiden Bibliotheken
belegen zusammen 22,53 MiB.

```sh
build/characters/venv/bin/python -B scripts/characters/dresses/build.py
luajit tests/dresses.lua
build/characters/venv/bin/python -B tests/dresses.py
build/characters/venv/bin/python -B tests/drape_fit.py
build-gpu/roleplaycity check3d dresses
build-gpu/roleplaycity check3d hems
build-gpu/roleplaycity check3d drape
```

Der erste Befehl erzeugt ausschließlich `dresses-male.glb` und
`dresses-female.glb`. Mit `--output build-next-dresses/assets/characters`
kann die Ausgabe separat geprüft werden. Der Lua-Test prüft die Materialwahl
und die Trennung von Haut und Strümpfen bei 16 Farben und 64 Stoffmustern.
Für die Oberkörperregler prüft er, ob der Cache die passende Form liefert.
Der Python-Test kontrolliert in beiden Bibliotheken die 63 Körperformen,
UV-Ecken, Gelenkgewichte, offenen Kanten, Ausschnittformen, Spitzenborten
und den vorderen Tennismini-Saum. Er prüft rund um Becken und Rumpf auch,
ob der Stoff im Stand und bei um 82 Grad gebeugter Hüfte geschlossen bleibt.
Zusammen dürfen die GLBs höchstens 25 MiB belegen.

[tests/drape_fit.py](../tests/drape_fit.py) prüft Grund-, Abend- und Brautkleider
gemeinsam mit den Röcken: Die Beine liegen im Stoff, Säume unter dem Knie
stehen höchstens um ein Zehntel tiefer als breit, Einfassungen und Ösen
bleiben flach. `check3d drape` färbt Stoff, Haut und Shorts um und sucht
bei 60 Schnitten an beiden Körpern nach durchstoßenden Beinen und Schuhen,
im Stand, im Sprint, beim Auslaufen auf hohen Absätzen und im Sitzen.

Der Grafiktest `require("tests.dresses_graphics")(renderer)` prüft die
Anbindung an gespeicherte Looks und die Garderobe. Er schreibt 23 Bildtafeln
mit insgesamt 398 Feldern nach `build/`. Der vorletzte Befehl nutzt dazu einen
lokal gebauten Client. Einige gezielte Vergleiche sind besonders nützlich.

- `dresses-necklines.png`, `dresses-contours.png`, `dresses-slim.png` und
  `dresses-offsets.png` zeigen die vier offenen Ausschnitte mit derselben
  Kamera bei breitem und schmalem Körper sowie mit seitlichen Korrekturen.
- Das erste Feld von `dresses-hems.png` zeigt den Tennismini mit Bogenspitze
  an den Strümpfen. Körper 2 hat Körperbau, Fitness und Größe jeweils auf 5.
  Der Blickwinkel beträgt 0,24 Radiant.
- `dresses-seat-heights.png` vergleicht die kleinste und größte Figur bei
  fester Sitzhöhe.
- Die Reihen von `dresses-stride-1.png` und `dresses-stride-2.png` zeigen
  von oben nach unten Gehen mit 1,55 m/s, Joggen mit 3,25 m/s, Rennen mit
  5,8 m/s und Sprinten mit 7,6 m/s. Die Figur durchläuft vor der Aufnahme
  die vorherigen Gangarten jeweils für 150 Schritte bei 60 Hz.
- `dresses-gowns-1.png` und `dresses-gowns-2.png` zeigen die sechs langen
  Röcke 8, 9, 14, 15, 17 und 21 an der größten, breitesten und trainiertesten
  Figur. Auf die seitliche Gehansicht folgen drei Sprintphasen von vorn,
  von der Seite und von hinten.

## Bewegungsprüfung und Grenzen

Der letzte Befehl zeigt beide Figuren bei Gehen, Rennen und Sprint,
im Sitzen und aus tiefer Kameraposition. Die Bildreihen `saum`, `fall`,
`lang`, `sprint` und `schoss` vergleichen jeweils vier Schnitte pro Ansicht.
`check3d sleeves` zeigt auch die Armhaltung vor dem Schürzenkleid.

Beim Modellbau landen die Höhen von Hüft- und Kniegelenk als Paar in
`TEXCOORD_0` der beweglichen Bahnen. Die negative erste Koordinate
unterscheidet sie vom üblichen Stoff. Der [Vertexshader](../shaders/drape.glsl)
berechnet den Ausschlag aus den vorhandenen Beinbewegungen. Am Bund
bleiben die Gelenkgewichte erhalten. Der Saum folgt erst, wenn der Stoff
nicht mehr locker fällt. Beim Rennen hebt die Figur den zurückschwingenden
Fuß weniger weit an. Das verändert weder die abgesetzten Schritte noch das Tempo.
Die Vorderbahn folgt dem führenden Knie, der Saum hinten der angehobenen Ferse.

Im Sitzen liegt der Rock auf den Oberschenkeln. [`LapFit`](../native/graphics/lap_fit.hpp)
misst beim Anziehen den Umfang des Stoffs und legt ihn um die Beinkontur dieser
Figur: Er hängt zwischen den Schenkeln durch, liegt oben auf, fällt außen herab
und schließt unter dem Bein. Überschuss sammelt sich neben dem Schenkel. Weitere
Lagen, Blenden und Ornamente behalten ihren Abstand zur innersten Stofflage. Vor
einem Bauch reicht die Vorderbahn weiter zum Knie. Kostüme lassen 20 mm Platz
für die Hose darunter. Die Ruhelage steht im ersten Morphkanal, den sonst nur
Gesichter nutzen, und folgt im Shader dem jeweiligen Bein. Unterhalb der Knie
fallen lange Röcke wieder frei. Die Hände ruhen auf dem Stoff.

Für [übereinandergeschlagene Beine](emotes.md#beine-im-sitzen) rechnet `LapFit::crossed`
eine zweite Ruhelage als Band um beide Schenkel. Die Morphkanäle zwei bis vier
halten die Lage am rechten und linken Bein und deren Anteile. Der Shader blendet
mit der Bewegung zwischen beiden Lagen über. Kurz heißt: Der Saum endet über dem Knie.

Mit `check3d drape seat` zeigt die Anprobe kurze und lange Säume
im Profil und schräg von vorn. Das Badekleid nutzt dieselbe Bewegung.
Die Innenseite bleibt eine dunklere, unbedruckte Fläche.

Diese Näherung benötigt weder ein eigenes Physiknetz noch eine
Kollisionsabfrage für jedes Bild. Für extreme Körperformen, hohe Stiefel,
Gesten und sehr weite Röcke sind einzelne Stoffkontakte weiterhin möglich.
