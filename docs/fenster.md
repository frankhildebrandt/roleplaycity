# Zimmer hinter Fassadenfenstern

Die undurchsichtigen Scheiben der Kulissen zeigen Wohnraum, Küche, Atelier, Büro oder eine Ladentheke.
Beim Vorbeigehen verschieben sich Gardinen, Leuchte, Möbel und Rückwand gegeneinander. Die
Blickrichtung bestimmt, ob man die seitliche Wand, den Boden oder die Decke sieht. Der Blick
endet an der ersten dieser Flächen. Spiegelung und Glanz bleiben auf der Scheibe.

## Anbindung

- In den Detailstufen 0 bis 2 markiert der Baukasten Glasflächen an leeren Gebäuden. Nur ausgewählte
  Kulissen verwenden dafür auch rechteckige `Kit:panel`-Scheiben. Am Kai betrifft das die
  Obergeschosse. Glas an Türen, in begehbaren Räumen und an Objekten behält seine Materialnummer.
- `Materials.window` liefert die Farben für zwei nach außen gerichtete Dreiecke. Von außen gesehen
  läuft das erste von links unten über rechts unten nach rechts oben, das zweite von links unten
  über rechts oben nach links oben. Die Alpha-Kennungen sind `0x19/0x1b` für dunkel und `0x1a/0x1c`
  für abends beleuchtet. RGB bleibt unverändert. `Materials.isPane` erkennt auch gewöhnliches Glas.
- `world.vs` setzt für diese Dreiecke aus dem Vertexindex modulo drei die Eckkoordinaten in `uv`.
  Über `secondary` laufen die Nummer und das Gewicht der gemeinsamen unteren Ecke. Ihr Verhältnis
  ergibt eine stabile Zimmerwahl. Die Fenstermaße folgen aus den Bildschirmableitungen der Position
  und von `uv`. Das setzt achsenparallele, nicht indizierte Dreiecke voraus.
- Zwischen 13 und 34 Metern blendet das Zimmer in `roomFromAfar` über: helle Decke, ein Möbelstück, Boden. Das ist
  eine Handvoll Rechenschritte statt des ganzen Zimmers und hält die Scheibe auch auf 60 Metern räumlich. Gardinen und Rollos bleiben in jeder Entfernung. Es gibt keine zusätzlichen Zeichenaufrufe,
  Sampler, Lichtquellen oder Raumgeometrie. Am Kai ersetzt ein Dreieckspaar den früheren Glaskasten.

## Begehbare Häuser

Zufällige Zimmer gibt es nur hinter Häusern, die niemand betreten kann. Bei Wohnungen in Klint nennt
[`homes/pictures.lua`](../games/linden/klint/homes/pictures.lua) die Art des Raums, der wirklich hinter der
Scheibe liegt: Wohnzimmer, Küche, Schlafzimmer, Arbeitszimmer, Bibliothek oder Treppenhaus. Alle übrigen Räume,
etwa Bad und Flur, bekommen das leere Zimmer (Motiv 12) ohne Möbel und Bilder. Villen und Lobbys mit
Glasfronten zeichnen ihre echten Räume ab 85 Metern. Weiter entfernt tragen sie schlichtes, abends
beleuchtetes Glas. `klint_homes.pictures` vergleicht jede gemalte Scheibe mit dem Grundriss.

## Glasfronten

Scheiben ab 2,30 Metern Höhe bekommen schlanke Metallrahmen, ab 2,60 Metern Breite zusätzlich einen Mittelstoß wie
bei einer Schiebetür (`slimShare` in [sashes.glsl](../shaders/sashes.glsl)). Bei Tag ist der Raum dahinter deutlich
dunkler als die Straße. Geschosshohes Glas spiegelt schon bei geradem Blick ein Fünftel, flach gesehen fast alles. Unten
zeigt das Spiegelbild eine ausgefranste Reihe aus Bäumen und Häusern, darüber den Himmel. Über 25 Metern Höhe tritt sie
zurück (`outlook` in [glass.glsl](../shaders/glass.glsl)).

## Fenster am Tag

