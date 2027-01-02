# Corvane 270–279 im Client

Der Client schneidet die zehn Tops für beide erwachsenen Körper standardmäßig bei
Bedarf zu und verwendet die gestaffelten Detailstufen für Figuren. Der Start mit
`RPC_CROP_PILOT=0` schaltet beides ab und lädt wieder die fünf GLB-Pakete je Körper.
Ohne native Werkstatt oder Körper-Rig bleibt der GLB-Weg erhalten. Fehler im
aktivierten Zuschnitt bleiben sichtbar. Der Pilot lädt dann keine Ersatz-GLB nach.

## Ausprobieren

Im Projektstamm mit einem eingerichteten Release-Build ausführen.

```sh
cmake --build build --parallel 4 --target roleplaycity crop-test
RPC_CROP_PILOT=0 build/roleplaycity check3d cloth 278 60 fit
build/roleplaycity check3d cloth 278 60 fit
build/roleplaycity check3d corvane crops top 270 279 2 0.35,3.5 bottom=60 4.5,1.27
```

Die Einzelproben überschreiben ihre Tafel. Für einen direkten Vergleich speichert
[die Bildprobe](../tests/crop_pilot.py) die Referenzen und den Pilot unter
`build/crops/reference` und `build/crops/pilot`. Sie kopiert den Client in zwei getrennte
temporäre Verzeichnisse, verlinkt dort die Ressourcen einzeln und lässt in der zweiten Kopie
alle zehn Crop-GLBs weg. Das Spiel findet seine Dateien zuerst neben der ausführbaren Datei.
Ein bloßer Wechsel des Arbeitsverzeichnisses wäre daher kein Nachweis.

```sh
build/crop-test
build/crop-test bench
RPC_CROP_PILOT=0 build/roleplaycity check3d cloth crops
build/roleplaycity check3d cloth crops
build/roleplaycity check3d cloth arrivals
build/roleplaycity check3d loading arrivals
build/roleplaycity check3d loading memory varied 4
build/characters/venv/bin/python -B tests/corvane_crops.py
build/characters/venv/bin/python -B tests/crop_pilot.py --render --reels
```

Mit `--reels` kommen Filmstreifen für Bremsen, Drehen, Winken und Hinsetzen dazu.
Die Bildprobe benötigt einen Grafiktreiber, Symlinks, NumPy, SciPy und Pillow. Optional misst
`--before PFAD` den komprimierten Mehrbedarf gegenüber einem unveränderten Client mit
gleichen Build-Optionen. Mit zusätzlichem `--revision bedc60eb` zählt sie die Änderungen
der Lua-Module samt ZIP-Einträgen mit. Enthielt die Vergleichsversion bereits die
Schnittmuster, nennt sie nur die Änderung von Client und Lua. Python wird nur für
Entwicklung und Vergleich gebraucht.

## Vom Schnitt zur Spielfigur

- [Lua](../games/linden/character/corvane/patterns.lua) enthält pro Top eine Zeile mit
  Schnittart, Schultermaßen in Millimetern, Ärmellänge, Zugaben und Bandbreiten. Der
  bestehende Katalog liefert Namen, Preise, Muster, Stoff und Futter. Profilnummern und
  Outfitcode bleiben unverändert.
- [Der Export](../scripts/characters/corvane/blocks.py) erzeugt je Körper einen gemeinsamen
  ungeschnittenen Workroom-Grundschnitt, vier Morphs, 16 aktive Gelenke, die
  Hautkoordinaten pro Dreiecksecke und sechs Messringe für den Hosenbund. Die separaten
  Bauteile enthalten nur die auf dem Originalschnitt platzierten Details wie Tasche,
  Knöpfe, Kragen, Risse, Perlen, Flechtstege, Schleife und Ring. Die beiden einfachen
  Schnitte brauchen keine Bauteildatei. Das Binärformat RPC1 verwendet Little Endian.
  Ein zweiter Export in ein leeres Verzeichnis ergab 18 bytegleiche Dateien.
- [Der native Zuschnitt](../native/graphics/cloth/draft.cpp) teilt benachbarte Dreiecke an
  denselben Kanten und interpoliert Haut, Stoff, Morphs und Gelenkgewichte gemeinsam.
  Er setzt Nähte ein, rafft Ärmel, unterteilt die elf Schlitze von 277 lokal und schlägt
  offene Kanten nach innen um. Nur der ausgewählte Bund wird ausgeformt. Bei 278 entsteht
  zusätzlich die blickdichte Lage `topCups278`.
- [Rig](../native/graphics/rig.cpp) reicht die erzeugten Arrays über eine flüchtige
  cgltf-Sicht an denselben SkinMesh-Konstruktor wie die Referenz. Körperanpassung,
  Tattoos, Stoffrollen, Muster, Animation und Shader bleiben gemeinsam. Keines der
  20 Referenz-Tops hat ein freies `_DRAPE`-Attribut. Die Bewegung kommt aus der
  Skelettbindung und der bestehenden Verformung. Die Berechnung freier Stoffvektoren
  für andere Kategorien ist noch offen.

## Start, Sichtweite und Wiederverwendung

Beim Start lädt ein [Worker](../native/graphics/cloth/workshop.cpp) die beiden Grundschnitte.
Sobald der Client die Spielerdaten verarbeitet, stellt er zuerst den eigenen und anschließend
die sichtbaren fremden Schnitte in die Warteschlange. Die Netzwerkgrenze bleibt bei 84 m.
Gleiche Aufträge teilen ein Ergebnis. Der Worker verarbeitet ausschließlich neutrale Geometrie.
Lua, Anpassung an die Figur und GPU-Upload bleiben auf dem Hauptthread.

Beim Laden hält der Client beide Grundmodelle, die beiden Standardgesichter und
das Übergangsshirt bereit. Für die zwei nächsten wartenden Figuren dekodiert
[SkinPhotos](../native/graphics/skin_photos.hpp) höchstens drei JPEGs gleichzeitig.
Die vier Plätze für Gesicht und Körper beider Figuren fassen bis zu 48 MiB
dekodierte RGB-Bilder bei 2048 × 2048 Pixeln. Hinzu kommen Arbeitsbereiche der
Dekoder. Anfragen für dasselbe Bild teilen sich die Arbeit. Die Körpertextur
kommt zuerst in die Warteschlange, damit beim Eintreffen des Gesichts möglichst
schon das endgültige Outfit bereitsteht. Die Szene belegt freie Plätze nach
der Anprobe noch im selben Bild neu. Abgebrochene Anfragen räumt sie auf,
sobald der Worker fertig ist. Das funktioniert auch bei leerer Sichtweite.
Die Zuordnung von Tattoos und das Hochladen übernimmt der Hauptthread.
Wenn das Gesicht noch fehlt, wartet die neue Figur mit dem ersten Aufbau.
Bei reinen macOS-arm64-Builds nutzt der JPEG-Dekoder von raylib die
NEON-Routinen aus stb_image. Das betrifft alle JPEGs im Client.
Universal-Builds und andere Plattformen behalten ihre bisherige Einstellung.

