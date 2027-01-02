# Fotografieren auf Lindenholm

**F12** speichert beim Spielen den aktuellen Blick ohne Anzeigen und Namensschilder. Die Kameraposition, das Fensterformat und die eingestellte Grafik bleiben erhalten. Die Datei liegt im Bilderordner des Betriebssystems unter `RoleplayCity`. Auf Macs mit Medienbelegung hältst du gegebenenfalls **fn** gedrückt.

**F6** öffnet den Sucher. Wer direkt nach einem Schnappschuss F6 drückt, landet bei der Vorschau. Mit **Neues Foto** geht es von dort zurück zum Sucher.

| Im Sucher | Wirkung |
| --- | --- |
| W, A, S, D | In Blickrichtung fliegen und seitlich versetzen |
| Leertaste, Strg | Steigen und sinken |
| Umschalt, C | Schnell fliegen oder fein ausrichten |
| Rechte Maustaste ziehen oder Pfeiltasten | Blick drehen und neigen |
| Q, E | Kamera um die Blickachse rollen |
| X, R | Horizont begradigen oder zur Figur zurückkehren |
| Mausrad im Bild | Stufenlos zwischen 10 und 200 mm zoomen, mit C fein |
| Klick ins Bild | Auf diesen Punkt scharf stellen |
| Mausrad über einem Feld oder T, G | Wert erhöhen oder senken |
| F, Umschalt + F | Nächstes oder voriges Feld wählen |
| Klick auf ein Feld oder V | Zwischen Auto und fest wechseln, sonst auf den üblichen Wert zurück |
| O | Alle Werte zurücksetzen |
| B | Für Ultra zwischen 100 %, 200 % und 400 % Renderauflösung wechseln |
| 1, 2, 3 | Full HD, 4K oder 8K im Seitenverhältnis 16∶9 |
| H | Die eigene Figur samt Schatten für das Foto ein- oder ausblenden |
| U | Zwischen Ultra und der persönlichen Spielgrafik wechseln |
| Eingabe, F12 oder weißer Auslöser | Aufnahme ohne Anzeigen speichern |
| Tab | Letzte Aufnahme dieser Sitzung ansehen |
| Esc | Zurück ins Spiel. Bei der Freigabe zurück zur Vorschau |

Im Mehrspielerbetrieb kann die Kamera bis zu zehn Meter vom Kopf der eigenen Figur wegfliegen. Wände, geschlossene Türen, Decken und der Boden begrenzen den Flug. Der Weg der Kamera und die direkte Verbindung zur Figur müssen frei bleiben. Mit der Discord-Rolle **Serverleitung** und im lokalen Labor kannst du frei fliegen. Die Freigabe zum Teilen auf Discord bleibt an die Serverrolle gebunden.

Im Sucher ruht die Steuerung der eigenen Figur. Auf dem Server läuft das Spiel weiter. Stelle dein Auto vor einer Aufnahme ab. Mit **Esc** kannst du eine laufende Belichtung abbrechen.

## Bild und Ausschnitt

Die Ecken markieren den 16∶9-Ausschnitt. Ultra wählt volle Sichtweite, hohe Detaildistanz, feine Texturen, Schatten, Wolken und Materialeffekte. Die Vorschau verwendet TAA. Beim Auslösen hält der Client die Szene fest und tastet jedes Pixel an mehreren Positionen ab. Bewegungsunschärfe gibt es nur mit einer eigenen Belichtungszeit. Nach der Aufnahme oder beim Schließen gelten wieder deine Grafikeinstellungen.

Auf Metal und Vulkan startet der Fotomodus mit **8K und 400 %**. Die Prozentzahl gilt pro Achse. Bei 200 % kommen vier und bei 400 % sechzehn Lichtproben auf jeden Ausgabepixel. Für 8K setzt der Client vier versetzte 4K-Raster zu **7680 × 4320** Pixeln zusammen. Bei 400 % braucht das 64 Durchgänge. Ein Balken zeigt den Fortschritt. Helligkeiten werden in linearem Licht gemittelt, anschließend speichert der Client das PNG im Hintergrund.

Für eine schnellere Aufnahme wähle mit **B** eine niedrigere Stufe oder mit **1** eine kleinere Ausgabe. Bei Spielgrafik und im OpenGL-Referenzmodus verwendet der Client den mittigen Ausschnitt des aktuellen Fensters und skaliert ihn auf die gewählte Größe.

## Blende, Zeit und ISO

Die Leiste über dem Auslöser stellt die Kamera ein. Solange dort nichts verändert ist, sieht das Foto aus wie im Spiel. Sobald Blende, Zeit, ISO oder Fokus fest stehen, gelten die Gesetze einer Vollformatkamera, auch für die Werte mit einem **A** davor. Diese wählt die Automatik.

