# Figuren im Spielpaket Lindenholm

![Die zwölf frei editierbaren Vorlagen aus dem Spiel](profile.png)

## Ein eigenes Gesicht

Die [Vorlagen](../games/linden/editor/templates.lua) liefern 12 Startpunkte. Ohne gespeichertes Profil erzeugt [Identity](../games/linden/character/identity.lua) die erste Auswahl aus dem Spielernamen. Dieselbe Schreibweise ergibt auf diesem Spielstand dieselbe Ausgangsfigur, unabhängig vom Serverplatz. Die Funktion reserviert keine Kombinationen. Spieler dürfen dieselben Einstellungen wählen.

Im Reiter **Gesicht** wechselt **Q/E** zwischen fünf Bereichen. Der Würfel ändert alle 25 Werte in diesem Reiter. **F** zeigt die Gesichtszüge vorübergehend ohne Haare, Bart und Brille. Der [Verlauf](../games/linden/editor/history.lua) merkt sich bis zu 40 Schritte pro Entwurf. **Z** nimmt einen Schritt zurück, **Y** wiederholt ihn. Eine Bewegung des Schiebereglers zählt bis zum Loslassen als ein Schritt.

| Bereich | Merkmale |
| --- | --- |
| Form | Kontur, Wangen, Wangenknochen, Kieferwinkel und Kinn |
| Augen | Acht Farben, Größe, Abstand, äußerer Augenwinkel und Lidfalte |
| Nase | Breite, Länge, Tiefe, Rücken und Spitze |
| Mund | Lippenfülle, Mundbreite, Position, Winkel und Kinnlänge |
| Details | Fünf Brauenformen, Höhe, Winkel, Ohrengröße und fünf Stufen für Sommersprossen |

In jeder Reihe ändern sich nur Werte des [Gesichtsreiters](../games/linden/editor/catalog.lua). Grundkörper, Profil, Alter, Hautton, Frisur, Kleidung, Pose und Beleuchtung bleiben pro Reihe gleich.

![Vier Gesichter je Ausgangsfigur](gesichter.png)

## Vom Entwurf zum Mitspieler

1. **K** öffnet den [Lua-Editor](../games/linden/editor/init.lua). Er arbeitet mit einer eigenen Kopie der Auswahl und einem eigenen Avatar. Die Vorschau dreht sich unabhängig von der Figur in der Welt. **Esc** verwirft die Kopie.
2. **Speichern** schreibt die Auswahl in das Benutzerverzeichnis und schickt die Aktion `look:<Auswahl>` zuverlässig an den Server. Bei einem Schreibfehler bleibt die Änderung für die Sitzung aktiv. Bei aktivierten Hinweisen meldet das Telefon den Fehler.
3. [Game.action](../games/linden/init.lua) prüft Länge und Werte und ändert nur den Teilnehmer, von dessen Verbindung die Aktion kam. Ein Wechsel im Sitzen behält den Stuhl bei. Das Paket überträgt die Auswahl in den [Zustandsbildern](../games/linden/state.lua) auch an später hinzukommende Spieler. Bis zur Bestätigung wiederholt der Editor die Aktion frühestens nach 350 ms.

Das [Format](../games/linden/character/look.lua) fasst 40 Werte in 20 ASCII-Zeichen zusammen. Jedes Zeichen enthält zwei Werte. Für die Kombination `(a, b)` mit `m` Wahlmöglichkeiten für den zweiten Wert ist der nullbasierte Index `(a - 1) * m + b - 1`. Das Alphabet umfasst Ziffern, Großbuchstaben, Kleinbuchstaben, Bindestrich und Unterstrich. Der Server verwirft ungenutzte Indizes. Das erste Zeichen enthält Grundkörper und Größe, damit die Blicksteuerung direkt die Augenhöhe des Gegenübers ermitteln kann.

Mit `look:` umfasst die Änderung 25 Zeichen. Geschoss oder Treppenlauf, Sitzstatus, Sprachmodus, Geste, Aussehen und optional die Gerätehaltung belegen zusammen höchstens 32 Zeichen im Spielzustand pro Person. Beide Geräte benötigen Protokollversion 7 und denselben Modellkatalog. Vorlagenname, Verlauf, Vorschauwinkel, Modelle und Dateipfade bleiben auf dem Client.

