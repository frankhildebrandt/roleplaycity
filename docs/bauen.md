# Vom Blender-Modell auf die Insel

Die lokale Bauansicht arbeitet auf demselben Gelände wie das Spiel. Du kannst einen Platzhalter verteilen, das Modell später in Blender bauen und mit **F5** alle Vorkommen aktualisieren. Die Bauansicht startet ohne Server und ohne Sprachgeräte.

![Bauansicht am Silbersee mit Katalog und Platzierungsvorschau](bauansicht.png)

## In zwei Minuten zum ersten Objekt

1. Im entpackten Paket **Bauansicht.command** auf dem Mac oder **Bauansicht.cmd** unter Windows starten. Aus dem Quellcode geht es mit `./build/roleplaycity workshop` oder `.\build\Release\roleplaycity.exe workshop`.
2. **Tab** drücken, **Bauflächen** wählen, **B04 · Am Mühlbach** anklicken und die Reise bestätigen. Das Grundstück ist eben. Der Ankunftspunkt in der Mitte bleibt frei.
3. Im Katalog **Pavillon** wählen. Über dem Feld erscheint ein Entwurf mit vier Pfosten und Dach. Mit dem Mausrad heranzoomen, mit **Q/E** drehen, per Linksklick setzen. Den Cursor danach zur Seite bewegen, um die nächste Vorschau vom gesetzten Objekt zu unterscheiden.
4. Zum Ausprobieren in Blender [pavillon.blend](../examples/blender/pavillon.blend) öffnen. Mit dem unten beschriebenen Export als `pavillon` ausgeben. Zurück in die Bauansicht wechseln und **F5** drücken. Das Modell übernimmt die Position und Drehung des Entwurfs. Auf dem Mac können für Funktionstasten zusätzlich **fn** oder die Globustaste nötig sein.
5. Mit **F3** die Kollisionen prüfen und **Lua speichern** anklicken. Das Spiel anschließend neu starten und über **Tab** zur selben Fläche reisen. Zum Testen kannst du auch schon vor dem Blender-Export speichern.

![Das exportierte Pavillon-Modell mit fünf Kollisionskörpern](pavillon.png)

## Steuerung

| Eingabe | Wirkung |
| --- | --- |
| WASD, mit Shift schneller | Kameraziel in der Landschaft bewegen |
| Rechte Maustaste ziehen, Mausrad | Kamera drehen und neigen, Abstand ändern |
| Linksklick im Modus Platzieren | Weitere Instanz des gewählten Modells setzen |
| Auswählen, Objekt anklicken, Ziel anklicken | Objekt aus dem Bauplan versetzen. Esc bricht den Vorgang ab |
| Q / E, mit Shift | Um 15° oder 1° drehen. Für ein bestehendes Objekt erst die Verschiebung beginnen |
| T / 0 | Höhe an der Kollisionsfläche unter dem Mauszeiger übernehmen oder zum Boden zurückkehren |
| R / F, mit Shift | Objekt um 10 cm oder 1 cm höher bzw. tiefer platzieren |
| Entfernen / Rückschritt | Objekt unter dem Zeiger im Auswahlmodus oder während des Versetzens löschen |
| G / F3 | 50-cm-Raster umschalten, Kollisionskörper anzeigen |
| Z / Y | Änderung zurücknehmen oder wiederholen |
| Tab / H | Inselkarte oder Hilfe öffnen |
| F5 | Aktives [Lua-Paket](lua-pakete.md) neu laden, sonst Modelle, Katalog und Platzierungsmodule neu einlesen |
| M | Die lokale MCP-Verbindung für die Bauansicht ein- oder ausschalten |
| Eingabe / X | Angebotskarte des Pakets prüfen / Vorschau entfernen |
| Strg oder Cmd + S / C | Lua-Datei speichern oder vollständigen Bauplan in die Zwischenablage kopieren |
| Esc | Dialog schließen oder Bauansicht beenden. Bei ungesicherten Änderungen zum Verwerfen erneut drücken |

Der grüne Rahmen markiert die Grundfläche der Vorschau. Die kurze Linie weist nach vorne. Rot bedeutet, dass die geprüfte Position blockiert ist. Mit **F3** siehst du die Boxen der platzierten Objekte in Gold, andere Hindernisse in Hellblau. Prüfe bei breiten Gebäuden auch die Ecken. Die Bauansicht prüft Überlappungen, Straßen, Wasser und Ankunftspunkte stichprobenartig. Sie ebnet das Gelände nicht automatisch ein und erkennt keine zugestellten Fluchtwege.

