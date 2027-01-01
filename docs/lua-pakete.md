# Lua-Werkstatt in Lindenholm

Bei [Tiedje am See](../packages/tiedje/main.lua) kannst du im laufenden Spiel den Preis für ein Franzbrötchen ändern oder einen Tisch versetzen. Die Karte dient dem Rollenspiel. Die Zahlen auf ihr lösen keine Käufe aus.

Für gemeinsame Arbeit an Karte, Lua-Verhalten und GLB-Modellen gibt es das [lokale Lua-Labor](lua-labor.md).

## Am Silbersee ausprobieren

1. Starte im Projektordner `./build-gpu/roleplaycity workshop tiedje`. Ersetze bei einem anderen Build `build-gpu` durch deinen Build-Ordner. Die Bauansicht springt zum Tisch neben dem Weg ans Seehaus.
2. Drücke **Eingabe**, um die Karte aus dem Spiel zu sehen. Für die Vorschau startet die Uhr mittags. **Esc** schließt die Karte.
3. Ändere in [main.lua](../packages/tiedje/main.lua) die Öffnungszeit oder das Angebot. **F5** lädt die Datei neu. **X** räumt die Vorschau ab. Mit **F5** holst du sie zurück. Bei einem Fehler bleibt der letzte gültige Stand sichtbar. Ohne ausgewähltes Paket aktualisiert F5 den üblichen Bauplan.
4. Zum Prüfen ohne Fenster dient `./build-gpu/roleplaycity checkpack tiedje`. Die Ausgabe enthält alle vorbereiteten Einträge. Nur ein erfolgreicher Prozess hat ein gültiges Paket erzeugt.

Die Bauansicht läuft eigenständig und hat keinen Weg zum Spielserver. Auch die lokale Verbindung zum MCP beginnt hier erst mit **M**.

## Im Spiel bearbeiten

Auf dem Server ist der Reiter **F5 → Lua** der Discord-Rolle **Serverleitung** vorbehalten. **M** schaltet die lokale Verbindung für diese Sitzung ein. Schließe F5 und gehe dorthin, wo du die Deko sehen willst. Die Brücke nutzt nur lokale Dateien im Profil. Zum Beenden **M** erneut drücken oder die Sitzung schließen.

| Werkzeug | Beispiel | Wirkung |
| --- | --- | --- |
| `linden_status` | `{}` | Standort, Blickziel, Spielzeit, Serverrevision und Vorschau |
| `linden_screenshot` | `{}` | Aktuelles Spielbild samt HUD als PNG |
| `linden_list` | `{}` | Verfügbare Projektordner |
| `linden_check` | `{"id":"tiedje"}` | Standortdatei und übersetzte Einträge lesen |
| `linden_preview` | `{"id":"tiedje","at":"ahead"}` | Tisch 1,8 m vor die Figur stellen. Weitere Orte sind `feet`, `aim` für das Kameraziel und `file` für den gespeicherten Ort |
| `linden_save_location` | `id` und `before` | Den gesehenen Standort in [place.lua](../packages/tiedje/place.lua) schreiben. Für `before` die bisherige return-Zeile aus dem letzten Check übernehmen |
| `linden_preview_stop` | `{"id":"tiedje"}` | Probeweise ein aktives Paket entfernen |
| `linden_reset` | `{}` | Vorschau verwerfen und zum aktuellen Serverstand zurückkehren |

Probiere zum Beispiel „Zeig mir Tiedje am Kameraziel, speichere noch nichts.“ Nach der Sichtprüfung kannst du den Standort in die Projektdatei übernehmen. Wurde die Datei inzwischen bearbeitet oder das Angebot verändert, muss die Vorschau erneuert werden. Kontrolliere das Ergebnis mit `git diff -- packages/tiedje`. Beide Dateien können im selben Commit eingecheckt werden.

```sh
git add -- packages/tiedje/main.lua packages/tiedje/place.lua
git commit --only -m "Move Tiedje to the lakeside terrace" -- packages/tiedje
```

Der Commit und die Freigabe sind unabhängig. Für einen Rückbau holst du den gewünschten Stand aus Git, siehst ihn dir vor Ort an und gibst ihn erneut frei. Halte die Paketversion beim Rückbau mindestens auf dem aktuell veröffentlichten Wert.

## Für alle freigeben

1. Schau dir die geladene oder entfernte Fassung vor Ort im freien Spiel an. Innerhalb von 32 m muss die Welt einmal ohne aktives Gerät gerendert worden sein.
2. Öffne **F5 → Lua** und kontrolliere Kennung, Version, Standort und Anzahl der Objekte. **R** verwirft die Vorschau.
3. Klicke **Freigeben**. Bestätige getrennt in der Zeile **Für alle aktivieren** oder **Für alle entfernen**. Alternativ funktionieren Eingabe und danach Strg + Eingabe. Ein Doppelklick auf den ersten Knopf bestätigt nichts. Der MCP bietet keinen Freigabebefehl.
4. Der Server prüft die Rolle, die Basisrevision und alle Einträge. Nach erfolgreichem Speichern erhalten die verbundenen Spieler die Änderung sofort. Neuankömmlinge erhalten denselben Stand. Eine fremde Freigabe in der Zwischenzeit erfordert eine neue Vorschau.

