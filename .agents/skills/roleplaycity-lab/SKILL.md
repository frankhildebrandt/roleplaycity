---
name: roleplaycity-lab
description: Starte oder finde das lokale RoleplayCity-Lua-Labor auf macOS mit Linden-MCP. Für „Lab Mode“, „Lua-Labor starten“ oder eine lokale Spielprobe in Ironhook Field oder mit einem benannten Laborpaket.
---

# RoleplayCity im Lab Mode

Führe `python3 <Skill-Ordner>/scripts/start.py` aus. Nimm den Ordner dieser SKILL.md. Nutze für das GUI und die Prozessprüfung die reguläre Sandbox-Freigabe. Ohne Ortsangabe startet Ironhook Field. Für eine andere Probe hänge die Paketkennung an, etwa `lotse`.

Das Skript verwendet eine laufende Sitzung weiter. Bei einem Kaltstart sucht es im aktuellen RoleplayCity-Checkout und in dessen lokalen Labor-Kopien. Mit `--project /absoluter/Pfad` wählst du einen bestimmten vertrauenswürdigen Checkout. Wenn dort der Starter fehlt, prüfe die RoleplayCity-Arbeitskopien mit `git worktree list`. Nutze einen Stand mit `Lua-Labor.command` und dem gewünschten Paket. Behalte den aktuellen Branch und fremde Änderungen bei. Ist der Laborcode nur auf `main` vorhanden, verwende eine separate lokale Kopie von `main` unter `build/lua-labor`. Erzeuge sie nur bei fehlendem Ziel mit `git clone --no-hardlinks --single-branch --branch main . build/lua-labor` im RoleplayCity-Repository und übergib den Ordner mit `--project`.

Melde den tatsächlichen Ort und die Fassung aus `linden_status`. Falls ein anderes Paket läuft oder MCP mit **M** getrennt wurde, benenne das und lasse das Fenster bestehen. Starte kein zweites Labor automatisch. Ein Startauftrag umfasst keine Kartenänderung und keine Veröffentlichung.

Verwende für Folgeaufträge den ausgegebenen Projektordner. Dort liefert `python3 tools/lindenmcp/call.py linden_screenshot` ein echtes Spielbild. Nach gewünschten Kartenänderungen lädt `python3 tools/lindenmcp/call.py linden_map_reload` Lua und Modelle im Stand bei geschlossenen Menüs neu. Das setzt den lokalen Testbestand zurück. Weitere Werkzeuge stehen in `docs/lua-labor.md`.