## Wo die Daten liegen

- [bauplan.lua](../games/linden/placements/bauplan.lua) enthält die editierbare Liste. **Lua speichern** ersetzt diese Datei über eine temporäre Datei. Eine zwischenzeitlich extern geänderte Datei wird nicht überschrieben. In diesem Fall den Entwurf mit **Strg/Cmd+C** sichern und die Änderungen außerhalb der Bauansicht zusammenführen. Ein unveränderter Bauplan erlaubt **F5** auch mit ungespeicherten Objekten.
- [catalog.lua](../games/linden/placements/catalog.lua) ordnet einer ID optionale Platzhalter und Sitzplätze zu. Alle importierten Objekte erscheinen nach **F5** automatisch im Katalog.
- [silbersee.lua](../games/linden/placements/silbersee.lua) zeigt die feste Gruppe mit Seehaus, zwei Bänken, drei Stühlen und sechs Bäumen. Solche Gruppen bleiben im Spielcode. Sie sind in der Bauansicht sichtbar und kollidieren, die Auswahl bearbeitet ausschließlich den Bauplan.

Die Datei `bauplan.lua` gehört dem Editor. Eigene Logik, Kommentare und Schleifen in ein separates Modul schreiben. Zum Beispiel als `games/linden/placements/muehlbach.lua` speichern und in [placements/init.lua](../games/linden/placements/init.lua) neben `lakeside(objects)` mit `require("games.linden.placements.muehlbach")(objects)` laden.

```lua
return function(objects)
    local hof = objects:group({x = 805, z = -1412, yaw = 15})
    hof:place("pavillon", {})
    hof:place("bank", {x = -1, z = -0.8, yaw = 12})
    hof:row("stuhl", {x = -1.5, z = 4, count = 3, dx = 1.4, yaw = 180})
    hof:place("kiefer", {x = 7, z = -2, scale = 1.2})
end
```

Die Gruppenposition ist der Drehpunkt. Positionsangaben darin sind lokal in Metern. Für einen Einzelpunkt geht auch `objects:place("bank", {x = 805, z = -1412, yaw = 15})`. Verwende jeweils eine Variante, um Doppelbelegungen zu vermeiden. Osten liegt auf +X, Süden auf +Z. Die Höhe kommt vom Gelände, `lift` versetzt sie in Metern. Bei 0° zeigt die Vorderseite nach Süden, bei 90° nach Osten. `scale` skaliert das gesamte Modell gleichmäßig. Sitzhöhe und Figurenanimation sind für Möbel in Originalgröße abgestimmt.

### Platzhalter vor dem Modell

Folgenden Eintrag in die Katalogfunktion setzen. Die Boxen sind in Metern relativ zum Ursprung definiert. `x`, `y` und `z` bezeichnen die Mitte, `w`, `h`, `d` die vollen Abmessungen. Ohne `y` steht die Box auf dem Boden.

```lua
objects:define("infotafel", {
    draft = {
        {w = 0.14, h = 2, d = 0.14, color = 0x684934},
        {y = 1.7, w = 1.4, h = 0.7, d = 0.09, color = 0x286657},
    },
})
```

Beim nächsten Laden ersetzt der Import mit der ID `infotafel` automatisch die Entwurfsgeometrie **und** ihre Kollisionsboxen. Den Ursprung beim Modellieren beibehalten. Dadurch bleiben alle bisherigen Positionen verwendbar.

## In Blender vorbereiten

Die [fünf Quelldateien](../examples/blender/) enthalten die Texturen, soweit das jeweilige Modell welche nutzt. Öffne das [Seehaus](../examples/blender/seehaus.blend) für einen begehbaren Grundriss oder [Bank](../examples/blender/bank.blend), [Stuhl](../examples/blender/stuhl.blend) und [Kiefer](../examples/blender/kiefer.blend) für kleine Objekte. Die Kiefer dient nur als Beispiel, im Spiel wächst `kiefer` aus den [Formen des Waldes](../games/linden/placements/pine.lua). Im Outliner sind die einfacheren Detailstufen und die Kollisionskörper anfangs ausgeblendet.