Jedes Zimmer bekommt aus seiner Nummer eigene Vorhänge, Rollos oder Jalousien
([blinds.glsl](../shaders/blinds.glsl)). Sie hängen verschieden tief, sind meist weiß oder creme, seltener grau, aus Holz
oder farbig, und ein Teil hängt schief. Einige Fenster bleiben ohne Behang, wenige sind unten mit Papier beklebt. Die
Sonne trifft den Behang fast ungeschwächt, das Zimmer dahinter wird mit der Tiefe schnell dunkel.

Auf einer Büroetage hängen die Jalousien auf einer Höhe, nur etwa jedes fünfte Büro weicht ab. Die Höhe steht in den fünf
Farbstufen aus [window_rooms.lua](../games/linden/klint/window_rooms.lua): Alle Büros einer Reihe übernehmen die Stufe
des ersten. Schlichtes Glas in der Ferne hat keine Zimmer. Dort stehen ab 90 Metern die helleren Glasfarben für
geschlossene Rollos, damit eine Wand so ungleichmäßig bleibt wie aus der Nähe.

Niedrigere Fenster spiegeln je nach Zimmer 9 bis 17 Prozent, manche Scheiben sind leicht wellig oder haben Staub am Rand.
In Klint steht im Spiegelbild eine gedachte Häuserreihe 22 Meter gegenüber (`streetOutlook`). Untere Fenster zeigen
deshalb deren dunkle Front, obere den Himmel. Was die Kamera wirklich sieht, ersetzt sie bis 60 Meter Entfernung.

## Mittlere Entfernung

Die dritte Detailstufe behält die Achsen, Zimmer, Pfeiler, Gurte und Fensterbänke der nahen Häuser, damit sich beim
Wechsel keine Fenster verschieben. Jeder Stein verliert dort nur die Flächen, die man von der Straße nicht sieht: Ein
Pfeiler behält Stirn und Flanken, ein Gurt Stirn und Unterseite. Das spart gegenüber einem Quader mindestens die Hälfte
der Dreiecke, und die dunkle Unterseite hält die Wand auch unter Wolken plastisch.

Feuertreppen, Balkone, Erker, Tore, Ladenfronten und Fensterrahmen stehen auf dieser Stufe schon da, nur ohne Stützen,
Streben und feine Teile. Innenräume der Läden und Hallen ersetzt eine dunkle Wand hinter den Scheiben. So springt beim
Näherkommen nichts aus der Fassade. Podest und Lauf kommen auf allen Stufen aus
[landings.lua](../games/linden/klint/houses/landings.lua).

## Skyline

Jenseits der Kacheln zeichnet Klint seine Häuser in großen Feldern auf der gröbsten Stufe. Dort bekommen sie weniger,
breitere Achsen und schlichtes Glas. Auf **Ultra** behalten sie die Achsen und die Zimmer der nahen Häuser: `Fine` in
[fine.lua](../games/linden/klint/fine.lua) gibt dem Haus dafür das Kennzeichen `fine`. Alle anderen Stufen zeichnen die
Ferne mit schlichtem Glas und weniger Achsen.

Bürotürme, Hotels und die Türme über den Läden kommen aus einem gemeinsamen Baukasten in
[klint/towers](../games/linden/klint/towers). Er gilt für jede Entfernung, damit sich der Umriss beim Näherkommen nicht
ändert.

- `designs.lua` legt zehn Bauarten mit Stoffen, Achsmaß und Geschosshöhe fest. Jede hat ein bis drei Wandtöne. `guests` enthält
  die Maße vor echten Hotelzimmern.
- `district.lua` verteilt sie in Crown Point auf die Grundstücke: Nachbarn unterscheiden sich in Bauart und Farbton, und am Wasser stehen
  dunkle und gläserne Schäfte zwischen den hellen. Anderswo entscheidet der Startwert des Hauses. Hotels tragen die Bauart
  ihres Grundstücks in eigenen Farben (`coat` in [sites.lua](../games/linden/klint/hotels/sites.lua)). Auch der Büroturm über
  dem Parkhaus 11 Pilot Avenue folgt seinem Grundstück.
