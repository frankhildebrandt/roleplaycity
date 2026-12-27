# Figuren im Spielpaket Lindenkai

![Sechs Varianten aus derselben Spielvorschau](profile.png)

## Vom Entwurf zum Mitspieler

1. **K** öffnet den [Lua-Editor](../games/linden/editor/init.lua). Er arbeitet mit einer eigenen Kopie der Auswahl und einem eigenen Avatar. Die Vorschau dreht sich unabhängig von der Figur in der Welt. **Esc** verwirft die Kopie.
2. **Speichern** schreibt die Auswahl in das Benutzerverzeichnis und schickt die Aktion `look:<Auswahl>` zuverlässig an den Server. Bei einem Schreibfehler bleibt die Änderung für die Sitzung aktiv. Das HUD meldet den Fehler.
3. [Game.action](../games/linden/init.lua) prüft Länge und Werte und ändert nur den Teilnehmer, von dessen Verbindung die Aktion kam. Ein Wechsel im Sitzen behält den Stuhl bei. Das Paket überträgt die Auswahl in den [Zustandsbildern](../games/linden/state.lua) auch an später hinzukommende Spieler. Bis zur Bestätigung wiederholt der Editor die Aktion frühestens nach 350 ms.

Das [Format](../games/linden/character/look.lua) besteht aus 16 ASCII-Ziffern. In Reihenfolge sind das Körper, Gesichtsprofil, Hautton, Augenfarbe, Frisur, Haarfarbe, Kleidung, Stofffarbe, Kontur, Wangen, Nase, Lippen, Kinn, Alter, Bart und Brille. Jede Ziffer beginnt bei 1. Die fünf Gesichtsregler sind bei 5 neutral. Die Clients nutzen denselben lokalen Katalog. Es werden weder Modelle noch Dateipfade über das Netz übertragen.

## Lokale Profile

[storage](../native/storage.cpp) verwendet das SDL-Benutzerverzeichnis. Die Datei heißt `profile-linden-v1-<Name in Hex>.txt`. Beispielsweise ergibt `Frank` den Schlüssel `4672616e6b`. Derselbe Spielername lädt das Profil unabhängig vom Platz auf dem Server. Fehlende oder beschädigte Dateien führen zur Standardfigur. Bei Änderungen des Formats müssen Profil- und Protokollversion berücksichtigt werden.

| System | Üblicher Ordner |
| --- | --- |
| macOS | `~/Library/Application Support/RoleplayCity/` |
| Windows | `%APPDATA%\RoleplayCity\` |

Es gibt keine Konten. Wer sich unter einem anderen Namen oder auf einem anderen Gerät verbindet, erhält ein separates lokales Profil. Die automatisierten Grafiktests verwenden flüchtige Profile.

## Darstellung und Bewegung

[Wardrobe.fit](../games/linden/character/wardrobe.lua) wählt Körper, Materialien und Formgewichte. [Rig](../native/graphics/rig.cpp) liest das von unserem [Konverter](../assets/characters/README.md) erzeugte glTF-Teilformat. Beide Körper verwenden je 56 Gelenke, darunter einzeln bewegliche Finger, Fußballen, Augen und zwei Gelenke für die Haare. [SkinMesh](../native/graphics/skin_mesh.cpp) passt die Geometrie beim Wechsel einer Auswahl an. Figuren mit gleichen Teilen teilen sich deren Geometrie und Texturen.

### Haut und Haare

Der [Hautshader](../shaders/skin.glsl) berechnet Poren und kleine Farbunterschiede auf dem unverformten Modell. So bleiben die Details beim Sprechen an derselben Stelle. Wangen und Ohren erhalten bei Gegenlicht einen wärmeren Ton. Stirn, Nase und Lippen reflektieren Licht unterschiedlich stark. In der Ferne blendet der Shader feine Details aus. Die weicheren Lichtübergänge sind eine Annäherung an die Lichtstreuung in der Haut.

Der [Haarshader](../shaders/hair.glsl) richtet den Glanz an der jeweiligen Strähne aus. Zusätzliche feine Strähnen laufen zu den Spitzen schmal aus. Sie verblassen zwischen zwei und 6,5 Metern und entfallen ab sieben Metern ganz. Beim Drehen und Laufen folgen bewegliche Haarpartien dem Kopf zeitversetzt. Lange Haare können in einzelnen Posen durch Kleidung fallen. Es gibt keine Kollision zwischen einzelnen Strähnen und Stoff.

### Animation in Lua

[Motion](../games/linden/character/motion.lua) berechnet jede Pose einmal pro Bild. Die Serverposition bleibt beim Hinsetzen und Aufstehen maßgeblich. Figur, Namensschild und Kamera wechseln in 0,41 Sekunden zwischen den beiden Positionen.

- [Gait](../games/linden/character/gait.lua) steuert die Schritte über die zurückgelegte Strecke. Aus Beinlänge und Fußposition berechnet es Hüft- und Kniewinkel. Die Sohle rollt von der Ferse zum Ballen ab.
- [Gesture](../games/linden/character/gesture.lua) steuert den Armschwung, die Handhaltung auf den Oberschenkeln und die geöffnete Hand beim Winken.
- [Expression](../games/linden/character/expression.lua) richtet Augen und Kopf zu sichtbaren Gesprächspartnern aus. Der Mund folgt dem Pegel der eigenen Aufnahme oder empfangener Opus-Daten. Die Bewegung unterscheidet keine einzelnen Sprachlaute.

Der [Vertex-Shader](../shaders/world.vs) kombiniert Skelettbewegung mit vier Gesichtsformen für Blinzeln, Mundöffnung, Lächeln und Brauen. Er passt dabei auch die Oberflächennormalen an. Diese Animationen benötigen keine zusätzlichen Netzwerkdaten.

## Testen

- [Editor](../tests/editor.lua) prüft Maus, Tastatur, ungültige Auswahlen, Abbruch, Speicherfehler, Profilwechsel und Fokusverlust.
- [Bewegung](../tests/motion.lua) misst für beide Körper und beide Beine bei vier Geschwindigkeiten je 240 Posen pro Schrittzyklus. Der Test prüft Bodenkontakt, Rutschen und Kniesprünge sowie Blickrichtung, Mimik, Winken, Kamera und das Ausschwingen der Haare.
- [Netzwerk](../tests/network.lua) prüft die Änderung im Sitzen und den späteren Beitritt. [Zwei 3D-Clients](../tests/pair.lua) prüfen gemeinsam Entwürfe, Speichern, Mundbewegung beim Sprechen, Stille hinter der geschlossenen Tür, Reichweite und Sitzplätze.
- `check3d` erzeugt unter `build/` die vier Reiter und [Vergleichsansichten](../tests/wardrobe.lua) für Gesichtsformen, Mimik, Frisuren, Kleidung, Schritte und Gesten. In `scheitel.png` lässt sich der Glanz am Mittelscheitel kontrollieren. `gespraech.png` und `gegenueber.png` zeigen das Licht an beiden Sitzplätzen im Café.