1. Pro Objekt-ID eine eigene Szene anlegen. Ein Blender-Meter entspricht einem Spielmeter. Der Szenenursprung liegt am Boden am gewünschten Drehpunkt. In Blender zeigen X nach Osten, Y nach Norden und Z nach oben. Die Vorderseite zeigt nach −Y. Der Export mit **+Y oben** erledigt die Umrechnung.
2. **Objekte** benennen. `LOD0_Wand` ist die Nahansicht. Ein sichtbares Mesh ohne Präfix zählt ebenfalls als LOD0. Optional folgen `LOD1_Wand` und `LOD2_Wand`. Jede Stufe muss das gesamte sichtbare Objekt am selben Ort darstellen. Keine Stufe überspringen. Ein Collection-Name allein genügt nicht.
3. Mit [Principled BSDF und der ersten UV-Karte](https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html) arbeiten. Der Importer übernimmt die deckende Grundfarbe oder eine eingebettete PNG-/JPEG-Textur am Eingang **Base Color** sowie [Rauheit, Metall und Relief](#rauheit-metall-und-relief). Lineare Filterung und Wiederholung verwenden. Holz, Schilder und andere prozedurale Materialien vorab in die Farbtextur backen. Klare Scheiben hängt erst das Spiel in die [offenen Fenster](grafik.md#durchsichtige-scheiben), beim Seehaus in der Nahansicht. Die entfernteren Stufen zeigen gemalte.
4. Pro Kollisionskörper einen eigenen geschlossenen Würfel anlegen, passend skalieren und z. B. `COL_Wand_L` nennen. Nur um die Hochachse drehen. Keine Fasen, Unterteilungen oder zusammengefügten Boxen. Diese Objekte werden beim Import aus dem sichtbaren Modell entfernt.
5. Transformierte Kinder unter einem gemeinsamen Ursprung sind möglich. Auf angewandte Modifikatoren achten. Der Import ist für statische Dreiecksnetze ausgelegt. Animationen, Skins, transparente Blätter, Vertexfarben und Kompression gehören noch nicht zum unterstützten Umfang.

### Dünnes Glas

Beim leeren [Wasserglas](../examples/kneipe/drinks.py) und [Kelch](../examples/restaurant/tableware.py) zuerst die Innenwand mit nach innen gerichteten Normalen anlegen, danach die Außenwand mit nach außen gerichteten Normalen. Beide Wände gehören in jeder Detailstufe in dieselbe Materialgruppe. So sieht man durch die Öffnung die Innenwand und von der Seite beide Wände in der richtigen Reihenfolge. Die Wände oben an den gerundeten Rand und unten an den Boden anschließen. Rand, Boden und Stiel bleiben deckend. Beim vollen [Pils](../examples/kneipe/drinks.py) genügt eine Außenwand um das deckende Bier und den Schaum.

Das Wandmaterial muss genau `RPC_thin_glass` heißen. In Blender **Backface Culling** einschalten, die Darstellung auf **Blended** stellen und am Principled BSDF **Metallic** auf 0 setzen. **Base Color** und **Roughness** sind feste Werte. **Alpha** liegt zwischen 0 und 1, beide Grenzen ausgeschlossen. Der GLB-Export muss `alphaMode: "BLEND"` und den Alphawert in `baseColorFactor` enthalten. Texturen, Emission und beidseitige Flächen sind hier ausgeschlossen. Andere transparente Materialien lehnt der Importer ab.

Für eine gewünschte Durchlässigkeit `T` durch zwei Wände ist **Alpha** je Wand `1 − √T`. Beim Becher ergibt das rund 0,128 für 76 % Durchlässigkeit, beim Kelch 0,117 für 78 %. Beim Pils gilt 0,16 für eine Wand. Eine dunkle, leicht kühle Grundfarbe wie linear RGB (0,12, 0,14, 0,15) lässt wenig Streulicht zu. Das hält das Glas vor dunklen Wänden auch mit HDR klar. Der [Bildtest](../tests/thin_glass_graphics.lua) misst den Kontrast vor zwei Hintergründen und mit HDR zusätzlich den Blick durch die Öffnung.

Das Spiel beleuchtet die Wand wie andere Objekte und zeichnet sie nach den deckenden Flächen und Figuren von hinten nach vorn. Nebeneinander sortierte Kopien derselben Wand können sich einen Zeichenaufruf teilen. Die Sortierung gilt je Objekt. Sich durchdringende Gläser können daher falsch erscheinen. Die Wand bricht kein Licht, schreibt keine Tiefe und wirft keinen Schatten. Boden, Rand und Stiel werfen weiterhin Schatten.

### Fugen in Böden

Eine Fuge ist schon nach wenigen Metern schmaler als ein Bildpunkt. Als echter Spalt oder als dünne Leiste zerfällt sie dann in Punkte. Deshalb Bretter und Platten ohne Lücke aneinandersetzen und die Fuge anders zeigen:

- **Importierte Modelle:** Die Fuge in die Farbtextur malen, zum Beispiel an den Rand eines Bretts, siehe `planks` in [oberflaechen.py](../examples/cafe/oberflaechen.py). Kleinere Stufen der Textur machen sie von allein blasser.
- **Geometrie in Lua:** `g:joint(x, y, z, breite, tiefe, dunkelheit, drehung)` legt eine dunkle Linie knapp über einen ebenen Boden. Die längere Seite ist ihr Verlauf, die Dunkelheit liegt zwischen 0 und 1. [joints.glsl](../shaders/joints.glsl) macht sie so breit wie einen Bildpunkt und im selben Maß blasser. Im [Baukasten](../games/linden/scenery/buildings/kit.lua) heißt sie genauso.

### Leuchtende Flächen

Lampenschirme, Schilder und Displays bekommen ein eigenes Material mit **Emission**. Die Farbe ist dieselbe Bilddatei wie bei **Base Color** oder ein fester Farbwert ohne Bild. Eine andere Bilddatei lehnt der Importer ab, weil das Spiel nur ein Farbbild je Material liest. Die Stärke darf bis 16 gehen. Als Anhalt nutzen die Python-Bausätze 1,2 für Displays, 2,2 für Schilder und 4 für Lampen. Die Fläche leuchtet erst, wenn die Laternen angehen, und beleuchtet ihre Umgebung nicht. Dafür gehört ein Licht in den [Lichthaken](grafik.md#lampen).

### Stoff im Wind

Eine Fahne, ein Behang oder ein Laken bewegt sich, sobald die Modell-ID in [cloth.lua](../games/linden/placements/cloth.lua) steht. Alle Maße gelten in Metern des Modells:

- `flag` ist der Rand des Masts. Alles rechts davon weht entlang X.
- `hem` ist die Oberkante eines leichten Behangs, `sheet` die eines schweren Tuchs. Alles darunter schwingt.
- `low` und `back` schließen Pfosten und Wand aus, die tiefer oder weiter hinten liegen.

Der Stoff braucht Unterteilungen in seiner freien Richtung, sonst bleibt er steif. Mehr dazu steht unter [Stoff im Wind](grafik.md#stoff-im-wind).

### Rauheit, Metall und Relief

Alle Angaben sind freiwillig. Ein Material mit Rauheit 1 und Metall 0 bleibt matt. Blender setzt neue Materialien auf Rauheit 0,5, das ergibt im Spiel sichtbaren Glanz. Für matte Stoffe, Putz und Papier den Wert deshalb auf 1 stellen.

- **Roughness** und **Metallic** gelten als Zahl oder als gepacktes glTF-Bild. Darin liegen Verschattung in Rot, Rauheit in Grün und Metall in Blau. Eine Verschattungskarte ist nur zusammen mit Rauheit und Metall im selben Bild möglich.
- **Normal Map** als Tangentenraum-Karte mit Grün nach oben, Stärke bis 4. Alle Karten nutzen die erste UV-Karte. Tangenten im Export sind nicht nötig.
- Jede Karte kostet Speicher und Ladezeit. Sinnvoll ist sie bei Oberflächen, vor denen Spielfiguren stehen bleiben, etwa Holz, Fliesen und Leder.

Python-Bausätze beschreiben das mit [Finish](../examples/finish.py). Farbfelder erhalten ihre Werte über eine zweite Palette und brauchen dafür keine weitere Materialgruppe. Aus der Helligkeit eines Musters entstehen Relief und Fugen. Der [Salon Küstenschnitt](../examples/friseur/material.py) ist das erste Set damit.

```python
FINISHES = {BRASS: Finish(.30, 1), walnut: Finish(.44, depth=1.6)}
source(models, FINISHES)
```

### Direkt exportieren

In Blender 4.5 unter **Einstellungen → Add-ons → Von Festplatte installieren** die einzelne Datei [roleplaycity_blender.py](../scripts/objects/roleplaycity_blender.py) wählen und aktivieren. In den Add-on-Einstellungen einmal den **absoluten, lokalen Stammordner** des eigenen Projekts oder des entpackten Spiels wählen. Dort müssen `scripts/objects/` und `assets/objects/` liegen. Das Add-on führt den Python-Importer genau dieses Projekts aus. Nur eigene oder vertrauenswürdige Ordner verwenden.

**Datei → Exportieren → RoleplayCity Objekt** übernimmt alle Meshes der aktiven Szene, einschließlich ausgeblendeter Stufen und Kollisionen. Namen wie `bank` oder `haus_am_see` verwenden. Die ID beginnt mit einem kleinen ASCII-Buchstaben, danach sind auch Ziffern und Unterstriche erlaubt. Vor dem Ersetzen einer vorhandenen ID die Checkbox zum Überschreiben aktivieren. Ein Export unter einer neuen ID erzeugt eine weitere Katalogzeile. Zum Wechsel vom Entwurf zum fertigen Modell dieselbe ID verwenden.

### Über eine GLB-Datei

Ohne Add-on in Blender **Datei → Exportieren → glTF 2.0**, Format **GLB**, wählen. Alle Detailstufen und Kollisionskörper einschließen. UVs, Normalen und Materialien exportieren, Animationen und Draco ausschalten. Die Eingabedatei separat ablegen. Dann im Projektordner mit Python 3.9 oder neuer konvertieren. Unter Windows ggf. `py -3` verwenden.

```sh
python3 scripts/objects/import_asset.py pfad/zum/pavillon.glb pavillon
```

Die Kommandozeile aktualisiert die angegebene ID direkt. Für einen Probelauf `--output build/probe` ergänzen. Das Ergebnis besteht aus `assets/objects/pavillon/model.glb` und `manifest.lua`. Die erste Datei enthält die optimierte Geometrie und Texturen. Die zweite liefert Abmessungen, Detailstufen und Kollisionsboxen. Die ursprüngliche Blender-Datei bleibt die bearbeitbare Quelle.

## Wann sich Greenware und Marmor lohnen

Das [Café Linde](cafe-linde.md) zeigt den vollständigen Ablauf vom leeren Erdgeschoss bis zur einzeln platzierbaren Tasse. Die Anleitung enthält die Modell-IDs, passende Höhen und ein Lua-Beispiel.

Blender bleibt der direkte Weg für Einzelstücke, freie Modellierung und die visuelle Kontrolle vor dem Export. Für Serien mit vielen Varianten lohnt sich ein Modellrezept als Text. Ein Agent kann die Parameter ändern und die Modelle ohne Grafikfenster neu erzeugen. Client und Server brauchen dafür keine neuen Abhängigkeiten.

- **[Greenware](https://pypi.org/project/greenware/0.1.7/)** eignet sich für maßabhängige Bauteile, Möbel und Vegetation. Beim Silbersee-Test passte das Python-Rezept für die Bank bei 1,48 m, 1,86 m und 2,18 m Breite die Sitzpunkte und Kollisionsboxen mit an.
- **[Marmor](https://github.com/AndreaDev3D/Marmor/releases/tag/v0.7.0)** eignet sich für Ausstattungsgegenstände mit Beschriftungen und Gebrauchsspuren. Beim Fahrkartenautomaten bündelte es die Oberflächen in einem Texturatlas. Die Materialwahl lässt sich im Rezept für weitere Varianten ändern.

**Importtest am Silbersee.** Der [Importer](../scripts/objects/import_asset.py) lehnte alle sieben unveränderten Nahmodelle ab. Je nach Modell enthielten sie zusätzliche Materialtexturen, Leuchteffekte oder Vertexfarben. Nachdem wir bei den beiden Bänken nur die Grundfarbtexturen beibehalten und die drei Detailstufen je Bank in einer GLB zusammengeführt hatten, gelang der Import. Bei jeweils 3.216 Dreiecken in der Nähe ergaben sich vier Materialgruppen für Greenware und eine für Marmor. Die Auswirkung auf die Bildrate muss im Spiel gemessen werden.

**Für den Spiel-Export** die gewünschten Details in die deckende Grundfarbe einbacken und die Objekte [wie in Blender beschrieben](#in-blender-vorbereiten) mit `LOD0_`, `LOD1_` und `LOD2_` benennen. Beide Testimporte hatten ohne `COL_`-Objekte null Kollisionsboxen. Deshalb die Körper aus Greenware-Metadaten oder Marmor-Hüllen als aufrechte `COL_`-Boxen nachbilden, Sitzplätze in [catalog.lua](../games/linden/placements/catalog.lua) eintragen und die Kollisionen mit **F3** prüfen.

## Begehbarkeit und Leistung

**Der Server prüft ausschließlich die Kollisionsformen.** Für eine Tür zwei schmale Wände mit einer Lücke modellieren. Die Spielfigur hat 0,32 m Radius. Die lichte Breite sollte deutlich über 0,64 m liegen, die Unterkante des Türsturzes über 2,08 m. Bei Bäumen genügt oft eine Box um den Stamm. Ohne `COL_` bleibt ein importiertes Objekt durchlässig. Die Kamera berücksichtigt die Höhe der Boxen. Eine offene Tür lässt sich separat in Lua um eine interaktive Türlogik ergänzen.

**Regenschutz.** Überdecke den Innenraum und gegebenenfalls das Vordach mit einem waagerechten Kollisionskörper. Beim [Seehaus](../examples/blender/seehaus.blend) beginnt `COL_Roof` 3,80 m über dem Boden. Die Oberkante liegt am First. Für Innenhöfe oder offene Dachabschnitte nimm mehrere Boxen und lass die Öffnung frei. Die [Regentropfen](wetter.md#darstellung-und-prüfung) enden auf der höchsten festen Fläche. Prüfe mit **F3** die Höhe und Abdeckung.

Die Füße folgen dem Gelände. Ein Fußboden als große Kollisionsbox würde den Eingang versperren. Lege sichtbare Böden knapp über ebenem Terrain an. Für Gebäude empfehlen sich die vorbereiteten [Bauflächen](insel.md).

Bei der [Stadtwache](polizei.md) beschreibt [etagen.lua](../games/linden/placements/polizei/etagen.lua) zusätzlich die Höhe der Geschosse, den Treppenverlauf und je Geschoss einen eigenen Sitzplan. [levels.lua](../games/linden/levels.lua) führt die Spielfigur zwischen den Etagen. Ein importiertes Treppenmodell allein erzeugt noch keinen begehbaren Aufstieg. Für eigene mehrstöckige Gebäude muss der Weg im Lua-Bausatz festgelegt werden.

Für einen bytegenauen Vergleich des Seehauses und der [Klinikgebäude](krankenhaus.md#quellen-und-export) mit den eingecheckten Spielmodellen verwende Blender 5.2.4 LTS und das Projekt-Add-on.

| Objekt | LOD0 | LOD1 | LOD2 | Kollisionsboxen |
| --- | ---: | ---: | ---: | ---: |
| Seehaus | 6.156 | 1.492 | 268 | 16 |
| Sitzbank | 2.660 | 432 | 192 | 1 |
| Stuhl | 1.364 | 240 | 120 | 1 |
| Kiefer | 2.984 | 936 | 254 | 1 |
| Pavillon nach Export | 908 | 428 | 84 | 5 |

Die drei LOD-Spalten zählen Dreiecke pro Instanz. Sparen kannst du besonders durch geteilte Materialien, kleine Farbtexturen und ein vereinfachtes Dach samt Fassade in der Ferne. Innenräume, Türgriffe und Balken dürfen dort entfallen. Bei großen Komplexen separat sichtbare Gebäudeteile als eigene IDs anlegen. Eine einzige riesige Halle lädt sonst alle Teile ihrer gewählten Detailstufe auf einmal.

Der [Importer](../scripts/objects/import_asset.py) bündelt Dreiecke je Material und Detailstufe und teilt große Gruppen für 16-Bit-Indizes auf. Der [Client](../engine/client/objects.lua) gruppiert Instanzen desselben Modells und derselben Stufe. Die GPU erhält Transformationslisten. Das spart Zeichenaufrufe, die Dreiecke und Pixel jeder Kopie bleiben Arbeit für die Grafikkarte. `./build/roleplaycity check3d benchmark` misst unter anderem zehn Häuser samt 100 und 500 Stühlen. Details und Grenzen der Messung stehen in der [Inseltechnik](insel.md).

## Zu zweit prüfen

Die Bauansicht arbeitet lokal. Für eine gemeinsame Welt den Bauplan, die eigenen Platzierungsmodule, den Katalog und die importierten Objektordner in demselben Stand auf beide Rechner bringen. Server und Clients neu starten. Der Server lädt aus den Objekten die Lua-Daten, die Clients benötigen zusätzlich die GLBs. Während des Betriebs gibt es keine Verteilung von Modellen, Baurechten oder Änderungen an verbundene Spieler.
