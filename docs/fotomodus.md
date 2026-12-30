# Fotografieren auf Lindenholm

**F12** speichert beim Spielen den aktuellen Blick ohne Anzeigen und Namensschilder. Die Kameraposition, das Fensterformat und die eingestellte Grafik bleiben erhalten. Die Datei liegt im Bilderordner des Betriebssystems unter `RoleplayCity`. Auf Macs mit Medienbelegung hältst du gegebenenfalls **fn** gedrückt.

**F6** öffnet den Sucher. Wer direkt nach einem Schnappschuss F6 drückt, landet bei der Vorschau. Mit **Neues Foto** geht es von dort zurück zum Sucher.

| Im Sucher | Wirkung |
| --- | --- |
| Rechte Maustaste ziehen oder Pfeiltasten | Bildausschnitt drehen und neigen |
| Mausrad | Abstand ändern |
| 1, 2, 3 | Full HD, 4K oder 8K im Seitenverhältnis 16∶9 |
| H | Die eigene Figur samt Schatten für das Foto ein- oder ausblenden |
| U | Zwischen Ultra und der persönlichen Spielgrafik wechseln |
| Eingabe, F12 oder weißer Auslöser | Aufnahme ohne Anzeigen speichern |
| Tab | Letzte Aufnahme dieser Sitzung ansehen |
| Esc | Zurück ins Spiel. Bei der Freigabe zurück zur Vorschau |

Das Spiel läuft weiter. Bei einer Aufnahme im Sucher ruht die Steuerung der eigenen Figur. Auf dem Server läuft die Zeit für alle weiter. Stelle dein Auto vor einer Aufnahme ab.

## Bild und Ausschnitt

Die Ecken markieren die Aufnahme. Im Sucher bleiben beim Wechsel auf Ultra die gewählte Perspektive und die persönlichen Audioeinstellungen erhalten. Ultra verwendet volle Sichtweite und Detaildistanz, feine Texturen, Schatten, Wolken, Materialeffekte und TAA. Der Bewegungsunschärfe-Regler wirkt sich nur bei Spielgrafik aus. Die normale Grafikkonfiguration wird nach dem Auslösen oder Schließen wiederhergestellt. Das Wetter bleibt erhalten.

Die ausgelieferten Grafiktreiber Metal und Vulkan erstellen für Ultra ein eigenes Bild außerhalb des Fensters. Die Szene bekommt acht Bilder zum Aufbau der zeitlichen Kantenglättung. Die Renderauflösung beträgt 150 % je Achse, soweit das Gerät dies unterstützt. Für Full HD beträgt die Ausgabe des Renderers 1920 × 1080, für 4K und 8K 3840 × 2160. Für **8K** vergrößert der Client diese Aufnahme auf **7680 × 4320**. Bei Spielgrafik und im OpenGL-Referenzmodus stammen die Pixel aus dem mittigen 16∶9-Ausschnitt des aktuellen Fensters. Die PNG-Kodierung erfolgt im Hintergrund. Bei knappem Grafikspeicher helfen Spielgrafik und eine kleinere Ausgabe.

## Über den Lindenboten teilen

Nur die Discord-Rolle **Serverleitung** sieht nach der Aufnahme **Über Lindenbote teilen**. Die Vorschau zeigt die auf 1920 × 1080 angepasste JPEG-Kopie. Schmale oder breite F12-Aufnahmen behalten ihren gesamten Bildinhalt, einschließlich der Balken. Erst der zweite, getrennte Klick auf **Auf Discord veröffentlichen** übermittelt diese Kopie an den Spielserver. Die Eingabetaste gibt kein Foto frei. Die Kopie enthält keine Pfade, Standortdaten oder Nutzernamen aus dem Dateisystem. Prüfe den sichtbaren Bildinhalt vor dem Posten.

Der Spielserver prüft die Rolle vor und nach der Übertragung. Der Lindenbote prüft das Bild und codiert es für **#bilder-aus-dem-spiel** neu. Die Datei im Bilderordner bleibt unangetastet. Über den Spielclient lässt sich nur die aktuell geprüfte Aufnahme dieser Sitzung teilen. Bei ausbleibender Antwort prüfe den Kanal, bevor du erneut fotografierst. Der Client sendet in diesem Fall kein zweites Mal.

## Lokale Prüfung

```sh
ctest --test-dir build-gpu -R 'photos|permissions|admissions' --output-on-failure
RPC_PHOTO_DIRECTORY=build-gpu/fototest build-gpu/roleplaycity check3d photos
python3 tests/photo_framing.py build-gpu/fototest
RPC_PHOTO_DIRECTORY=build-gpu/fotopixel build-gpu/roleplaycity check3d photo_pixels
python3 tests/photo_pixels.py build-gpu/fotopixel
python3 tests/photo_pipe.py build-gpu/roleplaycity-server
go test -race -count=1 ./cmd/lindenbote
```

Der Grafiktest speichert das 8K-Original und die bestätigte Full-HD-Kopie `bildkopie.jpg` im Prüfverzeichnis. Der Bildvergleich prüft den Ausschnitt im Sucher, in der Vorschau und im JPEG gegen das Original. Anschließend nimmt der Test ein anderes Motiv auf und prüft, dass die zweite Freigabe die neue Kopie verwendet. Der Verbindungstest verwendet einen temporären Unix-Socket. Die Tests schreiben keine Nachricht auf Discord.

## Betrieb

Der [Lindenbote](../cmd/lindenbote/) läuft mit der [Dienstdatei](../deploy/systemd/roleplaycity-lindenbote.service) und dem zugehörigen [Socket](../deploy/systemd/roleplaycity-pictures.socket). Diese Units gehören nach `/etc/systemd/system`. Nach dem Einrichten und Neuladen der Units startet der Dienst seinen Socket mit. Unter Linux hat der Spielserver als `rpcity-play` Zugriff auf `/run/roleplaycity-pictures.sock`. Die vier Bytes des Längenfelds sind in Netzwerkreihenfolge kodiert. Eine Länge von null liefert ausschließlich `ready`. Erlaubt sind höchstens 1536 KiB JPEG pro Übertragung. Ohne lokalen Bot bleibt die Speicherung im Bilderordner verfügbar.

Ein Aufruf von `lindenbote check-pictures` mit der Dienstkonfiguration prüft die Kanalrechte lesend. Der Bot braucht die Rechte, den Kanal zu sehen, Nachrichten zu senden und Dateien anzuhängen. Beim Posten akzeptiert er nur den beim Start ermittelten Textkanal der konfigurierten Community mit passender Kennung und passendem Namen.
