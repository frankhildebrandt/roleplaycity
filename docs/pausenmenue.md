# Pausenmenü

**Esc** oder **Start** auf dem Gamepad öffnet das Pausenmenü. Die Kamera fährt in etwa einer Sekunde um deine Figur herum vor ihr Gesicht, der Hintergrund wird dunkel und unscharf. Nochmals **Esc**, **Start** oder **B** fährt zur vorigen Ansicht zurück, auch mitten in der Fahrt. Die Welt läuft weiter, deine Figur bleibt stehen. Essen, Trinken und Rauchen gehen weiter, eine gehobene Waffe sinkt.

Das Menü zeigt Name, Ort, Uhrzeit, Wetter, Beruf und die Zahl aller Spieler auf dem Server, dich eingeschlossen. Darunter liegen **Einstellungen**, **Karte**, **Spiel beenden** und die Links zu Discord und den GitHub Issues. Aus Einstellungen und Karte führt **Esc** ins Pausenmenü zurück.

## Was Esc wann tut

| Lage | Esc |
| --- | --- |
| Im Spiel | öffnet das Pausenmenü |
| Pausenmenü | fährt zurück ins Spiel |
| Frage **Spiel beenden?** | zurück, ohne zu beenden |
| Karte, Telefon, Taschen, Fotomodus und andere Menüs | schließt nur das vorderste |
| Charaktererstellung und Regeln, erste Seite | fragt **Spiel beenden?** |
| Bewusstlos | fragt **Spiel beenden?** |
| Verbindungsaufbau, Ladebild, verlorene Verbindung | beendet das Spiel |

Das Schließen des Fensters beendet das Spiel immer sofort.

Ein Schlag, ein Sturz, Handschellen, eine Ohnmacht, ein Platz in einem anderen Auto oder mehr als 2,5 Meter Abstand vom Ausgangsort schließen das Menü. Im fahrenden Auto bleibt die normale Ansicht hinter dem Menü, das Auto rollt ohne Gas aus. Die Kamerafahrt beginnt, sobald es steht. Findet die Kamera keinen freien Platz vor der Figur, bleibt ebenfalls die normale Ansicht.

**O → Effekte → Rauschwirkung: Reduziert** ersetzt die Fahrt durch einen Schnitt. Die Unschärfe braucht den Bildaufbau **HDR**. Mit **Effizient** wird das Bild nur dunkler.

## Aufbau

[Pause](../games/linden/pause/init.lua) kennt Seiten und Tasten, [Film](../games/linden/pause/film.lua) fährt die Kamera und setzt Licht und Schärfe. [Framing](../games/linden/pause/framing.lua) wählt den Ausschnitt für Stehen, Sitzen, Liegen, Schwimmen und Fahren. [Portrait](../games/linden/pause/portrait.lua) sucht den Platz der Kamera, [Path](../games/linden/pause/path.lua) die Seite mit mehr Raum und hält auf dem Weg Abstand von Wänden. Andere Autos und Personen gelten dabei nicht als Hindernis.

Die Adressen stehen nur in [links.cpp](../native/links.cpp). Lua nennt einen Namen aus dieser Liste, SDL öffnet die Seite im Browser. Gelingt das nicht, liegt die Adresse in der Zwischenablage. Das geht nur in den Betriebsarten `play` und `client`. Tests, `check3d`, `check`, das Labor und die Werkstatt melden nur `held` und öffnen nichts.

`./build/roleplaycity test pause` prüft Tasten, Rückweg, Unterbrechungen und den Abstand zu Wänden. `./build/roleplaycity check3d pause [Name] [Grafikprofil]` speichert Bilder unter `build/pausenmenue`.
