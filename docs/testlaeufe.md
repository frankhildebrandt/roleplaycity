# Testläufe, Zeitlimits und Abstürze

Prüfprotokoll vom 31. Dezember 2026, ausgehend von `b54dded1`. Untersucht wurden 29 Job-Protokolle der GitHub-Läufe dieses Tages sowie alle lokalen Absturzberichte des Spiels ab dem 27. Dezember.

## Warum Läufe abbrachen

In keinem der untersuchten CI-Protokolle ist ein Programm abgestürzt. Es gab drei Arten von Ausfällen.

| Art | Beispiele | Ursache |
| --- | --- | --- |
| Zeitlimit | `footwear-wardrobe-1/2`, `costumes`, `tops`, `stations`, `ragdoll`, `tattoos`, `doors` | CTest lief ohne `--parallel`, also ein Test nach dem anderen. Die Limits lagen nur knapp über der normalen Laufzeit eines langsamen Runners. |
| Jobabbruch | Mac-Job 164162839006 | CTest brauchte 2251 der 3300 Sekunden. Der Rest reichte nicht bis zum Ende der Paketprüfung. |
| Echte Testfehler | `zones`, `klint_homes.stock`, `phone`, `intercom`, Zwei-Spieler-Prüfung | Inhaltliche Fehler oder verlorene Sprachpakete, vor diesem Stand behoben. |

`radio` hatte noch dieselbe Schwäche wie früher `phone` und `intercom`. Der Test schickte ein einzelnes Sprachpaket und verlangte dessen Ankunft. ENet darf solche Pakete verwerfen, auch auf demselben Rechner.

## Was sich geändert hat

- Die CI startet drei Suiten gleichzeitig. Die Verteilung auf die Systeme steht im nächsten Abschnitt.
- 19 Suiten mit echten Verbindungen, Audiogeräten oder eigener Uhr laufen allein (`RUN_SERIAL`).
- Es gibt nur noch zwei Zeitlimits, 60 und 600 Sekunden. Mit 300 Sekunden brach am 1. Januar `footwear-heels` auf einem langsamen Linux-Runner ab. Seitdem prüft die Suite beide Körper getrennt und verteilt die Arbeit je Körper auf sechs Teile. Sie beenden hängende Suiten und messen keine Leistung.
- `gesture_switches` prüft jede Geste gegen die erste jeder Gruppe aus Stil, Form und Seite. Jede Geste unterbricht dabei und wird unterbrochen.
- Der Speichercode der Figuren überspringt Felder, die auf ihrem neutralen Wert stehen. Das Format bleibt Byte für Byte gleich. Davon profitieren auch Spiel und Server.
- `headwear` prüft dieselben Eckpunkte mit festen Argumenten, die LuaJIT übersetzen kann.
- `radio` spricht vier Pakete lang und prüft bei jedem angekommenen Sprecher, Kanal, Nummer und Dopplung.

## Welche Suiten wo laufen

| System | Push auf `main` | Pull Request |
| --- | --- | --- |
| Linux | Alle Suiten | `core` und `native` |
| macOS | `core` und `native`, dazu Metal, Tattoos, Paket und Signatur | `core` und `native`, dazu Metal ohne die Suche nach durchstechender Kleidung, Tattoos, Paket und Signatur |
| Windows | `core` und `native`, dazu Launcher und Paket | wie beim Push |

Jedes System baut in mehreren Teilen gleichzeitig. `package` erzeugt und prüft die Pakete, `tests` führt die Suiten aus, `graphics` braucht das Metal-Gerät des Mac. Linux verteilt die Suiten nach ihrer Nummer auf vier Runner. Jeder Teil übersetzt das Programm selbst. Dank `ccache` bleiben dabei nur geänderte Dateien übrig, auf Windows baut dafür Ninja statt Visual Studio.

`native` umfasst die C++-Tests außerhalb des Kerns. Sie hängen von Compiler und Prozessor ab. Der Test `lamp_shadow_edges` braucht Clang und läuft deshalb nur auf dem Mac. Die drei Klint-Club-Tests fehlten auf Linux bisher, weil dort das Programm `luajit` nicht installiert war. Die CI installiert es nun.

Ein Fehler, der nur auf macOS oder Windows und nur außerhalb von `core` und `native` auftritt, bleibt in der CI unbemerkt. Einen nächtlichen Volltest auf allen Systemen gibt es bewusst nicht.

## Messung

Mac mit 18 Kernen, dieselben Programme, je ein Lauf mit `--parallel 3`.

