# Klint und Lindenholm · Übergabe vom 31. Dezember 2026

**Für den nächsten Build mit [21f95a0c](https://github.com/frankhildebrandt/roleplaycity/tree/21f95a0cccae22d61d6191a730d4c823edd5708a) starten.** Dieser Stand enthält die veröffentlichte Version 2026.12.67 und die gemeinsame Arbeit an den Inseln. Er ist ein Kandidat für den Onlinegang. Der letzte vollständige Testlauf gehört zu einem früheren Commit. Eine Veröffentlichung des Kandidaten ist zum Zeitpunkt der Übergabe nicht bestätigt.

Frank hat die parallele Arbeit beendet und den Onlinegang an die bestehende Releasebetreuung übergeben. Klint hat Vorrang. Die Arbeiten an Sandö ruhen. Dieses Dokument liegt auf einem eigenen Zweig und ändert weder den Spielzweig noch die veröffentlichte Version.

## In fünf Minuten wieder einsteigen

1. Vom GitHub-Stand ausgehen. Der lokale Hauptzweig kann abweichen. Vor der Integration die aktuelle Spitze von `origin/main` und zwischenzeitliche Veröffentlichungen prüfen.
2. Den gemeinsamen Spielstand als Ausgangspunkt verwenden und die offenen Korrekturen unten einzeln bewerten. Die früheren Arbeitszweige enthalten dieselben Änderungen teils unter anderen Commit-IDs. Ein vollständiger Merge dieser Zweige würde die Integration wiederholen.
3. Die Regenprobe auf einem echten 2×-Display reproduzieren. Den Korrekturstand mit derselben Kamera und demselben Profil vergleichen. Die Grenze im Test beibehalten.
4. Auf dem endgültigen Stand den vollständigen Build, die Spielprobe und die Plattformprüfungen durchführen. Erst danach den Onlinegang nach dem bestehenden Freigabeverfahren fortsetzen. Ergebnis mit SHA, Prüfungen und tatsächlicher Versionsnummer ergänzen.

```sh
git fetch --no-tags origin main t3/klint-spielstand-mit-telefon-jobs-und
git rev-parse origin/main origin/t3/klint-spielstand-mit-telefon-jobs-und
git rev-list --left-right --count origin/main...21f95a0c
git log --oneline 85f3fc84..21f95a0c
git diff --check b88482e1 21f95a0c
```

Beim Abgleich um 18:49 Uhr MEZ enthielt der Kandidat alle Commits von `origin/main`. Der Vergleich ergab **0 links und 286 rechts** und 974 geänderte Dateien. `git diff --check` blieb ohne Befund. Seit dem letzten vollständigen Testlauf sind 22 Commits in 56 Dateien hinzugekommen.

## Welcher Stand ist wie geprüft?

| Stand | Beleg | Was das Ergebnis abdeckt |
| --- | --- | --- |
| [b88482e1](https://github.com/frankhildebrandt/roleplaycity/commit/b88482e101d09ccc92947a676cd2a367b0b4251a) | Zuletzt als 2026.12.67 veröffentlicht | Telefon, Jobs, Startkorrektur und Fotokamera. Die neue Inselarbeit war in dieser Veröffentlichung noch nicht enthalten. |
| [85f3fc84](https://github.com/frankhildebrandt/roleplaycity/tree/85f3fc84f294b1e07697ffe59929843bcef3b084) | Zweiter Mac, Release mit CMake und Ninja, **291/291 CTests** in 415,92 s, davon 80 Kernprüfungen. Dedizierter PostgreSQL-Test und sieben Spielabend-Tests bestanden. | Zwei lokale Metal-Clients besuchten alle drei Clubs. Sechs Getränkekäufe blieben nach einem Neustart erhalten. Getrennte Hocker, gemeinsames Tanzen und das Verlassen der Tanzfläche durch nur eine Person wurden geprüft. Die separate Regenprobe schlug fehl. |
| [21f95a0c](https://github.com/frankhildebrandt/roleplaycity/tree/21f95a0cccae22d61d6191a730d4c823edd5708a) | Zweiter Mac meldete **19/19 Build-Schritte** und **7/7 Spielabend-Tests**. GitHub-Spitze und Dateiabgleich bestätigt. | Neu sind unter anderem Bus- und Controllerhinweise, Clubtüren, Flüstern, Bewegung am Bordstein, Plattenkiste, Feuerlöscher, Fernansicht und Lampenauswahl. Der vollständige Testlauf und die native Grafikabnahme für diese Kombination sind offen. |

Der zugehörige GitHub-Zweig heißt `t3/klint-spielstand-mit-telefon-jobs-und`. Sein vollständiger Stand bei der Übergabe ist `21f95a0cccae22d61d6191a730d4c823edd5708a`. Die sieben automatischen Spielabend-Tests ersetzen keinen manuellen Durchgang mit zwei Fenstern. Zwei gleichzeitige Clients mit 3200 × 1800 Pixeln brauchten bei der früheren Probe jeweils etwa 90–115 ms pro Bild. Das ist keine Messung eines einzelnen Clients.

## Offene Korrekturen außerhalb des gemeinsamen Spielstands

Die folgenden Angaben beziehen sich auf die festen Endpunkte. Für die beiden Bereiche gilt die übliche Git-Schreibweise mit ausgeschlossenem Start und eingeschlossenem Ende. Innerhalb jedes Bereichs vom ältesten zum neuesten Commit vorgehen. Die Detailkorrekturen in der angegebenen Reihenfolge prüfen. Die Shader können getrennt davon verglichen werden.

| Reihenfolge | Quelle auf origin | Nur diese Änderungen | Prüfung danach |
| --- | --- | --- | --- |
| 1 | `t3/insellicht-gemeinsame-spielversion` | `e1616bd6..d605ade5` umfasst `a3f27135`, `4b0e2022`, `4c3919e4`, `d943e52d`, `d605ade5` | Schräge Sicht an Clubtüren, Fernansicht der 16 Breakers-Villen, Topfpflanze und fünf Musikausrüstungen an abschüssigen Standorten prüfen. |
| 2 | `t3/2-6-ruby-rooms-tanzclub-und-salon-in` | `9eeb2d00` setzt den Türfalz aus Schritt 1 voraus | Alle sechs Pfosten bei geschlossener, halb und ganz geöffneter Tür prüfen. Kamera, Bewegung und Stimme müssen zum sichtbaren Blech passen. |
| 3 | `t3/balkenbruch-wandloescher` | `ed45ab6b` | An vier Stahlschuhen der Hallentore Spieler und Fracht prüfen. Fahrweg zwischen den Toren freihalten. |
| Grafik | `t3/integration-boden-fassade-und-licht-im` | `43279108..4b719acf` umfasst `d0e868b0`, `a9bba4ba`, `fc0d27e4`, `ba20a327`, `cafc228a`, `46319680`, `4b719acf` | Lampen, Mineralien und nassen Asphalt zusammen mit dem erzeugten GPU-Paket prüfen. Der Zwischenstand `cafc228a` enthält die Korrektur für geschützten Asphalt noch nicht. |

Für diese Reihenfolge wurden die jeweiligen Ausgangsdateien gegen den Kandidaten und die vorangehenden Änderungen im Speicher verglichen. Alle **22, 5, 3 und 51** betroffenen Pfade stimmten vor dem jeweiligen Schritt in Git-Objekt und Dateimodus überein. Dabei wurden keine Änderungen eingespielt. Das belegt die passende Dateibasis, keine gemeinsame Laufzeitprüfung. Der Shaderbaum von `21f95a0c` und `43279108` ist identisch.

### Regen und Grafik

In [wet_ground.lua](../tests/wet_ground.lua#L76) änderten sich auf `85f3fc84` bei 1440 × 960 Pixeln **5.195 von 996.480** untersuchten Bodenpixeln um mehr als drei Rotstufen. Erlaubt sind **höchstens 2.989**. Das Fenster ist logisch 720 × 480 Punkte groß. Auge und Ziel verschieben sich um 0,25 mm in X, Zeit und Blickrichtung bleiben konstant. Das entspricht 0,5213 Prozent bei einer Grenze von strikt unter 0,3 Prozent. Die separat ausgeführten nachfolgenden Prüfungen waren grün.

Beim Vergleich von `4b719acf` mit der Ausgangsversion auch trockene und überdachte Straßen, Markierungen, Gefälle und Frost kontrollieren. Die Shader- und CPU-Prüfungen des Einzelzweigs ersetzen die noch fehlende Bestätigung auf der GPU nicht. Die Optimierung aus [PR 133](https://github.com/frankhildebrandt/roleplaycity/pull/133) bleibt ein eigener Vorgang.

## Prüfablauf für den nächsten gemeinsamen Stand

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

Vor dem Onlinegang den dedizierten Server mit eigener Testdatenbank, Einreise, Telefon, Job, Fähre, Bus, Clubtüren, Sprachreichweite, Käufe und erneute Anmeldung prüfen. Keine Testdaten an den Live-Server senden. [Protokollversion 44](../engine/protocol.lua#L3) auf Client und Server gemeinsam prüfen. Unter Windows, Linux und macOS die jeweilige Releaseprüfung einschließlich Launcher und signiertem Update abschließen.

## Spielorte und Gestaltung

Von Lindenholm über den Südhafen nach Mist Wharf fahren. Mit Linie 05 geht es zum Ravenmere Park und später nach Klint Central. Für 02 und 03 dort den Steig wechseln. [Alle Bedienhinweise](klint-clubs.md) und [drei Originalaufnahmen aus der Zweispielerprobe](https://github.com/frankhildebrandt/roleplaycity/tree/651dc38d37c2d7c8d9f4661181707b8f52c7eb28/docs/klint-spielprobe) sind verfügbar.

| Ziel | Anfahrt | Bei der Sichtprüfung beachten |
| --- | --- | --- |
| Aftercut, 21 Civic Avenue | 05 · Ravenmere Park | Tanzclub mit Schallplattenboden, Licht an den zwei Hälften und Sicht zur Theke |
| Ruby Rooms, 7 East Cut Avenue | 03 · Slate Row | Rotlichtviertel und Varieté, Bühnenvorhang, Bistrotische und Bar |
| Velvet Finch, 9 Crown Street | 02 · Crown Point | Nachtsalon mit Nussbaumparkett, Samtsofa und goldenem Finken |
| Sägewerk Balkenbruch, Alte Forststraße | Westliches Lindenholm | Rinde, Stirnholz, Späne, Sägeauflager, Zinkdach, Absaugung und Kontakt der Träger. Die [Aufnahme im Spielprofil](woodland.md) zeigt Beleuchtung und Schatten. Das Referenzbild zeigt Form und Farbtextur ohne diese Effekte. |

Für die drei Clubs ist keine neue Musik eingebunden. Das Sägewerk ist eine Rollenspielkulisse. [Klint](klint-wohnen.md) dokumentiert 947 Wohnungen in 94 Häusern, ohne Kauf oder Mietsystem. Der [Lindenholmer Katalog](inselspuren.md) erfasst 145 Szenen mit 726 Platzierungen und 316 Modellen. Diese Zahlen beschreiben den Bestand des Kandidaten.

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

- **Klint**. Bei den Villen die Fensterscheiben ab 170 m mit der noch sichtbaren Fassade vergleichen. [Innenraumgrenze](../games/linden/klint/homes/interior.lua#L10), Schuhe an schrägen Bordsteinen und den Lichtübergang am KCPD-Obergeschoss nachprüfen. Die Beobachtungen erst am endgültigen gemeinsamen Stand erneut bewerten.
- **Weltcache**. Der getrennte [Stand d93c0f46](https://github.com/frankhildebrandt/roleplaycity/tree/d93c0f46c104d034b016118a1021650bab7711af) gehört nicht zum Kandidaten. Bei späterer Integration die Testregistrierungen in `CMakeLists.txt` und `tests/run.lua` zusammenführen. Das Zahlenfeld `planted` des Testdoubles in `tests/plant_probe.lua` kollidiert mit der neuen Methode gleichen Namens. `rooted_beds`, Profilwechsel, Schatten und Bildgleichheit separat prüfen.
- **Sandö**. [08e1bb38](https://github.com/frankhildebrandt/roleplaycity/blob/08e1bb3813fd7888f902468f0164bbe00e5be583/games/linden/sando/plan.lua) enthält einen separaten Küsten- und Koordinatenentwurf. Havelbrück, rund 3,31 km² Land, zweite Fähre, Stadtautobahn, Betriebe, unterschiedliche Wohnlagen, Hilfsangebote und Nachtleben bleiben Planungsziele. In dieser Spielversion ist die dritte Insel nicht freigeschaltet.
