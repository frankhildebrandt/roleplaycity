# Klint bei Nacht · Übergabe vom 31. Dezember 2026

**2026.12.68 ist online.** Stand der Prüfung um 20:51 Uhr MEZ. Ausgeliefert wurde [b54dded1](https://github.com/frankhildebrandt/roleplaycity/commit/b54dded1f116c811fb97d506f901c2c08ada1376). Die [Spielhinweise](https://github.com/frankhildebrandt/roleplaycity/blob/b54dded1f116c811fb97d506f901c2c08ada1376/cmd/gateway/web/neu.md) stimmen mit dem [Beitrag des Lindenboten](https://discord.com/channels/1586801568580243590/1586809089864900648/1588283247878607080) überein.

## Womit weiterarbeiten?

1. Für Änderungen den aktuellen Stand von `origin/main` holen. Den Stand oben zum Nachstellen der Veröffentlichung verwenden. Dieser Dokumentationszweig baut auf der [ersten Übergabe](https://github.com/frankhildebrandt/roleplaycity/blob/2611d42f68c94d65f8d98dc9a949451773bab473/docs/klint-handover.md) auf. Er enthält die damaligen Arbeitsdateien.
2. Die Inselzweige sind bereits integriert. Die 14 Einzelkorrekturen tragen bei der Übernahme neue Commit-IDs. Keine alten Arbeitszweige erneut zusammenführen.
3. Vor dem nächsten Spielupdate den geprüften Archivstand `a04e073a4244` aus `release/klint-live-68` auf dem Release-Mac berücksichtigen. Er ergänzt die Spielhinweise und den Discord-Link zu 2026.12.68. Eine Veröffentlichung des Archivs allein würde einen weiteren Serverwechsel auslösen.
4. Die nächsten Sichtprüfungen stehen [am Ende dieser Übergabe](#später-getrennt-fortsetzen). Beim Testen lokale Profile und den Testserver verwenden.

```sh
git fetch --no-tags origin main
git merge-base --is-ancestor b54dded1f116c811fb97d506f901c2c08ada1376 origin/main
git log --oneline b54dded1f116c811fb97d506f901c2c08ada1376..origin/main
git diff --stat b88482e101d09ccc92947a676cd2a367b0b4251a b54dded1f116c811fb97d506f901c2c08ada1376
```

## Was ist enthalten?

Der gemeinsame Stand `21f95a0c` baut auf 2026.12.67 mit Telefon, Jobs, Startkorrektur und Fotokamera auf. Die Einzelübernahmen umfassen die Asphaltkorrekturen aus `43279108..4b719acf`, die Arbeiten an Licht, Fassaden und Requisiten aus `e1616bd6..d605ade5`, die Türpfosten aus `9eeb2d00` und den Feuerlöscher im Sägewerk aus `ed45ab6b`.

[PR 133](https://github.com/frankhildebrandt/roleplaycity/pull/133) bereitet Grafikprogramme parallel vor. Die zusammengeführte Version berücksichtigt beide einseitigen Glasvarianten. `3104b0f2` bringt den Corvane-Piloten und die Speicherarbeit an Figuren ein. `7d5b210d` ergänzt die [Controllerbelegung](https://github.com/frankhildebrandt/roleplaycity/blob/b54dded1f116c811fb97d506f901c2c08ada1376/docs/gamepad.md). `6f6ab4d7` setzt die Vulkan-Konfiguration des Testbuilds auf dem Mac.

Am Bushalt öffnet Steuerkreuz rechts mit leeren Händen den Fahrplan. Mit gezogener Waffe bleibt es beim Waffenwechsel. Für die Abnahme wurden außerdem das Testmodell für gefütterte Stoffe und die Verlinkung der beiden eigenständigen Tattoo-Prüfungen korrigiert.

## Warum steht der Lauf bei GitHub auf „abgebrochen“?

Der [Lauf für diesen Commit](https://github.com/frankhildebrandt/roleplaycity/actions/runs/53017690239) hat die Pakete für Linux und Windows gebaut. Auf dem Mac bestanden alle 295 Tests, die Tattoo-Prüfung, der Clienttest und der Kleidungsvergleich. Beim anschließenden Test des gepackten Servers erreichte der Job das Gesamtlimit von 55 Minuten. Für diese Veröffentlichung wurde der Mac-Build einmalig lokal erstellt und der Test des gepackten Servers in 42,22 Sekunden abgeschlossen. Nach der lokalen Gegenprobe wurde der zweite automatische Versuch gestoppt, um einen weiteren Serverwechsel zu vermeiden.

Das Paket enthält die GitHub-Artefakte für Linux und Windows und den lokalen Mac-Build desselben Commits. Alle 5.622 Dateien der Spielwelt stimmen mit Git überein. Der reguläre Auslieferungscode hat das Paket geprüft, die Manifeste auf dem Server signiert und die neue Version aktiviert. Die Gesundheitsprüfung bestand beim ersten Wechsel. Eine Rücknahme war nicht nötig. Der temporäre Helfer wurde entfernt. Der nächste Push auf `main` verwendet wieder den regulären Ablauf. Eine erneute Ausführung dieses alten Laufs könnte einen zweiten Serverwechsel auslösen.

## Wie wurde das geprüft?

| Bereich | Ergebnis |
| --- | --- |
| Veröffentlichung | 291 Tests unter Linux, 294 unter Windows und 295 im frischen lokalen Mac-Build bestanden. Der gepackte Server und das Launcher-Update liefen auch auf dem Mac durch. Öffentliche Revision, Spielhinweise, Prüfsummen der drei Launcher, signierte Manifeste und Discord-Index abgeglichen. Netzwerkprotokoll 44. |
| Lokale Tests | 295 von 295 CTests, darunter 80 Kerntests. PostgreSQL mit Neustart und Migration, Go und Spiel-MCP mit Race-Detektor. Die Tattoo-Prüfungen umfassen 380 Motive, 24 Bänder und 360 Strahlen. |
| Anreise | 198 gerichtete Busverbindungen, 128 Ankünfte je Club, 45 Sitzplätze, zehn Barhocker. Geschlossene Türpfosten halten Flüstern auf. |
| Gemeinsamer Abend | Zwei lokale Clients, sechs Käufe, getrennte Sitze und gleichzeitig tanzende Figuren. Nach drei Prozessneustarts stimmten Bestände und Konten. Die Probe setzt die Figuren an Hocker und auf die Tanzflächen. Sieben ergänzende Tests decken unter anderem Fußwege, Fähre und Bus ab. Ein manueller Abend zweier Spieler steht noch aus. |
| Grafik | Auf dem 2×-Display änderten sich bei 0,25 mm Kameraversatz 1.631 von 996.480 Asphaltpixeln um mehr als drei Rotstufen. In der Gegenprobe davor waren es 5.198. Die Grenze blieb bei 2.989. Metal und Vulkan über MoltenVK geprüft, 75 Shader reproduziert. |
| Start und Speicher | Ultra auf dem Test-Mac brauchte mit leerem Cache 19,0 Sekunden zur Vorbereitung und beim zweiten Beitritt 2,0 Sekunden. In der Anprobe fiel der Median der letzten fünf Pausen von 2.385,4 auf 1.931,4 MiB. Der Spitzenwert stieg von 2.397,5 auf 2.506,2 MiB. |

Bei einer zusätzlichen Zeitmessung unter Last scheiterte die Funkprobe einmal an ihrer Vier-Sekunden-Grenze. Auf dem frisch gebauten Mac-Client bestanden zehn Wiederholungen in Folge. Eine Sichtprobe auf Windows- und Linux-Grafikkarten steht noch aus. Ein physisches Gamepad stand hier ebenfalls nicht für die Prüfung zur Verfügung. Beim Vergleich von 300 Kleidungskombinationen blieben die 17 bereits bekannten Durchdringungen bestehen.

## So lässt sich die Abnahme wiederholen

In einem sauberen Arbeitsverzeichnis des gewählten Kandidaten mit eigenen Build- und Ausgabeverzeichnissen arbeiten. Abhängigkeiten und andere Plattformen stehen in der [Bauanleitung](../README.md). Die Grafikprüfungen erfordern eine grafische Sitzung. Schwere Grafikläufe je Rechner nacheinander starten.

```sh
git rev-parse HEAD
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel 4
python3 -B scripts/shaders/check.py
python3 -B scripts/shaders/compile.py --check
ctest --test-dir build -j 6 --output-on-failure
python3 -B -m unittest examples.klint.test_spielabend
./build/roleplaycity check3d join 4 27311
./build/roleplaycity check3d wet_ground
./build/roleplaycity check3d vertex_paint
./build/roleplaycity check3d microdetails build/klint-abnahme sockel,fallrohr,klint-rohr,klint-licht tag,nass,nacht,nachtnass
./build/roleplaycity check3d woodland build/klint-muehle saege referenz
./build/roleplaycity check3d woodland build/klint-muehle saege spiel
```

Die [Einreiseprobe](../tests/join_graphics.lua) startet ihren eigenen lokalen Server auf Port 27311. Für den ersten Start nach einem Update ein frisches Testprofil mit leerem Shader-Cache verwenden. Auf macOS mit freiem lokalem Port 27180 und LuaJIT im Suchpfad über `python3 examples/klint/spielabend.py` zwei temporäre Profile starten. Den [Spielabend](spielabend.md) mit beiden Figuren durchspielen. Beide Fenster zum Beenden schließen.

Bei der nächsten Abnahme den dedizierten Server mit eigener Testdatenbank, Einreise, Telefon, Job, Fähre, Bus, Clubtüren, Sprachreichweite, Käufe und erneute Anmeldung prüfen. Keine Testdaten an den Live-Server senden. [Protokollversion 44](../engine/protocol.lua#L3) auf Client und Server gemeinsam prüfen. Unter Windows, Linux und macOS die jeweilige Releaseprüfung einschließlich Launcher und signiertem Update abschließen.

## Spielorte und Gestaltung

Von Lindenholm über den Südhafen nach Mist Wharf fahren. Mit Linie 05 geht es zum Ravenmere Park und später nach Klint Central. Für 02 und 03 dort den Steig wechseln. [Alle Bedienhinweise](klint-clubs.md) und [drei Originalaufnahmen aus der Zweispielerprobe](https://github.com/frankhildebrandt/roleplaycity/tree/651dc38d37c2d7c8d9f4661181707b8f52c7eb28/docs/klint-spielprobe) sind verfügbar.

| Ziel | Anfahrt | Bei der Sichtprüfung beachten |
| --- | --- | --- |
| Aftercut, 21 Civic Avenue | 05 · Ravenmere Park | Tanzclub mit Schallplattenboden, Licht an den zwei Hälften und Sicht zur Theke |
| Ruby Rooms, 7 East Cut Avenue | 03 · Slate Row | Rotlichtviertel und Varieté, Bühnenvorhang, Bistrotische und Bar |
| Velvet Finch, 9 Crown Street | 02 · Crown Point | Nachtsalon mit Nussbaumparkett, Samtsofa und goldenem Finken |
| Sägewerk Balkenbruch, Alte Forststraße | Westliches Lindenholm | Rinde, Stirnholz, Späne, Sägeauflager, Zinkdach, Absaugung und Kontakt der Träger. Die [Aufnahme im Spielprofil](woodland.md) zeigt Beleuchtung und Schatten. Das Referenzbild zeigt Form und Farbtextur ohne diese Effekte. |

Für die drei Clubs ist keine neue Musik eingebunden. Das Sägewerk ist eine Rollenspielkulisse. [Klint](klint-wohnen.md) dokumentiert 947 Wohnungen in 94 Häusern, ohne Kauf oder Mietsystem. Der [Lindenholmer Katalog](inselspuren.md) erfasst 145 Szenen mit 726 Platzierungen und 316 Modellen. Diese Zahlen beziehen sich auf die Inhalte der ersten Übergabe.

### Wo die neun Gestaltungstechniken sitzen

| Technik | Einstieg zur Weiterarbeit |
| --- | --- |
| Decals und Spuren | [Reifen und Fußabdrücke](../games/linden/scenery/marks/kinds.lua), [Schmutz in Klint](../games/linden/klint/grime.lua) und [Straßenmalerei](../games/linden/klint/expressway/retaining/paint.lua) |
| Kantenabrieb | [Kanten und Bodenkontakt](kantenkontakte.md) und [Ausbrüche](../shaders/chipped.fs) |
| Detailnormalen | [Feineres Relief im Nahbereich](naturmaterialien.md) |
| Stochastische Kachelung | [Auswahl der Texturausschnitte in Weltkoordinaten](../shaders/minerals.glsl) |
| Triplanare Projektion | [Fels, Erde und Kies](naturmaterialien.md) einschließlich der Normalen an Schrägen |
| Vertex Painting | [Farben pro Dreiecksecke](vertex-paint.md). Bei nachträglichen Schnitten fehlt noch die Interpolation an neuen Schnittpunkten. |
| Prozedurale Verwitterung | [Abfluss an Pflaster und Sockel](../shaders/wear.glsl), [Fassaden](../games/linden/scenery/buildings/patina.lua) und [Klint](../games/linden/klint/wear/runoff.lua) |
| Kontaktschatten | [Tiefenabfrage](../shaders/post_contacts.glsl) und [Kantenprobe](kantenkontakte.md) |
| Materialübergänge | [Gewichtung nach Untergrund und Reliefhöhe](bodenmischung.md) und [Asphalt](asphalt.md) |

Die [Mikrodetailprobe](mikrodetailprobe.md) deckt 13 Außenansichten und zwölf Motive in sieben Betrieben ab. Für neue Modelle zuerst die Silhouette aus Augenhöhe, sinnvolle Rundungen und Fasen, Materialmaßstab sowie Kontaktstellen prüfen. Dann bei Tag, Nässe und Nacht auf Wiederholungen, Schwebekanten und Übergänge zwischen Detailstufen achten. Es gibt keine flächendeckende Sichtabnahme aller Gebäude.

## Später getrennt fortsetzen

- **Fenster an der Küste**. Im ausgelieferten Stand werden die Fenster der begehbaren Villen auf Ultra bei 170 m ausgeblendet, obwohl die Fassade noch offen ist. Kamera vor 4 oder 12 Crown Walk festhalten und den Abstand der Spielfigur zur Hausmitte von 169,999 auf 170,001 m ändern. Die getrennte lokale Korrektur `86c0b6ad` knüpft die Fenster an die sichtbare Geometrie, auch beim Ausblenden der vorigen Detailstufe. Vor einer Übernahme auf dem dann aktuellen Stand gegenprüfen.
- **Bordsteine**. Vor den drei Clubtüren treffen 30 mm Straßenhöhe auf 181 mm Kante und 150 mm Gehweg. Nach vier Sekunden Stillstand blieben in 630 Posen beide Füße aufgesetzt. Bei der strengeren Grenze von 1 mm lagen 54 von 180 Kantenposen pro Club außerhalb der Toleranz. Die größte Abweichung im gesamten Test lag bei 4,21 mm. Den ersten Schritt und das Absetzen nach dem Anhalten getrennt von der Ruhepose beurteilen.
- **KCPD**. Drei feste Blickwinkel und eine 2,4 m lange Kamerafahrt im Obergeschoss zeigten nachts keinen auffälligen Helligkeitssprung. Über 61 Bilder änderte sich die mittlere Helligkeit am Bodenpunkt `(632, 14.49, 12014.5)` pro Bild um höchstens 1,1 von 255 Stufen. Andere Tageszeiten und Blickwinkel sind offen.
- **Weltcache**. Der getrennte [Stand d93c0f46](https://github.com/frankhildebrandt/roleplaycity/tree/d93c0f46c104d034b016118a1021650bab7711af) bleibt separat. Bei späterer Integration die Testregistrierungen in `CMakeLists.txt` und `tests/run.lua` zusammenführen. Das Zahlenfeld `planted` des Testdoubles in `tests/plant_probe.lua` kollidiert mit der neuen Methode gleichen Namens. `rooted_beds`, Profilwechsel, Schatten und Bildgleichheit separat prüfen.
- **Sandö**. [08e1bb38](https://github.com/frankhildebrandt/roleplaycity/blob/08e1bb3813fd7888f902468f0164bbe00e5be583/games/linden/sando/plan.lua) enthält einen separaten Küsten- und Koordinatenentwurf. Havelbrück, rund 3,31 km² Land, zweite Fähre, Stadtautobahn, Betriebe, unterschiedliche Wohnlagen, Hilfsangebote und Nachtleben bleiben Planungsziele. In dieser Spielversion ist die dritte Insel nicht freigeschaltet.
