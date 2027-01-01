# Lokales Lua-Labor

Auf dem Mac startet der Codex-Skill [`$roleplaycity-lab`](../.agents/skills/roleplaycity-lab/SKILL.md) die lokale Spielprobe und prüft die MCP-Verbindung. Er verwendet ein bereits geöffnetes Labor weiter. Der direkte Aufruf aus dem Projektordner ist `python3 .agents/skills/roleplaycity-lab/scripts/start.py`. Für den ersten Build brauchst du die [Build-Werkzeuge](../README.md), Python 3 und Go.

Mit bereits gebautem Client und Linden-MCP verwende `./Lua-Labor.command` für Ironhook Field oder `./Lua-Labor.command lotse` für die Poller am Seehaus. Beide starten eine eigene Simulation ohne Anmeldung, Serververbindung oder Spielerprofil. Der Starter aktiviert den MCP automatisch. Unten steht „MCP trennen“. Mit **F2** kannst du ihn aus- und wieder einschalten. Nur ein Laborfenster pro Profil öffnen.

Der lokale Starter und der Python-Client verwenden beide `build/solo` als Profil. Das hält sie von der [Lua-Werkstatt](lua-pakete.md) des normalen Spiels getrennt. Der Client startet das MCP über stdio. Die Spielverbindung bekommt für jede Anfrage eine eigene Kennung und tauscht nur vorübergehend Dateien im lokalen Profil aus.

## Figur und Einstellungen

**K** öffnet den Charaktereditor auf der Seite **Stil**. Klicke neben der Figur auf **Oberteil** und drücke **F** für die Kleiderauswahl. Unter **Schnitte → Korsagen** stehen alle 35 Korsagen und Mieder zusammen.

Über der Auswahl sortierst du dieselben Teile nach **Schnitten**, **Anlässen** oder **Marken**. **M** wechselt die Sortierung, **Q** und **E** die Gruppe darunter. **Tab** zeigt die übrigen Arten am selben Platz, etwa Sakkos neben Jacken. **R** legt das Teil ab. **Eingabe** zieht es an, **Esc** führt ohne Änderung zurück. Bestätige anschließend die Figur. Das Aussehen bleibt beim Kartenwechsel erhalten. Das Labor speichert es bei jeder Bestätigung und stellt es beim nächsten Start wieder her.

In Ironhook Field arbeitet **K** in Modeläden, Salons und beim Schneider wie im Spiel, ebenso **E**, mit Kleiderstange, Sets und Kasse. **P** öffnet überall den Kleiderschrank. Was du im freien Charaktereditor anziehst, hängt danach auch dort. Käufe gelten nur in dieser Labor-Sitzung und verfallen beim Neuladen der Karte, nur das Angezogene bleibt. Spielgeld gibt es im Adminmenü mit **F5**.

**O** oder **F3** öffnet die Einstellungen für Grafik, Licht, Effekte und Maus. Die Vorschau reagiert direkt auf Änderungen. Das Labor speichert seine Einstellungen getrennt vom Spiel. Schließe offene Menüs vor einem Kartenwechsel.

Einstellungen und Figur liegen im SDL-Benutzerverzeichnis, auf dem Mac unter `~/Library/Application Support/RoleplayCity/`. `LOCALAPPDATA` verschiebt nur die Lua-Werkstatt, nicht diese Dateien. Die Figur steht in `profile-linden-lab-figure-v1.txt`, eine einzelne Zeile mit dem Code aus [`Look.encode`](../games/linden/character/look.lua). Ist die Datei beschädigt oder veraltet, startet das Labor mit der Standardfigur. Zum Zurücksetzen die Datei löschen.

## Am Flughafen arbeiten

In Ironhook Field öffnet und schließt **F5** das Adminmenü. **U** lädt das Lua-Skript der Probe neu. **Tab** öffnet das lokale Inventar und an Verkaufsstellen direkt die Kasse. **N** öffnet an einer Haltestelle das Linienmenü. Die Probe behält Einkäufe nur bis zum Kartenwechsel oder zum Schließen des Labors. Die lokale Figur hat Teamrechte und kann den Adminflug im Terminal nutzen. Diese Rechte gelten nur in der lokalen Simulation. Die Einreise mit mehreren Personen und Profilen lässt sich im Servertest prüfen.

Alle Befehle laufen im Stammordner der Labor-Kopie.

```sh
python3 tools/lindenmcp/call.py tools
python3 tools/lindenmcp/call.py linden_status
python3 tools/lindenmcp/call.py linden_screenshot
python3 tools/lindenmcp/call.py linden_lua_event '{"name":"hour","value":"21.5"}'
python3 tools/lindenmcp/call.py linden_map_reload
```

