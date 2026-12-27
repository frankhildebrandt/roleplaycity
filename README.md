<img src="assets/icon.svg" width="64" height="64" alt="">

# RoleplayCity

Zwei Spieler treffen sich am Lindenkai. Sie können sich zuwinken, das Café öffnen, am selben Tisch Platz nehmen und sich unterhalten. Wer draußen bleibt, hört das Gespräch bei geschlossener Tür nicht mehr.

![Frank und Mira vor dem Café Linde im nativen 3D-Client](docs/lindenkai.png)

Ein Prototyp für macOS und Windows mit C++20 als nativer Basis, LuaJIT für die Engine und einem austauschbaren [Lua-Spielpaket](games/linden/init.lua). Die [Architektur](docs/architektur.md) beschreibt die Schnittstellen, das Netzwerk und den vorgesehenen Übergang vom Lua-HUD zu CEF.

## Die erste Begegnung

Starte das Programm ohne Argumente. Es öffnet einen lokalen Server und zwei Fenster für **Frank** und **Mira**. Klicke in das Fenster, dessen Figur du steuern möchtest. Wenn beide Fenster geschlossen sind, beendet sich auch der lokale Server.

1. Drücke bei Frank **G**. Die Figur dreht sich zum nächsten sichtbaren Mitspieler und winkt.
2. Laufe mit **W** auf das Café zu. Sobald „Tür öffnen“ erscheint, drücke **E** und gehe hinein.
3. Schließe mit **E** die Tür hinter dir. Halte **V** gedrückt. Mira bleibt draußen und hört nichts. Öffne wieder, bringe beide Figuren an einen Tisch und setze sie mit **E** auf freie Stühle.
4. Wechsle mit **C** in die Egoperspektive. Mit **R** wechselst du zwischen Flüstern (4 m), Sprechen (12 m) und Rufen (26 m).

[So sieht das Gespräch am Cafétisch aus.](docs/cafe.png)

Bei zwei Fenstern auf einem Gerät empfiehlt sich ein Headset, weil der andere Client deine eigene Stimme wiedergibt. Das Spiel öffnet das Mikrofon nur bei gedrücktem **V** im aktiven Fenster. Beim ersten Mal ggf. den Betriebssystemdialog erlauben, **V** loslassen und erneut drücken.

| Taste | Aktion |
| --- | --- |
| W A S D, linke Umschalttaste | Gehen, schneller laufen |
| Pfeiltasten oder rechte Maustaste ziehen | Umsehen |
| C, Mausrad | Perspektive wechseln, zoomen |
| E | Tür öffnen oder schließen, hinsetzen oder aufstehen |
| G | Winken |
| V halten, R | Sprechen, Reichweite ändern |
| M | Wiedergabe anderer Stimmen an- oder ausschalten |
| H oder F1 | Tastaturhilfe |
| Eingabe, Esc | Nach Verbindungsabbruch erneut verbinden, Fenster schließen |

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

Auf beiden Geräten dieselbe Version verwenden. Ersetze in beiden Befehlen `192.168.1.20` durch die lokale IPv4-Adresse des ersten Geräts. Unter Windows den Programmpfad wie oben anpassen.

```sh
# Gerät 1 startet Server und Frank
./build/roleplaycity play --lan 192.168.1.20

# Gerät 2 verbindet Mira
./build/roleplaycity client --host 192.168.1.20 --name Mira
```

Der Server läuft, solange das Fenster auf Gerät 1 geöffnet ist. Für einen separaten Server verwende `server --host 192.168.1.20` und starte beide Clients einzeln. Standard ist UDP-Port 27180. Bei Bedarf denselben freien Port auf beiden Seiten mit `--port` einstellen. Namen dürfen 1 bis 16 ASCII-Buchstaben, Ziffern, Bindestriche oder Unterstriche enthalten.

**Nur lokal oder in einem vertrauten LAN betreiben.** Der Prototyp hat keine Anmeldung, keine Transportverschlüsselung und keine dauerhafte Speicherung. Den Port nicht ins Internet weiterleiten. Lua-Pakete laufen lokal mit den Rechten des Prozesses.

## Prüfen ohne echtes Mikrofon

```sh
ctest --test-dir build --output-on-failure
./build/roleplaycity check
./build/roleplaycity check3d
```

CTest prüft unter anderem die Kartengrenzen, Sitzplätze, Kollisionen, Opus und 16 lokale Netzwerkverbindungen. Unter Windows bei CTest `-C Release` ergänzen. `check` startet zwei unsichtbare 3D-Clients mit synthetischen Sprachdaten und endet selbstständig. `check3d` speichert Ansichten der Stadt unter `build/`. Beide Grafiktests brauchen eine grafische Sitzung.

Für den automatisierten Test auf zwei Geräten auf dem ersten Gerät `check --lan 192.168.1.20` starten. Sobald der erste Client verbunden ist, auf dem zweiten Gerät innerhalb von vier Minuten `pair --host 192.168.1.20 --slot 2 --name Mira` ausführen. Beide Clients melden am Ende `PASS pair`.

## Umfang

Die prozedurale Stadt misst 6,192 × 6,192 km. Die Viertel verwenden wiederkehrende Bausteine für Geschäfte, Brunnenplätze, Kanäle und Brücken. Begehbar sind die Erdgeschosse. Die Spielfiguren bewegen sich auf einer Ebene. Der Server hat 16 Plätze. Die Erprobung mit zwei grafischen Clients und einer simulierten vollen Lobby erlaubt noch keine Aussage über MMO-Last.
