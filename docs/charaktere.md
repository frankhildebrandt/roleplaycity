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

1. Beim ersten Verbinden startet die [Registrierung](../games/linden/editor/register.lua). Wähle einen Rollenspielnamen mit 2 bis 32 Buchstaben und zulässigen Trennzeichen sowie ein Alter von 18 bis 99 Jahren. Auf **Basis** lässt sich das Erscheinungsalter separat einstellen. **Losspielen** legt den Charakter an.
2. **K** im Salon **Küstenschnitt** öffnet die Reiter für Körper, Gesicht, Haare und Kosmetik. Dort lassen sich unter anderem Lippenstift, Lidschatten, Wimpern, Eyeliner und Rouge kombinieren. Der Rollenspielname und das bei der Erstellung angegebene Alter bleiben bestehen.
3. **K** in einem der vier [Modehäuser](insel.md#gebäude-auf-lindenholm) öffnet die Anprobe. **Mitnehmen** ergänzt die Garderobe um die ausgewählten Stücke und Farben. Die Preislagen sind Teil der Ausstattung. Das Spiel hat noch kein Bezahlsystem.
4. Über **I** kannst du überall zwischen eigenen Stücken wechseln. Klicke auf eine Zeile oder drücke die Leertaste, um etwas abzulegen oder erneut anzuziehen. Die Pfeile wechseln Varianten. Die Hände, Ohren und alle zehn Finger sind unabhängig. Ein blickdichter Grundschutz bleibt immer erhalten.
5. Die Vorschau arbeitet auf einer Kopie. **Übernehmen** oder **Eingabe** sendet die Auswahl. Der [Server](../games/linden/character/service.lua) prüft den Standort und den [Kleiderbesitz](../games/linden/character/ownership.lua) anhand seiner eigenen Daten. Andere sehen nur übernommene Änderungen.

Das [Format](../games/linden/character/look.lua) fasst 68 Werte in 29 oder 30 Zeichen zusammen. Für die bisherigen Haar-IDs 1–11 bleibt die Kodierung bytegleich. Die neuen Schnitte verwenden einen freien Marker im Haarfeld und ein zusätzliches Zeichen. Ungenutzte Kombinationen werden verworfen. Die Aktion `ch:` mit Auswahl passt in 33 Byte. Im [Zustandsbild](../games/linden/state.lua) stehen stattdessen drei Zeichen für die übrigen Zustände vor der Auswahl. Ein optionaler Zusatz überträgt Haltung, Tätigkeit und Dienstgrad. Beide Seiten benötigen Protokollversion 9 und denselben Modellkatalog.

## Lokale Profile

Im [Online-Betrieb](betrieb.md) stellt der Server anhand des stabilen Discord-Pseudonyms den [Spielstand](../games/linden/character/save.lua) wieder her, auch nach einem Gerätewechsel. Er umfasst Name, Alter, Aussehen, Garderobe, angelegte Teile, Sprachreichweite, Blickrichtung, Position, Etage, Sitzplatz, Gehstil, [Tätowierungen](tattoo-studios.md) und [Dienstkleidung](dienst.md). Wer im Auto oder Bett ausloggt, kehrt zu Fuß zurück. Die Fraktionsliste auf dem Spielserver entscheidet beim erneuten Anmelden über das Recht auf die Uniform. Ist der Platz belegt oder nach einem Umbau verschwunden, sucht er eine freie Position. Telefonnummern, Kontakte und Gespräche gelten für die Sitzung. Der Spielserver schreibt regelmäßig und bei regulärem Verlassen. Bei einem Absturz können einige Sekunden fehlen.

Bei einer lokalen Runde auf dem Loopback-Interface verwendet der Server den gewählten Anmeldenamen und den Ordner `~/.roleplaycity/linden/local` bzw. `%LOCALAPPDATA%\.roleplaycity\linden\local`. Ein [Client-Entwurf](../games/linden/editor/init.lua) im SDL-Benutzerverzeichnis (v1, v2 oder v3) kann die erste Auswahl vorgeben. Ein bereits angelegter Servercharakter hat Vorrang. Ein eigener LAN-Server braucht für dauerhafte Profile ein separates Verzeichnis in `RPC_PROFILES`. Dort gelten frei gewählte Anmeldenamen. Dieses Verzeichnis darf nie mit einem öffentlichen Server geteilt werden.

### Einmaliger Neuanfang

Die Serverleitung kann über die [Discord-Rolle](betrieb.md#anmeldung-und-spielbetrieb) `characterzurücksetzung` einen einmaligen Neuanfang freigeben. **I → N → Neu erstellen** öffnet den Editor. **Figur ersetzen** ersetzt das gesamte bisherige Profil inklusive Besitz und Standort und beendet die bisherigen Kontakte und Gespräche. Ein Abbruch oder ein Schreibfehler lässt die Figur und die Freigabe bestehen. Nach dem Speichern ist auch bei erneuter Rollenzuweisung kein zweiter Neuanfang möglich. Ein allgemeines Inventar und Geld existieren in diesem Spielstand noch nicht.

## Darstellung und Bewegung

[Wardrobe.fit](../games/linden/character/wardrobe.lua) wählt Körper, Materialien und Formgewichte. [Rig](../native/graphics/rig.cpp) liest das von unserem [Konverter](../assets/characters/README.md) erzeugte glTF-Teilformat. Beide Körper verwenden je 56 Gelenke, darunter einzeln bewegliche Finger, Fußballen, Augen und zwei Gelenke für die Haare. [SkinMesh](../native/graphics/skin_mesh.cpp) passt die Geometrie beim Wechsel einer Auswahl an. Figuren mit gleichen Teilen teilen sich deren Geometrie und Texturen.

[Stature](../games/linden/character/stature.lua) setzt die Größe in Vierzentimeterschritten um. Typ A reicht von 165 bis 197 cm, Typ B von 154 bis 186 cm. Die Skalierung beeinflusst Augenhöhe, Blickrichtung und Schrittlänge. Beim Sitzen bleibt die Sitzfläche auf 47 cm. Die Kollision in der Welt bleibt für alle Figuren gleich. Statur und Muskulatur wirken auf den Körper und die passgenauen Kleidungsstücke. Eine zweite Texturkoordinate trennt die Färbung von Oberteil und Hose.

### Haut und Haare

Der [Hautshader](../shaders/skin.glsl) berechnet Poren und kleine Farbunterschiede auf dem unverformten Modell. So bleiben die Details beim Sprechen an derselben Stelle. Wangen und Ohren erhalten bei Gegenlicht einen wärmeren Ton. Stirn, Nase und Lippen reflektieren Licht unterschiedlich stark. In der Ferne blendet der Shader feine Details aus. Die weicheren Lichtübergänge sind eine Annäherung an die Lichtstreuung in der Haut.

Sommersprossen liegen fest auf Nase und Wangen. Der [Bart](../shaders/beard.glsl) folgt dem animierten Kiefer. Haar- und Bartfarbe lassen sich koppeln oder getrennt einstellen. Bei vier Frisuren legt sich der Pony mit Brille zur Schläfe. Der Konverter richtet die Gläser für beide Grundkörper an den Augen aus.

Der [Haarshader](../shaders/hair.glsl) richtet den Glanz an der jeweiligen Strähne aus. Zusätzliche feine Strähnen laufen zu den Spitzen schmal aus. Sie verblassen zwischen zwei und 6,5 Metern und entfallen ab sieben Metern ganz. Beim Drehen und Laufen folgen bewegliche Haarpartien dem Kopf zeitversetzt.

Für offenes langes Haar legt [Wardrobe.collar](../games/linden/character/wardrobe.lua) den Fallwinkel je Outfit und Statur fest. Die beiden Haargelenke reagieren auf Lauftempo und Blickrichtung. Bei neuen Jacken den Winkel in `collarAngles` ergänzen und mit `check3d` die Rückansichten in `build/haarfall.png` prüfen. Bei einzelnen Posen können sich Stoff und Haarspitzen noch überschneiden. Kollisionen einzelner Strähnen werden nicht simuliert.

### Animation in Lua

Mit **J** wählst du eine Geste oder den Gehstil **Natürlich**, **Lässig**, **Zielstrebig**, **Elegant**, **Federnd** oder **Wuchtig**. Der Stil ist besonders beim Gehen sichtbar und tritt beim Sprinten zurück. Bei Interaktionen und mit einer Last in der Hand gilt eine ruhigere neutrale Bewegung. Die [Alltagsbewegungen](alltag.md) ergänzen das Greifen, Drehen und Absetzen.

Die [Schrittlängen](../games/linden/character/animation/tempo.lua) und die Bodenkontaktzeiten wechseln kontinuierlich zwischen Gehen (1,55 m/s), Joggen (3,25 m/s), Rennen (5,8 m/s) und Sprinten (7,6 m/s). Becken, Rumpf, Schultern und Arme erreichen ihre größte Auslenkung zu eigenen Zeitpunkten des Schritts. Ausschlag und Zeitpunkt richten sich nach gemessenen Menschen. [Quellen, Lizenzen und Auswertung](gangreferenzen.md) sind einzeln aufgeführt. Die Bewegung entsteht direkt aus den Gelenken der eigenen Figuren.

Die [Haarbewegung](../games/linden/character/hair_motion.lua) verbindet Kopfwendung, Tempoänderung und Wind mit zwei gedämpften Gelenken. Kurze Schnitte und Hüte bleiben fest. Ein Dach schirmt die Böen ab. Die Bewegung ist lokal und benötigt keine zusätzlichen Netzwerkdaten.

[Motion](../games/linden/character/motion.lua) berechnet jede Pose einmal pro Bild. Die Serverposition bleibt beim Hinsetzen und Aufstehen maßgeblich. Figur und Kamera wechseln in 0,41 Sekunden zwischen den beiden Positionen.

- [Grip](../games/linden/character/grip.lua) blendet Arme, Handgelenke und Finger beider Grundkörper zwischen freier Bewegung, Smartphone, Tablet und Telefonat über. [Das Gerät](../games/linden/devices/prop.lua) folgt dem rechten Handgelenk. Nur die Haltung wird synchronisiert. Die Bildschirme in der 3D-Welt zeigen keine Nachrichten.
- [Gait](../games/linden/character/gait.lua) steuert die Schritte über die zurückgelegte Strecke. Aus Beinlänge und Fußposition berechnet es Hüft- und Kniewinkel. Die Sohle rollt von der Ferse zum Ballen ab.
- [Gesture](../games/linden/character/gesture.lua) steuert den Armschwung, die Handhaltung auf den Oberschenkeln und die geöffnete Hand beim Winken.
- [Expression](../games/linden/character/expression.lua) richtet Augen und Kopf zu sichtbaren Gesprächspartnern aus. Der Mund folgt dem Pegel der eigenen Aufnahme oder empfangener Opus-Daten. Die Bewegung unterscheidet keine einzelnen Sprachlaute.

Der [Vertex-Shader](../shaders/world.vs) kombiniert Skelettbewegung mit vier Gesichtsformen für Blinzeln, Mundöffnung, Lächeln und Brauen. Er passt dabei auch die Oberflächennormalen an. Diese Animationen benötigen keine zusätzlichen Netzwerkdaten.

## Testen

- [Identität](../tests/identity.lua) prüft jedes Feld, die Vorlagen und 1.000 aufeinanderfolgende Spielernamen. Er vergleicht zwölf Gesichtsmerkmale getrennt von Körper, Haar und Kleidung. Der Test misst die Vielfalt der Kombinationen. Ob ein Mensch zwei Figuren wiedererkennt, lässt sich daraus allein nicht ableiten.
- [Editor](../tests/editor.lua) prüft Maus, Tastatur, ungültige Auswahlen, Abbruch, Speicherfehler, Profilwechsel und Fokusverlust.
- [Bewegung](../tests/motion.lua) misst für beide Körper und beide Beine bei vier Geschwindigkeiten je 240 Posen pro Schrittzyklus. Der Test prüft Bodenkontakt, Rutschen und Kniesprünge sowie Blickrichtung, Mimik, Winken, Kamera und das Ausschwingen der Haare. Der [Vergleich mit Messwerten](../tests/animation_human.lua) prüft Größe und Zeitpunkt der Bewegungen beim Gehen und Joggen.
- [Netzwerk](../tests/network.lua) prüft die Änderung im Sitzen und den späteren Beitritt. [Zwei 3D-Clients](../tests/pair.lua) prüfen gemeinsam Entwürfe, Speichern, Mundbewegung beim Sprechen, Stille hinter der geschlossenen Tür, Reichweite und Sitzplätze.
- `check3d` erzeugt unter `build/` die fünf Reiter und Gesichtsbereiche und [Vergleichsansichten](../tests/wardrobe.lua) für Gesichtsformen, Mimik, Frisuren, Kleidung, Schritte und Gesten. In `scheitel.png` lässt sich der Glanz am Mittelscheitel kontrollieren. `gespraech.png` und `gegenueber.png` zeigen das Licht an beiden Sitzplätzen im Café.
- `check3d gait NAME view=side keys=control` filmt eine Figur mit den Bewegungsregeln des Servers und schreibt die Bilder nach `build/gait/`. [Alle Angaben](../tests/gait_graphics.lua) wie Vorlage, Gehstil, Tasten und Blickwinkel stehen am Anfang der Datei.
- `check3d portraits` rendert dieselbe [Namensfolge](../tests/portraits.lua) in zehn Bildern von `Spieler-0001-0100.png` bis `Spieler-0901-1000.png`. Jedes Bild zeigt 100 Porträts zeilenweise von links nach rechts. Die Serverkapazität beträgt weiterhin 16 Spieler.

## Frisuren

Im Haarreiter öffnet **F** den [Katalog](../games/linden/character/hair_catalog.lua). Die 71 Einträge inklusive rasierter Kopf stehen allen Figuren offen. **Q** wechselt die Länge, **E** den Stil. **R** leert die Filter. Navigiere mit den Pfeiltasten und drehe die Vorschau mit **1**, **2**, **3**. **Enter** übernimmt die Auswahl in den Entwurf. Die Änderung wird mit dem Speichern der ganzen Figur wirksam. Im Salon kannst du einen Hut zur Vorschau abnehmen. Im Spiel verstaut er das Haar, beim Ablegen erscheint deine gewählte Frisur wieder.

Die Neuzugänge reichen von kurzen Fades und Tollen über Stufenbobs und Locken bis zu Cornrows, Flechtkranz und Hochsteckfrisuren. Zur Orientierung dienten die öffentlichen Schnitt- und Stilbeispiele von [DIBO](https://barbershop-dibo.de/haarschnitt-trends-maenner/), [Friseur.com](https://www.friseur.com/frisuren/damen), [Friseur.org](https://www.friseur.org/damenfrisuren/kurzhaarfrisuren/), [Jeniz](https://jenizafrostyleshop.de/galerie/) und [Visavis](https://visavis-friseur.de/damen/hochsteckfrisuren/). Formen und Textur entstehen vollständig im [Generator](../scripts/characters/bake_styles.py). Fotos aus den Katalogen werden weder ausgeliefert noch zur Texturierung benutzt.

Die beweglichen Haarpartien folgen zwei gewichteten Gelenken. Lange offene Haare, Flechtzöpfe und Pferdeschwänze federn bei Richtungswechseln und Bremsen unterschiedlich stark nach. Draußen wirkt der Wind, den auch der Wetterverlauf beeinflusst. Das geschieht lokal auf den Clientfiguren. Unter einem Hut, bei kurzem Haar und bei festgesteckten Knoten bleibt die Form stabil. Die Simulation nähert die Lage am Kragen an, einzelne Strähnen kollidieren nicht miteinander.

`check3d styles` erzeugt zwölf Vergleichsbilder der neuen Schnitte mit beiden Grundkörpern. `check3d hair_picker` prüft die Anprobe im Salon und bei der Erstellung in zwei Fenstergrößen.