[Die Anprobe](../games/linden/character/skin_photos.lua) zählt eine Hauttextur pro
Outfit einmal, auch wenn mehrere Hautteile sie zeigen. Eine Futterprojektion
teilt sich das Bild mit der Haut und hat einen eigenen Eintrag. Beim Umziehen
übernimmt das neue Outfit zuerst die noch benötigten Bilder. Verlässt der letzte
Träger die Sichtweite, bleiben freie Bilder bis zu 0,5 Sekunden für eine rasche
Rückkehr verfügbar. Für neu benötigte Bilder räumt die Szene freie Plätze schon
früher. Danach müssen individuelle Hautbilder bei Wiederkehr erneut dekodiert
und hochgeladen werden. Die beiden Standardgesichter bleiben bereit.

Der [Rig-Lader](../native/graphics/rig_file.cpp) bildet GLBs schreibgeschützt
in den Adressraum ab. Das Betriebssystem kann ungenutzte Seiten verwerfen.
Die Dateien müssen während der Nutzung unverändert bleiben. Wenn die Abbildung
fehlschlägt, liest der Client wie bisher in einen eigenen Puffer. Beide Wege
prüfen dieselben eingebetteten GLB-Daten. Für Futter liefert Lua alle Lagen
an `Surface.lined`. C++ berechnet jede Silhouette ohne GPU-Mesh, gibt sie
vor der nächsten Lage frei und verwirft die zwei Arbeitsflächen mit zusammen
4 MiB nach dem Hochladen. Sichtbare Gurte behalten ihr Mesh. Auch der
GLB-Rückfall nutzt diesen Rig-Lader und dieselbe Futterberechnung.

