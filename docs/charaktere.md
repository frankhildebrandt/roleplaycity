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

[Wardrobe.fit](../games/linden/character/wardrobe.lua) wählt Körper, Materialien und Formgewichte. [Rig](../native/graphics/rig.cpp) liest das von unserem [Konverter](../assets/characters/README.md) erzeugte glTF-Teilformat. Die GLB-Dateien enthalten je ein Skelett mit 20 Gelenken und benannte Teilmodelle. Kopf und Hände werden pro Outfit an Kragen und Ärmeln ergänzt. Das Spiel bietet drei komplette Outfits. Lange Haare und Kleidung können bei einzelnen Posen ineinander greifen. Es gibt keine Stoffsimulation.

Beim Wechsel kombiniert [SkinMesh](../native/graphics/skin_mesh.cpp) die gewählten Formdaten mit dem Grundmodell. Aktive Figuren teilen sich identische Teile und Texturen. [Motion](../games/linden/character/motion.lua) steuert Gelenke, Blinzeln und Mundöffnung. Der [Vertex-Shader](../shaders/world.vs) bewegt pro Bild die Skelettpunkte und die beiden dynamischen Gesichtsformen. Der Mund folgt dem Lautstärkepegel der eigenen Aufnahme oder der empfangenen Opus-Daten. Das ist eine einfache Sprechbewegung ohne Phonemerkennung.

## Testen

- [Editor](../tests/editor.lua) prüft Maus, Tastatur, ungültige Auswahlen, Abbruch, Speicherfehler, Profilwechsel und Fokusverlust.
- [Netzwerk](../tests/network.lua) prüft die Änderung im Sitzen und den späteren Beitritt. [Zwei 3D-Clients](../tests/pair.lua) prüfen gemeinsam Entwürfe, Speichern, Sprachpegel, Reichweite, Türen und Sitzplätze.
- `check3d` erzeugt unter `build/` die vier Reiter und [Vergleichsansichten](../tests/wardrobe.lua) für Gesichtsformen, Mimik, Frisuren, Kleidung und Bewegung.
