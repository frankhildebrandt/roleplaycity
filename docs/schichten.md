# Kleidung in Schichten

Im Editor und in der Anprobe findest du die Garderobe unter **Stil**. Mit **I**
öffnest du deine eigenen Sachen. Klicke einen der 17 Plätze neben deiner Figur an.
Ein Plus markiert einen freien Platz. Das Kreuz oder ein Rechtsklick legt das Teil ab.
Mit **F** auf einer Zeile öffnest du dieselbe Galerie. Rechts kannst du erst die
Art und dann den Schnitt wählen.

- Die kleinen Bilder zeigen die Schnitte am eigenen Körper. In der Nahansicht
  blendet die Anprobe verdeckende Kleidung vorübergehend aus. **Ganzkörper**
  zeigt, wie die gewählten Teile zusammen aussehen.
- **Q/E** wechseln Gruppe oder Seite. **Tab** wechselt zwischen den Kategorien
  eines Platzes. Mit den Pfeilen probierst du ein Teil an, mit **R** legst du
  es ab. **Esc** verwirft die Anprobe, **Übernehmen** übernimmt sie in den Entwurf.
- Bestätige den Entwurf im Laden mit **Mitnehmen**, im Inventar mit **Eingabe**.
  **B** wechselt dort zwischen der Garderobe und den Taschen.

Unter **Einteiler → Kleider → Abendmode** stehen die 20 Brautkleider. Alle
lassen sich einfärben. **Kopf → Tierköpfe → Automatisch** kombiniert Bär, Giraffe
und Einhorn wie bisher. **Ohne Tierkopf** lässt die Figur im Anzug ihr Gesicht
zeigen. Du kannst einen vorhandenen Kopf mit einem anderen Anzug oder
Alltagskleidung tragen. Ein früherer Kauf des Anzugs umfasst auch den Kopf.

Unter **Unterteile** wählst du einen Rock anstelle einer Hose. Das Band und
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

## Daten und Prüfung

Alte Auswahlen bleiben lesbar. Die [Zuordnung](../games/linden/character/separates.lua)
teilt bisherige Kombinationen erst beim Umziehen auf. Wer einen Zweiteiler besaß,
behält beide Teile. Das [Inventar](../games/linden/character/ownership.lua) prüft
Einzelkäufe separat. Neue Felder folgen den bisherigen Daten. Neutrale Werte am
Ende entfallen. Die Spielstände verwenden weiter `linden5`.

Die Bibliotheken `separates-male.glb` und `separates-female.glb` entstehen aus
den [lokalen Figurendaten](../assets/characters/README.md). Die Grafiktests
öffnen nur ein verdecktes Fenster und schreiben die Ansichten nach `build/`.

```sh
build/characters/venv/bin/python -B scripts/characters/separates/build.py
build/characters/venv/bin/python -B tests/separates_fit.py
./build/roleplaycity test separates
./build/roleplaycity test outfit_layers
./build/roleplaycity check3d combinations
./build/roleplaycity check3d combinations gallery
./build/roleplaycity check3d combinations foundation
./build/roleplaycity check3d combinations suits
```