Beim Laden, nach großen Sprüngen, für Aufnahmen und für die eigene Figur darf die Anprobe
auf das Ergebnis warten. Alle fremden Figuren teilen sich im laufenden Spiel einen Anteil
von 2 ms pro Bild, siehe [Fremde Figuren](bildzeit.md#fremde-figuren-kommen-in-sicht). Bis ihre
Kleidung vollständig ist, bleiben Neuankömmlinge unsichtbar. Dauert der Zuschnitt eines Oberteils
länger als alles andere, tragen sie bis dahin wie bisher Shirt 4. Bei einem Wechsel bleibt die letzte
vollständige Kleidung an. Ändert sich der Look, verwendet der Client nur das jüngste Ergebnis.
Ein bereits laufender Zuschnitt darf fertig werden.

Die Kameraentfernung in der horizontalen Ebene wird durch den LOD-Faktor geteilt.
Bei Faktor 1 gelten für die Studio-Referenz des SDL-GPU-Piloten die folgenden [Übergänge](../native/graphics/lod_fade.hpp).
Der OpenGL-Vergleich behält die bisherigen Schwellen. Brillen, Accessoires und Skelett
bleiben von dieser Änderung unberührt.

| Bereich | Wechsel |
| --- | --- |
| 5–8 m | Wimpern ausblenden |
| 6–8 m | Körperhaare zur einfachen Variante überblenden, ab 14 m keine Zeichenaufrufe mehr |
| 24–30 m | Transparente Haarspitzen ausblenden, Haarkern behalten |
| 26–31 m | Offene Maschen schließen, dann den zusätzlichen Transparenzpass abschalten |
| 26–29 m | Kopf und Hände vereinfachen |
| 29–31 m | Übrige Hautflächen vereinfachen |
| 31–34 m | Kleidung vereinfachen |

Die Deckkraft der Haare und die Abdeckung der Maschen folgen einer glatten Kurve.
Für die Geometrie verwendet der [Shader](../shaders/person.glsl) zwei komplementäre,
zeitlich stabile Pixelmasken im Farb- und Schattenpass. Nur während des jeweiligen
Übergangs werden vorhandene Mesh-Paare gemeinsam gezeichnet. Am Umriss können bei
Vergrößerung einzelne Rasterpunkte sichtbar werden. Ein noch ausstehendes Mesh bleibt
bis zur Fertigstellung voll aufgelöst. Die Blende folgt der Entfernung, nicht der Zeit.
Ein Kamerasprung über das gesamte Intervall oder eine spät fertige Fernstufe kann
daher weiterhin einen sichtbaren Wechsel verursachen.

```sh
build/roleplaycity check3d cloth fade
build/roleplaycity check3d cloth 278 60 crowd fade
```

Die erste Probe zeigt bei fester Kamera und fünf erzwungenen Entfernungen beide
Körper mit Top 278 und Hose 60 in `build/lod-{lashes,skin,cloth,geometry}.png`.
Die ursprüngliche zweite Probe schaltete bei 80 animierten Figuren nach 30 Aufwärmbildern im selben
Prozess zwischen sieben Entfernungen um. Sie misst 40 Bilder pro Entfernung mit
GPU-Synchronisation. Alle Figuren wechseln gleichzeitig. Das ist ein Lasttest ohne
Welt und Netzwerk, keine typische Verteilung der Entfernungen in der Stadt.

| Entfernung | 24 m | 27,5 m | 29 m | 30 m | 31 m | 32,5 m | 35 m |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Median in ms | 27,54 | 33,99 | 23,03 | 25,45 | 20,08 | 25,29 | 19,41 |

Die größte Spitze liegt beim gemeinsamen Wechsel der Köpfe und Hände.
Die Laufzeiten schwankten zwischen Prozessstarts stark. Die folgenden älteren
Einzelmessungen und Downloadwerte beziehen sich auf den Stand vor der weichen Blende.

### Aktueller Spieler-Pilot

Die ID verteilt die Wechsel gleichmäßig über ein Entfernungsintervall. Die folgenden
Werte gelten bei LOD-Faktor 1. Die vorherige Staffelung bleibt im Kontrolltest verfügbar.

| Teil | Übergang |
| --- | --- |
| Zähne | 12–16 m über die Pixelmaske ausblenden |
| Haarspitzen | 14–20 m Deckkraft reduzieren |
| Kopf und Hände | Beginn bei 15–19,5 m, Dauer 1,5 m |
| Weitere Hautflächen | Beginn bei 19–21,5 m, Dauer 1,5 m |
| Kleidung und Haarkern | Beginn bei 21–24,5 m, Dauer 1,5 m |
| Offene Maschen | In den fünf Metern vor dem Kleidungswechsel schließen |

Zwischen 16 und 20 m wechselt jede Figur einmal auf eine einzelne vereinfachte
Schattenkontur. Augen, Brauen, Zähne und feine Haarschichten entfallen im Schatten.
Das Hauptmesh der Haut mit JPEG-Textur und Stoff mit dem ohnehin deckenden
Schattenpfad von `fabricColor` schreiben direkt Tiefe. Andere Texturmasken bleiben
aktiv. Die Kontur kann beim Wechsel springen und bei streifendem Licht vom
Farbmodell abweichen. Die sichtbaren Mesh-Wechsel bleiben weich.

```sh
export RPC_CROP_CACHE="$PWD/build/body-cache"
build/roleplaycity check3d cloth 278 60 crowd compare city
build/roleplaycity check3d cloth 278 60 crowd compare fast
```

Beide Proben vergleichen die vorherige Staffelung mit dem aktuellen Piloten und
wechseln pro Messpaar die Reihenfolge. Die 80 Figuren verwenden beide Körper,
Körperbau 1 und 9, Top 278 sowie Hose 60. Die Pose bleibt innerhalb eines Paares
gleich. Nach 30 Aufwärmrunden wartet der Test auf die Fernmeshes. Er misst die
Zeichenzeit bis zur GPU-Synchronisation ohne Animation, Stadt, Netzwerk oder
Nachladen. `city` misst 120 Paare mit einem Schattenpass, `fast` je 42 Paare
an 16 erzwungenen Entfernungen ohne Schatten. Bei `check3d cloth fade` zeigt
`build/lod-comparison.png` paarweise alt und neu bei 20, 25 und 35 m.

### Standardbetrieb nach der Shader-Aufteilung

Die Probe `active` zeichnet nur die beim Start gewählte Variante. Sie verwendet
dieselben 80 Figuren und 120 Messbilder wie `city` bei 20–36 m mit einem Schattenpass.

```sh
RPC_CROP_PILOT=0 build/roleplaycity check3d cloth 278 60 crowd compare active
build/roleplaycity check3d cloth 278 60 crowd compare active
```

Metal, Release auf Basis von `46fbe959`, 1560 × 1000. Median der drei Laufmediane
und der drei 95. Perzentile in Millisekunden. Bei `active` wechseln die Prozesse
die Startreihenfolge. Bei `city` wechseln die Varianten innerhalb eines Prozesses.

| Vergleich | Bisher | Neu | Rückgang Median / P95 |
| --- | ---: | ---: | ---: |
| `active` GLB ohne Pilot gegen neuen Standard | 13,948 / 14,694 | 8,631 / 9,369 | 38,1 % / 36,2 % |
| `city` frühere gegen optimierte Staffelung | 12,432 / 13,030 | 8,308 / 8,754 | 33,2 % / 32,8 % |

Die Ersparnis beim Zeichnen stammt überwiegend aus den Detailstufen. Sie gilt
nicht für das gesamte Spiel. Im Einzeltest ohne Schatten bei 14 m lag die neue
Staffelung bei 8,875 statt 8,797 ms, bei 25 m bei 6,155 statt 9,088 ms.
Andere Grafiktests auf demselben Rechner können die Messwerte beeinflussen.

Die direkte erste Anprobe aller 20 Kombinationen aus Körper und Top kostete
im Median 6,88 ms bei leerem Schnittcache, 2,82 ms nach Neustart mit gefülltem
Cache und 2,39 ms mit GLB. Eine Wiederholung im selben Prozess lag beim neuen
Standard bei rund 0,12 ms. Der teuerste kalte Aufruf war Top 278 auf Körper 2
mit 35,49 ms einschließlich Anpassung und GPU-Synchronisation.

Ohne die zehn Crop-GLBs und ohne gesetzten Pilot-Schalter wurden 42 Mesh-Dateien
für die 20 Anproben erzeugt. Bei zehn gleichzeitig eintreffenden Spielern waren
alle Outfits nach elf Bildern mit leerem und zehn Bildern mit warmem Cache
fertig. Der längste Renderaufruf in der Testszene lag beide Male bei 56,45 ms.
Das Vorladen der Schnitte allein beseitigt die Spitzen beim ersten Anziehen nicht.

### Frühere Messung vor der Shader-Aufteilung

Drei getrennte Metal-Läufe mit verteilten Figuren und Schatten ergaben folgende
Bildzeiten. Jede Zelle enthält Median und 95. Perzentil in Millisekunden.

| Lauf | Vorher | Aktuell |
| --- | ---: | ---: |
| 1 | 14,093 / 14,939 | 9,500 / 10,145 |
| 2 | 14,261 / 14,965 | 9,588 / 10,383 |
| 3 | 14,128 / 15,173 | 9,465 / 10,535 |

Der Median der drei Laufmediane sinkt um 32,8 %, der Median der drei
95. Perzentile um 30,6 %. Bei gleicher Projektion fällt vor allem auf, dass der
Netzstoff früher blickdicht wirkt. Diese Messung entstand vor der Saumkorrektur in Version 2. Diese Probe misst keine Bildrate im Live-Spiel.

Im separaten Durchlauf ohne Schatten sinkt der höchste Median über alle 16
Entfernungen von 10,591 auf 10,206 ms (3,6 %), das höchste 95. Perzentil von
11,578 auf 11,017 ms (4,8 %). Bei 16 m sind die Mediane fast gleich. Bei 25 m
sinken sie von 10,506 auf 7,219 ms und bei 35 m von 7,265 auf 6,565 ms.
Die 30 % gelten daher nur für bestimmte Entfernungen und die verteilte Schattenprobe.

### Vorherige Staffelung als Vergleich

Bei Spielern bestimmt die ID einen stabilen Versatz. Beim Drehen der Kamera, in
Schattenpässen und beim Umziehen bleibt er gleich. Kopf und Hände beginnen zwischen
23 und 27,5 m, weitere Hautflächen zwischen 27 und 29,5 m und Kleidung zwischen 29
und 32,5 m. Die Geometrie überblendet jeweils über 1,5 m. Die fünf Meter davor
schließen sich die Maschen. Wimpern und Haarspitzen behalten ihre Entfernungen.
Die unnummerierten Studiomodelle dienen weiter als Referenz.

Der [Kontrolltest](../tests/lod_crowd.lua) misst drei Varianten mit jeweils denselben
80 Posen und GPU-Synchronisation. Nach 30 Aufwärmrunden prüft er die Bereitschaft der
Fernstufen und rotiert pro Entfernung durch alle sechs Zeichenreihenfolgen. Die Ausgabe
enthält Median und 95. Perzentil in ms. Die letzte Spalte verwendet die paarweise
Differenz zwischen gestaffelter und kurzer synchroner Variante. Negative Werte bedeuten
einen Vorteil der Staffelung. Die Posenberechnung liegt außerhalb der Messung.

```sh
export RPC_CROP_CACHE="$PWD/build/body-cache"
build/roleplaycity check3d cloth 278 60 crowd compare
build/roleplaycity check3d cloth 278 60 crowd compare spread
```

Der erste Lauf erzwingt je 42 Messungen an elf gemeinsamen Entfernungen ohne
Schatten. Er hält die Kamera fest. Der zweite verteilt die Figuren auf etwa 20–36 m,
berechnet die Entfernung aus der Position und misst 120 Durchgänge inklusive
eines Schattenpasses. Beide laufen im Metal-Studio ohne Stadt oder Netzwerk.

| Messwert in ms | Ursprünglich | Kurz synchron | Kurz gestaffelt |
| --- | ---: | ---: | ---: |
| Höchster Median der elf Entfernungen | 11,95 | 11,94 | 10,81 |
| Höchstes 95. Perzentil der elf Entfernungen | 12,73 | 13,21 | 11,57 |
| Räumlich verteilt mit Schatten, Median | 15,52 | 14,52 | 14,73 |
| Räumlich verteilt mit Schatten, 95. Perzentil | 16,36 | 15,50 | 15,75 |

Kurz synchron setzt alle Phasen auf den Wert der ID 72 (0,498). Gegenüber der
ursprünglichen Variante ändern sich damit Breite und Lage der Intervalle.
Der Vergleich der beiden kurzen Varianten isoliert die Verteilung der Startpunkte.
Sie reduziert die gemeinsame Lastspitze, kostet in der räumlich verteilten Probe
aber im Median der Paardifferenzen 0,20 ms. Der Pilot priorisiert den ersten Fall.
Die Ergebnisse sind Stichproben auf einem Gerät.

Der native Test prüft die Übergänge der IDs 1–256 in Zentimeterschritten.
`check3d cloth fade` zeigt zusätzlich mit `build/lod-early.png` und `build/lod-late.png`
die IDs 34 und 55 im Sprint bei 7,6 m/s auf beiden Körpermodellen.

Die Verteilung kostet bei manchen Entfernungen zusätzliche Zeichenarbeit. Im Test mit
den IDs 1 bis 80 wechseln höchstens 28 Kopfmeshes, 50 weitere Hautgruppen oder
36 Kleidungsgruppen gleichzeitig je Kategorie. Beliebige ID-Mengen und ungleiche
Entfernungen können andere Verteilungen ergeben. Die kürzere Blende kann bei
schneller Fahrt deutlicher ausfallen.

Bei Top 278 und Hose 60 war in der weiblichen Studioansicht eine kantige Linie
am Bauch sichtbar. Die Schichtprobe bei 24 m ohne Geometriewechsel zeigt den Übergang
von der Haut am Saum zur zurückgesetzten Haut unter dem Netz. Die Linie verschwindet
beim Ausblenden der Saumhaut. Seit Schnittversion 2 reicht die Saumhaut bei diesem weiblichen Top bis zum Brustband.
Der Vergleich verlangt bei allen sechs Bundvarianten zusätzliche Dreiecke und prüft
weiter jedes ursprüngliche Dreieck samt Attributen. Die männliche Variante und die
GLB-Referenzen bleiben unverändert. Der Versionswechsel verwirft den alten Zuschnitt.

Der [Cache](../native/graphics/cloth/cache.cpp) im Worker behält den letzten
Zuschnitt und maximal acht neutrale Teile in Zugriffsreihenfolge. Schlüssel sind Version,
Körper, ID, alle Schnittwerte und Teilname einschließlich Bund. Die fertigen GPU-Meshes
nutzen zusätzlich den vorhandenen Figur- und Schichtschlüssel. Ein Farbwechsel benötigt
keinen neuen Zuschnitt. Beim Versionswechsel verwirft der Client auch die Grundschnitte.
Der [Plattencache](../native/graphics/cloth/disk.cpp) liegt im SDL-Benutzerverzeichnis
unter `RoleplayCity/crop-cache`. `RPC_CROP_CACHE` überschreibt den Pfad. Eine leere
Variable schaltet die Speicherung ab. Feste Dateinamen pro Körper und Teil begrenzen den
Bestand. Die Dateien enthalten keine Spielerkennungen oder individuellen Körperwerte.
Der Test prüft Neustart, Versions- und Maßänderungen, beschädigte Dateien, einen
nicht beschreibbaren Zielpfad und die Lebensdauer fertiger Aufträge. Bei Änderungen an Bauteilen, Grundschnitt oder Algorithmus
die Version in Lua erhöhen und den Client neu starten. Statisch platzierte Details passen
nicht automatisch zu beliebigen neuen Maßen. Bei einer Änderung ihrer Auflagefläche die
Referenzmaße aktualisieren und die Bauteile neu exportieren.

```sh
build/characters/venv/bin/python -B scripts/characters/corvane/blocks.py
```

## Messung auf macOS arm64 mit Metal

Ausgangspunkt war `bedc60eb`, CMake Release. Die Werte gelten für diesen Rechner und
diesen Prüfstand. Der native Vergleich prüft alle 132 Teile einschließlich aller fünf
zusätzlichen Hosenbünde der neun kurzen Tops pro Körper. Er gleicht Position und
Orientierung der Dreiecke, Materialrollen, UVs, Normalen, aktive Gewichte, Gelenke und
benannte Morphs ab. X-Werte unter 10⁻¹² m um die Mittellinie gelten als null. Für Normalen
und UV0 gilt 10⁻⁶ Toleranz. Der Test ändert außerdem Version, Körper und Saumlänge,
prüft die geänderte Geometrie und die Verdrängung aus dem Cache.

Die GLB-Prüfung deckt 63 Körperformen pro Modell ab. Die gesonderte Grafikprobe enthält
320 Ansichten mit Hose 60, neutraler, schmaler und breiter Figur, darunter Profil,
Unteransicht, Gehen, Sprint, Tragen, Winken und Sitzen. Zwei weitere Tafeln zeigen
die Katalogfarben und Muster von vorne und hinten. Der Vergleich ergab keine sichtbare
neue Hautdurchdringung oder fehlende Naht. Von 62.400.000 Pixeln der Posentafeln wichen
151 in mindestens einem RGB-Kanal um mehr als zehn Stufen ab, bei den Katalogtafeln
37 von 5.529.600. Die 20 Filmstreifen zeigen weitere 640 Zeitpunkte aus vier mit
60 Hz simulierten Abläufen je Schnitt und Körper. Dort lagen 132 von 54.912.000
Pixeln über derselben Schwelle. Die größte zusammenhängende Gruppe umfasste zwei Pixel mit
Achter-Nachbarschaft. Das schließt gemeinsame Fehler der Referenz und des Piloten
oder Fehler in ungeprüften Zwischenposen nicht aus.

### Aufwand

`crop-test bench` misst pro Kombination neun Durchgänge mit jeweils leerem nativem
Cache, einschließlich Einlesen der Daten, Standardhaut und gegebenenfalls Futter.
Der Betriebssystem-Dateicache wurde nicht geleert. Der warme Wert ist der Median der
Mittelwerte aus jeweils 1.000 Zugriffen auf dieselben Teile. Körperanpassung und GPU
sind in dieser ersten Messung nicht enthalten.

| Messgröße | Ergebnis |
| --- | ---: |
| Leerer Cache, neun Schnitte ohne 277, Spanne der Mediane | 2,09–3,33 ms |
| Leerer Cache, 277, Körper 1 / 2 | 8,16 / 8,02 ms |
| Warmer Cache, nur native Suche | 0,021–0,056 µs |
| Belegte Pufferkapazität je frischem Cache nach einer Kombination | 6,13–7,21 MiB |
| Maximales RSS des gesamten Benchmarkprozesses laut macOS time -l | 42,45 MiB |

Die zweite Messung umfasst `Wardrobe.fit` und GPU-Synchronisation. Pro Prozess zuerst
Top 16 laden, dann 270 bis 279 mit derselben Hose. Jeweils elf Wiederholungen und elf
Farbwechsel mit weiterhin referenziertem Mesh. Angegeben ist der Median aus drei
Prozessläufen. Beim GLB-Weg teilen sich jeweils zwei aufeinanderfolgende Schnitte eine
Bibliothek. Die Messung enthält weder das Zeichnen der Welt noch eine Netzwerklast.

| Anprobe in ms | GLB | Pilot |
| --- | ---: | ---: |
| Erste Wahl, Median aller 20 Kombinationen | 1,36 | 3,47 |
| Unverändert wiederholt, Median | 0,089 | 0,090 |
| Erste Wahl 277, Körper 1 / 2 | 1,49 / 1,91 | 8,67 / 9,35 |
| Erste Wahl 278, Körper 1 / 2 | 14,79 / 23,48 | 15,96 / 24,62 |
| Farbwechsel 278, Körper 2 | 7,86 | 7,74 |

Diese Anprobetabelle und die erste CPU-Messung beschreiben den synchronen Ausgangsstand
des Piloten vor Einbau des Workers.

### Messung mit Worker und Plattencache

Die letzten beiden Spalten von `crop-test bench` messen in µs bei geladenen Grundschnitten
die erste Erzeugung samt Speichern und das Laden in einen neuen Cache. Über die 20
Kombinationen betrug der Median der neunfachen Messreihen 4,54 ms (3,61–12,40 ms)
und 1,17 ms (0,92–1,98 ms). Der RAM-Zugriff lag bei 0,031 µs. Der gesamte Testprozess
mit mehreren Cache-Instanzen erreichte 67,73 MiB RSS. Die 42 tatsächlich benötigten
Dateien der Anprobe mit Hose 60 belegten 17.276.998 Byte.

Zwei aufeinanderfolgende Prozesse mit demselben anfangs leeren Cache benötigten bei
`check3d cloth crops` für die erste vollständige Anprobe im Median 6,15 und 2,79 ms.
Wiederholungen im selben Prozess lagen bei 0,107 ms. Diese Probe fordert den Schnitt direkt
an und wartet einschließlich GPU-Synchronisation. Bei 278 auf Körper 2 waren es 33,43
und 27,95 ms. Die Vorarbeit allein garantiert also keine 60 Bilder pro Sekunde.
Die Werte sind lokale Stichproben bei parallel laufenden Tests.

### Zehn gleichzeitige Ankünfte vor der Speicheroptimierung

Vergleich gegen `0585cf22` im Metal-Release-Build. Je ein Lauf mit leerem
Schnittcache und nach Neustart mit demselben Cache, ohne Leeren des Systemcaches.
Beide Builds verwenden dieselbe Testszene und dieselben Spielerzustände.
`varied` kombiniert beide Körper mit drei Altersstufen und drei Hauttexturen.
Die erste Zeit misst das längste CPU-seitige Rendern der ganzen Szene ohne
GPU-Synchronisation. Die anderen Zeiten laufen ab dem ersten Renderaufruf nach
dem Empfang der Spielerdaten. Alle Werte in ms, jeweils vorher → nachher.

| Szene | Cache | Spitze | Erste Figur | Alle angezogen |
| --- | --- | ---: | ---: | ---: |
| Standard | leer | 53,26 → 15,41 | 44,61 → 15,26 | 171,60 → 91,56 |
| Standard | warm | 55,60 → 15,40 | 51,04 → 13,20 | 157,71 → 89,80 |
| Gemischt | leer | 53,85 → 18,56 | 45,06 → 40,44 | 436,34 → 171,16 |
| Gemischt | warm | 55,51 → 18,80 | 52,38 → 38,10 | 425,97 → 169,20 |

Im Standardfall erschien die erste Figur im ersten Bild. Gemischt brauchte der
Client bei leerem Cache acht Bilder bis zur ersten sichtbaren Figur, insgesamt
27 statt elf Bilder bei kürzerer Gesamtdauer. Die Spitze liegt hier weiterhin
über dem Budget von 16,67 ms bei 60 Hz. Die Ladephase für Figuren und Kleidung
stieg von 154–156 auf 211–214 ms. Die maximale residente Prozessgröße laut
`/usr/bin/time -l` stieg in den Standardläufen um 32–35 MiB, bei gemischten
Figuren um 101–153 MiB. Das ist der Spitzenwert des gesamten Prozesses.

```sh
for scene in normal varied; do
    export RPC_CROP_CACHE="$(mktemp -d)"
    for pass in cold warm; do
        /usr/bin/time -l build/roleplaycity check3d loading arrivals "$scene"
    done
done
```

### Speicher bei Ankunft und Weggang

Vergleich mit `5b85ec64`, dem aktiven Pilotstand mit vier parallelen JPEG-Dekodern.
Beide Release-Builds liefen abwechselnd auf demselben Mac mit Metal. Die Probe
verwendet dasselbe Testskript und dieselben Spielerdaten. Ein Durchgang beginnt
mit `check3d loading` ohne Gäste. Für `normal` und `varied` kommen jeweils nach
dem ersten Stadtbild zehn Figuren mit den Tops 270–279 und Hose 60 hinzu.
Die Standardszene teilt sich Hautbilder, die gemischte Szene kombiniert beide
Körper mit drei Altersstufen und drei Hauttexturen. Der erste Prozess hat
einen leeren Schnittcache. Ein neuer Prozess nutzt danach denselben Cache.
System- und Treibercaches bleiben unangetastet.

Die Tabelle zeigt den Median der Spitzenwerte aus fünf separaten Prozessen pro
Fall und Stand. `/usr/bin/time -l` liefert die maximale residente Größe (RSS)
und den maximalen physischen Speicherbedarf (Footprint) des gesamten Clients.
Beide Größen überschneiden sich. Die Messung trennt den GPU-Anteil nicht ab.
Alle Werte in MiB, jeweils vorher → nachher. Differenzen vor dem Runden.

| Szene | Cache | Max. RSS | Max. Footprint | Ersparnis beim Footprint |
| --- | --- | ---: | ---: | ---: |
| Stadt ohne Gäste | leer | 684,2 → 608,3 | 1.543,6 → 1.407,1 | 136,6 |
| Standard | leer | 772,4 → 652,4 | 1.826,8 → 1.631,2 | 195,6 |
| Standard | warm | 764,0 → 649,7 | 1.819,0 → 1.622,4 | 196,5 |
| Gemischt | leer | 857,1 → 702,7 | 2.242,8 → 2.004,9 | 237,9 |
| Gemischt | warm | 842,7 → 688,0 | 2.238,0 → 1.990,6 | 247,4 |

Die Zeiten in ms stammen aus denselben Läufen. Die Spitze ist der Median
des jeweils längsten Renderaufrufs beim Eintreffen der Gruppe. Das Maximum
ist der längste einzelne Aufruf über alle fünf Läufe. Der Client misst die
ganze Szene auf der CPU ohne erzwungenes Warten auf die GPU. Die übrigen
Spalten zeigen die mediane Wartezeit ab dem ersten Renderaufruf nach dem
Empfang der Spielerdaten.

| Szene | Cache | Spitze | Maximum | Erste Figur | Alle angezogen |
| --- | --- | ---: | ---: | ---: | ---: |
| Standard | leer | 17,24 → 15,33 | 17,54 → 15,61 | 13,96 → 12,14 | 103,50 → 92,47 |
| Standard | warm | 16,88 → 15,77 | 17,74 → 16,54 | 14,15 → 13,00 | 100,77 → 95,34 |
| Gemischt | leer | 20,40 → 19,62 | 22,99 → 21,01 | 44,70 → 35,52 | 198,86 → 156,62 |
| Gemischt | warm | 20,40 → 19,02 | 20,96 → 22,42 | 43,57 → 33,12 | 207,19 → 151,95 |

Die Ladephase für Figuren und Kleidung ohne Gäste dauerte im Median
225 → 186 ms. In der gemischten Szene überschreiten einzelne Bilder
weiterhin das Zeitbudget von 16,67 ms bei 60 Hz. Die Messung gilt für
diesen Mac und die lokale Szene ohne echten Server.

#### Wiederholte Ankünfte

[Die Speicherprobe](../tests/crop_memory.py) lädt die Stadt und zeichnet 150
weitere Bilder. Pro Runde kommen die zehn gemischten Figuren zweimal. Nach der
ersten Abreise bleiben vier Bilder bis zur Rückkehr. Nach der zweiten Abreise
rendert der Client mindestens 120 Bilder und mindestens 0,7 s, danach 65 weitere
Bilder. Die Probe synchronisiert die GPU an den Messpunkten und fragt den
aktuellen `ri_phys_footprint` des Clients über macOS ab. Sie erzwingt keine
Lua-Speicherbereinigung. Durch die längere Laufzeit und das Nachladen der
Stadt sind diese Werte nur innerhalb der Wiederholungsprobe vergleichbar.

| Messpunkt | Footprint in MiB | RSS in MiB |
| --- | ---: | ---: |
| Stadt vor dem ersten Besuch | 1.866,6 → 1.694,3 | 745,0 → 666,1 |
| Erste Gruppe vollständig angezogen | 2.660,9 → 2.207,4 | 1.056,8 → 726,4 |
| Nach der ersten langen Pause | 2.405,1 → 1.839,3 | 879,5 → 731,5 |
| Nach der 14. langen Pause | 2.484,8 → 1.901,9 | 916,8 → 789,0 |

Je Stand lief eine Reihe mit 14 Runden und insgesamt 28 Gruppenbesuchen.
Nach vier Bildern Abwesenheit dauerte die Rückkehr bis zum letzten fertigen
Outfit im Median 21,54 → 23,43 ms. Nach der längeren Pause dauerte
es bis zur ersten sichtbaren Figur 2,32 → 22,60 ms, für alle zehn
Outfits 21,13 → 124,59 ms. Die individuellen Bilder müssen nach der
Freigabe erneut dekodiert werden. Die Warteschlange bleibt dabei aktiv.

Die längsten Renderzeiten während der langen Pausen lagen im Median bei
5,27 → 5,54 ms und im Maximum bei 5,82 → 5,75 ms. Das umfasst
auch andere Arbeiten der Szene und die reguläre Lua-Speicherbereinigung.

Am Ende lag der Footprint 582,9 MiB niedriger. Ein Teil davon entfällt
bereits auf die Stadt vor der ersten Ankunft. Bezogen auf diesen Ausgangswert
blieben nach der letzten Pause 618,2 bzw. 207,6 MiB zusätzlich belegt.
Die Probe deckt wiederkehrende Gruppen mit denselben Looks ab. Sie ist
kein Langzeittest mit ständig neuen Spielern und Tattoo-Kombinationen.

```sh
python3 -B tests/crop_memory.py --pairs 14 --source /Pfad/zum/Vergleichsstand
python3 -B tests/crop_memory.py --pairs 14
```

Der Vergleichsstand braucht seine eigenen Spiele- und Engine-Dateien sowie
`build/roleplaycity`. Die Tests stammen in beiden Fällen aus dem aktuellen
Stand. Ohne macOS-Speicherabfrage lässt sich die Szene mit
`build/roleplaycity check3d loading memory varied 14` wiederholen.

#### Einfluss der Dekodierung

Ein isolierter Vergleich des in raylib enthaltenen stb_image mit und ohne
`STBI_NEON` lieferte für alle 68 JPEGs in `assets` bytegleiche Pixel.
Für die 36 Hautbilder lag der Median aus drei Durchgängen mit abwechselnder
Reihenfolge bei 16,87 und 11,59 ms pro JPEG aus dem RAM. Im optimierten Client
mit identischem Lua-Code waren alle zehn gemischten Figuren im Median nach
194,41 und 159,13 ms angezogen. Die längsten Renderaufrufe lagen bei 19,05
und 19,00 ms. Das sind je drei Kalt- und Warmstarts zusammen.

#### Gegenproben

- 62 Bildpaare aus Anproben, Übersichten und Bewegungsstreifen mit beiden
  Körpern zeigen gegenüber dem aktiven Pilotstand `5b85ec64` 541 von
  122.841.600 Pixeln mit mehr als zehn Stufen Abweichung in mindestens einem
  RGB-Kanal. Die größte zusammenhängende Gruppe hat fünf Pixel. Bei der
  separaten Gurtprobe weichen die Farbkanäle höchstens um eine Stufe ab.
- Gegenüber den ursprünglichen GLBs weichen 35.209 Pixel stärker ab.
  Davon entfallen 35.007 auf die drei Einzeltafeln für Top 278 am weiblichen
  Körper und die zugehörige Übersicht. Hier enthält der Pilot bereits die
  Korrektur der sichtbaren Stufe am Bauch.
- Die Probe ohne die zehn Crop-GLBs erzeugt 42 Cache-Dateien für die
  vollständige Anprobe. Die Ankunftsszene nutzt 21 und bleibt nach einem
  Neustart bei 21. Der GLB-Rückfall lädt mit `RPC_CROP_PILOT=0`.
- Geprüft wurden außerdem 488 Futterkombinationen, 70 Bewegungsproben,
  die Zuordnung von Tattoos und die Freigabe gemeinsam genutzter Texturen.
  OpenGL wurde auf demselben Mac für Ankunft und Passform von 278 geprüft.
  Für Windows und Linux liegen keine Laufzeitmessungen vor.

### Frühere Messung ohne vorbereitete Hauttexturen

`check3d loading arrivals` speist nach dem ersten Stadtbild zehn simulierte Spieler
mit den zehn Schnitten in den Client ein und entfernt sie anschließend. Die Probe prüft
den Weg über Polling, Figurenverwaltung, Szenenaufbau und Zeichnen ohne echten Server.
Mit sofortigem Aufbau aller Übergangsfiguren dauerte der erste Renderaufruf 139,61 ms.
Mit gestaffeltem Aufbau waren alle zehn Outfits bei leerem Cache nach elf Bildern
und nach Neustart nach zehn Bildern fertig. Der längste Renderaufruf betrug 57,84
bzw. 57,04 ms. Die Werte umfassen die ganze Szene ohne erzwungenes GPU-Warten.
Weitere Optimierung der ersten Körper- und Materialanprobe bleibt nötig.
Die Fernstufe spart Zeichenarbeit, beschleunigt aber nicht den Aufbau der Körper.
Die folgende Messung trennt die Körpervereinfachung von der Materialumstellung.

### Vereinfachte Körper

Im SDL-GPU-Client des Piloten berechnet [body_lod.cpp](../native/graphics/body_lod.cpp)
beim ersten Bedarf pro Rig und Hautteil eine zweite Dreiecksliste im Hintergrund.
Bis sie bereit ist, bleibt die volle Geometrie sichtbar. Der OpenGL-Referenzrenderer
verwendet weiterhin das volle Mesh. Mit `RPC_BODY_LOD=0` lässt sich die Vereinfachung
auch beim SDL-Renderer getrennt von der Stoff-Fernstufe abschalten.

Der Algorithmus fasst kurze Kanten bis 9 mm in bis zu fünf Durchgängen zusammen.
Offene Ränder und UV-Nähte sind gesperrt. Er prüft Nachbarschaft und Orientierung
auf dem neutralen Körper. Kopf und Hände verwenden weiterhin die ursprünglichen
Vertexdaten einschließlich Gelenkgewichten, UVs und Gesichtsmorphs. Das spart eine
zweite Kopie der Vertexdaten. Der zusätzliche GPU-Indexpuffer entsteht beim ersten
Fernbild und kostet für das kombinierte Mesh rund 109 KiB pro eigenständigem SkinMesh.
Die folgenden Werte isolieren die Vereinfachung von Kopf und Händen.

| Kopf und Hände | Volle Geometrie | Fernstufe | Unveränderte Randkanten |
| --- | ---: | ---: | ---: |
| Körper 1 | 40.310 | 18.586 | 1.906 |
| Körper 2 | 40.724 | 18.676 | 1.856 |

`body-lod-test` prüft zusätzlich die getrennten Varianten `skinHead` und `skinHands`,
die Indexgrenzen, die Orientierung der Randkanten und doppelte gerichtete Kanten.
Für den Bildvergleich mit Top 278 und Hose 60 erzwingt die Probe 35 m LOD-Entfernung
bei gleicher naher Kamera, schmaler und breiter Figur, Sprint, Winken und Sitzen.
Auf beiden Tafeln zusammen änderten sich 1.608 von 3.120.000 Pixeln um mehr als
zehn Stufen in mindestens einem RGB-Kanal. Die Probe deckt keine beliebigen
Kombinationen aus Gesichtsmorphs, Mimik und Gelenkstellungen ab.

```sh
cmake --build build --parallel 4 --target roleplaycity body-lod-test
build/body-lod-test
export RPC_CROP_CACHE="$PWD/build/body-cache"
for mode in 0 1; do
    RPC_OUTFIT_LOD=0 RPC_BODY_LOD=$mode build/roleplaycity check3d cloth 278 60 lod
    RPC_OUTFIT_LOD=0 RPC_BODY_LOD=$mode build/roleplaycity check3d cloth 278 60 crowd 35
done
```

Der Metal-Test mit 80 animierten Figuren nutzt dieselbe Kamera und dieselbe
Material-Fernstufe. Nach 30 Aufwärmbildern misst er 90 Bilder mit GPU-Synchronisation.
In zwei Läufen pro Variante lagen die Mediane bei 10,47 und 10,40 ms mit voller
Geometrie sowie 8,58 und 8,64 ms mit reduzierter Geometrie. Das entspricht rund 17 %
weniger Bildzeit in dieser Szene ohne Welt und Netzwerk. Die Messung erfasst weder
die Kosten der ersten Anprobe noch die Leistung auf anderen Geräten.

### Übrige Hautflächen und Kleidung

Der Pilot verwendet auch vereinfachte Haut- und Kleidungsflächen.
[Der Worker](../native/graphics/outfit_lod.cpp) verarbeitet jedes neu angepasste Mesh nach
der Figur- und Schichtanpassung. Die zweite Dreiecksliste lebt mit dem angepassten Mesh.
Bis sie fertig ist oder falls mehr als 32 MiB Eingangsdaten warten würden, bleibt
das volle Mesh aktiv. Die Grenze betrifft wartende Eingaben, nicht den gesamten
Arbeitsspeicher. Teile unter 256 Dreiecken, Tattoo-Auswahl und aufgesetzte Applikationen
bleiben unverändert. Unter 5 % Ersparnis entfällt der zusätzliche GPU-Puffer.

Kanten unter 26 mm sind Kandidaten, wenn der Abstand zur Tangentialebene am jeweils
anderen Ende höchstens 1,5 mm beträgt. Diese lokale Prüfung begrenzt nicht die
Gesamtabweichung über mehrere Durchgänge. Offene Ränder sowie Übergänge der Materialrolle,
des stärksten Gelenks und der Fixierung sind gesperrt. Der native Test prüft diese
Übergänge auf einer zusammenhängenden Fläche.

Vergleich mit unveränderter Kopf- und Handstufe bei erzwungenen 35 m, je acht Ansichten
pro Körper und Outfit mit schmaler und breiter Figur, Sprint, Winken und Sitzen.
Die Prozentwerte beziehen sich auf die Summe der Dreiecke pro Gruppe vor der Reduktion.

| Outfit | Übrige Haut Körper 1 / 2 | Kleidung Körper 1 / 2 |
| --- | ---: | ---: |
| 270–279 mit Hose 60 | −31,5 / −33,1 % | −17,4 / −17,2 % |
| Kleid 25 | −31,2 / −32,9 % | −16,1 / −16,3 % |
| Mantel 31 | −39,2 / −40,0 % | −13,1 / −13,8 % |

Bei den zehn Tops wichen 60.529 von 31.200.000 Pixeln der vergrößerten Tafeln
um mehr als zehn RGB-Stufen in mindestens einem Kanal ab. Das ist keine Garantie
gegen Clipping in anderen Kombinationen. Vor der weichen Blende bei der Wimpernprobe mit Top 278 änderten
sich zwischen 7,99 und 8 m auf beiden Tafeln zusammen 107 von 3.120.000 Pixeln
über derselben Schwelle. Dieser frühere Wechsel war hart.

```sh
export RPC_BODY_LOD=1 RPC_CROP_CACHE="$PWD/build/body-cache"
for mode in 0 1; do
    RPC_OUTFIT_LOD=$mode build/roleplaycity check3d cloth 278 60 lod
    RPC_OUTFIT_LOD=$mode build/roleplaycity check3d cloth 278 60 crowd 35
done
build/roleplaycity check3d cloth 278 60 lod 7.99
build/roleplaycity check3d cloth 278 60 lod 8
```

Der Metal-Test mit 80 Figuren ergab über drei Läufe pro Variante einen Median
der Bildzeitmediane von 9,16 ms ohne und 8,66 ms mit der zusätzlichen Vereinfachung.
Das sind rund 5,4 % in dieser isolierten Szene. Der Abstand liegt in der Größenordnung
der Schwankungen einzelner Läufe. Die Werte stammen aus einer eigenen Messreihe
und lassen sich nicht mit der früheren Kopf- und Handmessung addieren.

### Download der ersten Pilotversion

Das Release-Archiv komprimiert jede Datei einzeln mit ZIP Deflate. Die zehn GLBs
belegen roh 23.432.972 Byte und im Vergleichs-ZIP 12.833.183 Byte. Die zwei
Grundschnitte, 16 Bauteildateien und die Lua-Schnitte belegen im ZIP 1.478.223 Byte.
Der gleich gebaute Client wächst komprimiert um 133.378 Byte, die sechs geänderten
Lua-Module zusammen um 1.391 Byte. Bei einem Paket ohne die zehn GLBs ergibt das
**11.220.191 Byte oder 10,70 MiB weniger**, rund 87,4 % des bisherigen Crop-Pakets.
Die Referenzen bleiben im Worktree. Wenn beide Wege gemeinsam ausgeliefert würden,
wäre das Paket rund 1,54 MiB größer. Am Release wurde nichts geändert.

Gegenüber dem bereits aktivierten Pilotstand `5b85ec64` kommen für die
Speicheroptimierung im macOS-Release-Build komprimiert 11.145 Byte für den
Client und 1.132 Byte für Lua hinzu. Die Asset-Größen bleiben gleich.

## Weitere Migration

1. Zunächst die Anpassung und den Upload für 278 getrennt messen. Die erste Darstellung
   vieler neuer Körper und die Übergänge der Fernstufe im Spiel unter Last prüfen.
2. Danach einfache Tops desselben Grundschnitts in kleinen Gruppen vergleichen.
   Die Referenzen erst aus dem jeweiligen Download nehmen, wenn Bund, Schichten,
   Bewegungsdaten, Bildvergleich und Zeitbudget bestehen.
3. Für weite Ärmel und lose Säume zuerst die Distanzberechnung und Bindung von
   `layers_drape.py` portieren. Für Hosen und Röcke eigene Grundschnitte, Sitzformen
   und Marker prüfen. Komplexe Beschläge dürfen separate Bauteile bleiben.

Es wurde keine weitere Kategorie umgestellt.