| Feld | Bereich | Wirkung |
| --- | --- | --- |
| Brennweite | 10 bis 200 mm | Bezogen auf eine Bildhöhe von 24 mm |
| Blende | f/1,4 bis f/16 | Je kleiner die Zahl, desto schmaler der scharfe Bereich |
| Zeit | 1/4000 bis 8 s | Ab Zeiten über 1/250 s verwischt, was sich bewegt |
| ISO | 50 bis 25600 | Empfindlichkeit, damit auch das Korn |
| Korrektur | ±3 Stufen | Heller oder dunkler, solange ein Wert auf Auto steht |
| Fokus | 0,3 bis 300 m | Auto folgt dem eigenen Gesicht, dann der Person in der Bildmitte |
| Weiß | 2500 bis 10000 K | Ein niedriger Wert nimmt Lampenlicht das Gelb |
| Körnung | Aus bis 100 % | Auto folgt dem ISO-Wert |
| Vignette, Raster | Aus bis 100 %, Drittel | Das Raster und alle anderen Hilfen fehlen im Foto |
| Schärfehilfe | An, Aus | Färbt Kanten im scharfen Bereich |

Der Belichtungsmesser zeigt drei Stufen in beide Richtungen. Stehen Blende, Zeit und ISO fest, hellt nichts mehr auf: Das Bild wird so hell oder dunkel, wie du es einstellst. Die Automatik hält die Helligkeit des Spiels für richtig. Volle Sonne zählt als Lichtwert 15, die Straße bei Nacht als 3. Innenräume haben keinen eigenen Wert.

Mit Ultra sammelt der Client viele Bilder durch verschiedene Punkte der Blende und über die ganze Belichtungszeit. Daraus entstehen Unschärfe, Lichtspuren und glattes Wasser. Die Vorschau rechnet dieselben Werte in einem einzigen Bild. Nur die Bewegung fehlt dort.

- Bei einer langen Belichtung läuft die Szene verlangsamt weiter. Acht Sekunden in 4K dauern je nach Karte etwa eine Minute. **Esc** bricht ab.
- Die Bilder folgen mit 240 pro Sekunde aufeinander. Sehr schnelle Lichter direkt vor der Kamera können trotzdem Stufen zeigen.
- Mit der Spielgrafik bleibt die Unschärfe aus der Vorschau, Bewegtes steht. Der OpenGL-Referenzmodus kann Unschärfe nur andeuten. Der Sucher weist darauf hin.
- F12 im Spiel nutzt diese Einstellungen nicht.

## Filter und Lichtstimmungen nach der Aufnahme

Die Vorschau zeigt unter dem Foto eine Leiste mit kleinen Proben des eigenen Bildes. Das gilt auch für ein Bild mit F12, sobald du es mit **F6** öffnest. Jeder Wechsel rechnet das Original neu. Die Datei des Originals bleibt unverändert.

| Gruppe | Auswahl |
| --- | --- |
| Filme | Sommerrolle (warmes Negativ), Fördeblau (kühles Negativ), Leuchttisch (Dia), Dachboden (verblichen), Hafengrau (weiches Schwarzweiß), Tusche (hartes Schwarzweiß) |
| Lichtstimmungen | Goldene Stunde, Blaue Stunde, Mittagslicht, Gewitter, Mondnacht, Neonnacht, Nebelmorgen, Kerzenlicht |
| Regler | Helligkeit, Kontrast, Wärme, Sättigung |

| In der Vorschau | Wirkung |
| --- | --- |
| Pfeil links, rechts | Filter wechseln |
| Pfeil hoch, runter | Stärke ändern |
| Q, E | Richtung des Lichts drehen, sofern die Stimmung eine hat |
| Leertaste oder Maus auf dem Foto halten | Original zeigen |
| S | Fassung speichern |
| R | Filter und Regler zurücksetzen |

**Fassung speichern** legt neben das Original eine zweite PNG in voller Größe, zum Beispiel `…-7680-goldene-stunde.png`. Ein schon vergebener Name bekommt eine Nummer. Ohne Filter endet der Name auf `-bearbeitet`. Du kannst dabei weiter fotografieren und spielen. Geteilt wird die Fassung aus der Bestätigung. Ob sie gespeichert ist, spielt dafür keine Rolle.

Die Werte der Filter stehen in [filters.lua](../games/linden/photos/filters.lua). Die Rechnung in [develop.cpp](../native/photo/develop.cpp) läuft auf der CPU und ist für Vorschau, Datei und alle Grafikschnittstellen dieselbe. Glühen und Lichtverlauf messen in Anteilen des Bildes, deshalb sehen 1080p und 8K gleich aus. Der Dunst liegt gleichmäßig über dem Bild, weil eine Aufnahme keine Tiefe speichert.

