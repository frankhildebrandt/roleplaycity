<img src="assets/roleplaycity.png" width="96" height="96" alt="RoleplayCity">

# RoleplayCity

[GPL-3.0-only](LICENSE) · [Lizenzen und Quellen](NOTICE.md) · [Architektur](docs/architektur.md) · [Bauen mit Blender und Lua](docs/bauen.md)

Auf **Lindenholm** treffen sich zwei Spieler am Lindenkai. Sie können sich zuwinken, das Café öffnen, am selben Tisch Platz nehmen und sich unterhalten. Wer draußen bleibt, hört das Gespräch bei geschlossener Tür nicht mehr. Über ihr Handy können sie Nummern austauschen, schreiben, einen Treffpunkt teilen und einander anrufen. Von der Altstadt führen Straßen zum Tannenpass, nach Mühlgrund und an die Küste.

![Frank und Mira vor dem Café Linde im nativen 3D-Client](docs/lindenkai.png)

Ein Prototyp für macOS und Windows mit C++20 als nativer Basis, LuaJIT für die Engine und einem austauschbaren [Lua-Spielpaket](games/linden/init.lua). Die [Architektur](docs/architektur.md) beschreibt die Schnittstellen, das Netzwerk und den vorgesehenen Übergang vom Lua-HUD zu CEF.

## Gemeinsam auf Lindenholm spielen