* **Spielbild**. Der MCP liefert das nächste fertig gezeichnete Spielbild mit HUD direkt als PNG. Der Python-Client legt es unter `build/labor/mcp-*.png` ab und gibt den Dateipfad aus. Mit **F6** öffnest du den Fotosucher für eine Aufnahme ohne HUD. Der Starter speichert diese Fotos in `build/labor/photos`. Im Solo-Labor gibt es keine Freigabe.
* **Karte**. Ändere zum Beispiel [das Schild](../games/linden/klint/airport/terminal/welcome.lua) oder [die Markierung](../games/linden/klint/airport/airfield/walkway.lua). Bleib auf freiem Boden stehen, schließe Fotosucher und Adminmenü und rufe `linden_map_reload` auf. Die lokale Simulation startet mit frischer Geometrie, Kollisionen und Modellcache. Standort, Blickrichtung und die aktive Laborprobe bleiben erhalten. Bewegliche Objekte, Türzustände und Adminoptionen werden neu initialisiert. Scheitert der Import oder wäre dein Standort blockiert, bleibt die bisherige Karte aktiv. Fehler auf später besuchten Kartenteilen können erst beim Laden dieser Bereiche auftreten.
* **Rücknahme**. Verwirf eine Kartenänderung in der betreffenden Quelldatei und lade die Karte erneut. `linden_reset` entfernt nur die aktive Probe und ihre Modellkopien. Es ändert keine Projektdateien. **R** kehrt zum Einstieg der Probe zurück. **Esc** öffnet das [Pausenmenü](pausenmenue.md), dort schließt **Spiel beenden** das Fenster.

## Skripte und Modelle testen

```sh
python3 tools/lindenmcp/call.py linden_nearby '{"radius":32}'
python3 tools/lindenmcp/call.py linden_lua_reload '{"id":"lotse","at":"ahead"}'
python3 tools/lindenmcp/call.py linden_lua_event '{"name":"use"}'
python3 tools/lindenmcp/call.py linden_model_reload '{"id":"baudi_hof_poller"}'
python3 tools/lindenmcp/call.py linden_reset
```

**F5** oder `linden_lua_reload` liest [labor.lua](../packages/lotse/labor.lua) neu. Beim gleichen Skript bleiben Zeit, Zustand und Anker standardmäßig erhalten. `restart: true` beginnt den Zustand neu. Mit `at` wählst du `keep`, `file`, `feet`, `ahead` oder `aim`. **Y** löst das Ereignis `use` bei sichtbarem Hinweis aus.

Das Skript liefert eine Funktion mit den Argumenten `site` und `state`. Unter `state` bleiben Zahlen, Texte und Wahrheitswerte erhalten. `site.prop` setzt ein Objekt relativ zum Anker. `site.hide` und `site.replace` nutzen die genaue Objektkennung aus `linden_nearby`. `site.sky`, `site.walk` und `site.prompt` steuern Wetter, Bewegung und Hinweis. Nur in der Solo-Simulation wirken die Kollisionen der Probe.

`linden_model_reload` prüft alle Detailstufen von `assets/objects/<id>/model.glb` mit der zugehörigen `manifest.lua`. Eine neue Modellkennung kann danach im Skript verwendet werden. Ohne aktives Skript erscheint das Modell als Einzelprobe. Fehlerhafte Exporte ersetzen das vorige Modell nicht. Für die statischen Platzierungen der Karte dient `linden_map_reload`.

`linden_lua_save_location` schreibt den vor Ort angesehenen Anker in `packages/<id>/place.lua`. Übergib die Kennung als `id` und den bisherigen Inhalt aus der letzten Ladeantwort als `before`. Prüfe vor einem lokalen Commit den Diff. Der MCP veröffentlicht keine Änderungen.

## Prüfen

```sh
go -C tools/lindenmcp test -race -count=1 ./...
go -C tools/lindenmcp build -trimpath -o ../../build/lindenmcp .
./build/roleplaycity test labor
./build/roleplaycity test klint_airport
RPC_PHOTO_DIRECTORY="$PWD/build/labor/photos" ./build/roleplaycity check3d labor
python3 tests/lindenmcp.py build
```

Bei einer regulären Spielverbindung oder in der Bauansicht gibt **M** den MCP und zusätzlich **L** das Labor frei. Ein Verbindungswechsel beendet die Probe. Der vollständige Kartenwechsel ist nur im Solo-Labor verfügbar. Verwende ausschließlich vertraute lokale Projektquellen.
