---
name: roleplaycity-lab
description: Starte oder finde das lokale RoleplayCity-Lua-Labor auf macOS mit Linden-MCP. Für „Lab Mode“, „Lua-Labor starten“, eine lokale Spielprobe in Ironhook Field oder mit einem benannten Laborpaket, und um geprüfte Änderungen ins laufende Labor zu laden.
---

# RoleplayCity im Lab Mode

Führe `python3 <Skill-Ordner>/scripts/start.py` aus. Nimm den Ordner dieser SKILL.md. Nutze für das GUI und die Prozessprüfung die reguläre Sandbox-Freigabe. Ohne Ortsangabe startet Ironhook Field. Für eine andere Probe hänge die Paketkennung an, etwa `lotse`.

Das Skript verwendet eine laufende Sitzung weiter. Bei einem Kaltstart sucht es im aktuellen RoleplayCity-Checkout und in dessen lokalen Labor-Kopien. Mit `--project /absoluter/Pfad` wählst du einen bestimmten vertrauenswürdigen Checkout. Wenn dort der Starter fehlt, prüfe die RoleplayCity-Arbeitskopien mit `git worktree list`. Nutze einen Stand mit `Lua-Labor.command` und dem gewünschten Paket. Behalte den aktuellen Branch und fremde Änderungen bei. Ist der Laborcode nur auf `main` vorhanden, verwende eine separate lokale Kopie von `main` unter `build/lua-labor`. Erzeuge sie nur bei fehlendem Ziel mit `git clone --no-hardlinks --single-branch --branch main . build/lua-labor` im RoleplayCity-Repository und übergib den Ordner mit `--project`.

Melde den tatsächlichen Ort und die Fassung aus `linden_status`. Falls ein anderes Paket läuft oder MCP mit **M** getrennt wurde, benenne das und lasse das Fenster bestehen. Starte kein zweites Labor automatisch. Ein Startauftrag umfasst keine Kartenänderung und keine Veröffentlichung.

Verwende für Folgeaufträge den ausgegebenen Projektordner. Prüfe, ob das Labor aus der Arbeitskopie läuft, die du änderst. Sonst siehst du fremden Code.

## Änderungen ins laufende Labor bringen

Lade jede geprüfte Änderung unaufgefordert ins laufende Labor, wenn es aus deiner Arbeitskopie läuft. Sieh dir danach mit `linden_screenshot` das Ergebnis an und nenne den Ort zum Ansehen.

| Geändert | Schritt |
| --- | --- |
| `games/linden`, Objektmodelle, `engine/client/scene.lua`, `camera.lua`, `glide.lua` | `linden_map_reload` |
| Skript der Laborprobe | `linden_lua_reload` |
| Einzelnes Modell der Probe | `linden_model_reload` |
| Übriges `engine/`, etwa `engine/world` | Neustart |
| Shader | `python3 scripts/shaders/compile.py --report build/shader-layout.txt`, dann Neustart |
| C++ unter `native/` | `cmake --build build --parallel 4 --target roleplaycity`, dann Neustart |

Aufruf: `python3 tools/lindenmcp/call.py linden_map_reload`. Das Neuladen klappt nur im Stand, bei geschlossenen Menüs und ohne Fotosucher. Standort und Figur bleiben. Käufe, Türen und bewegliche Objekte beginnen neu. Lehnt das Labor ab, läuft die alte Karte weiter. Lies die Meldung und behebe die Ursache. Fehler in entfernten Kartenteilen zeigen sich erst dort.

## Neustart

Ein Neustart unterbricht den Spieler. Kündige ihn an und warte, wenn ein Editor oder eine Anprobe offen ist. Unbestätigte Kleidung geht verloren. Beende nur das Labor dieser Arbeitskopie und starte es wieder mit dem Skript.

Die bestätigte Figur liegt auf dem Mac in `~/Library/Application Support/RoleplayCity/profile-linden-lab-figure-v1.txt`. Das Labor lädt sie beim Start. Überschreibe oder lösche die Datei nicht. Sichere sie, bevor du am Format der Figur arbeitest.

## Ansicht vergleichen

Labor und Spiel können verschiedene Grafikprofile und Sichtweiten haben. Vergleiche die Einstellungen, bevor du fehlende Häuser oder unscharfe Flächen als Fehler behandelst. Ein Standbild zeigt kein Ruckeln, Flackern oder Springen. Beweg dafür Figur und Kamera.

Weitere Werkzeuge und Grenzen stehen in `docs/lua-labor.md`.