- `masses.lua` stapelt die Baukörper: Rücksprünge, eingezogene oder abgeschrägte Ecken, Scheiben und Doppeltürme. Breite Türme mit
  schrägen Ecken falten sie in der oberen Hälfte weiter zurück.
- `orders.lua` gliedert die Wände in Pfeiler, Fensterbänder, Vorhangfassade oder Raster. Jede Seite bekommt ganze Achsen.
  Zwischen breiten Pfeilern stehen ein bis drei schmale Fenster über einer gemeinsamen Brüstung. Ecken und schmale Seiten bleiben
  geschlossen, alle paar Geschosse läuft ein helles Zierband durch. Hohe Türme haben ein Technikgeschoss mit Lamellen.
- `facade.lua` setzt hohe Hallenfenster in den Sockel über den Läden und lässt an Glastürmen einige Rollos herunter.
- `tones.lua` tönt Pfeiler und Brüstungen leicht unterschiedlich, immer aus festen Zahlen.
- `upkeep.lua` hängt an einige Glastürme eine Fensterputzgondel und stellt einzelne alte Fenster schräg.
- `crowns.lua` setzt Attika, Technikgeschoss, Wassertanks, Laternen, Pyramiden und Lamellen aufs Dach.
- `lights.lua` verteilt das Licht nach Einbruch der Dunkelheit: ganze Etagen und Gruppen von vier Achsen, dazwischen
  dunkle Geschosse. Einzelne hohe Kronen sind angestrahlt.

Sprossen gehören in den Shader, nicht in die Geometrie. Auf 300 bis 500 Metern ist ein Bildpunkt etwa 30 Zentimeter
breit, und schmalere Teile flimmern. Der Shader geht deshalb in der Ferne zum mittleren Glasanteil der Scheibe über.
Brüstungen und Rippen liegen im Ton nah an Wand und Glas, denn ein starker Kontrast auf weniger als einem Bildpunkt ergibt Moiré.
Aus demselben Grund geht das Muster von Putz und Beton zwischen 80 und 240 Metern in seinen Mittelwert über.
`klint_skyline` prüft Fenster, Umriss, Nachbarschaft und die Zahl der Dreiecke.

### Niedrigere Häuser

Die Häuser der übrigen Viertel teilen sich drei Mittel:

- `field` in [schemes.lua](../games/linden/klint/houses/schemes.lua) setzt Brüstungsfelder zwischen die Fenster
  zweier Geschosse. Zusammen stehen sie in hohen Schlitzen zwischen breiten Lisenen in der Hausfarbe. Das kostet kaum
  Dreiecke, weil die Wand dazwischen ein durchgehender Streifen ist.
- `belt` legt alle paar Geschosse ein Gesims um Häuser ohne Lisenen.
- [eaves.lua](../games/linden/klint/houses/eaves.lua) schließt das Dach mit Attika, Kranzgesims oder erhöhtem
  Mittelfeld ab. Hohe Wohnhäuser enden in ein oder zwei zurückgesetzten Geschossen. Die Dachkante ist auf jeder
  Detailstufe gleich.

Der Wohnturm 24 Ravenmere Drive trägt auch auf den geschlossenen Etagen Balkone
([stacks.lua](../games/linden/klint/houses/stacks.lua)). `klint_eaves` prüft Dachkanten und Balkone.

Mietshäuser in Slate Row und Wohnblöcke in Ashbank haben je eine Liste fertiger Entwürfe
([tenement_schemes.lua](../games/linden/klint/houses/residential/tenement_schemes.lua),
[estate_schemes.lua](../games/linden/klint/houses/residential/estate_schemes.lua)). Ein Entwurf legt Ziegel, Farbe des
Erdgeschosses, Stürze, Steinbänder und Gesims zusammen fest, der Seed wählt ihn aus. Bei den Wohnblöcken muss jeder zweite
Entwurf Fensterbänder haben, weil sich die Wohnungen dahinter nach deren Achsen richten.

