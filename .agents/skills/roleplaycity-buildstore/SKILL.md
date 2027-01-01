---
name: roleplaycity-buildstore
description: Lege Bauordner und große Zwischenergebnisse von RoleplayCity auf die externe Platte NVMII. Vor dem ersten Bau in einer neuen Arbeitskopie, vor Messreihen mit vielen Dateien, bei wenig freiem Speicher und beim Aufräumen nach einer Aufgabe verwenden.
---

# Bauen auf NVMII

Die interne Platte des Macs ist klein. Bauordner gehören deshalb auf die Platte `NVMII`. Der Pfad `build` in der Arbeitskopie bleibt dabei gleich, dort liegt nur noch ein Link.

1. Führe vor dem ersten Bau in der Arbeitskopie `python3 <Skill-Ordner>/scripts/link.py` aus. Nimm den Ordner dieser SKILL.md. Weitere Bauordner hängst du als Namen an, etwa `build build-gl`.
2. Baue und teste danach wie gewohnt mit `cmake -B build` und `ctest --test-dir build`.

Ein vorhandener Ordner wird kopiert, verglichen und erst dann durch den Link ersetzt. Läuft darin noch ein Bau, ein Test oder ein Labor, bricht das Skript ab. Beende dafür keine fremden Programme, sondern starte es in einer Pause noch einmal.

| Ort auf `/Volumes/NVMII/roleplaycity` | Inhalt |
| --- | --- |
| `builds/<Arbeitskopie>/` | Bauordner der Arbeitskopien |
| `archiv/` | Alte Bauordner und Messungen, nur zum Nachsehen |

## Regeln

- Lege große Bilder, Messreihen und Probekopien der Spielwelt unter `build` ab, nicht daneben und nicht in `/tmp`.
- Lösche den Inhalt mit `rm -rf build/*`, nicht den Link. Ist der Link weg, legt CMake wieder einen lokalen Ordner an. Dann das Skript noch einmal starten.
- Quelltext, Modelle und Berichte gehören in Git. Einmalige Dateien, die nicht hineingehören, etwa Originalaufnahmen, sicherst du unter `archiv/<Thema>/`.
- T3 löscht die Arbeitskopie, sobald ihr Thread abgeschlossen ist, samt allem, was `.gitignore` ausschließt. Mit dem Link bleibt der Inhalt auf NVMII erhalten, sonst ist er weg.
- Ändere und lösche nur den Ordner deiner eigenen Arbeitskopie. Die anderen Ordner auf NVMII gehören nicht zu diesem Projekt.
- Ist NVMII nicht angeschlossen, zeigt `build` ins Leere und der Bau bricht ab. Sag Frank Bescheid. Entferne den Link nur, wenn Frank ohne die Platte weiterarbeiten will.
- Lösche nach der Übernahme deiner Arbeit deinen Ordner unter `builds/`, wenn ihn niemand mehr braucht.