## Über den Lindenboten teilen

Nur die Discord-Rolle **Serverleitung** sieht nach der Aufnahme **Über Lindenbote teilen**. Die Vorschau zeigt die auf 1920 × 1080 angepasste JPEG-Kopie. Schmale oder breite F12-Aufnahmen behalten ihren gesamten Bildinhalt, einschließlich der Balken. Erst der zweite, getrennte Klick auf **Auf Discord veröffentlichen** übermittelt diese Kopie an den Spielserver. Die Eingabetaste gibt kein Foto frei. Die Kopie enthält keine Pfade, Standortdaten oder Nutzernamen aus dem Dateisystem. Prüfe den sichtbaren Bildinhalt vor dem Posten.

Der Spielserver prüft die Rolle vor und nach der Übertragung. Der Lindenbote prüft das Bild und codiert es für **#bilder-aus-dem-spiel** neu. Die Datei im Bilderordner bleibt unangetastet. Über den Spielclient lässt sich nur die aktuell geprüfte Aufnahme dieser Sitzung teilen. Bei ausbleibender Antwort prüfe den Kanal, bevor du erneut fotografierst. Der Client sendet in diesem Fall kein zweites Mal.

## Lokale Prüfung

```sh
ctest --test-dir build-gpu -R 'photos|photo_optics|photo_controls|photo_filters|photo-develop|photo-samples|projection|permissions|admissions' --output-on-failure
RPC_PHOTO_DIRECTORY=build-gpu/fototest build-gpu/roleplaycity check3d photos
python3 tests/photo_framing.py build-gpu/fototest
RPC_PHOTO_DIRECTORY=build-gpu/fotopixel build-gpu/roleplaycity check3d photo_pixels
python3 tests/photo_pixels.py build-gpu/fotopixel
RPC_PHOTO_DIRECTORY=build-gpu/objektiv build-gpu/roleplaycity check3d objektiv portraet
RPC_PHOTO_DIRECTORY=build-gpu/fotofilter build-gpu/roleplaycity check3d photo_filters portrait
python3 tests/photo_filters.py build-gpu/fotofilter
python3 tests/photo_pipe.py build-gpu/roleplaycity-server
go test -race -count=1 ./cmd/lindenbote
```

Der Grafiktest speichert das 8K-Original und die bestätigte Full-HD-Kopie `bildkopie.jpg` im Prüfverzeichnis. Der Bildvergleich prüft den Ausschnitt im Sucher, in der Vorschau und im JPEG gegen das Original. Anschließend nimmt der Test ein anderes Motiv auf und prüft, dass die zweite Freigabe die neue Kopie verwendet. Der Filtertest speichert jede Fassung, vergleicht sie mit der Vorschau und baut eine Übersicht. Statt `portrait` gibt es `strasse`, `nacht`, `ansicht` für die Bedienung und `messung` für Zeiten bei 8K. `objektiv` nimmt Beispielbilder mit eigenen Werten auf. Statt `portraet` gibt es `standard`, `nachtportraet`, `weitwinkel`, `iso`, `langzeit`, `wasser`, `gross`, `sucher` und `abbruch`. Der Verbindungstest verwendet einen temporären Unix-Socket. Die Tests schreiben keine Nachricht auf Discord.

## Betrieb

Der [Lindenbote](../cmd/lindenbote/) läuft mit der [Dienstdatei](../deploy/systemd/roleplaycity-lindenbote.service) und dem zugehörigen [Socket](../deploy/systemd/roleplaycity-pictures.socket). Diese Units gehören nach `/etc/systemd/system`. Nach dem Einrichten und Neuladen der Units startet der Dienst seinen Socket mit. Unter Linux hat der Spielserver als `rpcity-play` Zugriff auf `/run/roleplaycity-pictures.sock`. Die vier Bytes des Längenfelds sind in Netzwerkreihenfolge kodiert. Eine Länge von null liefert ausschließlich `ready`. Erlaubt sind höchstens 1536 KiB JPEG pro Übertragung. Ohne lokalen Bot bleibt die Speicherung im Bilderordner verfügbar.

Ein Aufruf von `lindenbote check-pictures` mit der Dienstkonfiguration prüft die Kanalrechte lesend. Der Bot braucht die Rechte, den Kanal zu sehen, Nachrichten zu senden und Dateien anzuhängen. Beim Posten akzeptiert er nur den beim Start ermittelten Textkanal der konfigurierten Community mit passender Kennung und passendem Namen.