Die Etagenhäuser in Gilt Terrace haben ihre Entwürfe in
[gilt/schemes.lua](../games/linden/klint/houses/gilt/schemes.lua). Dort stehen Fenster in Gruppen symmetrisch zur
Hausmitte, als Paar, einzeln oder breit mit zwei schmalen daneben. Ein gefugter Steinsockel, ein ruhiger Schaft und ein
bis zwei Abschlussgeschosse teilen die Wand. Nah liegen die Scheiben 20 Zentimeter tief, fern bündig. Häuser mit
begehbaren Wohnungen übernehmen nur Farben, Ecksteine und Gesims, weil ihre Fenster zu echten Zimmern gehören.

- [crests.lua](../games/linden/klint/houses/crests.lua) krönt die Straßenseite mit Blechgesims, Giebel, vorkragenden
  Ziegeln oder der verputzten Narbe eines verlorenen Gesimses, auch vor begehbaren Dächern.
- [flanks.lua](../games/linden/klint/houses/flanks.lua) merkt sich beim Füllen der Kachel, welche Seite zur Gasse liegt und
  welche ein Nachbar verdeckt. Verdeckte Fenster bekommen keine Sprossen und Bänke. Die sichtbare Brandwand zeigt
  zugemauerte Fenster, Teer über dem Nachbardach und den Umriss eines abgerissenen Hauses. An begehbaren Häusern
  bleibt alles, wie es war.
- [units.lua](../games/linden/klint/houses/units.lua) entscheidet je Fenster über Klimagerät, Bretter und Ablaufspur.

Fabriken, Lagerhäuser und Lofts bekommen ihre Wände aus [works.lua](../games/linden/klint/houses/industrial/works.lua).
Das Glas bleibt in der Hausebene, Pfeiler und Brüstungen stehen bis zu 34 cm davor.

- [looks.lua](../games/linden/klint/houses/industrial/looks.lua) listet die Entwürfe: Speicher mit Bogenfenstern und
  Eisenläden, Beton- und Ziegelraster, Ziegelarkaden und Gusseisenfronten. Straßenseite und übrige Wände können sich
  unterscheiden. Bewohnte Häuser wählen aus einer eigenen Liste ohne Läden und behalten die Fenster ihrer Räume.
- [axes.lua](../games/linden/klint/houses/industrial/axes.lua) legt die Fensterachsen fest. Kräne, Lüfter und Galerien aus
  [industrial.lua](../games/linden/klint/houses/industrial.lua) ersetzen ganze Achsen und lesen sie dort ebenfalls.
- [ageing.lua](../games/linden/klint/houses/industrial/ageing.lua) verteilt ausgebesserte Ziegelfelder, Sternanker, Rostläufe
  und Abzugsrohre. Alle Streuung folgt dem Seed des Hauses.

### Erdgeschosse an der Straße

[plan.lua](../games/linden/klint/houses/front/plan.lua) lost für jedes Haus aus dem Seed eine feste Reihe aus Läden,
Rollläden, Haustüren, Glasbausteinen, zugemauerten Fenstern und Lüftungsgittern. Alle Entfernungen zeichnen denselben Plan.
Der Anstrich kann die Farbe aus dem Entwurf des Hauses ersetzen und reicht bis in die Skyline. Häuser mit eigenem Laden oder
Schmuck behalten ihre Fenster.

- Diese Läden sind Kulisse. Ein Scherengitter oder Rollladen schließt jeden Eingang, damit er sich von den begehbaren
  Läden unterscheidet.
- Was am Gehweg hinzukommt, hängt flach an der Wand oder liegt bündig im Boden. Kollision und Wege bleiben gleich.
- Eine neue Art von Feld kommt in [bays.lua](../games/linden/klint/houses/front/bays.lua) dazu, ihre Häufigkeit in die
  Lostöpfe am Anfang von `plan.lua`.

## Rahmen, Sprossen und Gardinen

`Kit:window` und `Kit:framed` zeichnen ein Fenster aus zwei Dreiecken. Rahmen und Sprossen malt
[sashes.glsl](../shaders/sashes.glsl) auf die Scheibe, in der Nähe wie in der Ferne. Deshalb ändert sich
an diesen Fenstern beim Wechsel der Detailstufe nur noch die Fensterbank. In entfernten Wänden übernimmt `Wall:framed` diese
Aufgabe.