## Lokale Profile

[storage](../native/storage.cpp) verwendet das SDL-Benutzerverzeichnis. Die Datei heißt `profile-linden-v2-<Name in Hex>.txt`. Beispielsweise ergibt `Frank` den Schlüssel `4672616e6b`. Wenn kein gültiges Profil dieser Version vorliegt, liest der Editor die 16 Ziffern aus der bisherigen v1-Datei und ergänzt neutrale Werte. Beim nächsten Speichern entsteht die v2-Datei. Die v1-Datei bleibt unangetastet.

| System | Üblicher Ordner |
| --- | --- |
| macOS | `~/Library/Application Support/RoleplayCity/` |
| Windows | `%APPDATA%\RoleplayCity\` |

Im lokalen Spiel bestimmt der gewählte Name das Profil. Im [Online-Betrieb](betrieb.md) erhält jedes Discord-Konto eine beständige Spielerkennung. Für diese Kennung legt der Client ebenfalls ein lokales Profil an. Beim Wechsel auf einen anderen Rechner wandert die Figur nicht mit. Die automatisierten Grafiktests verwenden flüchtige Profile.

## Darstellung und Bewegung

[Wardrobe.fit](../games/linden/character/wardrobe.lua) wählt Körper, Materialien und Formgewichte. [Rig](../native/graphics/rig.cpp) liest das von unserem [Konverter](../assets/characters/README.md) erzeugte glTF-Teilformat. Beide Körper verwenden je 56 Gelenke, darunter einzeln bewegliche Finger, Fußballen, Augen und zwei Gelenke für die Haare. [SkinMesh](../native/graphics/skin_mesh.cpp) passt die Geometrie beim Wechsel einer Auswahl an. Figuren mit gleichen Teilen teilen sich deren Geometrie und Texturen.

[Stature](../games/linden/character/stature.lua) setzt die Größe in Vierzentimeterschritten um. Typ A reicht von 165 bis 197 cm, Typ B von 154 bis 186 cm. Die Skalierung beeinflusst Augenhöhe, Blickrichtung und Schrittlänge. Beim Sitzen bleibt die Sitzfläche auf 47 cm. Die Kollision in der Welt bleibt für alle Figuren gleich. Statur und Muskulatur wirken auf den Körper und die passgenauen Kleidungsstücke. Eine zweite Texturkoordinate trennt die Färbung von Oberteil und Hose.

### Haut und Haare

Der [Hautshader](../shaders/skin.glsl) berechnet Poren und kleine Farbunterschiede auf dem unverformten Modell. So bleiben die Details beim Sprechen an derselben Stelle. Wangen und Ohren erhalten bei Gegenlicht einen wärmeren Ton. Stirn, Nase und Lippen reflektieren Licht unterschiedlich stark. In der Ferne blendet der Shader feine Details aus. Die weicheren Lichtübergänge sind eine Annäherung an die Lichtstreuung in der Haut.

Sommersprossen liegen fest auf Nase und Wangen. Der [Bart](../shaders/beard.glsl) folgt dem animierten Kiefer. Haar- und Bartfarbe lassen sich koppeln oder getrennt einstellen. Bei vier Frisuren legt sich der Pony mit Brille zur Schläfe. Der Konverter richtet die Gläser für beide Grundkörper an den Augen aus.

Der [Haarshader](../shaders/hair.glsl) richtet den Glanz an der jeweiligen Strähne aus. Zusätzliche feine Strähnen laufen zu den Spitzen schmal aus. Sie verblassen zwischen zwei und 6,5 Metern und entfallen ab sieben Metern ganz. Beim Drehen und Laufen folgen bewegliche Haarpartien dem Kopf zeitversetzt.

Für offenes langes Haar legt [Wardrobe.collar](../games/linden/character/wardrobe.lua) den Fallwinkel je Outfit und Statur fest. Die beiden Haargelenke reagieren auf Lauftempo und Blickrichtung. Bei neuen Jacken den Winkel in `collarAngles` ergänzen und mit `check3d` die Rückansichten in `build/haarfall.png` prüfen. Bei einzelnen Posen können sich Stoff und Haarspitzen noch überschneiden. Kollisionen einzelner Strähnen werden nicht simuliert.

### Animation in Lua

[Motion](../games/linden/character/motion.lua) berechnet jede Pose einmal pro Bild. Die Serverposition bleibt beim Hinsetzen und Aufstehen maßgeblich. Figur und Kamera wechseln in 0,41 Sekunden zwischen den beiden Positionen.

- [Grip](../games/linden/character/grip.lua) blendet Arme, Handgelenke und Finger beider Grundkörper zwischen freier Bewegung, Smartphone, Tablet und Telefonat über. [Das Gerät](../games/linden/devices/prop.lua) folgt dem rechten Handgelenk. Nur die Haltung wird synchronisiert. Die Bildschirme in der 3D-Welt zeigen keine Nachrichten.
- [Gait](../games/linden/character/gait.lua) steuert die Schritte über die zurückgelegte Strecke. Aus Beinlänge und Fußposition berechnet es Hüft- und Kniewinkel. Die Sohle rollt von der Ferse zum Ballen ab.
- [Gesture](../games/linden/character/gesture.lua) steuert den Armschwung, die Handhaltung auf den Oberschenkeln und die geöffnete Hand beim Winken.
- [Expression](../games/linden/character/expression.lua) richtet Augen und Kopf zu sichtbaren Gesprächspartnern aus. Der Mund folgt dem Pegel der eigenen Aufnahme oder empfangener Opus-Daten. Die Bewegung unterscheidet keine einzelnen Sprachlaute.

Der [Vertex-Shader](../shaders/world.vs) kombiniert Skelettbewegung mit vier Gesichtsformen für Blinzeln, Mundöffnung, Lächeln und Brauen. Er passt dabei auch die Oberflächennormalen an. Diese Animationen benötigen keine zusätzlichen Netzwerkdaten.

## Testen

- [Identität](../tests/identity.lua) prüft jedes Feld, die Vorlagen und 1.000 aufeinanderfolgende Spielernamen. Er vergleicht zwölf Gesichtsmerkmale getrennt von Körper, Haar und Kleidung. Der Test misst die Vielfalt der Kombinationen. Ob ein Mensch zwei Figuren wiedererkennt, lässt sich daraus allein nicht ableiten.
- [Editor](../tests/editor.lua) prüft Maus, Tastatur, ungültige Auswahlen, Abbruch, Speicherfehler, Profilwechsel und Fokusverlust.
- [Bewegung](../tests/motion.lua) misst für beide Körper und beide Beine bei vier Geschwindigkeiten je 240 Posen pro Schrittzyklus. Der Test prüft Bodenkontakt, Rutschen und Kniesprünge sowie Blickrichtung, Mimik, Winken, Kamera und das Ausschwingen der Haare.
- [Netzwerk](../tests/network.lua) prüft die Änderung im Sitzen und den späteren Beitritt. [Zwei 3D-Clients](../tests/pair.lua) prüfen gemeinsam Entwürfe, Speichern, Mundbewegung beim Sprechen, Stille hinter der geschlossenen Tür, Reichweite und Sitzplätze.
- `check3d` erzeugt unter `build/` die fünf Reiter und Gesichtsbereiche und [Vergleichsansichten](../tests/wardrobe.lua) für Gesichtsformen, Mimik, Frisuren, Kleidung, Schritte und Gesten. In `scheitel.png` lässt sich der Glanz am Mittelscheitel kontrollieren. `gespraech.png` und `gegenueber.png` zeigen das Licht an beiden Sitzplätzen im Café.
- `check3d portraits` rendert dieselbe [Namensfolge](../tests/portraits.lua) in zehn Bildern von `Spieler-0001-0100.png` bis `Spieler-0901-1000.png`. Jedes Bild zeigt 100 Porträts zeilenweise von links nach rechts. Die Serverkapazität beträgt weiterhin 16 Spieler.