1. Lade den [Launcher für macOS auf Apple Silicon oder Windows x64](https://roleplaycity.hildebrandt.io/) herunter. Entpacke die ganze ZIP-Datei und öffne **RoleplayCity**.
2. Klicke **Mit Discord anmelden** und bestätige im Browser den Zugriff mit deinem Konto auf dem Discord-Server RoleplayCity. Der Launcher prüft den Spielstand und lädt fehlende oder geänderte Dateien.
3. Klicke auf **Spielen**. Lass das Fenster im Hintergrund geöffnet. Es trägt die verschlüsselte Verbindung für den Client und die Sprache. Mit **H** findest du im Spiel das Handbuch.

Die Testpakete haben noch keine Apple-Notarisierung oder Windows-Herausgebersignatur. macOS oder Windows können den Start blockieren. Der [Quellcode](#aus-dem-quellcode-starten) lässt sich auch für lokale Spielrunden ohne Discord bauen. Für den Zugang zum betriebenen Server gelten die [Spielregeln](https://roleplaycity.hildebrandt.io/terms) und die [Datenschutzhinweise](https://roleplaycity.hildebrandt.io/privacy).

Die [Betriebsanleitung](docs/betrieb.md) erklärt, wie eine Änderung an Lua, Modellen oder Client auf die Insel gelangt und wann laufende Sitzungen enden.

## Uhrzeit und Wetter

Lindenholm startet um **17 Uhr**. Ein Tag mit Nacht dauert zunächst **120 echte Minuten**. Die Uhr auf Smartphone und Tablet, der Sonnenstand und das Wetter richten sich für alle nach dem Server. Am Kai spiegeln sich bei Regen die Laternen und Fassaden im Asphalt.

In [config.lua](games/linden/environment/config.lua) wählst du den Tageszyklus, die lokale Serverzeit oder UTC mit einem festen Minutenversatz. Die [Anleitung zu Uhrzeit und Wetter](docs/wetter.md) zeigt auch, wie Lua während des Spiels die Zeit umstellt und Regen oder Nebel aufziehen lässt.

## Ein Treffen verabreden

Im Spiel gibt es keine Namensschilder, Türhinweise oder dauerhafte Statusleiste. **P** öffnet das Smartphone, **T** das Tablet. Eine Anfrage, Nachricht oder ein Anruf lässt das Telefon kurz unten rechts erscheinen. Unter **Ton → Telefon einblenden** oder mit `notifications = false` in [config.lua](games/linden/devices/config.lua) lässt sich das abschalten.

1. Geht auf ungefähr drei Meter mit freier Sicht zueinander. Wähle **P → Kontakte → Nummer anbieten** und die passende Richtung. Die andere Person nimmt mit **P → Annehmen** an.
2. Öffne den Kontakt und schreibe mit **Eingabe** eine Nachricht. Die Stecknadel sendet deine aktuelle Position. Ein Klick auf die Nachricht öffnet den Treffpunkt auf dem Tablet.
3. Der grüne Hörer startet einen direkten Anruf. Nach der Annahme **V** zum Sprechen halten. Mit **Esc** steckst du das Telefon ein und kannst weiterlaufen. **P** bringt dich zum roten Hörer zurück.

![Nachrichten und geteilter Standort am Lindenkai](docs/chat.png)

[Bedienung, Gesprächsregeln und eigene Lua-Apps](docs/geraete.md)

## Die Insel erkunden und bebauen

Mit **Tab** öffnest du die [Inselkarte](docs/insel.md). Unter **Gebäude** findest du [neun begehbare Ziele](docs/insel.md#gebäude-auf-lindenholm). Wähle eines aus und drücke **Eingabe**. Beide Spieler können vom Ankunftspunkt mit **W** gerade hineingehen. Mit **E** setzt du dich oder öffnest eine Tür.

Die [Stadtwache](docs/polizei.md#rundgang-durch-die-stadtwache) hat drei begehbare Geschosse. Vom Empfang aus führt links die Treppe zur Personaletage und weiter zum Besprechungsraum mit 15 Plätzen und zum Leitungsbüro. Mit **C** wechselst du in engen Räumen in die Ich-Perspektive.

Unter **Orte** gibt es zwölf weitere Ziele, darunter den Lindenkai mit Café Linde und den Silbersee mit Seehaus. Unter **Bauflächen** bleiben alle acht Grundstücke für eigene Projekte frei. Die Hauptstraße vom Nordkap zum Südhafen ist 12,96 km lang. Für künftige Fahrzeuge sind etwa 14 Minuten Fahrzeit geplant.

![Bauansicht am Seehaus mit den fünf Einträgen des Modellkatalogs](docs/bauansicht.png)

**Lokal bauen** geht mit `./build/roleplaycity workshop` oder unter Windows mit `.\build\Release\roleplaycity.exe workshop`. Im fertigen Paket öffnet **Bauansicht.command** bzw. **Bauansicht.cmd** diesen Modus. Per Klick platzieren, mit **Q/E** drehen, **F3** für Kollisionen und **F5** zum Neuladen. **Lua speichern** schreibt den Bauplan für den nächsten Spielstart.

[Bauanleitung mit Lua-Beispiel und Blender-Export](docs/bauen.md) · [Café Linde mit 28 Einzelmodellen](docs/cafe-linde.md) · [Blender-Vorlagen](examples/blender/) · [Add-on](scripts/objects/roleplaycity_blender.py)

## Deine Figur gestalten

Öffne mit **K** den Editor. Auf **Basis** kannst du eine von [zwölf Vorlagen](docs/profile.png) wählen, zur eigenen Figur zurückblättern oder mit **Alles würfeln** neu anfangen. Auf den anderen Reitern ändert der Würfel nur den jeweiligen Bereich. Mit **Nur Gesicht** behältst du zum Beispiel deine Statur, Frisur und Kleidung.

![Gesichtsregler im nativen Client mit der Vorlage Nora](docs/augen.png)

| Reiter | Auswahl |
| --- | --- |
| [Basis](docs/charakter.png) | Zwei Grundkörper, drei Gesichtsprofile, drei Altersstufen für Erwachsene und sechs Hauttöne |
| Körper | Neun Größen pro Grundkörper, Statur und Muskulatur |
| [Gesicht](docs/gesichter.png) | 25 Einstellungen für Form, Augen, Nase, Mund und Details wie Brauen, Ohren und Sommersprossen |
| Haare | Zehn Frisuren oder rasierter Kopf, neun Haarfarben, sechs Bartvarianten oder glattrasiert und eine eigene Bartfarbe |
| Stil | Sieben Outfits, je acht Farboptionen für Oberteil und Hose sowie drei Brillen oder keine |

Für die Nase lohnt sich ein Blick ins **Profil**. **Freie Sicht** oder **F** blendet beim Bearbeiten des Gesichts Haare, Brille und Bart aus. Die Auswahl bleibt erhalten. Ziehe die Figur mit der Maus, um sie zu drehen, und zoome mit dem Mausrad. Ein **Rechtsklick** auf einen Regler setzt ihn auf die Mitte zurück.

- **Tab** wechselt den Reiter, **Q/E** den Gesichtsbereich. Mit **↑ ↓** wählst du die Zeile und mit **← →** änderst du den Wert. **R** setzt den gewählten Regler zurück.
- **A/D** dreht die Figur. Die **Leertaste** wechselt zwischen Porträt und Ganzkörperansicht.
- **Z/Y** oder die beiden Pfeile über der Vorschau machen Änderungen rückgängig oder wiederholen sie.
- **Eingabe** speichert. Erst dann sehen andere Spieler die Änderung. **Esc** verwirft den Entwurf. Im Editor steht deine Figur still. Du hörst die Umgebung weiter, dein Mikrofon bleibt aus.

Ein neuer Spielername erhält einen wiedererkennbaren Vorschlag. Das Spiel lädt gespeicherte Figuren auf demselben Gerät unter demselben Namen. Groß- und Kleinschreibung zählen. Vorhandene Profile werden automatisch übernommen. [Technik und Speicherort](docs/charaktere.md) · [MakeHuman-Quellen und Lizenzen](assets/characters/README.md)

## Die erste Begegnung

Starte das Programm ohne Argumente. Es öffnet einen lokalen Server und zwei Fenster für **Frank** und **Mira**. Klicke in das Fenster, dessen Figur du steuern möchtest. Wenn beide Fenster geschlossen sind, beendet sich auch der lokale Server.

1. Drücke bei Frank **G**. Die Figur dreht sich zum nächsten sichtbaren Mitspieler und winkt.
2. Laufe mit **W** auf das Café zu. Drücke vor der Tür **E** und gehe hinein.
3. Schließe mit **E** die Tür hinter dir. Halte **V** gedrückt. Mira bleibt draußen und hört nichts. Öffne wieder, bringe beide Figuren an einen Tisch und setze sie mit **E** auf freie Stühle.
4. Wechsle mit **C** in die Egoperspektive. Mit **R** wechselst du zwischen Flüstern (4 m), Sprechen (12 m) und Rufen (26 m).

[So sieht das Gespräch am Cafétisch aus.](docs/cafe.png)

Bei zwei Fenstern auf einem Gerät empfiehlt sich ein Headset, weil der andere Client deine eigene Stimme wiedergibt. Das Spiel öffnet das Mikrofon nur bei gedrücktem **V** im aktiven Fenster. Beim ersten Mal ggf. den Betriebssystemdialog erlauben, **V** loslassen und erneut drücken.

| Taste | Aktion |
| --- | --- |
| W A S D, linke Umschalttaste | Gehen, schneller laufen |
| Pfeiltasten oder rechte Maustaste ziehen | Umsehen |
| C, Mausrad | Perspektive wechseln, zoomen |
| P oder F2, T oder F4 | Smartphone oder Tablet öffnen. Beim Schreiben funktionieren die F-Tasten. |
| Tab, Pfeiltasten, Eingabe | Karte auf dem Tablet öffnen, Ziel wählen, reisen |
| K | Charaktereditor öffnen |
| E | Tür öffnen oder schließen, hinsetzen oder aufstehen |
| G | Winken |
| V halten, R | Sprechen, Reichweite ändern |
| M | Wiedergabe anderer Stimmen an- oder ausschalten |
| H oder F1 | Handbuch auf dem Tablet |
| Esc | Gerät weglegen, im freien Spiel das Fenster schließen |
| Eingabe | Nach Verbindungsabbruch erneut verbinden |

## Aus dem Quellcode starten

Die Befehle im Projektverzeichnis ausführen. Der erste Build braucht CMake ab 3.26 und Internetzugang für die in [CMake](cmake/dependencies.cmake) festgelegten Quellarchive. Die Grafik benötigt OpenGL 3.3.

### macOS auf Apple Silicon

Vorausgesetzt sind die Xcode Command Line Tools und Homebrew.

```sh
brew install cmake ninja luajit sdl3 opus
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
./build/roleplaycity
```

### Windows x64

Visual Studio 2022 mit „Desktopentwicklung mit C++“, CMake und vcpkg installieren. In PowerShell muss `VCPKG_ROOT` auf das vcpkg-Verzeichnis zeigen. Die Abhängigkeiten stehen in [vcpkg.json](vcpkg.json).

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 "-DCMAKE_TOOLCHAIN_FILE=$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
cmake --build build --config Release --parallel
.\build\Release\roleplaycity.exe
```

## Zwei Geräte im selben LAN

Auf beiden Geräten denselben Stand mit Protokollversion 7 verwenden, einschließlich Bauplan und Objekten. Ersetze in beiden Befehlen `192.168.1.20` durch die lokale IPv4-Adresse des ersten Geräts. Unter Windows den Programmpfad wie oben anpassen.

```sh
# Gerät 1 startet Server und Frank
./build/roleplaycity play --lan 192.168.1.20

# Gerät 2 verbindet Mira
./build/roleplaycity client --host 192.168.1.20 --name Mira
```

Der Server läuft, solange das Fenster auf Gerät 1 geöffnet ist. Für einen separaten Server verwende `server --host 192.168.1.20` und starte beide Clients einzeln. Standard ist UDP-Port 27180. Bei Bedarf denselben freien Port auf beiden Seiten mit `--port` einstellen. Namen dürfen 1 bis 16 ASCII-Buchstaben, Ziffern, Bindestriche oder Unterstriche enthalten.

**Direkte Verbindungen nur lokal oder in einem vertrauten LAN betreiben.** Direkte ENet-Verbindungen verwenden UDP ohne Anmeldung oder Transportverschlüsselung. Den UDP-Port nicht ins Internet weiterleiten. Auf dem betriebenen Server dürfen nur angemeldete Spielclients über das HTTPS-Gateway beitreten. Der Server verwirft den Spielstand nach der Sitzung. Die Figur wird lokal gespeichert. Lua-Pakete laufen lokal mit den Rechten des Prozesses.

## Prüfen ohne echtes Mikrofon

```sh
ctest --test-dir build --output-on-failure
./build/roleplaycity check
./build/roleplaycity check3d
./build/roleplaycity check3d devices
./build/roleplaycity check3d weather
./build/roleplaycity check3d station
./build/roleplaycity check3d workshop
./build/roleplaycity check3d benchmark
python3 -B -m unittest discover -s scripts/objects
```

CTest prüft unter anderem den Editor, die Fußbewegungen, Sitzplätze, Kollisionen, Opus, drei Teilnehmer bei einem Telefonat und 16 lokale Netzwerkverbindungen. Unter Windows bei CTest `-C Release` ergänzen. `check` startet zwei unsichtbare 3D-Clients, ändert beide Figuren und prüft mit synthetischen Sprachdaten auch die Mundbewegung vor und nach dem Schließen der Tür. `check3d` speichert Ansichten von Stadt, Editor, Mimik, Frisuren, Gesten, Schritten und Kleidung unter `build/`. `check3d station` prüft die Wache auf Lindenholm mit zwei Spielern und einer anschließenden Besprechung bei voller Serverbelegung. Die Grafiktests brauchen eine grafische Sitzung und lassen die gespeicherten Profile unberührt.

Nach dem Café reisen beide Testspieler zum Tannenpass und gehen gemeinsam ins Seehaus. Dort tauschen sie Nummern aus, teilen einen Standort und telefonieren anschließend zwischen Nordkap und Silbersee. `check3d devices` bedient die Geräte per simulierten Eingaben, prüft den Mikrofonwechsel, die Anrufannahme und eine zusätzliche Lua-App. `check3d workshop` prüft Platzieren, Auswählen, Verschieben, Löschen, F5 und Speichern an einer temporären Datei. `check3d benchmark` misst fünf Szenen inklusive einer Ansammlung aus zehn Häusern und 500 Stühlen. Die Python-Tests überprüfen den GLB-Import ohne Blender.

Für einen visuellen Vergleich erzeugt `./build/roleplaycity check3d portraits` zehn Bildtafeln mit je 100 Startfiguren in `build/`. Der Test rendert `Spieler1` bis `Spieler1000` nacheinander. In `build/Auswahl.tsv` stehen die Bildposition und alle 40 Einstellungen jeder Figur. Für eine bestimmte Figur starte zum Beispiel `./build/roleplaycity play --name Spieler37`. Ohne gespeichertes Profil für diesen Namen siehst du die Figur aus Zeile 4, Spalte 7 der ersten Tafel.

Für den automatisierten Test auf zwei Geräten auf dem ersten Gerät `check --lan 192.168.1.20` starten. Sobald der erste Client verbunden ist, auf dem zweiten Gerät innerhalb von vier Minuten `pair --host 192.168.1.20 --slot 2 --name Mira` ausführen. Beide Clients melden am Ende `PASS pair`.

## Umfang

Der Prototyp umfasst rund 56,5 km² Land. Spieler laufen auf dem Gelände, in ausgewählten Gebäuden und über die Treppen der Stadtwache. Viele Gebäude sind bislang Kulissen. Freie Etagenplanung beim Import, Fahrzeuge, Live-Baurechte, Nachbarinseln und die CEF-Einbettung sind offen. Der Server hat 16 Plätze. Die Erprobung mit zwei grafischen Clients und einer simulierten vollen Lobby erlaubt noch keine Aussage über MMO-Last.