- `Materials.framed` gibt einer Glasfarbe die Kennungen `0x0a/0x0c` für dunkel und `0x0b/0x0d` für
  beleuchtet. Die Fläche ist an jeder Seite um `Materials.casing` größer als das Glas. Dieses Maß steht
  auch in [casing.glsl](../shaders/casing.glsl) und [lit_windows.cpp](../native/graphics/lit_windows.cpp).
- Jeder Bildpunkt bekommt genau den Anteil Holz, den er überdeckt. Dünne Sprossen werden in der Ferne
  blasser und flimmern nicht.
- Rollos und Gardinen entscheidet die Zimmernummer, alle Spieler sehen dasselbe. Jede Scheibe hängt außerdem ein wenig schief und spiegelt
  dadurch einen anderen Teil des Himmels.
- Häuser mit eigenen Rahmen, etwa in Klint und an Kontoren, lassen `Materials.framed` weg. Gardinen, Rollos
  und die verschiedenen Spiegelungen bekommen sie trotzdem.
- Hochhäuser und kleine Häuser behalten auch in der Stadtsilhouette alle Stockwerke und Fenster.

## Prüfung

```sh
./roleplaycity test windows
./roleplaycity test facades
./roleplaycity check3d windows build
./roleplaycity check3d sashes
./roleplaycity check3d windows build timing
python3 scripts/shaders/compile.py --check
```

Der Bildtest erzeugt `build/fenster-*.png` im versteckten Fenster und vergleicht zusätzlich
unverkleinerte Ausschnitte bei Tag, Nacht, Seitenblick, minimaler Kamerabewegung und gleicher
scheinbarer Fenstergröße aus 3, 26 und 42 Metern. `sashes` vergleicht eine Wand voller Fenster aus 20, 40,
80 und 200 Metern: Die Rahmen müssen ihren Anteil am Bild behalten, in allen Detailstufen gleich aussehen
und bei Drehungen um einen Achtel Bildpunkt ruhig bleiben. Die Zeitmessung zeichnet pro Ansicht 45
Aufwärmbilder und 180 Messbilder mit GPU-Synchronisation bei 1280 × 720. Sie misst die
gesamte Bildzeit einschließlich CPU und Wartezeit. Für die Referenz auf `120f4fb` nur den
Test und den Einstieg in `tests/graphics.lua` übernehmen und denselben Client verwenden.

Auf einem Apple M5 Pro ergaben sich für die Zimmer allein, noch ohne gemalte Rahmen, folgende Mediane der Laufmediane in Millisekunden,
jeweils vorher → nachher. Für jeden Grafikpfad liefen acht Durchgänge pro Stand in
wechselnder Reihenfolge. Der Vulkan-Test auf dem Mac lief über MoltenVK.

| Ansicht | OpenGL | Metal | Vulkan |
| --- | ---: | ---: | ---: |
| Nahaufnahme | 0,749 → 0,853 | 0,370 → 0,438 | 0,399 → 0,481 |
| Schaufenster | 0,885 → 0,997 | 0,383 → 0,456 | 0,418 → 0,497 |
| Wohnblock | 0,742 → 0,835 | 0,385 → 0,429 | 0,410 → 0,466 |
| Kai | 0,619 → 0,658 | 0,318 → 0,354 | 0,351 → 0,385 |
| 60 Meter | 0,530 → 0,543 | 0,306 → 0,315 | 0,342 → 0,350 |

Die Zeiten hängen von der Bildabdeckung und der Systemlast ab.

Für Rahmen, Sprossen und Gardinen gibt es keinen Schalter, deshalb liefen alter und neuer Stand sechsmal im
Wechsel, bei 2560 × 1600 mit allen Effekten auf Metal. Die GPU war dabei stark mit anderen Aufgaben belegt.
In `stadt` lag der Median bei 162 ms vorher und 152 ms nachher, in `kai-mittag` bei 185 ms und 192 ms. Einzelne
Läufe streuten zwischen 105 und 280 ms. Ein Unterschied ist damit nicht nachgewiesen, ein kleiner aber auch
nicht ausgeschlossen.
