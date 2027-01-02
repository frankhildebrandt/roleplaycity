# Licht, Schatten und Materialien

Lua beschreibt, was leuchtet und woraus etwas besteht. Auswahl, Schatten und Zeichenreihenfolge übernimmt der [native Renderer](../native/gpu/renderer.cpp). Deshalb muss kein Raum seine Lampen zählen oder ein- und ausschalten.

## Grafiktreiber und Updates

Die Spielwelt nutzt [SDL GPU](https://wiki.libsdl.org/SDL3/CategoryGPU). Der Client fordert auf macOS **Metal** und auf Windows und Linux **Vulkan** an. Der [Launcher](betrieb.md) zeichnet sein eigenes Fenster mit AppKit auf macOS, GDI+ unter Windows und GTK 3 unter Linux. Er kann einen fehlgeschlagenen Spielstart auch ohne OpenGL oder ein funktionierendes 3D-Gerät melden. Der dedizierte Server braucht keine Grafikkarte.

Unter Windows benötigt der Client das in [vcpkg.json](../vcpkg.json) aktivierte Feature `sdl3[vulkan]`. Der CTest `gpu-driver` führt `roleplaycity check3d driver` aus und prüft direkt im Client, ob SDL den vorgesehenen Grafiktreiber enthält. Das geht auch ohne Grafikkarte. Beim Packen muss das Feature für `x64-windows-static` installiert sein. Den tatsächlichen Fensterstart prüfst du auf dem Zielrechner mit `roleplaycity check3d display` aus dem Quellverzeichnis.

Die [Lua-Schnittstelle](../native/graphics/renderer_binding.hpp) bleibt auf beiden Plattformen gleich. Materialien, Licht, Spiegelungen, Figuren, Schrift und die Bildfilter verwenden vorbereitete Shader. Mit `python3 scripts/shaders/compile.py` entstehen aus den GLSL-Quellen SPIR-V und Metal-Quelltext. Die [Bauanleitung](../scripts/shaders/README.md) erklärt Werkzeuge und Prüfsummen. Das signierte Weltpaket enthält beide Formate. Änderungen an der C++-Schnittstelle erfordern weiterhin einen neuen Client.

Für einen direkten Vergleich mit der alten Darstellung in einem eigenen Build-Verzeichnis mit `-DRPC_OPENGL_REFERENCE=ON` konfigurieren. Der Schalter `-DRPC_TEST_VULKAN=ON` erlaubt auf macOS einen eigenen Vulkan-Testbuild mit installiertem Vulkan-Loader und MoltenVK. Damit lässt sich der SPIR-V-Pfad vorab prüfen. Er setzt `MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS=0` selbst, sonst stürzt Apples Shader-Compiler an [world.fs](../shaders/world.fs) ab. Tests auf echter Windows-Hardware bleiben erforderlich.

### Ankunft in Lindenholm

Der Client zeichnet beim Start den Hafen mit Leuchtturm und Fähre. Der Text folgt dem
tatsächlichen Ladeschritt. Nach drei Sekunden steht rechts unten die verstrichene Zeit.
Bei einer unterbrochenen Verbindung startet **Enter** einen neuen Versuch, **Esc** beendet
den Client. Der Hafen verschwindet mit dem ersten Spielbild oder der Charaktererstellung.

`./build/roleplaycity check3d loading` prüft den Start, einen simulierten Ausfall des Servers,
den zweiten Versuch und den Übergang in die Stadt. Vergleichsbilder landen in
`build/ankunft`. Der Test meldet die längste Pause zwischen zwei Hafenbildern beim
Initialisieren und den dabei sichtbaren Ladeschritt. Mit `check3d loading 1000`
schlägt er bei einer Pause über einer Sekunde fehl. Für den Vergleich auf demselben
Rechner jeweils den ersten und einen weiteren Start messen. Mit
`check3d loading visible` lässt sich der erste sichtbare Fensterinhalt prüfen.
Alle Varianten laufen ohne Spielkonto.

Shader übersetzt der Client hinter dem Hafenbild, bevor er sich verbindet. Solange
hält ein [Lebenszeichen](../native/beacon.hpp) den [Weg durch Launcher und Gateway](betrieb.md#lebenszeichen-beim-laden)
offen. Nach dem Verbinden antwortet der Client dem Server mit jedem Ladebild. Dauert ein einzelner
Schritt länger als 8 bis 12 Sekunden, trennt der Server. Das [Repertoire](../native/gpu/repertoire.cpp) nennt
deshalb alle Programme für die Szene und für ihr Spiegelbild. Kommt ein Programm oder
ein Bildziel dazu, gehört es dort hinein. `check3d join` meldet sich mit
verstecktem Fenster an einem lokalen Server an und schlägt fehl, wenn der Client ihn
länger als vier Sekunden warten lässt. Aussagekräftig ist nur der erste Start nach
geänderten Shadern, danach liegen die Programme im Cache des Grafiktreibers. Mit leerem Cache auf
einem M5 Pro und Ultra sank die längste Pause von 7,5 auf 1,5 Sekunden.

Die [Pipelines](../native/gpu/pipelines.cpp) übersetzen erst alle fehlenden Shader und
dann alle Kombinationen daraus, jeweils auf allen Kernen bis auf einen. Der freie Kern
zeichnet das Hafenbild. SDL erlaubt das gleichzeitige Erzeugen mit Metal und mit Vulkan.
Auf dem M5 Pro mit 18 Kernen, leerem Cache, Ultra und anderer Arbeit im Hintergrund
dauerte das Laden vor dem Verbinden noch 17 bis 21 statt 66 Sekunden:

| Übersetzer nebeneinander | Laden | Speicher der Metal-Übersetzer |
| ---: | ---: | ---: |
| 1 | 66 s | 1,0 GB |
| 4 | 30 s | 1,3 GB |
| 8 | 25 s | 1,5 GB |
| 17 | 17 bis 21 s | 1,9 bis 2,4 GB |

Rund sechs Sekunden davon übersetzt der Client weiter nacheinander, vor allem die
Bildeffekte und die Materialien.

### Bildwechsel im Vulkan-Client

Im unsichtbaren Grafiktest auf macOS mit MoltenVK blieben beim Wechsel zwischen
Outfits Teile des vorigen Bildes stehen. Der Test wechselt die Hintergrundfarbe
und rendert in jedem Bild acht Figuren mit neu geladenen Kleidungsstücken.
Er prüft in jeder Bildzeile einen Punkt im freien Rand zwischen den Figuren.

SDL GPU kann beim Abschicken eines separaten Mesh-Uploads die Speicherbelegung
einer Textur ändern. Der [Vulkan-Pfad](../native/gpu/swapchain.cpp) bindet das
aktuelle Renderziel deshalb beim Öffnen des Befehlsbuffers in einen Kopiervorgang
ein. Er kopiert einen Pixel in eine wiederverwendbare Textur auf der GPU.
Die CPU muss dafür weder Bilddaten lesen noch auf die GPU warten.

Der [Regressionstest](../tests/readback.lua) zeigte vor der Änderung zwei fehlerhafte
Bilder in 40 Durchläufen. Nach der Korrektur blieben 120 aufeinanderfolgende Bilder
fehlerfrei. Das ist eine lokale Messung mit MoltenVK. Für einen Vergleich auf
Windows lässt sich derselbe Test mit `check3d readback 120` starten.

## Nachladen bei der Fahrt

Die [Messreihe zur Bildzeit](bildzeit.md) vergleicht Stadt, Wald, Innenräume und Gruppen von bis zu 128 lokal bewegten Figuren bei gleicher Grafikstufe.

[Lua](../engine/client/object_stream.lua) schaut bei fortlaufender Bewegung 16 Meter voraus und priorisiert auf Basis des Raumindex die nächsten Modelle. Der Client verwendet das verbleibende Zeitbudget eines Bilds für die Vorbereitung. Bei einem Sprung auf der Karte entfällt die Vorhersage. Die [native Zeichenliste](../native/graphics/draw_list.cpp) trennt die Geometrie für Schatten von den Farbtexturen. Der [Bodenbewuchs](../native/graphics/plants.cpp) entsteht in C++ aus denselben Vorgaben wie in der Lua-Referenz.

```sh
RPC_STREAM_CSV=build/fahrt.csv ./build/roleplaycity check3d stream alle 3 gross
```

Die Messung fährt Stadt und Forst mit fester Schrittweite je zweimal ab. Die Kamera, die Fahrzeugbewegung und das Wetter sind reproduzierbar. `klein` wählt 1280 × 800, `gross` 2560 × 1600. Die Zahl davor bezeichnet die Qualitätsstufe. Die CSV trennt Kartenaufbau, Laden, Zeichnen und das Warten auf die GPU. Zeitwerte verschachtelter Phasen überlappen sich. `draw_load_n` zählt erst während des Zeichnens geladene Modelle. Die Messung synchronisiert die GPU nach jedem Bild, um Verzögerungen zuzuordnen. Das verändert die Bildrate gegenüber dem normalen Spiel.

## Lampen

Der Lichthaken der Szene läuft einmal pro Bild und meldet **alle** Lampen der geladenen Umgebung an. Jede Platzierungsfunktion mit eigenem Licht liefert dafür `lights(renderer)`.

```lua
function style.scenery.lights(renderer, tiles, climate)
    lights(renderer)
    renderer:light(x, 2.6, z, 5, 0xffd69f, 0.5)
    renderer:light(x, 3.9, z, 8.6, 0xffc882, 1.3 * climate.lamps, true)
end
```

Die Werte sind Position, Radius in Metern, Farbe und Stärke. Das letzte Argument kennzeichnet Lampen im Freien. Sie reichen weiter und bleiben auf große Entfernung sichtbar. In Klint melden Gebäude ihre Lampen über [klint/lamp.lua](../games/linden/klint/lamp.lua), und nur Lampen vor der Tür gelten dort als Lampen im Freien, was [klint_room_lamps.lua](../tests/klint_room_lamps.lua) prüft. Räume mit wenigen Lampen melden dort eine größere Reichweite, damit sie auf „Niedrig“ ohne Lampenschatten hell genug bleiben. Raumlampen blenden zwischen 85 und 110 m aus. Krankenhaus, KCPD und Old Town Hall leuchten danach über helle Flächen knapp vor dem Glas weiter, siehe [far_rooms.lua](../games/linden/klint/far_rooms.lua). Regen und Nebel **an der Lampe** verbreitern ihren [Lichthof](../shaders/glow.vs). Eine Nebelbank auf dem Weg dorthin dämpft das Licht. Ist [Wetter in der Ferne](#wetter-in-der-ferne) ausgeschaltet, gilt für alle Lampen das Wetter am Ort der Kamera.

- Gleichzeitig leuchten bis zu 223 feste und 32 bewegte Lampen, die nächsten zuerst. In jeder Zelle von 4 m Kantenlänge, weiter außen von 16 m, wirken bis zu 16 davon. Das Zellraster steht fest in der Welt. Drehen und Gehen verändern die Auswahl nicht sprunghaft.
- Die 144 nächsten Lampen haben ab Detailstufe 2 einen Tiefenwürfel ihrer Umgebung. Ihr Licht endet an Wänden und erreicht dafür fast den doppelten Radius. Pro Bild entsteht höchstens ein Würfel, nach acht Sekunden wird er erneuert.
- In Häusern mit vielen Etagen meldet `renderer:slab(bottom, top, left, back, right, front, openings)` jede geschlossene Decke an, einmal zusammen mit den Lampen des Hauses. `openings` reiht je vier Werte für Treppen und Rampen aneinander. In einer vollen Zelle treten dann die Lampen zurück, die mit Tiefenwürfel hinter der Decke liegen und die Zelle nicht erreichen. Ihr Abstand zur Decke muss dafür mindestens 0,5 m betragen, denn der Tiefenwürfel überspringt alles davor. Hängt eine Lampe näher unter der Decke, scheint sie außerdem in die nächste Etage. Ohne Tiefenwürfel ändert sich nichts. Scheinwerfer verdrängen in einer vollen Zelle zuerst diese verborgenen Lampen. Wer die Tiefenwürfel im Stand umschaltet, bekommt die Listen einmal neu.
- In Klint leuchtet jede Haustür mit einer eigenen Lampe, siehe [houses/lamps.lua](../games/linden/klint/houses/lamps.lua) und [oldtown/lamps.lua](../games/linden/klint/oldtown/lamps.lua). Läden, Clubs und umgebaute Häuser melden ihre Lampen selbst an.
- Das Licht darf etwas unter der Leuchte hängen, damit es Gehäuse und Mast gut trifft. Bis 70 m zeichnet der Renderer dort nur einen weichen Schein. Hell ist allein das Lampenglas. Gib ihm deshalb das Material `0x18…` oder im Blender-Modell `lamp`. Erst ab 150 m, wenn das Glas zu klein wird, steht ein heller Punkt an der Stelle des Lichts.
- Ohne Tiefenwürfel endet das Licht am angegebenen Radius. Wähle ihn deshalb nicht größer als den Raum.
- Für Licht, das sich bewegt, gibt es `renderer:movingLight(x, y, z, radius, rgb, power)`. Es behält seinen Radius und fordert keinen Tiefenwürfel an. Ebenfalls einmal pro Bild im Lichthaken aufrufen.
- Licht in eine Richtung gibt `renderer:spotLight(x, y, z, dx, dy, dz, range, slope, rgb, power, shape)`, etwa für Scheinwerfer und Taucherlampen. `slope` ist die halbe Breite in 1 m Entfernung. In `shape` steht optional mit `lift` die Steigung der Linie, über der es dunkel bleibt, mit `twin` der halbe Abstand zweier Scheinwerfer und mit `stop` die Strecke bis zur ersten Wand. `faint` kennzeichnet schwache Lichter wie Rückleuchten. Sie bekommen nie ein Tiefenbild und nur Plätze, die Scheinwerfer frei lassen.

### Menschen und Autos im Lampenlicht

Mit **O → Licht → Menschen im Lampenlicht** werfen Personen, ihre Kleidung und alles in ihren Händen sowie Fahrzeuge unter Laternen und in Räumen einen Schatten. Er beginnt an den Schuhen und wird mit der Höhe weicher. Ab Mittel ist das an, auf Niedrig aus. Wie die übrigen Lampenschatten braucht es Detailstufe 2.

Die Tiefenwürfel der Lampen entstehen nur alle paar Sekunden und zeigen deshalb nur feste Dinge. Für alles Bewegte wählt [mover_lamps.cpp](../native/graphics/mover_lamps.cpp) in jedem Bild bis zu vier Lampen aus, deren Licht in der Nähe auf jemanden trifft. Jede behält ihren Platz, bis eine andere deutlich wichtiger ist, und blendet dann in 24 Bildern aus. `Shadows:movers` sammelt dafür einmal pro Bild alle Figuren und Fahrzeuge im Umkreis von 30 m. `renderer:castMovers()` zeichnet sie danach ohne weiteren Aufruf aus Lua um jede gewählte Lampe. Die Würfel liegen in einer eigenen Lage des vorhandenen Tiefenbilds und brauchen 5 MB, ab Detailstufe 3 19 MB. Ein Raster aus 16 × 16 Feldern je Würfelseite hält fest, wo etwas steht. An allen übrigen Stellen entfällt der Zugriff auf die Textur.

Am teuersten ist das Zeichnen der Figuren. Deshalb nehmen sie dafür ihre grobe Form, und in dichten Gruppen werfen nur die 32 nächsten einen Schatten. Alle Werte stammen aus `laterne-menge` auf Mittel mit 1280 × 800 Pixeln, Metal und einem M5 Pro, auf dem nebenher andere Arbeit lief:

| Figuren unter der Laterne | Bildzeit ohne | mit | Unterschied |
| ---: | ---: | ---: | ---: |
| 1 | 5,30 ms | 5,37 ms | 0,07 ms |
| 10 | 7,55 ms | 8,04 ms | 0,5 ms |
| 128 | 34,20 ms | 37,16 ms | 3,0 ms |

Im Café und im Salon mit vier Gästen sind es 1,0 bis 1,2 ms, auf einer Straße in Klint mit sechs Gästen 0,5 ms. Als Alternative lief ein Versuch mit Kapseln, die der Shader je Bildpunkt prüft. Er kostete im Café 0,5 bis 1,5 ms. Röcke, Haare, Dinge in der Hand und Autos fehlten dabei, und die Kosten wuchsen mit jeder Person im Lampenlicht.

[`casts`](../tests/casts.lua) prüft Beginn, Weichheit, Wände und den Weg von Lampe zu Lampe, auch mit TAA. [`switch`](../tests/render_switch.lua) misst eine beliebige Option im ständigen Wechsel und setzt auf Wunsch eine feste Zahl anderer Personen in die Szene.

```sh
./build/roleplaycity check3d casts
./build/roleplaycity check3d switch casts laterne-menge 2 klein 9
RPC_OFF=casts ./build/roleplaycity check3d scenes laterne-gaeste 2
```

### Licht aus Fenstern

Mit **O → Licht → Licht von Fenster und Neon** leuchten erhellte Fenster ab der Dämmerung auf Gehweg, Autos und Personen davor. Der Fleck ist so breit wie das Fenster, hat die Farbe der Lampe im Zimmer und endet nach 7,5 m. Obere Stockwerke werfen einen schwachen Schimmer an Bäume und die Wand gegenüber. In Pfützen steht das Fenster zusätzlich als Spiegelbild.

Eine Lampe je Fenster passt nicht in die Grenze von 223 Lampen. Der Renderer sammelt die Fenster deshalb beim Abtasten des sichtbaren Himmels ein, siehe [lit_windows.cpp](../native/graphics/lit_windows.cpp). [windows.fs](../shaders/windows.fs) schreibt ihr Licht in ein Volumen mit 0,5 m Raster und 144 m Kantenlänge, das der Figur in Schritten von 12 m folgt. In der Szene kostet das einen Zugriff je Bildpunkt, am Tag nur mit [Tageslicht in Räumen](#tageslicht-in-räumen). In `wache-nacht` und `strasse-nachtregen` lag der Unterschied unter der Messgenauigkeit von etwa 0,5 ms bei gedrosselter GPU. Zusammen mit dem Licht der [Leuchtreklame](#licht-von-leuchtreklame) belegt das Volumen 58 MB.

Ein Haus braucht dafür nur Scheiben mit `Materials.lit` oder `Materials.window`, die mindestens 0,5 m² groß sind. Das Licht geht durch Wände, die näher als 7,5 m vor dem Fenster stehen. Begehbare Läden mit klarem Glas melden weiter echte Lampen an. Farbiges Licht aus Klubs wird aus einem warmen und einem kalten Anteil gemischt und wirkt daher blasser als das Fenster.

### Licht von Leuchtreklame

Neonröhren und leuchtende Flächen mit `0x18…` sowie Schriftzüge mit [`glow`](#leuchtende-schriftzüge) geben ab der Dämmerung von selbst Licht in ihrer Farbe an die Wand, den Gehweg und die Menschen davor. Der Schalter ist derselbe wie beim Licht aus Fenstern. Ein neuer Laden braucht dafür keinen Eintrag.

Beim Hochladen eines Netzes zerlegt [neon.cpp](../native/graphics/neon.cpp) alles Leuchtende in Stücke von höchstens 75 cm. Eine lange Röhre leuchtet dadurch als Streifen. Für jedes Stück suchen je neun Strahlen in sechs Richtungen die nächste Wand im selben Netz. Dort endet das Licht. Was schmaler ist als etwa 1,4 m, zählt nicht als Wand, damit ein Ausleger seine eigene Rückseite nicht abdunkelt. Die Suche dauert in großen Häuserblöcken bis zu 15 ms und läuft deshalb in einem eigenen Thread.

[neon.fs](../shaders/neon.fs) backt die Stücke in voller Farbe in 24 eigene Lagen über dem Fensterlicht, mit 0,5 m Raster und 75 cm Höhe je Lage. Sie reichen von Straßenhöhe bis mindestens 10 m darüber. Abgefragt wird 60 cm vor der Oberfläche. Eine Wand bekommt ihr Licht so von ihrer eigenen Seite, und der abgewandte Rücken einer Person bleibt dunkler. Glanzlichter entstehen dabei nicht, auf nasser Straße spiegelt sich die Röhre selbst.

Steht bis 1 m neben einer Röhre eine feste [Lampe](#lampen) ähnlicher Farbe, gibt die Röhre kein eigenes Licht. Bis 3 m Abstand blendet es ein. Laternen und Läden mit eigener Lampe werden also nicht doppelt hell. Eine Lampe nur für ein Neonzeichen ist überflüssig.

In `neon-klub` und `neon-kaffee` dauerte ein Bild mit Fenster- und Neonlicht 6,84 und 6,18 ms, ohne beides 6,83 und 6,15 ms (Mittel, 1280 × 800 Pixel, Metal auf einem M5 Pro). [`neon`](../tests/neon.lua) prüft Farbe, Streifenform, Wand, Tag, doppelte Lampen und Schriftzüge.

```sh
./build/roleplaycity check3d neon
./build/roleplaycity check3d scenes neon- 2
```

### Tageslicht in Räumen

Mit **O → Licht → Tageslicht in Räumen** fällt am Tag der Himmel durch klare Scheiben in den Raum. Neben dem Fenster ist es am hellsten, nach 13 m endet das Licht. Scheint die Sonne auf das Fenster, wird es stärker und wärmer. Wo viel Tageslicht ankommt, treten die Lampen zurück. Morgens, mittags, bei Regen und nachts sieht derselbe Raum deshalb verschieden aus. Räume ohne Fenster, Anprobe und Friseureditor bleiben unverändert.

In den drei [Nachtclubs](klint-clubs.md) bleibt es auch mittags dunkel. [halls.glsl](../shaders/halls.glsl) nimmt dort hinter den ersten drei Metern das Licht von Sonne und Himmel auf den Wert der Nacht zurück, in Ruby Rooms auf 15 Prozent davon. Das kostet je Bildpunkt drei Vergleiche mit festen Raumgrenzen und keinen Texturzugriff. Wird ein Club verschoben oder verlängert, meldet `tests/klint_club_halls.lua` die veralteten Grenzen.

Das Licht liegt im selben Volumen wie das [Licht aus Fenstern](#licht-aus-fenstern). [lit_windows.cpp](../native/graphics/lit_windows.cpp) meldet dafür auch Scheiben aus `Materials.pane` ab 0,5 m². Welche Seite draußen liegt und wie viel Himmel sie sieht, liest [windows.vs](../shaders/windows.vs) aus dem Höhenbild von oben. Eine Scheibe zwischen zwei Räumen gibt kein Licht. Ein neues Haus braucht also nur klare Scheiben und ein geschlossenes Dach.

Trennwände kennt das Volumen nicht. Liegt hinter einer Wand innerhalb von 13 m ein weiterer Raum in Blickrichtung des Fensters, wird auch er ein wenig heller.

Im Café Linde am Mittag stieg die Bildzeit von 70,0 auf 71,4 ms, gemessen mit allen Effekten bei 2.560 × 1.600 Pixeln im direkten Wechsel auf einem Rechner mit anderer Last. Am Kai ging der Unterschied im Rauschen unter.

## Materialien

Der Renderer erzeugt [14 Materialien](../shaders/material_list.glsl) beim Start selbst. Es gibt dafür keine Bilddateien. Addiere ein [Material](../games/linden/scenery/materials.lua) zur Farbe einer Fläche. Die Farbe bleibt frei wählbar, das Material liefert Struktur, Relief und Glanz.

`wool` und `velvet` sind matte Stoffe mit sichtbarem Flor aus [textile.glsl](../shaders/textile.glsl). Wolle zeigt aus der Nähe feine Köperrippen, Samt leuchtet an den Flanken der Falten auf. Das Muster verschwindet, bevor es feiner als die Bildpunkte wird. Für schlichten Stoff bleibt `wear`. `ctest -R textile` misst Kontrast, Flimmern und Übergänge mit demselben Shadercode auf der CPU.

```lua
local Materials = require("games.linden.scenery.materials")
g:box(0, 1.5, 0, 8, 3, 0.3, Materials.brick + 0xaa5e48)
g:box(0, 1.2, 0.16, 1.4, 1.1, 0.02, Materials.glass + 0x23394d)
local wood = Materials.palette(Materials.planks, {frame = 0x6b4630, boards = {0x92563d, 0x875038}})
```

`glass` spiegelt Himmel und Umgebung. `lit` zeigt nach Einbruch der Dunkelheit ein warm beleuchtetes Zimmer. `lacquer` ist Autolack. `backlit` ist für Zifferblätter und Tasten mit einer kleinen Lampe dahinter: bei Tag normale Farbe, bei Nacht ein schwacher Schein. GLB-Modelle behalten ihre eigenen Texturen.

### Feuchte am Sockel

Für Außenwände mit `Materials.exterior` und für Stahl mit `Materials.iron` gibt [`wallUV`](../native/graphics/geometry.cpp) die Höhe über dem Sockel und den Abstand zu den Hausecken an. [Pflaster und Straßen](../shaders/wear.glsl) und [Fassaden](../shaders/facade.glsl) nutzen am selben Ort dasselbe Muster für Regenabläufe. Spritzwasser reicht bis zu 33 cm hoch. In porösen Wänden steigt Feuchte weiter auf und hinterlässt beim Trocknen einen Saum. Stahl fängt nur Spritzwasser auf.

Nach einem Schauer trocknet die Südseite früher als die Nordseite. Bei Starkregen bleibt der Einfluss der Ausrichtung auf die Restnässe aus. Unter einem Dach und bei Frost bleiben die alten Spuren sichtbar, frischer Nassglanz entfällt. Der [Fassadentest](../tests/facade_wetness.lua) vergleicht beide Seiten bei halber Restnässe jeweils mit der trockenen und der durchnässten Wand. Die [Materialrezepte](reliefrezepturen.md) beschreiben die Oberfläche darunter.

### Tiefe in Stein und Kies

Mit **O → Effekte → Tiefe in Stein und Kies** verschieben sich Fugen und Steine beim Vorbeigehen gegeneinander, und tiefe Stellen verschwinden hinter hohen. [materials.glsl](../shaders/materials.glsl) verfolgt dafür den Blick durch die Höhenkarte des Materials. In [material_list.glsl](../shaders/material_list.glsl) legt `depthOf` die Tiefe fest. Sie beträgt 1,2 cm für Ziegel, Klinkerpflaster und Erde, 3 cm für Schotter und 4 cm für Fels. Putz, Holz und Beton behalten ihr Oberflächenrelief ohne Tiefenversatz.

Auf [Fels, Erde und Kies](naturmaterialien.md) geht das Muster von der Oberseite in die Flanken über. An [Bodenübergängen](bodenmischung.md) mischt der Shader die Schichten nach ihrer Höhe. Pro Bildpunkt sucht er höchstens einmal in der Höhenkarte nach der sichtbaren Stelle, auch wenn am Straßenrand Schotter auf Erde und Fels trifft.

Die höchsten Steine liegen auf der Fläche des Meshes, deshalb stehen Füße und Räder darauf. Zwischen 6 und 12 m läuft der Effekt aus. Den Umriss eines Hauses verändern erst [bestoßene Kanten](#bestoßene-kanten). In `kai-mittag` lag der Unterschied der Bildzeit bei 2.560 × 1.600 Pixeln unter der Messgenauigkeit von 0,1 ms. Der Test [`relief`](../tests/relief.lua) vergleicht Ecken und Böden aus vier Materialien mit und ohne Tiefe.

### Bestoßene Kanten

Mit **O → Effekte → Bestoßene Kanten** sind Kanten aus Stein, Ziegel und Putz abgenutzt. Eine schmale, helle Linie zieht sich an ihnen entlang, und hier und da ist ein Stück bis 5,5 cm Tiefe herausgebrochen. Vor dem Himmel oder einer Wand dahinter wird der Umriss unregelmäßig. Das Mesh und die Kollision bleiben gerade.

[chipped.fs](../shaders/chipped.fs) sucht im Tiefenbild die nächste Kante, an der sich eine Fläche vom Betrachter wegdreht oder endet. An einer Ecke übernimmt der Shader Licht von der Nachbarfläche nur bei ähnlicher Farbe und Bruchneigung. Das Muster bleibt beim Vorbeigehen am selben Ort. Ab 16 m läuft der Effekt aus, nach 26 m endet er. [Kanten und Bodenkontakt](kantenkontakte.md) erklärt auch, wie der Kontaktschatten auf schrägen Flächen bleibt.

Wie leicht ein Material bricht, steht in [brittle.glsl](../shaders/brittle.glsl): Beton und Fels am leichtesten, dann Ziegel, Putz, Dachziegel und Holz. Werkstein an Außenwänden (`Materials.exterior`) bricht nur ein Drittel so stark wie Gehwegplatten. Lack, Glas, Blätter und GLB-Modelle bleiben heil. Ein Bauteil aus Stein braucht deshalb ein Material und nicht nur eine Farbe:

```lua
g:box(0, 2, 0, 0.5, 4, 0.5, Materials.concrete + 0xf1dfbc)
```

Am Kai und in der Stadt kostete der Effekt bei 2.560 × 1.600 Pixeln und vollem Takt der GPU 0,3 bis 0,5 ms, mit gedrosselter GPU am Kai 1,8 ms. Etwa die Hälfte davon ist die Kopie des Bilds. Dafür braucht es HDR. Der Test [`chipped`](../tests/chipped.lua) prüft das Bild.

### Durchsichtige Scheiben

`pane` ist klares Glas für Schaufenster, Vitrinen und Türen. Eine Scheibe ist ein dünner Kasten in einer gewöhnlichen `Geometry` und braucht keinen eigenen Aufruf:

```lua
g:box(0, 1.5, 0, 5.8, 2.1, 0.012, Materials.pane + 0xffffff)
```

- Von vorn bedeckt das Spiegelbild gut drei Prozent, bei flachem Blick bis zu 60. Draußen zeigt es Himmel und Straße, drinnen den beleuchteten Raum. Weiß ist klares Glas. Je dunkler die Farbe, desto weniger Licht kommt durch. Den Farbton selbst zeigt das Glas nicht.
- Die Scheibe wirft keinen Schatten und hält weder Licht noch Regen auf. Ein Glasdach braucht deshalb eigene Sprossen oder ein zweites, deckendes Bauteil.
- Lampen spiegeln sich nur mit wenigen Prozent in klarem Glas. Ihre Schatten prüft die Scheibe deshalb mit einem einzigen Vergleich je Lampe, ohne weiche Ränder, Kontaktschatten und Figuren. Neben vielen Lampen bleibt großes Glas trotzdem teuer, siehe [Glaswand im Motorradladen](bildzeit.md#glaswand-im-motorradladen).
- Der Renderer zeichnet alle Scheiben nach der Umgebung und den Figuren, die fernste zuerst. Er sortiert ganze Meshes. Stehen in einem Mesh mehrere Scheiben hintereinander, zählt die Reihenfolge der Aufrufe, der Unterschied ist kaum zu sehen.
- Begehbar wird ein Durchgang dadurch nicht. Kollision kommt wie bei jeder Wand aus dem Weltmodell.
- An Gegenständen in der Hand und in GLB-Modellen gibt es das Material nicht. Die OpenGL-Referenz lässt Scheiben weg.
- Drei Schaufenster in Klint kosteten bei 2.560 × 1.600 Pixeln 0,2 bis 0,4 ms, am meisten formatfüllend aus einem Laden mit Lampen.

**Fahrzeuge** haben getönte Scheiben aus [glass.lua](../games/linden/vehicles/glass.lua). Jede Fläche zeigt nur nach außen, am Steuer liegen deshalb nur [Regentropfen](#regen-auf-scheiben) vor dem Blick auf die Straße. Ab der dritten Detailstufe ist das Glas deckend. Zwanzig geparkte Autos kosteten mit Scheiben bis zu 0,15 ms mehr.

**Haustüren** aus [doors.lua](../games/linden/scenery/doors.lua) und Fenster begehbarer Häuser können klares Glas haben. Die Waschräume und WC-Kabinen am Flughafen behalten durchgehende, undurchsichtige Türfüllungen. In der Klinik schützt Folie die Umkleide und die Patientenzimmer vor Einblicken. [openings.lua](../games/linden/scenery/openings.lua) findet die Fenster in den Kollisionskörpern: eine Öffnung in der Außenwand mit Brüstung, Sturz und Seiten. Ein neues Haus braucht dafür nur einen Eintrag in [eingangstueren.lua](../games/linden/placements/eingangstueren.lua). Läuft der Kollisionskörper durchgehend über das Fenster, gehört die Scheibe in [panes_by_hand.lua](../games/linden/scenery/panes_by_hand.lua). Dort stehen auch Obergeschosse ohne eigenen Eingang. Die Front des Autohauses kostete formatfüllend bei 2.560 × 1.600 Pixeln 0,6 ms.

### Leuchtende Schriftzüge

`font:sign(text, x, y, z, size, yaw, rgb, tracking, glow)` schreibt einen Schriftzug in die Welt. Mit `glow` leuchten die Buchstaben, sobald die Laternen angehen: 2 bis 4 passt zu Neonröhren und Leuchtbuchstaben, ohne Angabe bleibt die Schrift angemalt. Den Hof darum erzeugt der [Lichtschein](#schein-stimmung-und-lichtkegel). Ohne HDR ändert sich nichts. Die Schrift beleuchtet auch ihre Wand und den Gehweg, siehe [Licht von Leuchtreklame](#licht-von-leuchtreklame).

Ein neues Material beginnt mit einem Rezept in `shaders/recipes_*.glsl`. Es beschreibt Farbe, Höhe, Rauheit und Verschattung eines Punkts mit den [Grundmustern](../shaders/patterns.glsl). Die Kanten müssen sich nahtlos wiederholen. Trage es in [bake.fs](../shaders/bake.fs) und am Ende der beiden oben verlinkten Listen ein und erhöhe die Anzahl der Lagen in [materials.cpp](../native/graphics/materials.cpp). `test materials` vergleicht die Listen, `check3d materials` zeigt jedes Material auf Boden, Wand, Pfeiler und Kugel.

## Glanz und Materialkarten

Die Rauheit aus den Rezepten bestimmt, wie stark eine trockene Fläche Sonne und Lampen spiegelt. Im Asphalt liegt Splitt in drei Größen verstreut im Bindemittel ([recipes_street.glsl](../shaders/recipes_street.glsl)). Lückenlos aneinanderstoßende Körner sähen aus wie Pflaster, Wolken im Farbton wie Teppich. Große Unterschiede kommen deshalb aus dem [Querschnitt der Straße](strassen.md#fahrbahnen-in-klint). Trocken tritt das Korn etwas stärker hervor und glänzt nur schwach im flachen Gegenlicht ([asphalt.glsl](../shaders/asphalt.glsl), `dryGrain`), Putz und Gras bleiben matt. Auf nassem Boden verdeckt der Wasserfilm diesen Glanz. Die Formeln stehen in [sheen.glsl](../shaders/sheen.glsl).

Importierte Objekte sind matt, solange ihr Material nichts anderes angibt. [objects.glsl](../shaders/objects.glsl) wertet Rauheit und Metall sowie eine Normalkarte und ein gepacktes Bild für Verschattung, Rauheit und Metall aus. Metall spiegelt Himmel und Umgebung in seiner eigenen Farbe. Mit **O → Licht → Oberflächenglanz** zeigen polierte Metalle den Glanz der Umgebung. Mit HDR und **Glas und Lack spiegeln** können auch Gegenstände im sichtbaren Bild erscheinen. Außerhalb des Bilds nähert der Shader die Umgebung anhand von Licht und Blickrichtung an. Wie die Karten ins Modell kommen, steht in der [Anleitung für Modelle](bauen.md#rauheit-metall-und-relief). Haut, Haare und Kleidung der Figuren haben ihre [eigene Schattierung](#haut-stoff-und-augen).

## Schein, Stimmung und Lichtkegel

Mit **O → Licht → Bildaufbau: HDR** sammelt der Renderer das Licht der Szene in Gleitkommawerten. [film.fs](../shaders/film.fs) entwickelt es einmal am Ende zum Anzeigebild. Erst dadurch bleibt eine Lampe heller als eine weiße Wand. Jeder Effekt hat einen eigenen Schalter.

| Einstellung | Wirkung | Mehraufwand |
| --- | --- | ---: |
| Bildaufbau: HDR | Licht in 16-Bit-Gleitkomma, gemeinsame Entwicklung | +0,10 ms |
| Leuchten: Flächen | Schilder, Displays und Lampenschirme leuchten ab der Dämmerung | +0,06 ms |
| Leuchten: Mit Lichtschein | Helles Licht streut in fünf Stufen ab Viertelgröße | +0,14 ms |
| Farbstimmung | Look nach Tageszeit, Wetter und Ort | im Messrauschen |
| Lichtkegel | Kegel in feuchter Luft in halber Auflösung | bis +0,4 ms |
| Oberflächenglanz | Glanzlichter und Materialkarten | +0,12 ms |
| Alle bisherigen zusammen | 3,63 → 4,19 ms | +0,56 ms |
| Umgebungsschatten | Weniger Umgebungslicht in Ecken, Falten und Nischen | +0,7 bis +1,0 ms |
| Wolkenschatten | Die Wolken am Himmel ziehen als Schatten über die Insel | etwa +0,1 ms |
| Weiche Sonnenschatten | Schattenränder werden mit dem Abstand breiter | 7 bis 14 % der Bildzeit, siehe [unten](#schatten-und-himmelslicht) |
| Licht von Fenster und Neon | Warme Flecken vor beleuchteten Fenstern, farbiges Licht um Leuchtreklame | im Messrauschen |
| Falten in Kleidung | Stoff staucht sich an gebeugten Gelenken | im Messrauschen |
| Hautlicht | Licht streut in der Haut, Ohren leuchten im Gegenlicht | im Messrauschen |
| Farbiges Abpralllicht | Farbige Flächen färben ihre Umgebung | +0,6 bis +1,0 ms |
| Spiegelungen | Glas, Lack, Wasser und glatte Böden zeigen, was im Bild steht | bis +0,3 ms, viel Glas oder Wasser bis +1,3 ms |
| Lichter in der Ferne | Laternen und Lichtschein ferner Orte | +0,2 ms bei Nacht |
| Wolken mit Volumen | Haufenwolken mit hellen Rändern und dunkler Unterseite | +0,1 bis +0,3 ms |
| Wetter in der Ferne | Regenvorhänge, Nebelbänke und nasse Straßen am richtigen Ort | bis +1,4 ms mit acht Wetterzellen |
| Sonnenstrahlen | Strahlen zwischen Bäumen, Häusern und Wolken | +0,6 bis +0,8 ms |
| Dampf und Rauch | Schwaden über Schornsteinen und Gullys | bis +0,1 ms |
| Belichtung anpassen | Die Belichtung folgt der Helligkeit des Bilds | +0,1 ms |

Gemessen mit `check3d effekte gross 3` als Mittel der Medianwerte aus zwölf Szenen bei 2.560 × 1.600 Pixeln, Grafikstufe 3, auf einem M5 Pro mit Metal. Auf dem Rechner liefen dabei andere Programme, Unterschiede unter 0,1 ms sind deshalb nicht belastbar. Umgebungs- und Wolkenschatten, Hautlicht und Abpralllicht kamen später dazu und wurden genauso in `stadt`, `cafe`, `personen-nacht` und `nebel` gemessen, die Spiegelungen in `cafe`, `stadt`, `kanal`, `ausstellung`, `salon-tag` und `nebel`, die Sonnenstrahlen in `nebel` und `stadt`, der Dampf in `gully-tag`, `gully-regen`, `raeucherei` und `stadt`, die Augenanpassung in `cafe`, `stadt` und `nebel`, die Wolken in `himmel-mittag`, `himmel-wolken`, `gipfel`, `stadt` und `baudi-aussen`. Das Wetter in der Ferne wurde in `kai-mittag`, `stadt`, `himmel-mittag`, `strand` und `forst` mit acht Zellen rund um die Kamera gemessen.

**Bildaufbau: Effizient** schaltet Lichtschein, Farbstimmung, Lichtkegel, Umgebungsschatten, Abpralllicht, Spiegelungen, Lichter in der Ferne, Dampf, Sonnenstrahlen, die Augenanpassung und das Volumen der Wolken ab und gibt deren Texturen frei. Sind zusätzlich **Leuchten**, **Oberflächenglanz** und **Wolkenschatten** aus, entsteht das bisherige Bild. In 34 festen Szenen wichen 2 von 54,4 Millionen Bildpunkten um mehr als 2 von 255 Stufen ab. HDR allein verändert 0,9 Prozent der Bildpunkte, vor allem Lichthöfe vor hellem Hintergrund, Regenfäden, nasse Spiegelungen und die weichen Kanten von Schriftzügen.

- **Leuchtende Flächen** kommen aus dem Modell. Die [Bausätze](../examples/glow.py) markieren sie mit `lamp`, `sign` oder `screen`. `climate.lamps` blendet sie mit den Laternen ein.
- **Farbstimmungen** stehen in [look.lua](../games/linden/environment/look.lua). Ein Eintrag verschiebt Schatten, Lichter, Sättigung, Kontrast und Belichtung gegenüber neutral. Mit `glow` und `threshold` bestimmt er auch, wie stark helles Licht streut und ab welcher Helligkeit. Bei Nebel und Regen und am Nordkap streuen Lampen dadurch weiter. Dichter Nebel schluckt ferne Lampen allerdings, bevor sie die Schwelle erreichen. Das wirkt auch bei abgeschalteter Farbstimmung. Übergänge laufen weich. Die Anprobe bleibt neutral, damit Stofffarben stimmen.
- **Lichtkegel** entstehen für die nächsten Lampen im Freien bei Regen oder Nebel. Für alles andere gibt es `renderer:beam(x, y, z, dx, dy, dz, range, edge, rgb, power, haze)`, einmal pro Bild im Lichthaken aufgerufen. `edge` ist der Kosinus des halben Öffnungswinkels. `haze` ist die Feuchte, die der Kegel auch bei klarer Luft annimmt. Damit bleibt das [Leuchtfeuer am Nordkap](../games/linden/scenery/beacon.lua) jede Nacht sichtbar. Höchstens 16 Kegel im Bild werden gezeichnet. Gegenstände im Kegel werfen darin keinen Schatten.

Die [Sicht unter Rausch](rausch.md) läuft im selben Nachbearbeitungsschritt und gilt nur für die eigene Figur.

### Lichter heller als Weiß

Mit **O → Licht → Lichter heller als Weiß** strahlen Lampen, Sonne und Glanzlichter auf einem HDR-Display bis zu viermal so hell wie das Weiß der Menüs. Eine weiße Wand in der Mittagssonne geht nur wenig darüber hinaus. HUD, Texte und Menüs bleiben unverändert. Am Anfang ist die Option aus. Auf einem gewöhnlichen Bildschirm steht dort „Kein HDR-Display“, und das Bild ist Punkt für Punkt dasselbe wie ohne sie. Eine gespeicherte Wahl bleibt erhalten.

[high_range.cpp](../native/gpu/high_range.cpp) fragt den Bildschirm vor jedem Bild, wie hell er kann. Zieht das Fenster auf einen anderen Monitor, wechselt die Ausgabe ohne Neustart. Auf dem Mac antwortet [mac_headroom.mm](../native/gpu/mac_headroom.mm), weil SDL 3.4 dort den Wert des ersten Bildschirms behält.

Das fertige Bild bleibt ein gewöhnliches Bild mit 8 Bit. [post.glsl](../shaders/post.glsl) rechnet aus der Helligkeit zurück, wie stark das Licht vor der Entwicklung war, und legt den Anteil über Weiß in den Alphakanal. Was das HUD deckend übermalt, verliert ihn wieder. Erst [present.fs](../shaders/present.fs) macht daraus lineares Licht für das Display. Bildschirmfotos und Fotomodus lassen den Anteil weg. Der Aufwand liegt bei 0,1 ms.

Geprüft ist die Ausgabe auf einem MacBook mit drei Monitoren, mit Metal und mit Vulkan über MoltenVK. Unter Windows nutzt sie denselben Weg über Vulkan, dort fehlt noch ein Test auf echter Hardware.

## Kanten und Renderauflösung

**O → Effekte → Kantenglättung** bietet vier Stufen. Den Fehler misst [`antialias`](../tests/antialias.lua) an schrägen Streifen gegen ein Bild mit neun Proben pro Pixel. 0 wäre exakt. Unruhige Pixel zählt `flicker all` an 35 Orten.

| Stufe | Wirkung | Fehler im Stand | Fehler beim Gehen | Unruhige Pixel | Mehraufwand zu FXAA |
| --- | --- | ---: | ---: | ---: | ---: |
| Aus | Harte Kanten | 1,43 | 1,43 | – | keiner |
| FXAA | Voreinstellung, macht feine Schrift etwas weicher | 1,12 | 1,12 | 173 | – |
| SMAA | Erkennt Kantenformen und lässt Schrift scharf | 0,66 | 0,66 | 289 | +0,3 ms |
| TAA | Sammelt mehrere leicht versetzte Bilder, auch Laub und Muster stehen ruhig | 0,79 | 1,33 | 1 | +0,7 bis +0,85 ms |

[temporal.fs](../shaders/temporal.fs) sammelt im Stand bis zu zehn Bilder und in Bewegung drei. Jede Fläche meldet dafür, wo sie im letzten Bild war. Figuren, Fahrzeuge, Türen, Pflanzen und Stoff im Wind ziehen deshalb nicht nach. Ein Lua-Skript muss dafür nichts tun, [trails.cpp](../native/gpu/trails.cpp) merkt sich die letzte Lage. Auf ruhendem Boden erscheint ein wandernder Schatten etwas verzögert, nach vier Bildern zu 86 Prozent. Wo eine Figur oder ein Auto gerade den Blick freigibt, gilt sofort das neue Bild. Regen und Gischt haben keinen festen Platz und werden kaum gesammelt.

**O → Grafik → Renderauflösung** zeichnet die Szene mit 67, 77, 100 oder 150 Prozent der Pixel je Seite. Menüs und die Figur in der Anprobe behalten die volle Auflösung. TAA setzt das kleinere Bild in voller Größe zusammen: Bei 67 Prozent liegt der Fehler mit 1,14 fast so niedrig wie bei FXAA mit allen Pixeln (1,12). FXAA erreicht dort 1,96. Mit 150 Prozent werden die Kanten in jeder Stufe außer SMAA genauer.

**O → Grafik → Grafik am Steuer** senkt Auflösung und Effekte nur während der Fahrt. Die Stufen und Messwerte stehen unter [Fahrphysik](fahrphysik.md#bild-und-ton).

| Bildzeit bei 2.560 × 1.600 | `kai-mittag` | `personen-nacht` |
| --- | ---: | ---: |
| FXAA, 100 % | 4,14 ms | 6,13 ms |
| SMAA, 100 % | 4,43 ms | 6,41 ms |
| TAA, 100 % | 4,86 ms | 6,98 ms |
| TAA, 77 % | 3,81 ms | 5,52 ms |
| TAA, 67 % | 3,30 ms | 4,90 ms |
| FXAA, 150 % | 7,80 ms | 11,05 ms |

Gemessen mit `check3d effekte gross 2 <Szene>` und allen Effekten auf einem M5 Pro mit Metal. Die OpenGL-Referenz kennt nur ihre eigene Glättung und ignoriert beide Einstellungen.

Apples MetalFX lief zum Vergleich mit denselben aufgenommenen Bildern aus sieben Szenen bei 67 und 77 Prozent. Es zeichnet Kanten bewegter Fahrzeuge und Räder sauberer, der mittlere Fehler ist drei bis vier Prozent kleiner. Dafür braucht es bei 2.560 × 1.600 etwa die zweieinhalb- bis dreifache GPU-Zeit und einen eigenen SDL-Umbau, der nur auf dem Mac wirkt. Deshalb bleibt es bei TAA. Mehr dazu steht in [#55](https://github.com/frankhildebrandt/roleplaycity/issues/55).

## Schatten und Himmelslicht

Die Sonne wirft Schatten in drei Lagen von 40, 150 und 620 m Breite. Die nahe Lage entsteht in jedem Bild neu und enthält auch Figuren und Türblätter. Die beiden weiten zeigen nur die Umgebung. Pro Bild erneuert der Client höchstens eine davon.

Die Sonne ist eine Scheibe und kein Punkt. Mit **O → Licht → Weiche Sonnenschatten** wird der Rand eines Schattens deshalb breiter, je weiter er vom Baum, Mast oder Dach entfernt liegt. Am Fuß einer Laterne bleibt er scharf. Dunst und Wolken machen ihn noch weicher. [shadows.glsl](../shaders/shadows.glsl) sucht an zwölf Stellen je Schattenlage, was zwischen dem Punkt und der Sonnenscheibe steht, und mittelt über die passende Breite. Wird der Rand für eine Lage zu breit, übernimmt die nächste gröbere. Unter einer geschlossenen Wolkendecke entfällt die Suche, dort bleibt von der Sonne kaum etwas übrig. Das Muster ist für jeden Bildpunkt gleich und rauscht deshalb nicht. Der Rand ist etwa doppelt so breit wie in der Natur, damit er im Bild auffällt. Den Wert liefert `sunWidth` in [film_settings.hpp](../native/graphics/film_settings.hpp). Schatten von Lampen und Scheinwerfern bleiben, wie sie sind.

Gemessen bei 2.560 × 1.600 Pixeln mit gedrosselter GPU, abwechselnd mit und ohne den Effekt. Die Bildzeit stieg in `stadt` von 19,3 auf 22,2 ms, in `kai-mittag` von 23,2 auf 24,9 ms und in `personen-nacht` von 27,6 auf 29,9 ms. Bei vollem Takt sind alle Zeiten kürzer.

Wie viel Himmel ein Punkt sieht, schätzt der Renderer aus einer Höhenkarte rund um die Figur. Innenräume werden dadurch von selbst dunkler und unter Vordächern wird es schattig. Ein Gebäude braucht dafür ein geschlossenes Dach.

Die Höhenkarte reicht 72 m in jede Richtung und von 6 m unter bis 120 m über die Figur. Unten liegen die Schichten 1,5 m auseinander, ab 24 bis 30 m Höhe 6 m, siehe [skylight_grid.glsl](../shaders/skylight_grid.glsl). Zwischen Hochhäusern werden Fassaden zur Straße hin dunkler, ein einzelner Turm behält sein Licht. Das kostet keine messbare Bildzeit.

### Umgebungsschatten

In Ecken, unter Tischen und in Kleiderfalten kommt weniger Licht aus der Umgebung an. [occlusion.fs](../shaders/occlusion.fs) schätzt das aus der Tiefe des Bilds nach [GTAO](https://www.activision.com/cdn/research/Practical_Real_Time_Strategies_for_Accurate_Indirect_Occlusion_NEW%20VERSION_COLOR.pdf), in halber Auflösung und bis 90 m Entfernung. [occlusion_blur.fs](../shaders/occlusion_blur.fs) glättet das Muster entlang der Objektkanten.

Die Szene merkt sich im Alphakanal, welcher Anteil des Lichts aus der Umgebung stammt. Nur dieser Anteil wird dunkler. Ein Platz in der Sonne bleibt also hell. Derselbe Durchgang verfolgt die Strahlen für den **Kontaktschatten**, der nur das direkte Licht dämpft. Er ist weicher als die Fassung in `post.fs` und beseitigt deren Kanten am Hals der Figuren. Im Motel fiel die Zahl flimmernder Bildpunkte damit von 262 auf 0. Ohne HDR oder mit **O → Effekte → Umgebungsschatten: Aus** gilt weiter die Fassung in `post.fs`.

### Farbiges Abpralllicht

Mit **O → Licht → Farbiges Abpralllicht** färbt eine rote Hauswand den Boden daneben, und auf einer Kaimauer liegt das Blau des Wassers. [bounce.fs](../shaders/bounce.fs) sucht dafür rund um jeden Punkt nach Flächen, die ihm zugewandt und höchstens 4 m entfernt sind. Es zählt das Licht der Szene, das von dort durch den sichtbaren Winkel ankommt. Die Szene schreibt zusätzlich die Eigenfarbe jeder Fläche mit. [film.fs](../shaders/film.fs) multipliziert beides, deshalb bleibt ein schwarzer Gegenstand schwarz. Lampen und leuchtende Schilder zählen nicht mit, sie werden schon als Lichtquellen berechnet.

Die Suche läuft in Viertelgröße mit vier Richtungen je Punkt. [bounce_blur.fs](../shaders/bounce_blur.fs) mittelt 16 Nachbarn mit unterschiedlichen Richtungen. In Ecken ersetzt das gefundene Licht die Schätzung aus dem Umgebungsschatten, sobald es heller ist. In offenen Szenen ist der Unterschied klein, am meisten bringt er in Schatten neben besonnten farbigen Flächen.

Das Verfahren kennt nur, was im Bild ist. Dreht sich eine Wand aus dem Bild, nimmt ihre Farbe über mehrere Grad ab. Licht von Flächen hinter der Kamera fehlt. Ab 42 m Entfernung blendet der Effekt aus und endet bei 70 m. Ohne HDR ist er abgeschaltet.

### Bedienung bei wenig Platz

Die Schalter für Licht und Natur stehen auf den Seiten **O → Licht** und **O → Welt**. In kleinen Fenstern teilt sich eine lange Liste in **Erster Teil** und **Zweiter Teil**. Mit den Pfeiltasten kannst du die Grenze zwischen beiden Teilen in beiden Richtungen überqueren. Der Hinweis unten beschreibt die ausgewählte Einstellung.

Die fünf neuen Schalter folgen in gespeicherten Profilen auf die Einstellung für räumliche Stimmen. Beim Laden eines älteren Profils bleiben Mikrofon und Kopfhörerwahl erhalten. Im Profil **Niedrig** sind die fünf Effekte aus, ebenso alle später ergänzten. Der Fotomodus kann sie für ein einziges Bild mit **U** einschalten.

### Tiefenunschärfe

Unter **O → Effekte → Tiefenunschärfe** bestimmst du die Stärke. In der Außenansicht bleibt deine Figur auch auf **Maximal** scharf. Der Fokus liegt auf ihr. Scharf bleibt alles von der halben bis zur dreifachen Entfernung, also auch der Boden und die Menschen neben dir. Dahinter wird das Bild nach und nach weicher. Vor der Figur verschwimmt nur, was näher als 1,5 m an der Kamera ist. In der Ego-Ansicht und mit der freien Fotokamera sucht der Autofokus die erste Fläche oder Person in der Bildmitte. [confusion.glsl](../shaders/confusion.glsl) legt den scharfen Bereich fest.

Lampen außerhalb der Schärfe werden zu hellen, runden Scheiben. Zu den Ecken des Bilds hin werden sie leicht oval, weil dort der Rand des Objektivs Licht abschneidet. Auf **Maximal** ist eine Scheibe höchstens 2,5 % der Bildhöhe breit, die kleineren Stufen verkleinern sie im gleichen Verhältnis wie bisher.

[bokeh.cpp](../native/gpu/bokeh.cpp) verteilt das Licht in halber Auflösung, nach dem Entwickeln des Bilds und vor der Kantenglättung. [bokeh_split.fs](../shaders/bokeh_split.fs) verkleinert das Bild und merkt sich je Punkt, wie weit er außerhalb der Schärfe liegt. [bokeh_far.fs](../shaders/bokeh_far.fs) sammelt nur den Hintergrund, deshalb bekommt eine scharfe Figur keinen Saum. [bokeh_near.fs](../shaders/bokeh_near.fs) lässt den Vordergrund über seine Kante hinaus auslaufen. [bokeh.fs](../shaders/bokeh.fs) legt beides über das scharfe Bild.

[Die Kamera](../engine/client/scene.lua) kennzeichnet beim Zeichnen die eigene Figur. Ihre sichtbaren Pixel bleiben scharf und fließen in keine der beiden Ebenen ein. Bewegungsunschärfe und Rauschwirkung bleiben unabhängig einstellbar. Die OpenGL-Referenz behält ihre einfache Unschärfe mit zwölf Nachbarn in [post_lens.glsl](../shaders/post_lens.glsl).

Gemessen auf **Maximal** bei 2.560 × 1.600 Pixeln mit gedrosselter GPU, abwechselnd mit und ohne den Effekt. Die Bildzeit stieg in `personen-nacht` von 34,1 auf 35,7 ms und in `kai-mittag` von 37,1 auf 44,6 ms. Nebenher rechneten andere Programme, die Werte schwanken deshalb. Ist die Tiefenunschärfe aus, entfallen alle Durchgänge und ihre Texturen.

### Spiegelungen auf Glas und Lack

Mit **O → Licht → Glas und Lack spiegeln** zeigt ein Autodach nachts die erleuchteten Fenster gegenüber, und ein polierter Boden spiegelt Möbel und Lampen. [echoes.glsl](../shaders/echoes.glsl) verfolgt den gespiegelten Strahl durch das Bild des vorigen Frames. [echo.fs](../shaders/echo.fs) hebt dafür das Licht und die Entfernung in halber Größe auf. Raue Flächen lesen eine kleinere Stufe davon und spiegeln deshalb unscharf. Ab einer Rauheit von 0,55 entfällt die Suche.

Der Strahl trifft, sobald er vor dem Bild war und einen Schritt später dahinter liegt. Auf einer flachen Straße kann das gleich ein ganzes Stück sein, denn dort springt die Entfernung von Zeile zu Zeile. Findet der Strahl nichts, bleibt das bisherige Spiegelbild aus Himmel und Häuserton. Zum Bildrand hin und bei Strahlen zur Kamera geht das eine weich in das andere über. Was verdeckt oder außerhalb des Bilds liegt, kann das Verfahren nicht spiegeln. Das Wasser in der Nähe behält sein eigenes Spiegelbild.

Die gemalten Scheiben der Häuser sind leicht gewellt, siehe `paneNormal` in [glass.glsl](../shaders/glass.glsl). Die Wellen müssen breit und flach bleiben. Die Häuser gegenüber vergrößern jede Neigung, feine Wellen zerreißen ihr Spiegelbild in einzelne Punkte. Zwischen 28 und 60 m geht das Bild in Himmel und Häuserton über. Danach hält der [Fensterbaukasten](fenster.md#rahmen-sprossen-und-gardinen) die Scheiben verschieden hell.

Autolack hat das Material `lacquer` mit der Kennung `0x3d`. Der Klarlack und die Metallflocken wirken mit **Oberflächenglanz**, die Umgebung darin kommt mit den Spiegelungen dazu. Ohne HDR sind sie abgeschaltet.

### Spiegel an der Wand

In Salon, Umkleiden, Bädern und Garderobe siehst du dich im Spiegel, dazu den Raum hinter dir und alle anderen Personen. Das gehört zu **O → Grafik → Spiegelungen** und kommt ohne HDR aus. Mit **Spiegelungen → Aus** bleibt die gemalte Spiegelfläche.

Eine zweite Kamera steht spiegelbildlich hinter der Wand und schaut durch das Glas zurück. Sie zeichnet nur den Ausschnitt, den der Spiegel im Bild einnimmt. Damit ist das Spiegelbild so fein wie die übrige Szene, auch bei flachem Blick entlang der Wand. [looking_glass.hpp](../native/graphics/looking_glass.hpp) berechnet Projektion und Bildgröße, [looking_glass.glsl](../shaders/looking_glass.glsl) setzt das Bild auf das Glas.

[mirrors.lua](../engine/client/mirrors.lua) zeichnet pro Frame höchstens ein Spiegelbild. Es gewinnt der Spiegel, der im Bild am größten ist. Nebeneinander hängende Spiegel an derselben Wand teilen sich ein Bild. Stehen zwei Wände zur Wahl, blendet das alte Bild in 0,2 Sekunden aus und das neue ein. Ab 10 m Entfernung wird es schwächer, bei 12 m endet es. Verdeckte Spiegel und Spiegel auf anderen Stockwerken kosten nichts.

Ein neues Modell mit Spiegel braucht eine Zeile in [scenery/mirrors.lua](../games/linden/scenery/mirrors.lua) mit der Tiefe des Glases und seinen Kanten. Das Glas muss senkrecht stehen und eben sein. Gemalte Glanzstreifen bis 1 cm davor verschwinden unter dem Bild.

Im Spiegel fehlen Umgebungsschatten, Abpralllicht und die Buchstaben, die erst nach der Szene über Schilder gezeichnet werden. Ein Spiegel im Spiegel zeigt seine gemalte Fläche. Solange ein Spiegelbild zu sehen ist, spiegeln nasse Straßen nur den Himmel.

| Szene | ohne | mit |
| --- | ---: | ---: |
| Salon, dicht vor dem Spiegel | 1,93 ms | 2,71 ms |
| Salon, drei Spiegel und zwei Gäste | 2,79 ms | 3,82 ms |
| Salon, flach entlang der Wand | 2,16 ms | 2,55 ms |
| Bad im Motel | 1,67 ms | 2,34 ms |
| Garderobe im Fotostudio | 1,91 ms | 2,85 ms |

Gemessen bei 1.280 × 800 Bildpunkten auf einem M5 Pro mit Metal, je 144 Bilder im Wechsel mit und ohne Spiegel. Ohne Spiegel in der Nähe entsteht kein Aufwand auf der Grafikkarte.

### Scheinwerfer

Ab der Dämmerung leuchten besetzte Autos und Räder die Straße mit Abblendlicht aus. Es endet an einer Hell-Dunkel-Grenze, die nach rechts ansteigt. Personen, Bäume und andere Autos werfen Schatten, die mit dem Auto wandern. Nach einem mittleren Frontschaden fällt die linke Lampe aus, nach einem schweren leuchtet die rechte nur noch schwach. [lights.lua](../games/linden/vehicles/lights.lua) legt Richtung und Stärke fest, [spots.glsl](../shaders/spots.glsl) die Verteilung des Lichts.

Die vier nächsten Kegel zeichnen in jedem Bild ihre Umgebung in ein Tiefenbild mit 768 × 768 Bildpunkten. Ab 56 m Entfernung wird der Schatten schwächer. Weitere Kegel und die Geometriestufe **Niedrig** kommen ohne Schatten aus, ihr Licht endet an der ersten Wand. Bis zu 24 Kegel leuchten gleichzeitig.

| Zehn Autos und sechs Personen auf einer Straße | Bildzeit |
| --- | ---: |
| frühere Kugellampe vor dem Kühler | 4,0 ms |
| Kegel ohne Schatten | 4,7 ms |
| Kegel mit vier Schatten | 5,8 ms |

Ein einzelnes Auto ändert die Bildzeit nicht messbar. Gemessen im Stand bei 1.280 × 800 Bildpunkten auf einem M5 Pro mit Metal. Fahrende Autos sparen dagegen Rechenzeit: Früher ordnete jede Bewegung alle Lampen neu, bei 400 Laternen 3,5 ms pro Bild. Jetzt kommen nur die bewegten dazu, für zehn Autos 0,6 ms.

### Rückleuchten

Rücklichter werfen einen schwachen roten Schein auf die Straße und den Bug des nächsten Wagens. Beim Bremsen wird er gut dreimal so stark und reicht 5,5 m weit. Beide Leuchten teilen sich einen Kegel ohne Schatten. Zehn Autos belegen damit 20 der 24 Kegel. Auf nasser Straße spiegelt sich jede Leuchte einzeln. Das Material `Materials.signal` für Bremslicht und Blinker leuchtet anders als `0x18…` auch am Tag.

Auf der CPU kosten die Rückleuchten von zehn Autos 0,1 ms je Bild. Auf der Grafikkarte ließ sich kein Unterschied nachweisen: Mit und ohne Schein lagen in einer nassen Nachtstraße mit zehn bremsenden Autos bei 1.280 × 800 Bildpunkten 72,6 und 75,4 ms. Die Karte war dabei stark gedrosselt und von anderen Programmen belegt, die Streuung betrug mehrere Millisekunden. Einen Schalter gibt es deshalb nicht.

### Blaue Stunde und Mondlicht

Nach Sonnenuntergang leuchtet der Himmel noch gut eine Stunde blau und gibt dieses Licht an Straßen, Wiesen und Figuren weiter. Danach übernimmt der Mond. Sein Licht folgt der [Phase](wetter.md#mond-sterne-und-milchstraße), und bei klarem Himmel ist er hell genug, dass Häuser, Bäume und Personen Schatten werfen. In mondlosen Nächten hellt der Himmel den Boden auf. Unter Wolken bleibt es dunkel, und Laternen und Fenster sind immer heller als der Mond. Die Kurven stehen in `twilight` und `sunColor` in [light.glsl](../shaders/light.glsl). Sie kosten keine Bildzeit, der Tag ändert sich nicht.

### Farben der Dämmerung

Wie der Himmel eines Tages aussieht, bestimmen die [Lichtstimmungen](wetter.md#lichtstimmungen). `renderer:mood(numbers)` übergibt sie einmal pro Bild nach `atmosphere`: die Farbe der Glut um die tiefe Sonne, Dunst, die Farbe des Nachleuchtens, Menge und Form der hohen Wolken.

- **Glut:** Ein Band am Horizont, nahe der Sonne gelb, weiter weg rot. Es färbt auch den Dunst vor fernen Hügeln.
- **Nachleuchten:** Die Sonne erreicht Wolken noch, wenn sie für den Boden schon untergegangen ist, und beleuchtet sie von unten. Über der Glut steht das Purpurlicht, gegenüber steigt das rosa Band über dem Erdschatten auf.
- **Hohe Wolken** in [wisps.glsl](../shaders/wisps.glsl) sind Streifen oder Flocken weit über den Haufenwolken. Sie entstehen aus dem vorhandenen Rauschen und brauchen keine eigene Textur.
- **Dunst** macht die Sonne röter, den Mittagshimmel blasser und die Ferne weicher. Auch ohne Nebel nimmt er mit den Wolken zu, damit eine Skyline in ein bis zwei Kilometern Entfernung zurücktritt (`airDensity` in [air.glsl](../shaders/air.glsl)).

Das kostete bei 2.560 × 1.600 Pixeln mit Blick aufs Meer 0,1 ms, in der Stadt lag es im Messrauschen. Es wirkt auch ohne HDR. Das Band am Horizont gibt es auch bei abgeschaltetem Wechsel.

### Lichter in der Ferne

Mit **O → Licht → Lichter in der Ferne** leuchten nachts auch die Laternen, deren Straßen noch nicht geladen sind. Über dichten Vierteln steht ein warmer Schein, der bei Wolken und Nebel stärker wird. Tagsüber ändert sich nichts.

`Ground.patch` übergibt jedem fernen Geländestück eine Liste `p.lamps`. Sie nimmt dieselben Aufrufe wie der Renderer entgegen und merkt sich die Lampen im Freien, siehe [glimmer.lua](../games/linden/scenery/glimmer.lua):

```lua
City.lights(p.lamps, cell, 1)
```

Der Client meldet alle Listen zusammen mit `renderer:skyline(lamps)` an, je Lampe Ort, Farbe und Stärke. Eine ferne Laterne sieht genauso aus wie der Lichthof der geladenen. Der Renderer fasst sie auf Feldern von 256 m zu Vierteln zusammen und zeichnet den Schein der zwölf hellsten in [shafts.fs](../shaders/shafts.fs).

### Dampf und Rauch

Mit **O → Welt → Dampf und Rauch** steigen Schwaden aus Gullydeckeln, aus etwa jedem vierten Schornstein und aus den Schloten der Räucherei. [plumes.lua](../games/linden/scenery/plumes.lua) sammelt die Quellen der geladenen Kacheln. Eine Zelle oder ein Ort bringt eigene in `plumes` mit:

```lua
cell.plumes = {{x = 12, y = 0.05, z = -4, color = 0xf1f3f4, power = 0.4, width = 0.7}}
```

`power` ist die Deckung eines frischen Schwadens, `width` die Breite der Öffnung in Metern. Davon hängen auch Höhe und Steigen ab. Der Client meldet alle Quellen mit `renderer:steam(list)` an, sechs Zahlen je Quelle. Neue und wegfallende blenden über.

[steam.vs](../shaders/steam.vs) berechnet jeden Schwaden allein aus der Uhrzeit. Er treibt mit derselben Bö, die Pflanzen und Haare biegt, siehe [wind.glsl](../shaders/wind.glsl). Sonne, Schatten, Himmel und alle Lampen im Freien beleuchten ihn. Der Renderer zeichnet die 32 auffälligsten Quellen in das fertige Licht der Szene und lässt sie vor Flächen und vor der Kamera weich auslaufen. Dafür braucht er HDR. Das Wasser und die Spiegelungen auf Glas zeigen den Dampf nur, soweit sie ihn dem vorigen Bild entnehmen.

### Gischt, Staub und Auspuff

Derselbe Schalter gilt für die Wolken hinter Fahrzeugen. Auf nasser Straße steht hinter den Rädern Gischt, die mit dem Tempo wächst und in Pfützen dichter wird. Trockener Sand, Erde und Kies stauben. Verbrenner rauchen im Leerlauf dünn, sobald die Luft kühl oder feucht ist, also nachts, früh am Morgen, bei Nebel und Regen. Unter einem Dach bleibt die Straße trocken.

[wake](../games/linden/scenery/wake/init.lua) findet die Fahrzeuge im Umkreis von 75 m und meldet jede Wolke einzeln. Woraus sie besteht, steht in [kinds.lua](../games/linden/scenery/wake/kinds.lua):

```lua
renderer:puff{x = x, y = y, z = z, dx = 0, dy = 0.5, dz = 4, life = 1.3, color = 0xdfe5e8, cover = 0.6,
              size = 0.2, growth = 1.0, rise = -0.1, grit = 0.7, puddle = 1}
```

Die Luft bremst die Wolke, danach treibt sie mit dem Wind. `grit` macht aus einem weichen Schwaden Tropfen oder Körner, `puddle` sagt, wie viel von einer Pfütze abhängt. `glow` und `shine` sind das Licht einer Lampe am Entstehungsort, damit färben die Rücklichter die Gischt. Scheinwerfer leuchten in Gischt und Dampf hinein. [puffs.vs](../shaders/puffs.vs) berechnet Ort und Licht, der Renderer hält höchstens 1.024 Wolken und zeichnet sie von hinten nach vorn. Kurz vor der Kamera lösen sie sich auf, damit die Sicht aufs eigene Steuer frei bleibt.

Zehn Autos mit 54 km/h im Regen kosteten bei 2.560 × 1.600 Pixeln 0,55 ms (16,53 zu 17,08 ms im Wechsel gemessen), die Suche in Lua 0,02 ms. Der Test [`puffs`](../tests/puffs.lua) prüft das Bild, `test wake` die Auslöser.

### Brunnen

Wasserstrahlen bestehen aus einzelnen Tropfen, die alle auf ihrer Wurfbahn fliegen. Dicht an der Düse schließen sie sich zu einem Strahl, unterwegs reißt er auf. Wo er auftrifft, spritzt eine Krone, und Ringwellen verziehen das Spiegelbild. Der Wind drückt die Tropfen zur Seite, Laternen beleuchten sie. Das braucht weder HDR noch eine Einstellung.

Ein Ort meldet seinen Brunnen in der Zelle an und baut das Wasser mit [water.lua](../games/linden/scenery/fountains/water.lua):

```lua
cell.fountains = {{x = x, z = z, water = function(x, z)
    local w = Water.new(x, z)
    local u, v = w:jet(1, 0.6, 0, -0.5, 4.2, 0, 0.45, {count = 200, width = 0.012, spread = 0.02, cover = 0.9})
    w:splash(u, 0.45, v, 1, 0.8)
    return w:finish()
end}}
```

`jet` nimmt Düse, Geschwindigkeit in m/s und die Höhe des Wasserspiegels und gibt die Stelle zurück, an der der Strahl landet. Das Ergebnis ist ein unbewegtes Netz, [drops.glsl](../shaders/drops.glsl) bewegt es allein aus der Uhrzeit, [fountain.glsl](../shaders/fountain.glsl) malt es. Es ist nur im Umkreis von 85 m geladen. Auf dem Alten Markt speisen vier Strahlen das Becken unter dem [Bronzeschiff](../games/linden/scenery/city/fountain.lua). Der Brunnen im Ravenmere Park steht in [fountain.lua](../games/linden/klint/park/fountain.lua), dort laufen auch zwei Schalen über. Dessen Wasser kostete bei 2.560 × 1.600 Pixeln aus der Nähe tags 1,2 ms und nachts 0,6 ms, gemessen auf einem Rechner, der nebenbei ausgelastet war. Der Test [`fountain`](../tests/fountain.lua) prüft das Bild, `test fountains` Bahnen und Nachladen.

### Ringe und Gischt im Wasser

Mit **O → Effekte → Ringe und Gischt im Wasser** schlägt Wellen, wer im Meer oder im See unterwegs ist. Beim Waten laufen Ringe von den Beinen weg, beim Rennen und nach einem Sprung kommen Schaum und Tropfen dazu. Schwimmer ziehen einen flachen Keil hinter sich her. Er entsteht von selbst, weil jeder Zug einen eigenen Ring aussendet. Wer tiefer als einen halben Meter taucht, stört die Oberfläche nicht. Die Ringe verbiegen Spiegelbild und Glanz wie im Brunnen und bündeln das Sonnenlicht am Grund. Im Sturm gehen sie in den Wellen unter.

[wakes](../games/linden/scenery/wakes/init.lua) liest die Füße aus der Haltung der Figur. Ein Fuß spritzt so stark, wie er auf das Wasser fällt. Wer auf einem Steg steht, berührt es nicht. Jeder Client rechnet das im Umkreis von 32 m selbst, über das Netz geht nichts.

```lua
renderer:ripple({x, z, radius, slope, length, foam, life}) -- sieben Zahlen je Ring, beliebig viele hintereinander
```

Die Ringe liegen in derselben Karte wie die Druckstellen im [Gras](#gras), nur in einer eigenen Schicht ([ripples.fs](../shaders/ripples.fs)). Schaum erscheint deshalb nur dort, wo auch Wasser ist. Die Tropfen sind dieselben wie am Brunnen und fliegen ihre Bahn nur einmal. In der OpenGL-Referenz fehlen die Ringe. Ohne den Schalter bleibt Schwimmern die frühere, einfache Spur.

Bugwelle und Kielwasser für Schiffe gibt es noch nicht. Die Fähren liegen fest, eine Überfahrt versetzt die Reisenden direkt, und vertäute Boote schaukeln nur.

Mit 20 Personen im Wasser dauerte ein Bild bei 2.560 × 1.600 Pixeln abwechselnd gemessen 160,7 ms mit und 158,8 ms ohne Ringe, in einem zweiten Lauf 202,4 zu 197,2 ms. Die GPU war durch andere Programme völlig ausgelastet, deshalb zählt nur der Abstand, und auch der liegt in der Streuung. Lua brauchte 0,16 ms je Bild. Der Test [`ripples`](../tests/ripples.lua) prüft das Bild, `test wading` Orte und Stärke.

### Nasse und schmutzige Fahrzeuge

Mit **O → Welt → Nasse und schmutzige Autos** liegen Regen und Schmutz auf Karosserien und Rädern. Woher die Werte kommen, steht unter [Schmutz und Nässe](unfallschaeden.md#schmutz-und-nässe). Der Client gibt sie mit `renderer:weathered(nässe, schmutz, tempo)` vor dem Zeichnen mit. Sie reisen in der freien vierten Zeile der Modellmatrix, kein Mesh entsteht neu.

Die Muster hängen am Ort auf der Karosserie und an der gemeinsamen Uhr, deshalb sehen alle dieselben Tropfen. Einzelne Tropfen verschwinden, bevor sie kleiner als ein Bildpunkt werden. Weiter weg bleiben die dunklen Streifen des Wasserfilms und der Schmutz.

Gemessen bei 2.560 × 1.600 Pixeln mit stark gedrosselter GPU, abwechselnd mit und ohne den Effekt: Ein nasses Auto direkt vor der Kamera (`auto-nachtregen`) erhöhte die Bildzeit von 82,8 auf 87,2 ms, also um gut 5 Prozent. Am Tag (`lack-tag`) waren es 41,7 statt 40,2 ms. Trockene, saubere Fahrzeuge überspringen die Rechnung.

### Regen auf Scheiben

![Der Blick vom Fahrersitz im Regen, die Wischer haben ihr Feld gerade frei gemacht](wetter/scheiben.jpg)

Mit **O → Welt → Regen auf Scheiben** liegen Tropfen auf klarem Glas. Sie zeigen die Umgebung dahinter auf dem Kopf und glitzern vor Lampen und Sonne. Im Stand laufen sie nach unten, bei Fahrt nach hinten und über die Frontscheibe nach oben. [pane_rain.glsl](../shaders/pane_rain.glsl) malt sie auf die vorhandene Scheibe:

- **Fahrzeuge** bringen ihre [Nässe](unfallschaeden.md#schmutz-und-nässe) mit. Unter einem Dach kommt nichts Neues dazu, liegende Tropfen trocknen weg. Nur nasse Fahrzeugscheiben zeichnet der Renderer von beiden Seiten, damit auch der Fahrer die Tropfen sieht.
- **Schaufenster, Türen und Fenster** werden nur nass, wo gerade Regen hinfällt. Unter Vordach und Markise bleiben sie trocken. Das liest der Shader aus dem Himmelslicht, ein neues Haus braucht dafür nichts.
- Mit HDR und **Glas und Lack spiegeln** zeigen die Tropfen das letzte Bild, sonst Himmel und Boden.
- Ab 14 m entfällt der Effekt, einzelne Tropfen blenden schon vorher aus. So flimmern ferne Scheiben nicht.

**Scheibenwischer** aus [wipers.lua](../games/linden/vehicles/wipers.lua) haben alle elf Fahrzeuge mit Frontscheibe. Sie laufen, solange jemand am Steuer sitzt und es dort regnet, einmal in 1,6 Sekunden. Der Takt kommt aus der gemeinsamen Uhr, alle Spieler sehen dieselbe Bewegung. Das Feld hinter dem Wischerblatt ist frei und füllt sich langsam wieder. `Glass.across` merkt sich die Frontscheibe, Lage und Länge der Wischer folgen daraus von selbst. Sie laufen auch bei abgeschaltetem Effekt.

Gemessen bei 2.560 × 1.600 Pixeln mit allen übrigen Effekten in der Voreinstellung, auf einer gedrosselten GPU, die nebenbei andere Arbeit hatte. Mit und ohne den Effekt wechselten sich 70-mal ab, angegeben ist der Median der Unterschiede:

| Ansicht | Bildzeit ohne | Unterschied |
| --- | ---: | ---: |
| Vom Fahrersitz im Regen | 53 bis 55 ms | +5,0 ms |
| Dieselbe Ansicht im Trockenen | 54 ms | +0,1 ms |
| Nasses Fenster aus 2 m | 66 ms | +1,8 ms |
| Nullmessung, beide Male mit Effekt | 57 ms | +0,3 ms |

### Pfützen

Nach einem Schauer ziehen sich die Spiegelungen in die Senken zurück. Auf Pflaster versickert das Wasser schneller als auf Asphalt. Reifenspuren, Gefälle und Überdachung begrenzen die Pfützen. Nur auf stehendem Wasser schlagen Tropfen Ringe. [Boden und Gischt](bodenmischung.md#nässe-und-schnee) verwenden dieselbe Wasserlinie. Was das letzte Bild zeigt, auch Leuchtschrift, spiegelt der Boden daraus. Den Rest ergänzt ein zweites Bild von unterhalb der Fahrbahn. Bordsteine und Kaimauern in der Nähe schalten dieses nicht ab, nur Hänge und Rampen (`roadway` in [scenery/init.lua](../games/linden/scenery/init.lua)). Der [Bildtest](../tests/wet_ground.lua) vergleicht Beläge, Gefälle und Restnässe.

### Ablaufender Regen

![Tropfen fallen von der Markise des Cafés, zwei Fallrohre entleeren sich auf den Gehweg, im Rinnstein läuft Wasser zum Gully](wetter/ablauf.jpg)

Mit **O → Effekte → Regen läuft ab** tropft es von Dächern, Vordächern und Markisen. Fallrohre spucken Wasser auf den Gehweg, und im Rinnstein fließt es zum nächsten Gully. Menge und Ende bestimmt das [Wetter an der jeweiligen Stelle](wetter.md): Hinter einem Schauer tropft es noch einige Minuten vereinzelt, und unter den Kanten bleibt der Boden länger dunkel. Bei Schnee und Frost läuft nichts. Alle Spieler sehen dieselben Tropfen, weil Ort, Uhr und Wetter sie festlegen.

- **Dachkanten** findet [runoff.vs](../shaders/runoff.vs) selbst im Höhenbild von oben, das auch das Himmelslicht nutzt. Ein neues Haus oder eine neue Markise braucht dafür nichts. Eine Kante liegt mindestens 1,1 m über dem Boden oder einer Theke und gehört zu einer Fläche, die drei Bildpunkte von je 25 cm breit und tief ist. Mauern, Pfosten und Baumkronen tropfen deshalb nicht. Von flachen Dächern über 6,5 m tropft es nicht, Hochhäuser entwässern nach innen. Tropfen sind bis 25 m Entfernung zu sehen.
- **Fallrohre** stehen für Zeichnung und Wasser gemeinsam in [downpipes.lua](../games/linden/scenery/buildings/downpipes.lua).
- **Rinnsteine** melden beide Städte als Stücke ihrer Bordsteine an, [Lindenholm](../games/linden/island/streets/gutters.lua) und [Klint](../games/linden/klint/gutters.lua). [lines.lua](../games/linden/scenery/runoff/lines.lua) verbindet Stücke mit gemeinsamem Ende, auch um Rundungen. [channels.lua](../games/linden/scenery/runoff/channels.lua) teilt jede Linie an ihren Gullys und verteilt welche, wo eine Straße keine nennt. Der gezeichnete Gully und das Ende des Wassers kommen aus derselben Liste.
- **Gullys** sitzen auf Lindenholm alle 18 m, in Klints Raster 16 m neben jeder Kreuzungsmitte und in den alten Straßen etwa alle 48 m. Abgesenkte Bordsteine bleiben frei.
- **Richtung:** Bei Gefälle läuft das Wasser bergab, sonst zum näheren Gully. Liegt eine Rundung dazwischen, fließt alles durch sie hindurch zu dem Gully, der ihr am nächsten ist. Endet ein Gefälle ohne Gully, bleibt das Stück trocken.
- **Unter Hochstraßen** kommt kein Wasser dazu. Dort fließt nur, was von draußen in den Rinnstein läuft.

Bei 2.560 × 1.600 Pixeln auf Hoch stieg die Bildzeit in `kai-regen` von 57,8 auf 59,5 ms, in `strasse-nachtregen` lag sie mit 64,2 statt 65,8 ms sogar darunter. Die GPU rechnete nebenbei an anderer Arbeit, solche Unterschiede sind dort Rauschen. Deshalb zeichnete eine zweite Messung den Effekt 20-mal im selben Bild. Umgerechnet kostete er im Median 0,5 ms am Kai und 0,4 bis 0,9 ms auf der Straße.

Für die Rinnsteine beider Städte entstehen je Kachel im Mittel 136 Dreiecke auf Lindenholm, höchstens 332, und 70 in Klint, höchstens 368. Eine Kachel braucht im Mittel 0,4 und 0,1 ms in Lua, höchstens 1,5 ms. Klints Linien berechnet das Spiel einmal in 28 ms, sobald die erste Kachel der Stadt entsteht. Die Zahlen stammen aus LuaJIT auf einem Apple-Rechner unter Nebenlast.

Der Test [`runoff`](../tests/runoff_graphics.lua) prüft das Bild, `test runoff` Gefälle, Rundungen, Hochstraßen, Gullys und Nachladen.

### Hitzeflimmern

An sonnigen Tagen flirrt zwischen etwa zehn und zwei Uhr die Luft über Asphalt, Pflaster und Sand. Weit entfernte Häuser verziehen sich um wenige Bildpunkte. Ganz flach gesehen spiegelt die Straße voraus den Himmel wie eine Pfütze, die beim Näherkommen verschwindet. Hinter dem Auspuff laufender Verbrenner und über Schornsteinen mit Feuer darunter flirrt es auch aus der Nähe und nachts. Wolken, Nebel und nasser Boden beenden die Hitze am Mittag, Regen und Sturm auch die Schwaden. Wem das Flirren unangenehm ist, schaltet es mit **O → Welt → Hitzeflimmern** ab.

[heat.lua](../games/linden/environment/heat.lua) berechnet die Stärke aus der gemeinsamen Uhr und dem Wetter, deshalb haben alle Spieler denselben Mittag. [heat](../games/linden/scenery/heat/init.lua) schaut viermal in der Sekunde nach, wie viel heißer Boden in Blickrichtung liegt, und sucht die acht nächsten Auspuffe und Schornsteine. Auspuffe zählen bis 30 m Entfernung, Schornsteine bis 55 m:

```lua
renderer:heat(strength, ground, {x, y, z, dx, dy, dz, width, power})
```

`ground` ist die Höhe des heißen Bodens. Jede Schwade hat acht Zahlen: Ort, Weg, Breite und Kraft. [post_heat.glsl](../shaders/post_heat.glsl) verschiebt das fertige Bild, erst nach TAA, damit sich keine Schlieren sammeln. Über heißem Boden bleibt bis 28 m Entfernung alles ruhig, eine Schwade bewegt nur, was hinter ihr liegt. An den Kanten naher Dinge setzt die Verschiebung aus, sonst zöge sie deren Farbe mit. In der Außenansicht entfallen Schwaden zwischen Kamera und Figur. Das HUD kommt erst danach ins Bild. Die Spiegelung auf der Straße steht in [mirage.glsl](../shaders/mirage.glsl). Die OpenGL-Referenz zeigt nur sie.

Ohne heiße Luft bekommt der Renderer nichts gemeldet, dann bleibt im Shader nur die Abfrage. Fünf Läufe in `kai-mittag` bei 2.560 × 1.600 Pixeln, abwechselnd mit und ohne den Effekt gemessen, ergaben Unterschiede zwischen −4,0 und +2,3 ms bei 32 bis 70 ms Bildzeit. Die GPU war gedrosselt, nebenher rechneten andere Programme. Im Regen, wo der Effekt nichts zeichnet, wichen die beiden Werte um bis zu 1,9 ms ab. Der Aufwand geht in dieser Streuung unter, eine genauere Zahl braucht einen freien Rechner.

Der Test [`shimmer`](../tests/shimmer.lua) prüft das Bild, `test heat` Uhrzeit, Wetter und Orte.

### Spuren am Boden

Mit **O → Welt → Spuren am Boden** hinterlassen Schuhe und Reifen Mulden in Sand, Erde und Schnee. Auf hartem Grund tragen sie Wasser und Schmutz weiter. Jede Sohle und jeder Hinterreifen verliert dabei mit jedem Schritt oder Meter einen Teil der Ladung. Im Stand trocknet der Wasserfilm weiter, Schmutz bleibt am Reifen. Bei starkem Bremsen kann Gummi auf dem Asphalt zurückbleiben. Die Brandung wäscht einen Abdruck weg, sobald eine Welle ihn erreicht.

Jeder Client verfolgt selbst, wo ein Fuß aufsetzt und wo die Hinterräder entlangrollen. [feet.lua](../games/linden/scenery/marks/feet.lua) erfasst Schritte bis 26 m, [tyres.lua](../games/linden/scenery/marks/tyres.lua) Reifen bis 39 m von der Kamera. Zwischen 24 und 32 m blendet der Shader die Spuren aus. Über das Netz geht nichts.

```lua
renderer:mark({x = x, y = y, z = z, yaw = yaw, length = 0.28, width = 0.10, rise = 0,
               shape = Kinds.shape.sole, matter = Kinds.matter.dent, strength = 1, life = 110})
```

`width` ist beim linken Fuß negativ. `rise` ist die Steigung in Blickrichtung. Welcher Boden weich ist, steht in [underfoot.lua](../games/linden/island/underfoot.lua), dieselbe Datei bestimmt auch den Klang der Schritte. Der Renderer hält die letzten 2.048 Spuren. [tracks.fs](../shaders/tracks.fs) legt sie auf das fertige Licht der Szene und sucht den Boden im Tiefenbild. Deshalb liegen sie auch auf Stufen richtig und nie auf Wänden oder Beinen. Dafür braucht es HDR.

Bei Reifenspuren gibt `strength` die Stärke in der Mitte an. [`falloff`](../native/graphics/marks.hpp) im letzten der 16 Zahlenfelder bestimmt, wie schnell Wasser oder Schmutz pro Meter exponentiell abnimmt. So passen die Enden unterschiedlich langer Abschnitte zusammen. Bei gleichmäßigen Spuren ist der Wert null.

Vor der Erweiterung um Schmutz und Reifenprofile kosteten die Spuren von 128 gehenden Figuren bei 2.560 × 1.600 Pixeln 0,3 ms mehr (24,9 zu 25,2 ms im Mittel über drei Läufe). Der Test [`tracks`](../tests/tracks.lua) prüft das Bild. [`test marks`](../tests/marks.lua) prüft auch den [Übergang zwischen Abschnitten](../tests/marks_film.lua) und [Stopps](../tests/marks_stops.lua).

### Sonnenstrahlen

Mit **O → Welt → Sonnenstrahlen** bleibt die Luft im Schatten von Bäumen, Häusern und Wolken dunkler, und zwischen ihnen scheint die Sonne hindurch. Am deutlichsten ist das im Nebel und mit Blick zur Sonne, an klaren Tagen kaum. Nachts tut der Mond dasselbe.

[sunrays.fs](../shaders/sunrays.fs) geht in halber Auflösung mit acht Schritten den Blick entlang, höchstens 260 m weit, und schlägt jeden Punkt in den drei Schattenkarten der Sonne nach. 16 Nachbarn beginnen an verschiedenen Stellen und werden danach gemittelt. Das Muster hängt nicht an der Zeit, deshalb flimmert es auch ohne TAA nicht. [sunrays_blend.fs](../shaders/sunrays_blend.fs) legt das Ergebnis über das Licht der Szene: Besonnte Luft fügt Licht hinzu, beschattete nimmt etwas Dunst weg. Über alle Blickrichtungen bleibt ein Nebelwald dabei gleich hell. Räume ohne Fenster bleiben klar, unter Wasser und bei geschlossener Wolkendecke entfällt der Durchgang.

### Augen gewöhnen sich ans Licht

Mit **O → Licht → Belichtung anpassen** wird ein dunkler Raum nach dem Eintreten allmählich heller, und die Straße blendet beim Hinaustreten kurz. [meter.fs](../shaders/meter.fs) verkleinert das Licht der Szene auf 16 × 9 Punkte und mittelt die Helligkeit in Verdopplungen. Sehr helles Licht zählt dabei nicht mehr als eine sonnige Wand, sonst zöge eine einzelne Lampe das ganze Bild mit. [iris.fs](../shaders/iris.fs) nähert die Belichtung diesem Wert an, an Helles in etwa einer Sekunde, an Dunkles doppelt so langsam.

Maßstab ist ein gewöhnlicher Blick ins Freie bei gleichem Sonnenstand und Wetter. Deshalb bleibt das Bild draußen fast unverändert. Am Tag kann es um eine Fünftelblende heller werden, damit ein Zimmer dunkler bleibt als die Straße davor. Nachts wird es nie heller, nur ein hell erleuchteter Raum um eine Viertelblende dunkler. Nach einem Sprung auf der Karte gilt sofort der neue Wert. Messung und Ergebnis bleiben auf der Grafikkarte, der Prozessor wartet nicht darauf. Anprobe, Studio und Menüs haben keine Kamera in der Welt und behalten ihr Licht.

### Wolken mit Volumen

Mit **O → Welt → Wolken mit Volumen** türmen sich dichte Stellen der Wolkendecke auf. [billows.fs](../shaders/billows.fs) geht dafür in 64 Schritten durch eine etwa 500 m dicke Schicht. Zwei Proben zur Sonne geben den Wolken eine helle Seite, einen dunklen Kern und einen leuchtenden Rand im Gegenlicht. Die Verteilung kommt aus derselben Karte wie die [Wolkenschatten](#wolkenschatten), deshalb passen Himmel und Boden zusammen.

Die Karte liefert nur die grobe Form, ihre feinen Falten bleiben hier weg. Senkrecht hochgezogen würden sie als Fransen herunterhängen. Die Seiten bekommen stattdessen runde Köpfe in drei Größen aus einem räumlichen Muster, das mit der Wolke zieht. Dünne Ränder lösen sich weich auf. Am Horizont ist ein Schritt breiter als die kleinen Köpfe, dort gehen sie in ihren Mittelwert über und die Wolken liegen flach und geschichtet. Ein Streifen kostet bei Sonne 0,40 statt 0,57 ms je Bild, bei halb bedecktem Himmel 0,57 statt 0,55 ms und bei geschlossener Decke 0,22 statt 0,20 ms. Dafür wurden je Fassung 150 ganze Himmel zu 32 Streifen auf einem M5 Pro mit Metal gezeichnet, dreimal im Wechsel. Angegeben ist der Lauf, den andere Programme am wenigsten störten.

Der ganze Himmel liegt in einem Bild von 1536 × 1536 Pixeln. Jeder Frame rechnet einen von 32 Streifen neu, und zwei fertige Bilder blenden ineinander über. [billows.glsl](../shaders/billows.glsl) gleicht beim Nachschlagen aus, wie weit die Wolken und der Betrachter seitdem gekommen sind. Fenster, Lack und Wasser spiegeln dieselben Wolken. Stellt jemand die Uhr oder das Wetter schlagartig um, entsteht der Himmel in einem einzigen Frame neu. Die Bilder belegen etwa 57 MB. Ohne den Schalter oder ohne HDR bleibt die flache Decke.

### Wolkenschatten

[clouds.glsl](../shaders/clouds.glsl) beschreibt die Wolkendecke für Himmel und Boden. Steht eine Wolke zwischen Sonne und Straße, wird es dort dunkler. Die Decke zieht mit etwa 10 m/s. Bei Sonnenwetter liegt ein Ort rund 30 Prozent der Zeit im Schatten, und das Licht wechselt etwa alle 90 Sekunden. Eine geschlossene Decke wirft keine einzelnen Schatten, sie dämpft die Sonne schon insgesamt.

### Wetter in der Ferne

Mit **O → Welt → Wetter in der Ferne** hat jede Stelle im Bild ihr eigenes [Wetter](wetter.md#ziehende-schauer-gewitter-und-nebelbänke). [view.lua](../games/linden/environment/view.lua) übergibt in jedem Bild die acht nächsten Wetterzellen. [fronts.glsl](../shaders/fronts.glsl) rechnet daraus mit denselben Formeln wie der Server Wolken, Regen, Nebel und Nässe eines Orts aus. Nach `visitWeather(place)` beschreiben `weather` und `thunder` diesen Ort, vorher den des Betrachters.

- **Boden, Häuser und Figuren** nehmen Licht und Nässe ihres eigenen Orts an.
- **Wolken** richten sich nach dem Ort unter ihnen. Rauschen franst den Rand einer Front aus.
- **Regenvorhänge und Nebelbänke** entstehen aus der Strecke, die der Blick durch die Zelle zurücklegt. Diese Strecke lässt sich direkt berechnen, ohne schrittweise durch die Luft zu gehen. Sonne und Mond verschwimmen dahinter. Gegenüber der Sonne steht darin ein [Regenbogen](wetter.md#regenbogen).

Ohne Zellen oder ohne den Schalter bleibt das Bild wie zuvor. Der Wind folgt dem Wetter am eigenen Standort. Die Höhe der [Wellen](wetter.md#wellen-und-strand) richtet sich auch ohne den Schalter nach dem Wetter über dem Wasser. `weatherAtSea(place)` in [fronts.glsl](../shaders/fronts.glsl) rechnet es an jedem Eckpunkt des Wassers aus. Farbe und Schaum nehmen das Wetter, das der Bildpunkt schon kennt.

## Haut, Stoff und Augen

Mit **O → Welt → Oberflächenglanz** bekommen Figuren Poren und Gewebe als feines Relief. Haut spiegelt an flachen Kanten etwas Himmel, Stoff fängt dort Licht in seinen Fasern. Der Glanzpunkt im Auge folgt der Helligkeit der Umgebung und leuchtet im Dunkeln nicht mehr. Die Formeln stehen in [person_gloss.glsl](../shaders/person_gloss.glsl).

In Haut wandert Licht ein paar Millimeter weit, bevor es wieder austritt, Rot am weitesten. Mit **O → Welt → Hautlicht** richtet sich der weiche, rötliche Schattenrand deshalb nach der Wölbung: An Nase und Fingern ist er breit, an Wange und Stirn schmal. Steht die Sonne hinter einem Ohr, scheint sie rot hindurch. Dafür sucht der Shader ein Stück hinter der Fläche noch einmal in der Schattenkarte, ein ganzer Kopf bleibt also dunkel. [scatter.glsl](../shaders/scatter.glsl) rechnet das je Bildpunkt beim Zeichnen der Figur. Bart, Sommersprossen und Tattoos bleiben scharf, Kleidung und Haare unverändert. Es wirkt auch in der Anprobe und ohne HDR. Ohne den Schalter gilt überall derselbe weiche, fast farblose Schattenrand.

### Falten in Kleidung

![Lederjacke, Hemd und Pullover im Sitzen, beim Winken und in der Hocke](kleidung/falten.jpg)

Mit **O → Effekte → Falten in Kleidung** staucht sich Stoff dort, wo sich der Körper beugt: in der Armbeuge, in der Kniekehle, an der Leiste, unter der Achsel und am Bauch. Außen am Gelenk bleibt er straff, ein gestrecktes Glied hat keine Falten. Dreht sich der Oberkörper beim Gehen, ziehen sie schräg über den Bauch.

Wie stark sich ein Gelenk beugt, liest [creases.cpp](../native/graphics/creases.cpp) in jedem Bild aus den Knochen. Dafür braucht es keine Daten vom Server, alle Spieler sehen dieselben Falten. [folds.glsl](../shaders/folds.glsl) formt daraus ein Relief für das Licht, der Umriss ändert sich nicht. Es ist an der Ruhehaltung festgemacht. Deshalb wandert keine Falte über den Stoff, und Drucke, Nähte und Karos verziehen sich nicht.

[folds.lua](../games/linden/character/folds.lua) nennt Tiefe und Breite der Falten in Millimetern. Dünner Stoff wirft viele feine, dicker wenige grobe, Leder und enge Sportsachen geben kaum nach. Ein neuer Schnitt bekommt die Werte seines Platzes, etwa Hemdstoff für ein Oberteil. Für einen anderen Stoff steht seine Nummer dort in der passenden Zeile. Haut, Haare, Schuhe, Gürtel, Handschuhe, Badekleidung, Korsagen und Rüstungen behalten ihre Form, hängende Röcke fallen weiter nach [skirt.glsl](../shaders/skirt.glsl).

Ab 9 m werden die Falten schwächer, ab 14 m entfallen sie. Die OpenGL-Referenz zeigt keine.

Gemessen bei 2.560 × 1.600 Pixeln, abwechselnd mit und ohne den Effekt. Die GPU war gedrosselt und mit anderen Programmen geteilt, deshalb zählt nur der Unterschied. 128 meist sitzende Figuren in Hemd und Hose, dicht vor der Kamera: Im schnellsten Zehntel der Bilder sank die Zeit aus 2 m von 89,6 auf 88,5 ms und stieg aus 6 m von 48,7 auf 50,7 ms. In `personen-nacht` und mit 128 gehenden Figuren im Kreis war der Median mit Falten sogar niedriger als ohne. Der Aufwand geht also in der Streuung unter, eine genauere Zahl braucht einen freien Rechner.

Vorbild waren Fotos auf Wikimedia Commons: [Jeans](https://commons.wikimedia.org/wiki/File:02017_blue_jeans.jpg) legt sich an der Leiste strahlenförmig und an der Jacke in wenigen schrägen Falten, eine [Lederjacke](https://commons.wikimedia.org/wiki/File:Keef_Trouble_against_green_fence_Margate_Kent_England.jpg) knickt am Ellbogen in wenigen breiten, ein [weißes Hemd](https://commons.wikimedia.org/wiki/File:100A9121_mm.jpg) zieht von der Achsel schräg herab. Die Bilder zeigen einzelne Haltungen. Wie sich Falten in Bewegung bilden, ist deshalb nicht mit Aufnahmen verglichen.

## Flächen dicht übereinander

In Metal und Vulkan liegt die nahe Ebene der Kamera bei 1 und die ferne bei 0 (Reversed Z). Die Projektionsmatrix berechnet beide Tiefenkoeffizienten direkt aus den Entfernungen. Mit einem 32-Bit-Gleitkommapuffer bleiben so auch dünne Schichten in größerer Entfernung getrennt. Das gilt ebenfalls im Spiegelbild, in der Anprobe und für die Schrift auf Schildern. Die Bildfilter lesen die Entfernung mit der inversen Abbildung zurück. Für Schattenkarten und die Himmelsabdeckung gilt weiter die normale Tiefenrichtung.

Deckungsgleiche Flächen können weiterhin flackern. Leisten und Schilder brauchen deshalb einen Abstand zur Wand. Der 16-Bit-Ersatzpuffer und die OpenGL-Referenz haben eine gröbere Tiefenauflösung. Bei den bisherigen 24 Bit liegt eine Tiefenstufe in 100 m Entfernung bei etwa 5 mm und in 200 m bei etwa 2 cm.

Einige Kilometer vom Ursprung entfernt kann bereits das Runden der Kamera und der Figur auf zwei getrennte Gleitkommawerte die Kontur der Figur um einen Bildpunkt versetzen. Metal und Vulkan berechnen den Abstand der Figur zum Ursprung des Bildes in doppelter Genauigkeit. Die Projektionsmatrix berücksichtigt den Rest der Kameraposition einmal für alle Objekte und Beschriftungen. Beim [Kameratest](../tests/projection.cpp) bleibt der Abstand über 64 kleine Schritte in beiden Inselhälften konstant.

Die Beschriftung der Bauflächen verwendet eine zur Kamera relative Position. Die nächste Schriftzeile bekommt keinen zusätzlichen Tiefenversatz aus der 2D-Zeichenliste. Der Tiefentest bleibt aktiv, sodass eine Wand auch die Schrift dahinter verdeckt. [B08 und B01](../tests/signs.lua) prüfen Vorder- und Rückseite, Distanz und Verdeckung.

## Vegetation

[Lua](../games/linden/scenery/nature/species.lua) bestimmt Art, Form, Höhe und Nachbarschaft. Linden, Eichen, Birken, Buchen, Erlen, Fichten, Tannen und Kiefern ergeben 54 Varianten. Dazu kommen je drei von Zelkove, Platane, Gleditschie und Ginkgo für die Straßen von Klint. Lockere Blattbüschel sitzen um die Enden der Zweige, dazwischen sieht man Äste und Himmel. `crown` in [materials.glsl](../shaders/materials.glsl) löst jede Fläche vom Rand her in einzelne Blätter auf und dunkelt sie zum Holz hin ab. In mittlerer Entfernung bleibt jedes zweite Büschel an seinem Platz. Jeder Baum hat einen eigenen Farbton, `foliageTone` in [cards.glsl](../shaders/cards.glsl) leitet ihn aus dem Standort ab. Dahinter folgen [Bilder der Bäume](#ferne-bäume). Der [C++-Zwischenspeicher](../native/graphics/plants.cpp) merkt sich die lokale Geometrie beim ersten Aufbau. Weitere Exemplare derselben Form und Detailstufe erhalten beim Einfügen in eine Kachel ihre eigene Größe und Drehung. **F5** verwirft den Speicher beim Neuladen in der Bauansicht.

In den Straßen und im Park von Klint sind die Bäume verschieden alt. [growth.lua](../games/linden/scenery/nature/growth.lua) legt die gezeichnete Höhe nach dem Standort fest. Der Stamm versperrt den Weg weiterhin wie der eines ausgewachsenen Baums.

Gegen die Sonne leuchten dünne Stellen am Rand einer Krone, das Innere bleibt dunkel. Wie viel Laub im Weg steht, liest [backlight.glsl](../shaders/backlight.glsl) aus den Schattenkarten. Einen Schalter braucht das nicht.

Von Hand gesetzte Bäume wie die `kiefer` am Silbersee wachsen aus [denselben Formen](../games/linden/placements/pine.lua) und stehen im Mesh ihrer Kachel. Sie wiegen sich im Wind und wechseln ihre Stufen wie der Wald.

Der [Vertexshader](../shaders/world.vs) bewegt die Kronen im Farbpass. Die Wurzel ist verankert. Oben wirken Wind und kleinere Schwingungen stärker. [Haar und Pflanzen](../games/linden/environment/wind.lua) nutzen die gleiche Windfront. Für die stabilen Kollisionen und die seltener aktualisierten Schatten bleibt die Geometrie in Ruhe.

Für das Verfahren waren die Trennung von [Baumbewegung und Detailstufen](https://developer.nvidia.com/gpugems/gpugems3/part-i-geometry/chapter-6-gpu-generated-procedural-wind-animations-trees), die [Biegung im Vertexshader](https://developer.nvidia.com/gpugems/gpugems3/part-iii-rendering/chapter-16-vegetation-procedural-animation-and-shading-crysis) und das [Bündeln von Vegetation](https://dev.epicgames.com/documentation/unreal-engine/foliage-mode-in-unreal-engine?lang=en-US) hilfreich. Hier werden Baumgruppen pro Kachel gezeichnet. Der CPU-Test trennt den Aufbau der Geometrie von der Bildzeit.

### Gras

Mit **O → Grafik → Dichtes Gras** stehen bis 95 m um die Figur Halme auf Wiesen, Äckern, in Gärten und im Wald. Nahe der Kamera sind es 240 Plätze je Quadratmeter, bei 10 m 170, bei 20 m 56, bei 40 m 16. Ab etwa 20 m stehen nur noch Büschel aus zwei Halmen. Die Halme übernehmen die hellen und trockenen Flecken der Wiese und lesen für ihre Körnung nur die Graskarte. Sie bleiben matt und behalten ihre eigene Neigung zum Licht. Die [Mischung aus Gras, Erde, Laub und Stein](bodenmischung.md) liegt auf dem Boden darunter. Alle Halme biegt dieselbe Bö wie Büsche und Haare.

In Flecken, an Wegrändern und an Gartenzäunen steht das Gras höher, dazwischen blühen Blumen. Gepflegter Rasen bleibt kurz. Eine [Blüte](../shaders/blossom.glsl) ist ein Halm, dessen fünf Eckpunkte an seiner Spitze einen Blütenkopf bilden, sie kostet also kein zusätzliches Dreieck. Welche Farbe wo wächst, hängt nur vom Ort ab.

[lawn.lua](../games/linden/scenery/nature/lawn.lua) beschreibt je Kachel Höhe, Bewuchs, Farbe und Halmlänge an jedem Punkt des Geländes. Eine neue Art Wiese braucht dort nur eine Zeile. [lawns.lua](../engine/client/lawns.lua) schickt pro Bild höchstens vier Reihen davon an den Renderer. [grass.vs](../shaders/grass.vs) setzt die Halme auf der Grafikkarte, ganz ohne Meshes. Ihr Platz hängt nur vom Ort ab.

Der Boden ist dafür in Felder von 4 m eingeteilt. Jedes Feld hat eine feste Reihenfolge von Halmen, und jeder Halm hat seine eigene Reichweite ([grass.vs](../shaders/grass.vs)). Die späteren enden zuerst, deshalb wird die Wiese ohne Ringe und Kanten dünner. [lawn_patches.cpp](../native/graphics/lawn_patches.cpp) sucht in jedem Bild die Felder im Blickfeld, lässt kahle aus und fordert nur so viele Halme an, wie die Entfernung noch zeigt. Einzelne Plätze unter Dächern und auf Wegen verwirft der Vertexshader. Ein Compute-Durchgang ist dafür nicht nötig. Mit der Entfernung gehen die Halme im Ton der Wiese auf, damit einzelne nicht flimmern.

Ob ein Platz frei ist, entscheidet das Höhenbild von oben, aus dem auch das Himmelslicht entsteht. Unter Dächern, auf Wegen, Straßen und Terrassen wächst deshalb nichts, auch nicht unter Gebautem, von dem die Beschreibung nichts weiß. Nur unter Baumkronen sieht man von oben nichts, dort gilt der Plan aus Lua. Das Bild von oben reicht rund 60 m weit, dahinter gilt der Plan ebenfalls allein. Im Spiegelbild und in der OpenGL-Referenz fehlen die Halme.

Halme weichen Füßen, Knien und Rädern aus und richten sich danach langsam wieder auf: nach einem Schritt in 16 Sekunden, nach dem Liegen in 30, in einer Reifenspur in vier Minuten. Büsche, Farn und Blumen bis 2,4 m Höhe geben nach, solange jemand sie streift. Bäume bleiben stehen. Unter dem Wagenboden liegt das Gras so tief, dass kein Halm in den Fahrgastraum ragt. [trodden](../games/linden/scenery/trodden/init.lua) findet Personen und Fahrzeuge im Umkreis von 34 m bei jedem Client selbst. Über das Netz geht nichts, deshalb fehlen Spuren von jemandem, der vorher außerhalb dieses Umkreises vorbeikam.

```lua
renderer:tread({ax, az, bx, bz, radius, strength, life}) -- sieben Zahlen je Druckstelle, beliebig viele hintereinander
```

`strength` 1 legt Halme flach, weniger schiebt sie nur zur Seite. Ohne `life` gilt die Stelle für ein Bild. Der Renderer merkt sich die letzten 8.192 und malt sie in jedem Bild neu in eine Karte von 64 m Seitenlänge ([stamp_maps.cpp](../native/gpu/stamp_maps.cpp), [trodden.fs](../shaders/trodden.fs)). Zum Rand der Karte läuft die Wirkung aus. Solange eine Kachel ihre Detailstufe wechselt, zeigt ihr Boden keine Spur und ihr Wasser keine Ringe, dort liest [transition.fs](../shaders/transition.fs) die Baumbilder. Gras und Büsche lesen auch die Karte des vorigen Bildes, damit TAA ihre Bewegung kennt.

Bei 2.560 × 1.600 Pixeln kostete das Gras auf Hoch im Wohnviertel rund 1,1 ms, mit den früheren drei Ringen bis 32 m waren es 0,7 ms. Belegen andere Programme die GPU, wachsen beide Werte auf etwa das Doppelte. `check3d meadows` zeichnet Wiese, Garten, Forst und Schnee zum Vergleich. Das Ausweichen maß ein Vergleich mit 128 gehenden Figuren auf einer Wiese, abwechselnd mit und ohne: 247,8 zu 248,9 ms und in einem zweiten Lauf 380,1 zu 386,0 ms. Die GPU war dabei durch andere Programme völlig ausgelastet, die absoluten Zeiten sagen also nichts. Ein Unterschied war nicht zu erkennen. Lua brauchte für alle 128 Figuren 0,6 bis 0,7 ms je Bild. Der Test [`grass`](../tests/grass.lua) prüft Wiese, Straße, Dach, Baumkrone, Wind und Reichweite.

### Waldboden

Unter Nadelbäumen liegen braune Nadeln mit Moospolstern, unter Laubbäumen altes Laub, und es wächst weniger Gras. [floor.lua](../games/linden/scenery/nature/floor.lua) rechnet für jeden Punkt des Geländes aus, unter welcher Krone er liegt, auch über Kachelgrenzen hinweg. [ground.lua](../games/linden/scenery/ground.lua) färbt danach den Boden, [forest_floor.glsl](../shaders/forest_floor.glsl) erkennt die Farbe und zeichnet Nadeln, Moos oder Blätter. Für eine Kachel braucht das einmalig etwa 0,7 ms, danach liegt sie im Speicher.

Farn, Heidelbeeren, junge Bäume und Äste stehen in [Gruppen](../games/linden/scenery/nature/thicket.lua): Heidelbeeren unter Nadelbäumen, Farn im Schatten der Laubbäume, Jungwuchs in den Lücken. Sie ersetzen den früheren gleichmäßigen Bewuchs, eine nahe Waldkachel hat mit im Mittel 27.400 statt 28.300 Dreiecken nicht mehr als zuvor. Einzelne [Stämme](../games/linden/scenery/nature/fallen.lua) liegen quer im Wald und sind fest. Wege, Straßen und Bauflächen bleiben frei: Unter allen 2.317 Stämmen der Insel liegt der nächste 3,5 m neben einem Weg. Alles entsteht aus dem Ort der Kachel, deshalb sehen alle dasselbe, ohne dass der Server etwas überträgt.

Bodenfarbe, Gruppen und Stämme gibt es auf jeder Grafikstufe, denn an den Stämmen stößt man sich überall. Halme und Blüten hängen an **Dichtes Gras**.

### Stoff im Wind

Fahnen, Markisen, Wimpel und Wäsche bewegt dieselbe Bö wie die Pflanzen daneben. Bei Flaute hängt eine Fahne am Mast herunter, im Gewitter steht sie waagerecht und schlägt Wellen. Von einer Markise flattert nur der Behang, Wäsche schwingt als ganzes Tuch an der Leine. Die Bewegung folgt allein aus der gemeinsamen Uhr, dem Ort und dem Wetter. Alle Spieler sehen deshalb dieselbe Welle, ohne dass der Server etwas überträgt.

Jeder Eckpunkt kennt seinen Abstand zur befestigten Kante. Dort ist er null, Mast und Gestell bleiben also stehen. [cloth.glsl](../shaders/cloth.glsl) rechnet daraus im Farbpass und im Schattenwurf dieselbe Bewegung, eigene Meshes je Bild gibt es nicht. Für TAA und Bewegungsunschärfe meldet jeder Punkt auch, wo er im letzten Bild war. Die fernen Schattenlagen behalten den Stoff bis zu ihrer nächsten Aktualisierung, wie er beim Zeichnen hing.

Neue Teile brauchen nur eine Markierung. In gezeichneten Szenen umschließt `k:flag(x, z, function() … end)` alles, was an einem Mast weht, und `k:hem(oben, function() … end)` alles, was unter einer Kante hängt. In den Straßen von Klint gilt das für die Markisen der Läden und Wohnhäuser, Marktstände, Wäsche, die irische Fahne und die Wimpel am Autohaus. Importierte Modelle stehen mit einer Zeile in [cloth.lua](../games/linden/placements/cloth.lua). Eine Fahne braucht entlang der Wehrichtung mehrere Unterteilungen, sonst knickt sie. Stoff in Innenräumen bekommt keine Markierung, denn dort weht kein Wind.

120 Fahnen zugleich im Bild kosteten im direkten Wechsel mit stillstehenden Fahnen keine messbare Zeit: Die Unterschiede lagen unter 0,4 ms und fielen mal in die eine, mal in die andere Richtung, bei 640 × 400 Pixeln, allen Effekten, 640 Bildern je Fassung und anderer Last auf dem Rechner. Einen Schalter gibt es deshalb nicht. Der Test [`cloth`](../tests/cloth.lua) prüft Mast, Behang, Wäsche, Schatten und TAA.

### Laub, Papier und Pollen

Mit **O → Welt → Laub und Pollen** lösen sich unter Laubbäumen einzelne Blätter, taumeln zu Boden und rutschen mit den Böen ein Stück weiter. In Gassen, am Kai und in den Straßen von Klint liegt ab und zu ein loses Blatt Papier, in den ärmeren Blöcken öfter. Über Wiesen, Feldern und Waldboden schweben Pollen, die man fast nur im Gegenlicht sieht. Im Regen ist die Luft leer. Nasses Laub klebt am Boden, bis die Straße trocknet. Solange Schnee liegt, fehlt beides.

Der Server überträgt davon nichts. [drift](../games/linden/scenery/drift/init.lua) baut je Kachel ein festes Mesh aus Bäumen, Gassen und Gelände, [drift.glsl](../shaders/drift.glsl) bewegt es allein mit der gemeinsamen Uhr und dem Wetter. Deshalb sehen alle dasselbe Blatt an derselben Stelle.

Für jedes Blatt steht vorher fest, wie weit der Boden in Windrichtung frei ist. Der [Weg](../games/linden/scenery/drift/path.lua) endet, wo die höchste feste Fläche mehr als 5 cm vom Gefälle abweicht, also an Wänden, unter Dächern, an Bordsteinen und Stämmen. In Räume gelangt so nichts, auch nicht bei offener Tür. Personen und Autos halten ein Blatt nicht auf.

Eine Kachel wächst über mehrere Bilder verteilt, das kostete die CPU im Wald 0,4 bis 0,8 ms pro Bild, bis alles steht. Bei 2.560 × 1.600 Pixeln auf Hoch lag die Bildzeit im direkten Wechsel in vier Szenen aus Stadt, Wohnviertel, Forst und Kai um 0,0 bis 0,2 ms höher als ohne. Die Zahl unruhiger Bildpunkte blieb an zwölf Außenstandorten von `flicker` mit 63 gleich. Dort steht die Uhr, gemessen ist also das Bild bei kleinsten Kamerabewegungen und nicht der Flug der Blätter. Der Test [`drift`](../tests/drift_graphics.lua) prüft Weg, Regen, Papier und Gegenlicht, `test drift` alle Wege in zehn Kacheln beider Inseln.

### Ferne Bäume

Auf der fernen Stufe der Kacheln und überall dahinter steht statt eines Baummodells sein Bild auf zwei Dreiecken. Je nach Geometriedetails beginnt sie 60 bis 132 m vor der Kamera. Beim Start fotografiert der [Renderer](../native/gpu/portraits.cpp) alle 66 Varianten mit den Shadern der Szene aus acht Richtungen und drei Höhen und behält nur ihre Eigenfarbe. Licht, Schatten, Wetter und Dunst rechnet der [Shader](../shaders/portrait.glsl) in jedem Bild wie bei einem nahen Baum. Die Richtung der Krone zum Licht leitet er aus ihrer runden Form ab, ein zweites Bild dafür ist unnötig. Aus der Nähe wären die Texel der Bilder zu sehen. Deshalb fransen die Blätter der nahen Bäume Rand und Fläche aus. Laub, das sich selbst beschattet, macht breite Kronen so weit dunkler, wie die Schattenkarten reichen.

Jede Karte dreht sich zum Standort der Kamera und nicht zu ihrer Blickrichtung. Beim Umsehen bewegt sie sich deshalb nicht. Zwischen den Richtungen blendet sie über. Den Schatten wirft ein Drachenviereck, so breit und so hoch angesetzt wie die Krone. Im Wind bewegen sich ferne Bäume nicht.

Die Bilder belegen 39 MiB und entstehen vor dem ersten Bild in 25 ms auf Metal und bis zu 50 ms auf Vulkan. Dafür schrumpfen die Netze der Landschaft: im Blick vom Ausguck über den Forst auf Ultra von 288 auf 68 MiB, auf Mittel von 28 auf 17 MiB. Dabei stehen auf Mittel bis zu viermal so viele ferne Bäume wie zuvor. Die Bildzeit blieb im direkten Wechsel beider Fassungen gleich. Der Test [`portraits`](../tests/portraits.lua) vergleicht Bild und Baum aus 120 m Entfernung am Morgen, Mittag, Abend und im Nebel. Die mittlere Farbe weicht um höchstens 6 von 255 Stufen ab, die Fläche um höchstens 12 %. Der Test [`crowns`](../tests/crowns.lua) vergleicht alle Stufen miteinander bei 30, 60 und 150 m: Zwischen den beiden Modellen ändern sich höchstens 12 % des Umrisses, beim Wechsel zum Bild wegen der vielen Lücken bis zu 17 %. Die Farbe ändert sich um höchstens 6,7 Stufen. Eine Waldkachel im Forst hat dadurch im Mittel 5.800 statt 3.360 Dreiecke auf der mittleren und 87 statt 638 auf der fernen Stufe. Die OpenGL-Referenz zeigt glatte Kronen mit Stamm.

## Grafikstufen

Unter **O → Grafik → Grafikprofil** wählst du eine Vorgabe. Bei eigenen Werten zeigt das Menü **Individuell**. Sichtfeld, Bildratenlimit, Bewegungs- und Tiefenunschärfe, Lichter heller als Weiß sowie Bedienung, Ton und Rauschwirkung bleiben unabhängig. Alte Profile behalten auch die frühere Einstellung für unbegrenzte Bildrate.

| Profil | Sichtweite | Detaildistanz | Materialkante | Sonnenschatten | Spiegelbreite |
| --- | ---: | ---: | ---: | ---: | ---: |
| Niedrig | 2,2 km | 75 % | 256 px | 1024 px | aus |
| Mittel | 3,3 km | 100 % | 512 px | 2048 px | 640 px |
| Hoch | 4,3 km | 175 % | 1024 px | 3072 px | 1280 px |
| Ultra | 12 km | 275 % | 2048 px | 4096 px | 1920 px |

**O → Grafik → Sichtweite** bietet zusätzlich 7 km an. Wer vor allem vom Ausguck weit sehen möchte, kann dort 12 km mit mittleren Geometriedetails kombinieren. Die Angabe bezeichnet die Obergrenze für die Landschaft bei freier Sicht. Wetter, Gelände und Wasser begrenzen die Sicht weiterhin. Wenn eine ältere Landschaft noch im Bild ist, steigt die Sichtweite erst mit dem vollständigen neuen Satz Kacheln.

Die [Baumgrenze](../games/linden/scenery/nature/canopy.lua) übernimmt Arten und Standorte aus den benachbarten Spielkacheln. Weiter entfernt steht ein Baum für alle um ihn herum. Beide sind [Bilder der echten Bäume](#ferne-bäume). Die [Straßen](../games/linden/scenery/distant_roads.lua) folgen jedem Dreieck des vereinfachten Höhenrasters. Die Ackerkanten verwenden die Kurven der Hecken. Die Landschaft hat bei maximaler Sichtweite ein eigenes Himmels- und Meeresmodell. Der [Autofokus](../shaders/confusion.glsl) geht bei einem freien Blick zwischen 24 und 32 m stufenlos auf Fernsicht über.

**O → Welt** stellt die Materialauflösung ein, **O → Licht** die drei Sonnenschattenkarten. Automatische Materialien folgen den Geometriedetails. 2048 Pixel benötigen etwa viermal so viel Texturspeicher wie 1024. Auf der niedrigsten Geometriestufe entfallen die Lampenschatten. Auf Ultra beginnen die sechs Stufen des Lichtscheins bei halber Bildgröße. Kontaktschatten reichen auf Ultra bis 36 statt 26 m. Mit Umgebungsschatten geht der gemeinsame Durchgang dafür 18 Schritte zur Sonne, ohne ihn verfolgt der Bildfilter drei Richtungen im Tiefenbild. **Niedrig** schaltet Umgebungs- und Wolkenschatten, Hautlicht, Abpralllicht, Spiegelungen, Lichter in der Ferne, Dampf, Sonnenstrahlen, die Augenanpassung, das Volumen der Wolken, das Gras, die Tiefe in Stein und Kies, bestoßene Kanten, weiche Sonnenschatten, das Licht aus Fenstern, die Schatten von Menschen im Lampenlicht, den Regenbogen, die Milchstraße, Laub und Pollen, das Hitzeflimmern, die Falten in Kleidung, Ringe im Wasser, ablaufenden Regen sowie Spuren am Boden aus.

Mit **O → Grafik → Detaildistanz (LOD)** verschiebst du Detailgrenzen in Schritten von 25 % zwischen 75 und 275 %. Bei 100 % gelten die bisherigen Entfernungen. Das betrifft Geländekacheln, Modelle, Fahrzeuge und Figuren. Die maximale Sichtweite, die Kollisionsprüfung und die Hörweite bleiben unabhängig davon.

**O → Effekte → LOD-Übergang** bestimmt, wie lange sich Geländekacheln und feste Objektmodelle beim Wechsel dieselben Bildpunkte teilen. **Weich** dauert 320 ms, **Kurz** 160 ms, **Langsam** 550 ms und **Sehr weich** 850 ms. **Sofort** gibt die alte Stufe direkt frei. Ein Richtungswechsel kehrt die laufende Überblendung um. Bei Sprüngen auf der Karte, im Spiegelbild und beim Schattenwurf wird nur eine Detailstufe gezeichnet. Fahrzeuge verwenden versetzte Entfernungsgrenzen für Annäherung und Rückweg.

### Messung am 29. Dezember 2026

Auf dem Mac mit M5 Pro lief [`timing gross`](../tests/render_timing.lua) mit 2560 × 1600 Pixeln und Metal. Die neun Szenen umfassen jeweils 90 Bilder im Stand und 90 in Bewegung. Der Test wartet nach jedem Bild auf die GPU. Der Spitzenverbrauch umfasst den ganzen Prozess einschließlich Grafikspeicher.

| Einstellung | Mittel über 1620 Bilder | 95. Perzentil | Spitzenspeicher |
| --- | ---: | ---: | ---: |
| Bisherige Stufe 2 | 4,57 ms | 10,54 ms | 1,84 GB |
| Mittel | 4,62 ms | 10,13 ms | 1,87 GB |
| Ultra | 7,92 ms | 15,21 ms | 4,00 GB |

Die Tabelle entstand vor den Umgebungs- und Wolkenschatten. Zusammen kosteten sie in denselben Szenen auf Mittel 0,6 ms (5,39 zu 6,01 ms) und auf Ultra 0,1 ms (8,81 zu 8,95 ms). Dort entfallen dafür die drei alten Kontaktstrahlen. Nebenher lief andere Arbeit auf dem Rechner, deshalb sind nur die Unterschiede vergleichbar.

Im Fahrtest mit Ultra dauerten 19 von 6600 Bildern länger als 16,7 ms. Das langsamste Bild dauerte 18,53 ms. Die Messung beginnt nach dem Laden. Beim Wechsel von Mittel auf Ultra am regennassen Kai benötigte das erste Bild rund 0,24 s und der vollständige Wechsel rund 2 s. Die Werte hängen von Szene, Wetter und Hardware ab.

### Kleine Programme je Oberfläche

Eine GPU hält für jeden Bildpunkt Platz für den größten Teil eines Shaders frei, auch wenn ihn dort nichts braucht. Ein Programm für alles bremst deshalb jede Wand mit dem Code für Wasser, Zimmer und Autolack. Der Renderer verwendet darum kleine Programme:

- **Gemalte Geometrie:** [world.fs](../shaders/world.fs) für Wände, dazu [lacquer.fs](../shaders/lacquer.fs), [ground.fs](../shaders/ground.fs), [casement.fs](../shaders/casement.fs) für gemalte Fenster samt Zimmern, [water.fs](../shaders/water.fs) und [sky.fs](../shaders/sky.fs). Alle übersetzen dieselbe [world.glsl](../shaders/world.glsl) mit einer festen Art, der Compiler lässt den Rest weg. Nasse und schmutzige Fahrzeuge nehmen für jedes Material das Programm für Lack.
- **Objekte und Wetter:** [object.fs](../shaders/object.fs) und [weather.fs](../shaders/weather.fs).
- **Figuren:** eigene Programme für Haut, Haare, Strähnen, Kleidung und Maschen aus [person.glsl](../shaders/person.glsl). Alles Übrige zeichnet [person.fs](../shaders/person.fs).
- **Nachbearbeitung:** Steht die Kamera still und verzerrt nichts das Bild, glättet [still.fs](../shaders/still.fs) nur die Kanten.

Welche Markierung zu welchem Programm gehört, steht in [programs.glsl](../shaders/programs.glsl) und in `layerOf` in [layers.cpp](../native/graphics/layers.cpp). Beide müssen zusammenpassen. Beim Hochladen sortiert `arrange` die Dreiecke eines Netzes nach diesen Lagen, Schatten zeichnen es weiter in einem Zug. Beim Wechsel der Detailstufe und in der OpenGL-Referenz zeichnet weiter ein Programm alles.

Teure Abfragen entfallen, wo sie nichts zum Bild beitragen: die Sonne auf abgewandten, trockenen Flächen, die Suche nach weichen Schattenrändern unter geschlossener Wolkendecke und der Spiegelstrahl fürs Hitzeflimmern außerhalb des flachen Blicks.

`stadt` brauchte auf Ultra mit SMAA bei 2.560 × 1.600 Pixeln vorher 28,1 ms je Bild und danach 11,9 ms. Gemessen mit `timing gross 4` direkt nacheinander auf einem M5 Pro mit Metal, je 90 Bilder im Stand und beim Gehen. Alle Szenen, der Weg dorthin und die verworfenen Ideen stehen im [Protokoll](bildzeit-ultra.md).

## Prüfen

- [`panorama`](../tests/panorama.lua) zeigt Aussichtsturm, Himmelsbogen, Wald und Hafen bei festem Wetter. Die letzte Zahl wählt das Profil. Mit `turm focus` folgt eine zusätzliche Aufnahme bei maximaler Tiefenunschärfe.
- [`profiles`](../tests/graphics_profiles.lua) wechselt sechsmal die Einstellungen auf regennasser Straße und prüft den Neuaufbau der Schatten, Spiegelungen und Landschaft.
- [`lod`](../tests/lod_graphics.lua) hält die Kamera fest, prüft den Verlauf an Kacheln und instanzierten Bäumen, kehrt die Bewegung auf halbem Weg um und zeigt beide Einstellungen auch bei 560 × 420 Punkten.

```sh
./build/roleplaycity test nature
./build/roleplaycity test visibility
./build/roleplaycity test plant_cache
./build/roleplaycity check3d panorama build/fernsicht 4
./build/roleplaycity check3d panorama build/fernfokus 4 turm focus
./build/roleplaycity check3d profiles
./build/roleplaycity check3d bewegung
./build/roleplaycity check3d signs
./build/roleplaycity check3d flicker
./build/roleplaycity check3d materials
./build/roleplaycity check3d lamps
./build/roleplaycity check3d scenes strasse
./build/roleplaycity check3d timing klein 2
./build/roleplaycity check3d timing gross 4
./build/roleplaycity check3d stream alle 4 gross
./build/roleplaycity check3d effekte gross 3
./build/roleplaycity check3d antialias
RPC_EDGES=3 RPC_SCALE=0.67 ./build/roleplaycity check3d flicker all
./build/roleplaycity check3d polish
./build/roleplaycity check3d surroundings
RPC_FILM="hdr emission bloom" ./build/roleplaycity check3d scenes kai
```

- [`depth`](../tests/depth.lua) zeichnet eine rote Fläche vor einer grünen Wand in beiden Zeichenreihenfolgen. Der Test prüft an 180 Punkten, welche Farbe sichtbar ist. Die Abstände zur Kamera reichen von 1 bis 200 m, die Flächen liegen auf Metal und Vulkan mit D32 nur 1 mm auseinander. Die OpenGL-Referenz verwendet 10 cm.
- [`flicker`](../tests/render_flicker.lua) bewegt die Kamera in acht Bildern insgesamt etwa einen Viertelmillimeter. Im Salon, bei Baudi, in der Stadtwache und im Modeladen müssen weniger als 0,01 Prozent der Bildpunkte dreimal einen Farbsprung über 40 von 255 Stufen aufweisen. `flicker all` prüft 35 Standorte um 14 Uhr, darunter beide Tattoo- und Musikstudios, die neuen Wohnungen, Häuser und Hinterhöfe. `flicker all 22` wiederholt die Messung nachts. Für den Bewegungsnachweis zählt auch ein kleiner Farbunterschied. Das ist zum Beispiel auf dem dunklen Tannenpass wichtig. Ein einzelner Name wie `flicker salon 14` schreibt stattdessen vier RGBA-Rohbildfolgen zum Nachmessen.
- In den ursprünglichen 23 Ansichten mit 1.600 × 1.000 Pixeln fiel die Summe der auffälligen Bildpunkte auf einem MacBook Pro mit M5 Pro und Metal von 723 auf 134 mit umgekehrter Tiefe und auf 91 mit präziserer Kameraposition. Vulkan über MoltenVK kam zuletzt auf 101. Im Abstand von 80 m zu Baudi blieben mit Metal 4 von 164 übrig. Diese Probe zählt auch geglättete Kanten, die ihre Helligkeit beim Überqueren eines Bildpunkts in mehreren Schritten ändern.
- `RPC_FILM` wählt die Lichteffekte für `scenes` und `flicker`. Möglich sind `hdr`, `emission`, `bloom`, `grading`, `shafts`, `polish`, `occlusion`, `clouds`, `scatter`, `bounce`, `mirrors`, `skyline`, `steam`, `iris`, `billows`, `sunrays`, `relief`, `tracks`, `chipped`, `penumbra`, `windows`, `daylight`, `raindrops` und `folds`, `aus` steht für das bisherige Bild. Ohne die Variable gelten die Voreinstellungen des Spiels.
- `effekte` misst jeden Lichteffekt mit und ohne in denselben Szenen. Den Test allein laufen lassen. `RPC_VARIANTS="hdr,hdr+dampf"` vergleicht nur die genannten, dafür öfter.
- [`compare_frames.py`](../scripts/compare_frames.py) misst zwei Stände des Projekts gegeneinander, zum Beispiel vor und nach einer Änderung. Beide laufen gleichzeitig und wechseln sich jede halbe Sekunde ab. Nacheinander gemessen verfälscht der schwankende Takt der GPU das Ergebnis, derselbe Stand brauchte so mal 25 und mal 50 ms.
- `surroundings` prüft, dass eine Ecke dunkler wird und offener Boden nicht, dass Wolkenschatten wandern und dass beides ohne Schalter verschwindet.
- `skin` prüft, dass die Sonne durch ein Ohr leuchtet, aber nicht durch den Kopf, und dass Kleidung gleich bleibt.
- `bounce` prüft, dass eine rote Wand den Schatten neben sich färbt und eine graue nicht, dass offener Boden gleich bleibt und dass die Farbe beim Drehen der Kamera nicht springt.
- `mirrors` prüft, dass Lack eine rote Wand spiegelt und matter Boden nicht, dass das Spiegelbild weich verschwindet, wenn die Wand das Bild verlässt, und dass ferne Scheiben die Häuser gegenüber ohne einzelne Punkte zeigen.
- `joints` prüft, dass eine Bodenfuge mit der Entfernung blasser wird und mit jeder Kantenglättung eine durchgehende Linie bleibt.
- [`focus`](../tests/focus.lua) vergleicht zwei gleich weit entfernte Figuren mit und ohne Tiefenunschärfe, tauscht die eigene Figur und wechselt in die Ego-Ansicht. Mit `check3d focus <Ordner> proof` speichert der Test die Vergleichsbilder in einem vorhandenen Ordner.
- `looking_glass` prüft, dass ein Wandspiegel den Raum seitenrichtig zeigt, nichts hinter der Wand und nichts über den Rahmen hinaus, dass Nachbarn sich ein Bild teilen und dass beim Wechsel nichts springt.
- `gorge` prüft, dass es zwischen zwei Hochhäusern zur Straße hin ohne Kante dunkler wird, ein einzelner Turm gleich hell bleibt und das Licht eines Orts nicht davon abhängt, wo die Figur steht.
- [`lamp_glass`](../tests/lamp_glass.lua) hängt ein Licht 36 cm unter sein Lampenglas. Der Test prüft den hellen Punkt aus der Nähe und der Ferne, Regen und Nebel an beiden Enden der Sichtlinie, eine Nebelbank dazwischen und die Verdeckung durch eine Wand.
- `skyline` prüft, dass ferne Laternen nur nachts leuchten, die Luft über ihnen warm schimmert und eine Laterne beim Laden ihrer Straße nicht springt.
- `undergrowth` prüft Nadeln, Moos und Laub auf dem Boden und dass Blumen nur in hohem Gras blühen und stillstehen. `test forest_floor` prüft auf der echten Insel, dass der Boden den Kronen folgt, für alle gleich ist und liegende Stämme fest sind.
- `grass` prüft, dass Halme auf offener Wiese und unter Kronen wachsen, nicht auf Straßen und unter Dächern, dass die Wiese ihre Farbe behält und ohne Wind alles stillsteht.
- `ripples` prüft, dass ein Ring mit der Zeit wächst und vergeht, der Sturm ihn verschluckt, Schaum nur auf dem Wasser liegt, Tropfen einmal fliegen und mit TAA nichts zurückbleibt.
- `trodden` prüft, dass kein Halm einen Schuh verdeckt, dass sich das Gras in seiner Zeit aufrichtet, ein Busch ausweicht und ein Baum nicht, dass am Rand der Karte nichts springt, der Schalter alles entfernt und mit TAA nichts zurückbleibt. `test trample` prüft Füße, Reifen, Straßen und wer keine Pflanzen berührt.
- `relief` prüft, dass Fugen und Steine nah an der Kamera Tiefe haben, in der Ferne nicht, dass nichts flimmert und dass Putz, Holz und Beton glatt bleiben.
- `crowns` prüft, dass Bäume zwischen ihren Stufen Umriss und Farbe behalten, in der Ferne nicht glatt werden und gegen die Sonne am Rand leuchten.
- `portraits` prüft, dass Bilder ferner Bäume morgens, mittags, abends und im Nebel Farbe und Größe der echten Bäume treffen.
- `fountain` prüft, dass Strahlen ihre Bahn halten, während sich die Tropfen bewegen, dass sie hinter Wänden verschwinden, Ringe schlagen und Lampenlicht annehmen.
- `puffs` prüft, dass Wolken hinter Fahrzeugen vergehen, mit dem Wind ziehen, in Pfützen dichter sind, das Licht von Laternen, Scheinwerfern und Rücklichtern annehmen, die Kamera nicht blenden und mit TAA keine Spur hinterlassen.
- `tracks` prüft, dass Abdrücke auf Boden und Stufen liegen, nicht auf Wänden und Pfosten, dass Mulden Licht und Schatten haben, nasse Tritte trocknen und Brandung und Regen sie löschen.
- `chipped` prüft, dass Stein und Ziegel an Kanten Stücke verlieren, Holz wenig, Lack und runde Säulen nichts, dass die Flächen dazwischen und der Boden gleich bleiben und dass der Schaden beim Vorbeigehen an seinem Ort bleibt. Entlang feiner Fugen dürfen keine schwarzen Punkte stehen.
- `bodywork` prüft, dass Regen und Schmutz außen liegen und nicht im Innenraum, dass Wasser läuft und auf trocknendem Lack stehen bleibt, dass Schrift lesbar bleibt und aus 30 m nichts flimmert.
- `raindrops` prüft, dass Tropfen die Sicht mit und ohne HDR nur dort bedecken, wo kein Wischer war, dass sie nach dem Regen stehen bleiben, von beiden Seiten eines Schaufensters zu sehen sind und unter Dächern und auf fernen Scheiben fehlen. `test wipers` prüft Takt, Dach und Maße der Wischer.
- `folds` prüft, dass sich Stoff in Armbeuge und Kniekehle staucht, außen und in Ruhe glatt bleibt, Leder kaum nachgibt, Haut unverändert ist, beim Gehen nichts springt und aus 15 m nichts mehr zu sehen ist.
- `runoff` prüft, dass es im Regen von einem Dach tropft und danach weniger, dass der Boden unter der Kante feucht bleibt und der Rinnstein fließt. Bei Trockenheit und Frost, unter dem Dach und an einer Gartenmauer darf nichts tropfen.
- `bokeh` prüft, dass eine kleine Lampe zu einer runden, lückenlosen Scheibe wird, die zur Ecke hin schmaler ist und mit TAA ruhig steht, dass eine scharfe Platte keinen Saum bekommt und dass der Rand einer unscharfen Platte davor nach beiden Seiten ausläuft.
- `shimmer` prüft, dass sich über heißer Straße nur Fernes bewegt, eine Schwade nur verzieht, was hinter ihr liegt, eine nahe Platte ihren Rand behält, die Straße nur weit voraus spiegelt und mit TAA nichts zurückbleibt.
- `penumbra` prüft, dass der Schatten eines Bretts mit dessen Höhe weicher wird, dicht darunter scharf bleibt, ohne Ringe verläuft und beim Wechsel der Schattenlage gleich breit bleibt.
- `window_light` prüft, dass ein beleuchtetes Fenster den Boden davor in seiner Farbe erhellt, nicht aber hinter der Wand, am Tag oder neben einer dunklen Scheibe, und dass sich beim Gehen nichts ändert.
- `daylight` prüft, dass ein Raum am Fenster heller ist als an der Rückwand, dass weder Wand noch Straße, ein Raum ohne Fenster oder eine Scheibe zwischen zwei Räumen Licht bekommen und dass sich beim Gehen nichts ändert.
- `snow` prüft, dass Schnee auf offenem Boden und auf Kisten liegt, nicht an Wänden, unter Dächern oder auf gefahrenen Autos, dass eine dünne Decke Lücken hat, Flocken langsam fallen und das Bild ohne Winter gleich bleibt.
- `rainbow` prüft Winkel und Farbfolge beider Regenbögen und dass sie bei hoher Sonne, nachts, unter Wolken, ohne Regen und vor nahen Häusern fehlen.
- `night` prüft, dass die beleuchtete Seite des Mondes zur Sonne zeigt, Wolken und Regen ihn verdecken, Sterne beim Drehen der Kamera nicht flimmern, Schatten vom Mond weg zeigen, Neumondnächte hell genug bleiben und die Dämmerung bei keiner Phase springt.
- `cloth` prüft, dass Fahnen bei Flaute hängen und im Sturm stehen, dass Mast und obere Kanten stillhalten, dass der Schatten mitgeht und dass TAA den Stoff nicht verwischt.
- `drift` prüft, dass Blätter fallen und nur so weit rutschen, wie der Boden frei ist, dass sie im Regen liegen bleiben, dass Pollen gegen die Sonne leuchten und dass derselbe Moment immer dasselbe Bild ergibt.
- `twilight` prüft, dass der Abend ohne Sprung dunkler wird, die blaue Stunde blau ist, der Mond Schatten wirft und Wolken ihn verdecken.
- `sunrays` prüft, dass die Sonne neben einem Turm durch den Nebel scheint und nicht durch ihn hindurch, dass ein Raum ohne Fenster klar bleibt und dass nichts kriecht.
- `storm` prüft, dass ein Blitz Boden und Dunst für einen Moment erhellt und das Auge danach nicht dunkler sieht.
- `highlights` prüft mit einem gedachten HDR-Display, dass eine Lampe über Weiß hinausgeht und ein Menü davor nicht, dass gespeicherte Bilder gewöhnlich bleiben und dass sich ohne ein solches Display nichts ändert.
- `iris` prüft, dass ein dunkler Raum am Tag nach und nach heller wird, die Straße danach kurz blendet, Nächte dunkel bleiben und weder eine Lampe am Bildrand noch das Studio etwas ändert.
- `billows` prüft, dass Wolken mit Volumen dort stehen, wo die flache Decke sie hat, dass sie nicht in senkrechte Fransen zerfallen, dass sie mitziehen, beim Wetterwechsel nicht springen und nach einem Zeitsprung sofort stimmen.
- `moods` prüft, dass Abendglut, Nachleuchten, Gegenseite und hohe Wolken ihre eigenen Farben haben und Dunst den Mittag blasser macht. `test moods` prüft, dass alle Spieler dieselbe Stimmung haben, nichts springt und sich benachbarte Abende unterscheiden.
- `fronts` prüft, dass Shader und Lua an jedem Ort dasselbe Wetter berechnen, dass ein Schauer nur in seiner Richtung zu sehen ist und dass beim Durchziehen nichts springt.
- `steam` prüft, dass Schwaden mit dem Wind ziehen, das Licht einer Lampe annehmen, an Wänden und Boden weich auslaufen, langsam erscheinen und mit TAA keine Spur hinterlassen.
- `polish` prüft Normalkarte, Glanz, Metall und Verschattung an [Prüftafeln](../tests/polish_models.py), die der echte Importer geschrieben hat.
- `flicker all` ergab mit allen Lichteffekten um 14 Uhr 172 auffällige Bildpunkte über alle Standorte, um 22 Uhr 40. Der höchste Wert eines Standorts lag bei 54 im Abstand von 80 m zu Baudi, mit und ohne Effekte fast gleich. Erlaubt sind 160. `flicker all 11 schnee` legt überall Schnee, dort lag der höchste Wert bei 45.
- Weiche Sonnenschatten, Licht aus Fenstern, nasse Autos, Scheibenregen, Regenbogen, Milchstraße, Laub und Hitzeflimmern kosteten zusammen 3,1 bis 3,6 ms, bei 32 bis 41 ms Bildzeit mit allen Effekten. Gemessen in `stadt`, `kai-mittag`, `auto-nachtregen` und `personen-nacht` bei 2.560 × 1.600 Pixeln im direkten Wechsel, auf einer gedrosselten GPU.
- `plant_cache` vergleicht den CPU-Aufwand für 162 Bäume bei gleicher Dreieckszahl. `bewegung` prüft stillen Boden, Wind, den gekippten Stuhl und das Zurücksetzen.
- `spots` prüft, dass Scheinwerfer die Straße erhellen, über ihrer Linie und hinter der Lampe nichts, dass eine Person einen Schatten wirft, dass höchstens vier Kegel ein Tiefenbild bekommen und dass Rückleuchten den Scheinwerfern weder Bild noch Platz nehmen.
- `tail_lights` prüft den roten Schein hinter dem Auto, das stärkere Bremslicht bei Tag und Nacht, eine beschädigte Rückleuchte und die Zahl der Kegel bei zehn Autos.
- `lamps` prüft, dass jede feste Lampe genau einen Tiefenwürfel erhält und bewegte Lampen die übrigen nicht aufhalten.
- `scenes` schreibt Ansichten mit festem Ort, fester Uhrzeit und festem Wetter nach `build/szene-*.png`. Damit lassen sich zwei Stände Bild für Bild vergleichen. Das Wort dahinter wählt Szenen nach ihrem Namen aus, eine Zahl danach die Grafikstufe.
- `timing` misst neun Szenen im Stehen und Gehen. Es nennt die Zeit bis zum fertigen Bild und den Anteil der CPU. `klein` steht für 1280 × 800, `gross` für 2560 × 1600 Pixel, die Zahl für die Grafikstufe. Mit `RPC_PROFILE=1` kommt der Anteil von Lua dazu. Der Profiler von LuaJIT ist nicht ganz zuverlässig, ein solcher Lauf kann hängen bleiben.