Im Spiel öffnet **E** die Karte vor Ort, sofern keine normale Interaktion Vorrang hat. Unter **I** findest du die App auf einer weiteren Handyseite. **Eingabe** öffnet die Suche, sobald ein Paket einen Befehl registriert hat. Zum Beispiel öffnet `/kaffee` mit Eingabe die Karte. Eine Angebotszeile wechselt im Takt der Inseluhr. Sie wird nur während der Öffnungszeit hervorgehoben.

## Paket schreiben

Ein Ordner unter `packages/` enthält `main.lua` und `place.lua`. Beginne mit einer Kopie von Tiedje. Ändere Ordner, `id`, App- und Befehlsnamen. Die Kennung beginnt mit einem Kleinbuchstaben, enthält höchstens 24 kleine ASCII-Buchstaben, Ziffern oder Unterstriche und muss dem Ordnernamen entsprechen. Der Standort verwendet Weltmeter, Drehung in Grad und einen Höhenversatz über dem Boden.

Ein Paket deklariert `version`, `stateVersion = 1` und `requires`. Die lokale Übersetzung ruft `start(add)` und optional `stop(add)` auf. Die Aufrufe erzeugen ausschließlich Daten. Der [Dienstkatalog](../games/linden/packages/services.lua) definiert die akzeptierten Einträge.

| Dienst | Aufrufe in start |
| --- | --- |
| world | `add("object", modell, x, z, höhe, drehung)` aus der [Modellliste](../games/linden/packages/models.lua), relativ zum Standort |
| menu | `add("menu", name, "07:30", "19:00")`, anschließend bis zu zehnmal `add("item", bezeichnung, preistext)`. Gleiche Uhrzeiten bedeuten durchgehend geöffnet |
| interaction | `add("interaction", 2.3)` für den Radius in Metern |
| app | `add("app", "Tiedje")` für den Handybildschirm |
| command | `add("command", "kaffee")` für die Suche |
| timer | `add("special", 30)` für den Angebotswechsel in Sekunden |

Beim Entfernen verschwindet die gesamte Registrierung. Das optionale `add("notice", text)` aus `stop` erscheint beim Schließen einer entfernten Karte. Die Weltobjekte sind Dekoration. Kollisionskörper, Fahrzeuge, Besitz, Profile und Wirtschaft bleiben vom Wechsel unberührt. Für neue Dienste, Modelle und Protokolle ist ein reguläres Spielupdate erforderlich.

Bearbeite nur vertrauten lokalen Lua-Quelltext. Je Datei sind 32 KiB erlaubt. Ein Prozess mit eingeschränkter Lua-Umgebung erzeugt daraus höchstens 4 KiB Daten für maximal 16 Objekte pro Paket. Der Server akzeptiert bis zu acht Pakete, zusammen höchstens 12 KiB, und hält sie getrennt von den Spielerprofilen in `live-packages.txt` im Profilverzeichnis. Erst nach vollständiger Prüfung und atomarem Ersetzen dieser Datei wechselt die aktive Revision. Bei einem unlesbaren Stand sperrt er Änderungen, bis die Datei repariert und der Server neu gestartet ist. Über das Netzwerk werden weder Lua-Funktionen noch Dateipfade ausgeführt.

## MCP lokal bauen und prüfen

Der MCP verwendet das [offizielle Go-SDK](https://github.com/modelcontextprotocol/go-sdk) über [stdio](https://modelcontextprotocol.io/specification/latest/basic/transports). Er benötigt eine lokale Spiel-Binärdatei aus demselben Checkout. Die Verbindung öffnet keinen Netzwerkport. Die temporären Anfragen und Antworten liegen unter `.roleplaycity/linden/werkstatt` im Benutzerprofil.

```sh
cmake --build build-gpu --config Release
go -C tools/lindenmcp test ./...
go -C tools/lindenmcp build -trimpath -o ../../build-gpu/lindenmcp .
python3 tests/lindenmcp.py build-gpu
ctest --test-dir build-gpu -R 'packages|server-admissions|admin.ui|workshop' --output-on-failure
```

Der Python-Test läuft unter macOS mit einem versteckten Spielclient und einer Wegwerfkopie des Pakets. In T3 Code ist der stdio-Befehl der absolute Pfad zu `build-gpu/lindenmcp`, mit `-project` und dem absoluten Projektordner als zwei Argumenten. Lege ihn nur für das Projekt RoleplayCity an. Ein anderer Build lässt sich mit `-game` auswählen.