| | Vorher | Nachher |
| --- | ---: | ---: |
| `footwear-wardrobe-1` | 89,5 s | 44,9 s |
| `footwear-wardrobe-2` | 92,0 s | 44,8 s |
| `headwear` | 37,2 s | 13,4 s |
| `costumes` | 36,1 s | 17,6 s |
| Summe aller Suiten | 1051 s | 916 s |
| Gesamtdauer | 363 s | 345 s |

Lokal ändert sich die Gesamtdauer wenig, weil hier schon parallel gemessen wurde und die 19 Einzelläufe Zeit kosten. In der CI fällt der serielle Ablauf weg. Auf Mac und Windows entfallen außerdem die langen Suiten. Wie viel das zusammen bringt, zeigt der nächste normale GitHub-Lauf.

## Geprüft

- Alter und neuer Speichercode im Direktvergleich mit 192 000 zufälligen Figuren und 1,15 Millionen veränderten Codes, ohne Abweichung in Text, Gültigkeit und Inhalt, über alle Seitenformate.
- 271 Suiten und die Zwei-Spieler-Partie mit AddressSanitizer, UndefinedBehaviorSanitizer und aktiven Asserts. Kein Speicherfehler. Gemeldet wurde nur ein Zeigermuster in ENet, das Feldabstände berechnet und nichts liest. Die langen Kleidungs-, Klint- und Ortssuiten liefen dabei nicht mit.
- `radio` unter Überlast, 150 Läufe mit 50 gleichzeitig auf 18 Kernen. Vorher 27 Ausfälle, nachher 3. `phone` (24), `intercom` (6) und `network` (6) fielen dabei ebenfalls aus. Nachgesehen wurde bei `radio`, `phone` und `intercom`, dort fehlten immer Sprachpakete. Darum laufen diese Suiten allein.
- Volle Suite mit 295 von 295, Go-Tests mit `-race`, Inhalts- und Paketwerkzeuge, Tattoo-Prüfung, `check` mit zwei Clients und die Suche nach durchstechender Kleidung.
- Auswahl `core` und `native` mit 92 von 92 in 109 s auf dem Mac. Die drei Klint-Club-Tests bestehen auch unter Linux mit dem LuaJIT aus Ubuntu 24.04 (Container, arm64).
- Nicht geprüft sind Windows und Linux mit drei gleichzeitigen Suiten. Das zeigt erst der nächste GitHub-Lauf.
- `check3d workshop` scheitert lokal schon ohne diese Änderungen in `tests/workshop_graphics.lua:118`. Der Aufruf gehört nicht zur CI.

## Lokale Absturzberichte

Unter `~/Library/Logs/DiagnosticReports` liegen 48 Berichte von Client und Server. Keiner nennt den Launcher als Elternprozess, sie stammen aus Entwicklungsläufen.

| Zeitraum | Stelle | Stand |
| --- | --- | --- |
| 27. bis 29. Dezember, häufigster Fall | OpenGL-Referenz ohne geladene GL-Funktionen, meist beim Schließen | Mit erzwungen fehlendem Pixelformat und Kontext endet der aktuelle Stand mit einer Fehlermeldung. Nicht mehr auslösbar. |
| 27. Dezember, 22:28 | Physik-Assert im Server beim Umsetzen eines Körpers | Seit `78868229` löst `place` zuerst den Collider. |
| 28. Dezember, 13:45 | Fehlende Bibliothek beim Start | Lokale Umgebung, kein Fehler im Spiel. |
| 28. bis 30. Dezember | Sprung auf ungültige Adressen in den Rig-Bindungen | Kurze Läufe eigener Zwischenstände. Ursache offen, unter ASan nicht aufgetreten. |
| 31. Dezember, 01:35 | `StaticModel` beim Beenden | Fünf Läufe in zwei Minuten. Ursache offen, unter ASan nicht aufgetreten. |

Der Launcher fiel macOS außerdem dreimal mit hohen Schreibmengen auf, am 29. Dezember mit 8,6 GB in 2,7 Stunden. Das ist kein Absturz, verdient aber eine eigene Untersuchung.

## Empfehlung

1. Nach dem laufenden Release über einen normalen Pull Request übernehmen und die Mac-Zeit im ersten vollständigen Lauf ablesen.
2. Das Joblimit von 55 Minuten beibehalten. Es zeigt früh, wenn die Läufe wieder wachsen.
3. Neue Suiten mit Netz, Ton oder eigener Uhr in `realtime_suites` in [CMakeLists.txt](../CMakeLists.txt) eintragen und Sprache immer als kurze Paketfolge senden.
4. Checkout und Packen kosten zusammen vier bis sechs Minuten je Plattform. Bei 3,2 GB unter `assets` ist das der nächste Ansatzpunkt.
