# Kleidung in Schichten

Im Editor findest du die Kleidung unter **Stil**, im Laden in der Anprobe. Mit **I**
öffnest du deine eigenen Sachen. Die 20 Plätze neben deiner Figur sind überall gleich.
Klicke einen Platz an, um rechts seinen Schnitt, die Farbe und das Muster zu sehen.
Ein Plus markiert einen freien Platz und öffnet direkt die Auswahl. Das Kreuz oder ein
Rechtsklick legt alles an diesem Platz ab, zum Beispiel sämtliche Ringe.

- **Q/E** wechseln den Platz. Hat er mehrere Arten, etwa Jacken und Sakkos, wechselst
  du sie rechts oder mit **1** bis **3**. Mit **↑ ↓** wählst du die Zeile und mit
  **← →** die Variante.
- **F** oder ein Klick auf den Namen zeigt alle Teile als Bilder am eigenen Körper.
  Sortiere sie nach **Schnitten**, **Anlässen** oder **Marken**, auch mit **M**.
  Zu Hause siehst du nur, was dir gehört.
- In der Nahansicht blendet die Anprobe verdeckende Kleidung vorübergehend aus.
  **Ganzkörper** zeigt, wie die gewählten Teile zusammen aussehen. **L** wechselt
  die sichtbaren Lagen.
- **Anziehen** behält das Teil im Entwurf, **Zurück** oder **Esc** verwirft die Anprobe.
  **Z/Y** macht Schritte rückgängig oder wiederholt sie, auch zu Hause.
- Erst **Outfit mitnehmen** im Laden oder **Outfit speichern** zu Hause ändert deine Figur.
  Die Zeile darüber nennt neue Teile, die dabei in deinen Schrank kommen.
- Zu Hause legt die **Leertaste** ein Teil ab und wieder an. **B** wechselt zu den Taschen.

Unter **Einteiler → Kleider → Abendmode** stehen die 20 Brautkleider. Alle
lassen sich einfärben. **Kopf → Tierköpfe → Automatisch** kombiniert Bär, Giraffe
und Einhorn wie bisher. **Ohne Tierkopf** lässt die Figur im Anzug ihr Gesicht
zeigen. Du kannst einen vorhandenen Kopf mit einem anderen Anzug oder
Alltagskleidung tragen. Ein früherer Kauf des Anzugs umfasst auch den Kopf.

Unter **Unterteil** wählst du einen Rock anstelle einer Hose. Das Band und
die Schließe eines Gürtels haben eigene Farben. Bei den Armstulpen unter
**Hände** sind Schnitt, Seite und Handabschluss getrennt wählbar. Du kannst
die Hand frei lassen, nur die Finger zeigen oder einen Vollhandschuh tragen.

Die [Farbpalette](stoffe.md) hat 16 Gruppen mit je acht Tönen. Bei klassischen
Teilen verwendet **Automatisch** die bisherige Farbe. Eine Farbe aus der
Palette übersteuert die alte Auswahl, bis du sie wieder zurücksetzt.

## Beispiele

| Platz | Kombination |
| --- | --- |
| Oberteil und Jacke | Eine Schnürkorsage oder ein bedrucktes T-Shirt unter dem offenen Sakko |
| Oberteil und Jacke | Ein V-Ausschnitt-Shirt unter der Steppjacke |
| Wäsche oben und unten | Ein Triangel-Top und ein beliebiger Bikinislip, darüber One-Shoulder-Crop und Sakko |
| Unterhemd | Klassisch, Feinripp, Doppelripp, Racerback, V-Ausschnitt oder Kurzarm zwischen Wäsche und Oberteil |
| Beine | Strümpfe oder eine der beiden Strumpfhosen, darüber Socken und Schuhe |
| Hose und Überziehshorts | Laufleggings, Capri oder Radler mit einer zweiten, separat gefärbten Shorts |

Ein Badeanzug belegt beide Wäscheplätze. Du kannst darüber eine Hose und ein
Oberteil tragen. Beim Ablegen erscheinen die vorher gewählten Teile wieder.
Badekleid, Neopren- und Surfanzug bleiben ganze Kleidungsstücke. Geschlossene
Jacken verdecken das Shirt. Ein blickdichter Unterkörper bleibt immer erhalten.
Dienstuniformen gibt es ausschließlich mit Berechtigung an der Dienstumkleide.

Die [Grundshorts](../scripts/characters/layers.py) haben zwei offene,
nach innen umgelegte Beinsäume. Die separaten Oberschenkel reichen bis
unter den Stoff. Nur der verdeckte Bund ist geschlossen.

## Daten und Prüfung

Alte Auswahlen bleiben lesbar. Die [Zuordnung](../games/linden/character/separates.lua)
teilt bisherige Kombinationen erst beim Umziehen auf. Wer einen Zweiteiler besaß,
behält beide Teile. Das [Inventar](../games/linden/character/ownership.lua) prüft
Einzelkäufe separat. Neue Felder folgen den bisherigen Daten. Neutrale Werte am
Ende entfallen. Die Spielstände verwenden weiter `linden5`.

Die Grundshorts liegen in `layers-{male,female}.glb`, die Kombinationen in
`separates-{male,female}.glb`. Beide Bibliotheken entstehen aus den
[lokalen Figurendaten](../assets/characters/README.md). Die Grafiktests
öffnen nur ein verdecktes Fenster und schreiben die Ansichten nach `build/`.

```sh
build/characters/venv/bin/python -B scripts/characters/layers.py --meshes-only
build/characters/venv/bin/python -B scripts/characters/separates/build.py
build/characters/venv/bin/python -B tests/wardrobe_assets.py
build/characters/venv/bin/python -B tests/separates_fit.py
./build/roleplaycity test separates
./build/roleplaycity test outfit_layers
./build/roleplaycity check3d combinations
./build/roleplaycity check3d combinations gallery
./build/roleplaycity check3d combinations foundation
./build/roleplaycity check3d combinations suits
```
