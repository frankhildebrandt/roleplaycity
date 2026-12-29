# Inselgram auf Lindenholm

Öffne das [Smartphone oder Tablet](geraete.md) mit **F2** oder **F4** und wähle **Inselgram**.
Beide Geräte zeigen dasselbe Album und denselben Feed.

![Henrik hat ein Selfie am Kai veröffentlicht. Elif hat darauf mit einem Herz und einem Kommentar reagiert.](inselgram.png)

## Ein Foto aufnehmen

1. Öffne **Kamera**. Im Quadrat siehst du den aktuellen Bildausschnitt. Richte ihn mit den
   Pfeiltasten oder mit gedrückter rechter Maustaste aus. Das Mausrad oder die Zoomtaste
   schalten zwischen einfacher, anderthalbfacher und zweifacher Vergrößerung um.
2. **Selfie** dreht die Kamera zu deiner Figur. **Motiv** schaltet zurück.
   Stehst du zu dicht an einer Wand, geh erst einen Schritt zurück.
3. Klicke auf den runden Auslöser oder drücke **Eingabe**. Deine Aufnahme landet im privaten
   **Album**. Unter **Übersicht** findest du die übrigen Bilder. Bei 16 Fotos ist das Album voll.
   Lösche ein Bild, um Platz zu schaffen.

Die Aufnahme zeigt die Spielwelt mit dem Licht und Wetter dieses Augenblicks.
Hilfslinien, Handy und sonstige Bildschirmanzeigen bleiben draußen. Die App hat keinen Zugriff
auf eine Gerätekamera, das Mikrofon oder eine Auswahl eigener Dateien.

## Veröffentlichen und zurückziehen

* Wähle im Album ein Foto und dann **Beitrag erstellen**. Eine Bildunterschrift ist optional.
  Mit **Feed → + Text** kannst du auch ohne Foto schreiben. Für beides stehen 120 Zeichen bereit.
  Erst **Veröffentlichen** teilt den Beitrag mit allen auf diesem Spielserver.
  **Eingabe** im Beitragsentwurf veröffentlicht nichts.
* Mit den Pfeilen blätterst du im Feed. **Alle** bringt dich zum neuesten Eintrag, **Meine** zu
  deinen Beiträgen. Ein Klick auf das Herz setzt oder entfernt dein Like. Die Sprechblase öffnet
  die Kommentare. Tippe bis zu 90 Zeichen und sende mit **Eingabe** oder dem Pfeil. Löschen kannst
  du eigene Kommentare und Beiträge nach Bestätigung.
* **Folgen** abonniert die Person neben dem Beitrag. An der Nummer neben dem Datum erkennst du
  gleichnamige Figuren. Unter **Abos** kannst du Abos beenden oder **Nur Abos anzeigen** wählen.
* **Album → Löschen** entfernt nur die private Aufnahme. Jeder geteilte Beitrag bleibt im Feed.
  **Feed → Meine → Löschen** zieht den jeweiligen Beitrag samt Bild, Likes und Kommentaren zurück.
  Das Original im Album bleibt dabei erhalten.

## Wo die Daten bleiben

Das Album liegt im lokalen Profilordner des Spielclients. Die Zuordnung gilt für dieses Gerät,
diesen Server-Spielstand und diese Figur. Die Originalaufnahmen werden weder auf ein zweites
Gerät synchronisiert noch beim Verbinden verschickt. Bei einem Figurenwechsel erhält die neue
Figur ein eigenes Album und eigene Abos. Ziehe Beiträge der alten Figur vor dem Zurücksetzen
zurück, falls sie aus dem Feed verschwinden sollen.

Der Server bewahrt die letzten 32 Veröffentlichungen auf. Jeder Beitrag hat Platz für 16 Kommentare
und 256 Likes. Pro Figur sind 32 Abos möglich. Mit einem dauerhaften Profilverzeichnis bleiben
Feed, Abos und Zuordnung nach einem Neustart erhalten. Ein temporärer Server startet danach mit
einem neuen Spielstand und einer neuen Albumzuordnung.

Wie der übrige Mehrspielerbetrieb ist Inselgram für ein vertrautes LAN ausgelegt.
Die Trennung privater Alben gilt im Spiel. Wer auf die lokalen Profildateien zugreifen kann,
kann deren Inhalt lesen. Das Zurückziehen entfernt die serverseitige Kopie und verwirft das Bild
bei verbundenen Spielclients. Unabhängig angefertigte Kopien lassen sich nicht zurückholen.

## Technik und Prüfung

Lua setzt den Blickpunkt und löst den Sucher direkt nach der 3D-Szene aus. Metal und Vulkan
kopieren den mittleren Ausschnitt aus dem SDR-Farbbild, OpenGL aus dem Framebuffer.
Der Sucher bleibt auf der GPU. Erst beim Auslösen gelangt das Bild zum Prozessor.
Ein Foto hat 160 × 160 Pixel und immer 12 800 Byte. Je 4 × 4 Pixel teilen sich zwei RGB565-Farben
und 16 Zweibit-Indizes. Es gibt keine frei wählbare Auflösung, Dateipfade oder Metadatenfelder.

Der Server nimmt pro Verbindung höchstens einen Upload gleichzeitig an. Er prüft Kennung,
Reihenfolge, Frist und genaue Länge jedes Teils. Ein unvollständiger Upload erscheint nie im Feed.
Die Bilddaten werden in 34 Teilen zu höchstens 384 Byte hochgeladen und bei Bedarf in 13 Teilen
zu höchstens 1024 Byte abgerufen. Der Feed verteilt zunächst nur Angaben zum Beitrag. Erst für
das beim Öffnen oder Blättern ausgewählte Foto fordert der Client das Bild an. Bei einer neuen
Meldung im offenen Feed kann man es über **Foto laden** abrufen.

Starte die lokalen Tests nach dem Bau von Client und Server im Projektstamm.

```sh
export SDL_AUDIO_DRIVER=dummy
ctest --test-dir build -R '^photo-codec$' --output-on-failure
./build/roleplaycity-server test photos
./build/roleplaycity test photos
./build/roleplaycity check3d viewfinder
./build/roleplaycity check3d photos
```

Die Netzwerktests verwenden zwei lokale ENet-Verbindungen und ein temporäres Archiv.
Die verdeckten Grafiktests prüfen Ausrichtung, Lichtwechsel, Fenstergrößen, Selfies,
Bedienung und Widerruf mit zwei bekleideten erwachsenen Spielfiguren. Sie schreiben
Prüfbilder nach `build/inselgram-<Backend>-*.png` und verwenden ein eigenes Testalbum im Speicher.
