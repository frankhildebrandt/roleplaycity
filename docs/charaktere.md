# Figuren im Spielpaket Lindenholm

![Die zwölf frei editierbaren Vorlagen aus dem Spiel](profile.png)

## Ein eigenes Gesicht

Die [Vorlagen](../games/linden/editor/templates.lua) liefern 16 Startpunkte und dazu die 18 Streetwear-Looks. Lenja, Ole, Malou und Cem zeigen, wie sich unterschiedliche Proportionen kombinieren lassen. Ohne gespeichertes Profil erzeugt [Identity](../games/linden/character/identity.lua) die erste Auswahl aus dem Spielernamen. Dieselbe Schreibweise ergibt auf diesem Spielstand dieselbe Ausgangsfigur, unabhängig vom Serverplatz. Die Funktion reserviert keine Kombinationen. Spieler dürfen dieselben Einstellungen wählen.

Im Reiter **Gesicht** wechselt **Q/E** zwischen den Unterseiten von sechs Bereichen. Der Würfel erzeugt eine neue Auswahl für alle Merkmale dieses Reiters. Die feinen Regler verändert er nur leicht. **F** zeigt die Gesichtszüge vorübergehend ohne Haare, Bart und Brille. Der [Verlauf](../games/linden/editor/history.lua) merkt sich bis zu 40 Schritte pro Entwurf. **Z** nimmt einen Schritt zurück, **Y** wiederholt ihn. Eine Bewegung des Schiebereglers zählt bis zum Loslassen als ein Schritt.

| Bereich | Unterseiten |
| --- | --- |
| Kopf | Umriss, Schädel, Stirn, Wangen und Kinn |
| Augen | Lage mit acht Farben, Öffnung, Lider, Unterlid und Brauen mit fünf Formen |
| Nase | Form, Rücken, Spitze und Flügel |
| Mund | Form, Oberlippe, Unterlippe und Winkel mit Grübchen und Lachfalten |
| Ohren | Größe, Stellung und Form |
| Make-up | Sieben Unterseiten für Lidschatten, Lidstrich, Wimpern und Brauen, Lippen, Teint, Rouge und Gesichtsbemalung, siehe [Make-up](#make-up). Beim Teint stehen auch die fünf Stufen für Sommersprossen |

Die obere Knopfreihe wählt den Bereich, die untere eine der 28 [Unterseiten](../games/linden/editor/face_catalog.lua). Dort stehen 102 Schieberegler. Zwischen zwei ganzen Stufen liegen je 16 Schritte, die Pfeiltasten bewegen den Regler um einen davon. **R** oder ein Rechtsklick stellt den neutralen Wert wieder her. Umrisse und Ohrformen wachsen vom neutralen Gesicht aus nur in eine Richtung. Beim Kinngrübchen und bei den Lachfalten liegt die glatte Haut in der Mitte.

80 der Regler stammen aus den feinen MakeHuman-Zielen in [`visage.py`](../scripts/characters/visage.py). [`face.lua`](../games/linden/character/face.lua) nennt sie in derselben Schreibweise. Was am Kopf getragen wird, braucht dafür keine eigenen Formen. Das [Kopffeld](../native/graphics/head_field.hpp) liest die Verschiebung der Gesichtshaut und bewegt Haare, Bart, Brille, Hut, Maske und Ohrschmuck mit. Öffnet ein Regler die Lider weiter, ergänzt eine eigene Form das Blinzeln, damit sich das Auge noch schließt.

In jeder Reihe ändern sich nur Werte des [Gesichtsreiters](../games/linden/editor/catalog.lua). Grundkörper, Profil, Alter, Hautton, Frisur, Kleidung, Pose und Beleuchtung bleiben pro Reihe gleich.

![Vier Gesichter je Ausgangsfigur](gesichter.png)

### Make-up

Jeder Teil hat eigene Regler und lässt sich einzeln weglassen. Lidschatten, Lidstrich und Wimpern sind deshalb frei mischbar. **Alle anzeigen** öffnet Kacheln, die jede Form am eigenen Gesicht zeigen.

| Unterseite | Auswahl |
| --- | --- |
| Schatten | 15 Farben, 24 Techniken von Halo über Cut Crease bis Smokey Eyes, eine zweite Farbe und vier Finishes von matt bis Glitzer |
| Liner | 31 Formen vom feinen Strich bis zur Perlenreihe in 129 Farben |
| Wimpern | Vier eigene, elf aufgeklebte oder keine, farbige Mascara und acht Arten, die Brauen zu stylen |
| Lippen | 15 Farben in zwölf Aufträgen, darunter Ombré, dunkle Kontur, Gloss und Lack |
| Teint | Sechs Grundierungen, sechs Konturen und sechs Highlighter |
| Rouge | 15 Farben an zehn Stellen |
| Motive | 23 Bemalungen von Strasssteinen bis zum Totenkopf |

Wählt man eine Form ohne Farbe, setzt der Editor eine passende dazu. Eine schon gewählte Farbe bleibt stehen. Der Würfel ändert nur die offene Unterseite.

## Körper und Passform

Unter **Körper → Silhouette** gibt es je neun Stufen für Körperfülle, Bauch, Hüftbreite, Gesäß, Oberschenkel, Oberschenkelabstand, Waden und Oberarme. Der Abstand verändert die Innenkontur der Oberschenkel. Die Mittelstellung erhält die bisherige Form. Für eine sehr füllige Figur wähle zuerst eine kräftige Statur, erhöhe dann die Körperfülle und passe die einzelnen Proportionen an. **R** stellt den angewählten Regler auf die Mitte zurück. **Q** und **E** wechseln den Bereich. Bei breiteren Figuren halten die Arme mehr Abstand zum Rumpf und die Füße setzen weiter auseinander auf. Die Spielfigur braucht an Türen und auf Treppen weiterhin denselben Platz.

Unter **Körper → Proportionen** ändern **Brustkorbumfang** und **Brustvolumen** die Breite des Rumpfs und die Wölbung vorn unabhängig voneinander. Beide Regler haben je 129 Positionen und reichen über die bisherige Maximalgröße hinaus. **Dekolleté** hebt die Kontur in 65 Schritten an. In **Brustdetails** kannst du Höhe und Volumen für die linke und rechte Seite deiner Figur einzeln anpassen. Drehe sie mit der Maus ins Profil, um die Wölbung zu beurteilen. Die Mitte der vier Feinregler lässt beide Seiten gleich. Die Pfeiltasten bewegen jeden Regler um eine Position. Ein Rechtsklick auf den Regler setzt ihn auf den markierten Ausgangswert zurück.

**Falte im Ausschnitt** bestimmt in 65 Stufen, wie deutlich die Falte zwischen den Brüsten ausfällt. Die Mitte entspricht der natürlichen Form. Zu sehen ist sie an Kleidung mit tiefem Ausschnitt, an BHs und an Bikinis. Geschlossener Stoff liegt wie bisher glatt darüber. Das Spiel wechselt die Form beim Umziehen selbst.

Die Form entsteht in C++ beim Anpassen eines Körper- oder Kleidungsstücks. Pro Bild übernimmt das Skelett die Bewegung. Alle Schnitte stehen beiden Körperformen offen. Die Form bleibt beim Wechsel von Oberteil, Uniform und Badeanzug erhalten. Bestehende Figuren behalten ihre bisherigen Maße.

## Kleidung kombinieren

Bei der Erstellung und im Laden öffnet **Stil** die [Anprobe mit 17 Plätzen](schichten.md). Klicke neben der Figur ein Teil an oder öffne mit **F** die Galerie. **Q** und **E** wechseln die Rubrik. Mit **P** kannst du unterwegs eigene Stücke wechseln. Der Server prüft den Besitz und speichert auch die gewählten Farben und Muster. Die neuen Stücke kosten in dieser Fassung kein Spielgeld.

- [Oberteile](oberteile.md), [Jacken](jacken.md) und [Hosen](hosen.md) lassen sich einzeln wählen. Für die Bundhöhe zählt auch, ob eine Jeans, eine klassische Shorts oder eine separate Hose darunter sitzt.
- [Kleider](kleider.md) lassen sich mit offenen Jacken tragen. [Kostüme](kostueme.md) verdecken die übrige Kleidung. [Bademode](bademode.md) findest du bei der Wäsche. Badetop und Badehose kannst du einzeln wählen.
- [Wäsche](waesche.md) und [Strümpfe](struempfe.md) haben eigene Schnitte, [Stofffarben und Muster](stoffe.md). Unter **Beine → Strümpfe** findest du 20 Längen, 16 Abschlüsse, zwei Strumpfhosen und sechs Gewebe. Socken liegen darüber. Ohne Oberbekleidung und in der Tattoo-Anprobe zeigt die stilisierte Figur die gewählten Tätowierungen. Am Unterkörper bleibt immer eine blickdichte Schicht.
- Unter [Schuhe](schuhe.md) wählst du im selben Feld zwischen **Ohne Schuhe**, den drei klassischen Paaren und 30 neuen Modellen. Bei den neuen Modellen kannst du Hauptfarbe und Akzent getrennt einstellen. Für die Nahansicht von Socken und Strümpfen blendet die Vorschau Schuhe und lange Hosen aus. Das gespeicherte Outfit bleibt dabei erhalten.

Zur Schnittführung dienten öffentlich gezeigte Nähmuster für [Rundhals](https://www.seamwork.com/sewing-patterns/pattern-hacks-how-to-create-a-scoop-neck-and-tie), [Wickelbluse](https://patternsandplains.com/products/burda-style-pattern-b6425-womens-feminine-wrap-blouses-6425), [Herzausschnitt](https://couponscouture.fr/products/patron-vogue-1922-a5-haut-femme-double-et-sans-manches?variant=53588588822876) und [Wickelkleid](https://www.burdastyle.de/burda-schnittmuster-damen-wickelkleider-mit-v-ausschnitt-5648-gr-34-44) als Anschauungsmaterial. Die Geometrie und Muster erzeugen die Generatoren des Projekts.

## Vom Entwurf zum Mitspieler

1. Beim ersten Verbinden startet die [Registrierung](../games/linden/editor/register.lua). Wähle einen Rollenspielnamen mit 2 bis 32 Buchstaben und zulässigen Trennzeichen sowie ein Alter von 18 bis 99 Jahren. Auf **Basis** lässt sich das Erscheinungsalter separat einstellen. **Losspielen** legt den Charakter an.
2. **E** im Salon **Küstenschnitt** öffnet die Reiter für Körper, Gesicht, Haare und Kosmetik. Dort lassen sich unter anderem Lippenstift, Lidschatten, Wimpern, Eyeliner und Rouge kombinieren. Der Rollenspielname und das bei der Erstellung angegebene Alter bleiben bestehen.
3. **E** im [Modeladen](insel.md#gebäude-auf-lindenholm) und in der [Zweitfaden-Umkleide](zweitfaden.md) öffnet die Ständer. Dort kaufst du [fertige Markenstücke](kleidung.md). Eigene Entwürfe näht der Schneider **Nadelöhr** im Zweitfaden.
4. Über **P** kannst du überall zwischen eigenen Stücken wechseln. Der Schrank zeigt sie mit Bild, Name und Marke. Hände, Ohren und alle zehn Finger sind unabhängig.
5. Erst die Bestätigung des Entwurfs sendet die Auswahl. Der [Server](../games/linden/character/service.lua) prüft den Standort und den [Kleiderbesitz](../games/linden/closet/init.lua) anhand seiner eigenen Daten. Andere sehen nur bestätigte Änderungen.

Das [Format](../games/linden/character/look.lua) speichert die Auswahl in fester Reihenfolge. Die ersten 68 belegen 29 Zeichen, ab der zwölften Frisur 30. Der Katalog kann auf 138 Frisuren und 70 Bärte wachsen. Jedes spätere Merkmal hat ein eigenes Zeichen an fester Stelle, zuerst die [Körperdetails](../games/linden/character/torso.lua), dann die [Kollektion](../games/linden/character/collection.lua). Die acht Silhouettenwerte stehen auf den Positionen 131 bis 138. Ein neutraler Rest am Ende entfällt. Der [Codec](../games/linden/character/details.lua) reserviert zehn Bit je Kleidungskatalog, also bis zu 1.024 Schnitte je Art, und begrenzt den Grundcode einschließlich Stoffwahl, Körperhaaren, Harness, Passform, Färbung und feiner Gesichtswerte auf 384 Zeichen. Färbungen, Augen-Make-up und die zweite Hälfte der Lippenstifte und Lidschatten stehen dahinter, danach die feinen Gesichtswerte und das übrige Make-up. Figuren ohne diese Merkmale behalten ihren bisherigen Code. Neue Merkmale kommen ans Ende der Liste. Ältere Figuren bleiben dann ohne Umwandlung lesbar.

Im [Zustandsbild](../games/linden/state.lua) stehen drei Zeichen für die übrigen Zustände vor der Auswahl. Ein optionaler Zusatz überträgt unter anderem Haltung, Tätigkeit und Dienstgrad. Client und Server benötigen dieselbe [Protokollversion](../engine/protocol.lua) und denselben Modellkatalog. Hinter den Schnitten folgt für jedes veränderte Stück seine [Ausführung](../games/linden/closet/finish.lua) mit Farben, Materialien und Applikationen.

Der [Zustand](../engine/protocol.lua) einer Figur und die Anfrage zum Anlegen dürfen je 1.024 Zeichen lang werden. Der [Kleidungstest](../tests/separates.lua) prüft die längste Auswahl samt Haltung und Bewegung. Ein [Spielstand](../engine/profiles.lua) darf 2048 Byte belegen.

## Lokale Profile

Über **Tab** erreichst du [Geld und Inventar](wirtschaft.md). Der Server speichert beide Salden, die bisherige Gehaltszeit, deine Gegenstände, Taschen und Schlüssel sowie Hunger, Durst, Rausch und Erholung im selben Profil wie die Figur.

Im [Online-Betrieb](betrieb.md) stellt der Server anhand des stabilen Discord-Pseudonyms den [Spielstand](../games/linden/character/save.lua) wieder her, auch nach einem Gerätewechsel. Er umfasst Name, Alter, Aussehen, Garderobe, angelegte Teile, Sprachreichweite, Blickrichtung, Position, Etage, Sitzplatz, Gehstil, [Tätowierungen](tattoo-studios.md), [Geld und Inventar](wirtschaft.md) und [Dienstkleidung](dienst.md). Wer im Auto oder Bett ausloggt, kehrt zu Fuß zurück. Der [Job](jobs.md) entscheidet beim erneuten Anmelden über das Recht auf die Uniform. Ist der Platz belegt oder nach einem Umbau verschwunden, sucht er eine freie Position. Blockiert eine neue Straßenfassade den letzten Standort, sucht der Server zuerst einen freien Platz vor dem Haus. Telefonnummer, Handyprofil, Kontakte, Nachrichten, Mails und Job liegen in der [Datenbank](betrieb.md#datenbank). Ein laufender Anruf endet mit der Verbindung. Der Spielserver schreibt regelmäßig und bei regulärem Verlassen. Bei einem Absturz können einige Sekunden fehlen.

Bei einer lokalen Runde auf dem Loopback-Interface verwendet der Server den gewählten Anmeldenamen und den Ordner `~/.roleplaycity/linden/local` bzw. `%LOCALAPPDATA%\.roleplaycity\linden\local`. Ein [Client-Entwurf](../games/linden/editor/init.lua) im SDL-Benutzerverzeichnis (v1, v2 oder v3) kann die erste Auswahl vorgeben. Ein bereits angelegter Servercharakter hat Vorrang. Ein eigener LAN-Server braucht für dauerhafte Profile ein separates Verzeichnis in `RPC_PROFILES`. Ohne Verzeichnis behält er bis zu 1.024 Profile bis zum Beenden des Servers im Arbeitsspeicher. Im LAN gelten frei gewählte Anmeldenamen. Das Profilverzeichnis darf nie mit einem öffentlichen Server geteilt werden.

### Zustimmung zu den Regeln

Auf dem öffentlichen Server steht vor der ersten Bewegung eine Seite mit den wichtigsten Regeln: Im Spiel spricht nur die Figur, jeder darf jederzeit streamen, und Nachrichten und E-Mails bleiben gespeichert. Neue Figuren sehen sie vor der Namenswahl, bestehende einmal beim nächsten Start. Bis **Ich bin einverstanden** nimmt der Server weder Bewegung noch Aktionen oder Sprache an. **Beenden** schließt das Spiel.

Die Antwort gehört zum Konto und gilt auch nach einem Neuanfang. Ohne [Datenbank](betrieb.md#datenbank) fragt der Server nach jedem Neustart erneut. Ändern sich die Regeln wesentlich, erhöhe `Consent.version` in [consent.lua](../games/linden/character/consent.lua), dann werden alle noch einmal gefragt. Lokal und im LAN entfällt die Seite.

### Einmaliger Neuanfang

Die Serverleitung kann über die [Discord-Rolle](betrieb.md#anmeldung-und-spielbetrieb) `characterzurücksetzung` einen einmaligen Neuanfang freigeben. **P → N → Neu erstellen** öffnet den Editor. **Figur ersetzen** übernimmt Bargeld, Bankguthaben und bisherige Gehaltszeit. Die neue Figur beginnt mit der Erstausstattung. Kleidung, Gegenstände, Taschen, Schlüssel, Fachinhalt und Standort der bisherigen Figur gehen verloren. Kontakte und Gespräche enden. Ein Abbruch oder ein Schreibfehler lässt die Figur und die Freigabe bestehen. Nach dem Speichern ist auch bei erneuter Rollenzuweisung kein zweiter Neuanfang möglich.

Stirbt eine Figur, folgt ihr eine neue [ohne diese Freigabe und ohne Erbe](charaktertod.md).

## Darstellung und Bewegung

[Wardrobe.fit](../games/linden/character/wardrobe.lua) wählt Körper, Materialien und Formgewichte. [Rig](../native/graphics/rig.cpp) liest das von unserem [Konverter](../assets/characters/README.md) erzeugte glTF-Teilformat. Beide Körper verwenden je 56 Gelenke, darunter einzeln bewegliche Finger, Fußballen, Augen und zwei Gelenke für die Haare. [SkinMesh](../native/graphics/skin_mesh.cpp) passt die Geometrie beim Wechsel einer Auswahl an. Figuren mit gleichen Teilen teilen sich deren Geometrie und Texturen.

[Stature](../games/linden/character/stature.lua) setzt die Größe in Vierzentimeterschritten um. Typ A reicht von 165 bis 197 cm, Typ B von 154 bis 186 cm. Die Skalierung beeinflusst Augenhöhe, Blickrichtung und Schrittlänge. Beim Sitzen bleibt die Sitzfläche auf 47 cm. Die Kollision in der Welt bleibt für alle Figuren gleich. Statur und Muskulatur wirken auf den Körper und die passgenauen Kleidungsstücke. Eine zweite Texturkoordinate trennt die Färbung von Oberteil und Hose.

### Haut und Haare

Der [Hautshader](../shaders/skin.glsl) berechnet Poren und kleine Farbunterschiede auf dem unverformten Modell. So bleiben die Details beim Sprechen an derselben Stelle. Wangen und Ohren erhalten bei Gegenlicht einen wärmeren Ton. Stirn, Nase und Lippen reflektieren Licht unterschiedlich stark. In der Ferne blendet der Shader feine Details aus. Die weicheren Lichtübergänge sind eine Annäherung an die Lichtstreuung in der Haut.

Sommersprossen liegen fest auf Nase und Wangen. Bartstoppeln zeichnet derselbe Shader auf die Haut. Alle anderen [Bärte](#bärte) sind eigene Netze und folgen Kiefer, Mimik und Gesichtsform. Haar- und Bartfarbe lassen sich koppeln oder getrennt einstellen. [`cosmetics.lua`](../games/linden/character/cosmetics.lua) legt für acht Zonen Farbe und Form fest. Der [Kosmetikshader](../shaders/cosmetics.glsl) zeichnet sie auf dieselbe Haut, die [Bemalung](../shaders/face_paint.glsl) steht in einer eigenen Datei. Die Formen sind gerechnet und bleiben deshalb auch ganz nah scharf. Aufgeklebte Wimpern nutzen das Netz der eigenen mit Texturen aus [`lashes.py`](../scripts/characters/lashes.py). Ponys enden über der Brillenfassung, die Bügel verschwinden unter dem Haar. Der Konverter richtet die Gläser für beide Grundkörper an den Augen aus.

Bei schlanken Figuren treten Schlüsselbeine, Halsgrube und die beiden Halsmuskeln hervor. Die Stärke folgt aus Körperfülle und Statur, die Körperfülle zählt doppelt. Ab der Mittelstellung bleibt die Haut glatt. [`Figure.lean`](../games/linden/character/figure.lua) rechnet die Stufe aus, [`bones.glsl`](../shaders/bones.glsl) zeichnet das Relief auf jede freie Haut. Der Figurencode braucht dafür kein eigenes Feld.

Der [Haarshader](../shaders/hair.glsl) richtet den Glanz an der jeweiligen Strähne aus. Jede Frisur und jeder Bart besteht aus einem geschlossenen Netz mit einzelnen Strähnen darüber. Der Client zeichnet zuerst die deckenden Haare und danach die weich auslaufenden Spitzen. Haar im Inneren eines Schnitts und unter anderen Lagen ist dunkler. Beim Drehen und Laufen folgen bewegliche Haarpartien dem Kopf zeitversetzt.

Für offenes langes Haar legt [Wardrobe.collar](../games/linden/character/wardrobe.lua) den Fallwinkel je Outfit und Statur fest. Die beiden Haargelenke reagieren auf Lauftempo und Blickrichtung. Bei neuen Jacken den Winkel in `collarAngles` ergänzen und mit `check3d` die Rückansichten in `build/haarfall.png` prüfen. Bei einzelnen Posen können sich Stoff und Haarspitzen noch überschneiden. Kollisionen einzelner Strähnen werden nicht simuliert.

### Nasse Figuren

Regen durchnässt eine Figur im Freien in 45 Sekunden, wer schwimmt, ist sofort nass. Unter einem Dach oder bei trockenem Wetter dauert das Trocknen drei Minuten. [wetness.lua](../games/linden/character/wetness.lua) führt den Wert je Figur auf jedem Client selbst, es fallen keine Netzwerkdaten an. Wer eine Figur im Regen erst erblickt, sieht sie deshalb gleich nass. Im Auto wird niemand nass. Die Dachprüfung teilt sich der Wert mit dem [Wind im Haar](../games/linden/environment/wind.lua).

[person_wet.glsl](../shaders/person_wet.glsl) macht nassen Stoff dunkler und legt einen Wasserfilm auf Haut, Haare und Schuhe. Schultern und Haare werden zuerst nass. Aus der Nähe stehen Tropfen auf der Haut. In der Anprobe bleibt alles trocken, damit Stofffarben stimmen. Bei sieben Figuren im Bild lag der Unterschied zwischen trocken und nass mit 0,07 ms im Messrauschen (1.600 × 1.000 Pixel, M5 Pro, Metal).

### Animation in Lua

Mit **J** wählst du eine Geste oder den Gehstil **Natürlich**, **Lässig**, **Zielstrebig**, **Elegant**, **Federnd** oder **Wuchtig**. Der Stil ist beim Gehen und beim Warten sichtbar und tritt beim Sprinten zurück. Bei Interaktionen und mit einer Last in der Hand gilt eine ruhigere neutrale Bewegung. Unter **Sitzen** legst du fest, ob deine Figur die [Beine übereinanderschlägt](emotes.md#beine-im-sitzen). Die [Alltagsbewegungen](alltag.md) ergänzen das Greifen, Drehen und Absetzen.

Mit **WASD** gehst du. Halte **Strg** zum Joggen, **Shift** zum Rennen oder **Strg und Shift** zum Sprinten. Wer einen Gegenstand trägt, geht immer im Schritttempo. Beim [Richtungswechsel](gangreferenzen.md#richtungswechsel) bestimmt die Eingabe sofort die Laufrichtung. Blick, Schultern und Becken folgen mit eigenem Tempo. Beschleunigung und Abbremsen beim Gangwechsel berechnet der Server.

Die [Schrittlängen](../games/linden/character/animation/tempo.lua) und die Bodenkontaktzeiten wechseln kontinuierlich zwischen Gehen (1,55 m/s), Joggen (3,25 m/s), Rennen (5,8 m/s) und Sprinten (7,6 m/s). Becken, Rumpf, Schultern und Arme erreichen ihre größte Auslenkung zu eigenen Zeitpunkten des Schritts. Ausschlag und Zeitpunkt richten sich nach gemessenen Menschen. [Quellen, Lizenzen und Auswertung](gangreferenzen.md) sind einzeln aufgeführt. Die Bewegung entsteht direkt aus den Gelenken der eigenen Figuren.

Wer eine Sekunde steht, beginnt zu [warten](../games/linden/character/animation/idle/init.lua). Die Figur verlagert ihr Gewicht, schaut sich um und macht gelegentlich eine kleine Geste. [Sechs Stile](../games/linden/character/animation/idle/styles.lua) legen fest, wie oft und wie weit. Den Zeitpunkt bestimmen die Nummer der Figur und die lokale Uhr, deshalb bewegen sich Nachbarn nicht im Gleichtakt und es fallen keine Netzwerkdaten an. Gehen, Drehen, Geräte, Lasten, Gesten, Sitze, Treppen und Interaktionen beenden das Warten in rund einer Drittelsekunde. [Taillenmaß](../games/linden/character/animation/idle/waist.lua) und Kleidung bestimmen, wo eine Hand am Körper aufliegt. Ein neuer Regler, der die Hüfte verbreitert, gehört in diese Datei. [Quellen, Messwerte und Grenzen](standreferenzen.md) sind einzeln aufgeführt.

Die [Haarbewegung](../games/linden/character/hair_motion.lua) verbindet Kopfwendung, Tempoänderung und Wind mit zwei gedämpften Gelenken. Kurze Schnitte und Hüte bleiben fest. Ein Dach schirmt die Böen ab. Die Bewegung ist lokal und benötigt keine zusätzlichen Netzwerkdaten.

[Motion](../games/linden/character/motion.lua) berechnet jede Pose einmal pro Bild. Die Serverposition bleibt beim Hinsetzen und Aufstehen maßgeblich. Figur und Kamera wechseln in 0,41 Sekunden zwischen den beiden Positionen.

- [Grip](../games/linden/character/grip.lua) blendet Arme, Handgelenke und Finger beider Grundkörper zwischen freier Bewegung, Smartphone, Tablet und Telefonat über. [Das Gerät](../games/linden/devices/prop.lua) folgt dem rechten Handgelenk. Nur die Haltung wird synchronisiert. Die Bildschirme in der 3D-Welt zeigen keine Nachrichten.
- [Gait](../games/linden/character/gait.lua) steuert die Schritte über die zurückgelegte Strecke. Aus Beinlänge und Fußposition berechnet es Hüft- und Kniewinkel. Die Sohle rollt von der Ferse zum Ballen ab.
- [Gesture](../games/linden/character/gesture.lua) steuert den Armschwung, die Handhaltung auf den Oberschenkeln und die Armbewegungen der [Gesten und Tänze](emotes.md). Beim [Tanzen](../games/linden/character/animation/footwork.lua) folgen die Schritte demselben Takt wie die Arme.
- [Expression](../games/linden/character/expression.lua) richtet Augen und Kopf zu sichtbaren Gesprächspartnern aus. Der Mund folgt dem Pegel der eigenen Aufnahme oder empfangener Opus-Daten. Die Bewegung unterscheidet keine einzelnen Sprachlaute.

Der [Vertex-Shader](../shaders/world.vs) kombiniert Skelettbewegung mit vier Gesichtsformen für Blinzeln, Mundöffnung, Lächeln und Brauen. Er passt dabei auch die Oberflächennormalen an. Diese Animationen benötigen keine zusätzlichen Netzwerkdaten.

## Testen

- [Gesicht](../tests/face.lua) prüft, dass jeder feine Regler auf beiden Körpern wirkt und Zwischenstufen den Code unverändert überstehen.
- [Identität](../tests/identity.lua) prüft jedes Feld, die Vorlagen und 1.000 aufeinanderfolgende Spielernamen. Er vergleicht zwölf Gesichtsmerkmale getrennt von Körper, Haar und Kleidung. Der Test misst die Vielfalt der Kombinationen. Ob ein Mensch zwei Figuren wiedererkennt, lässt sich daraus allein nicht ableiten.
- [Editor](../tests/editor.lua) prüft Maus, Tastatur, ungültige Auswahlen, Abbruch, Speicherfehler, Profilwechsel und Fokusverlust.
- [Bewegung](../tests/motion.lua) misst für beide Körper und beide Beine bei vier Geschwindigkeiten je 240 Posen pro Schrittzyklus. Der Test prüft Bodenkontakt, Rutschen und Kniesprünge sowie Blickrichtung, Mimik, Winken, Kamera und das Ausschwingen der Haare. Der [Vergleich mit Messwerten](../tests/animation_human.lua) prüft Größe und Zeitpunkt der Bewegungen beim Gehen und Joggen.
- [Nässe](../tests/wetness.lua) prüft Regen, Nieseln, Dach, Auto und Wasser sowie die Dauer von Durchnässen und Trocknen.
- [Warten](../tests/idle.lua) misst eine Minute lang Bodenkontakt und Rutschen für alle Stile, beide Körper und drei Größen. Geprüft werden auch die Unterschiede zwischen den Stilen und zwischen Nachbarn, der Abstand der Hände für vier Taillenmaße, der Übergang in zwölf andere Tätigkeiten und die ruhige Kamera.
- [Netzwerk](../tests/network.lua) prüft die Änderung im Sitzen und den späteren Beitritt. [Zwei 3D-Clients](../tests/pair.lua) prüfen gemeinsam Entwürfe, Speichern, Mundbewegung beim Sprechen, Stille hinter der geschlossenen Tür, Reichweite und Sitzplätze.
- `check3d` erzeugt unter `build/` die fünf Reiter und Gesichtsbereiche und [Vergleichsansichten](../tests/wardrobe.lua) für Gesichtsformen, Mimik, Frisuren, Kleidung, Schritte und Gesten. In `scheitel.png` lässt sich der Glanz am Mittelscheitel kontrollieren. `gespraech.png` und `gegenueber.png` zeigen das Licht an beiden Sitzplätzen im Café.
- `check3d gait NAME view=side keys=control` filmt eine Figur mit den Bewegungsregeln des Servers und schreibt die Bilder nach `build/gait/`. [Alle Angaben](../tests/gait_graphics.lua) wie Vorlage, Gehstil, Tasten und Blickwinkel stehen am Anfang der Datei.
- `check3d idle` zeigt unter `build/idle/` alle Stile über eine halbe Minute und jede Geste an schlanken, kräftigen und dick gekleideten Figuren aus drei Richtungen.
- `check3d portraits` rendert dieselbe [Namensfolge](../tests/portraits.lua) in zehn Bildern von `Spieler-0001-0100.png` bis `Spieler-0901-1000.png`. Jedes Bild zeigt 100 Porträts zeilenweise von links nach rechts. Die Porträtserie läuft ohne Server. Die Grenze von 128 Spielern prüfen wir getrennt in einer Simulation.

## Frisuren

Im Haarreiter öffnet **F** den [Katalog](../games/linden/character/hair_catalog.lua). Dasselbe bewirkt ein Klick auf die Mitte der Zeile oder auf **Alle anzeigen**. Die 74 Einträge inklusive rasierter Kopf stehen allen Figuren offen. **Q** wechselt die Länge, **E** den Stil. **R** leert die Filter. Navigiere mit den Pfeiltasten und drehe die Vorschau mit **1**, **2**, **3**. **Enter** übernimmt die Auswahl in den Entwurf. Die Änderung wird mit dem Speichern der ganzen Figur wirksam. Im Salon kannst du einen Hut zur Vorschau abnehmen. Im Spiel verstaut er das Haar, beim Ablegen erscheint deine gewählte Frisur wieder.

Die Auswahl reicht von kurzen Fades und Tollen über Stufenbobs und Locken bis zu Cornrows, Flechtkranz und Hochsteckfrisuren. Zur Orientierung dienten die öffentlichen Schnitt- und Stilbeispiele von [DIBO](https://barbershop-dibo.de/haarschnitt-trends-maenner/), [Friseur.com](https://www.friseur.com/frisuren/damen), [Friseur.org](https://www.friseur.org/damenfrisuren/kurzhaarfrisuren/), [Jeniz](https://jenizafrostyleshop.de/galerie/) und [Visavis](https://visavis-friseur.de/damen/hochsteckfrisuren/). Formen und Textur entstehen vollständig im [Generator](../scripts/characters/bake_styles.py). Bei den [Föhnwellen](../scripts/characters/salon/blowout.py) liegen drei Stufen über der langen Länge. Ihre Enden drehen sich vom Gesicht weg, feine Haare am Ansatz verdecken die Kante zur Stirn. Offenes Haar wächst am Scheitel aus der Kopfhaut und liegt auf dem Kopf auf. Der [Test](../tests/hair_rest.lua) lässt am Oberkopf höchstens 13 mm Abstand zu, bei offenen Locken 20 mm. Fotos aus den Katalogen werden weder ausgeliefert noch zur Texturierung benutzt.

Die beweglichen Haarpartien folgen zwei gewichteten Gelenken. Lange offene Haare, Flechtzöpfe und Pferdeschwänze federn bei Richtungswechseln und Bremsen unterschiedlich stark nach. Draußen wirkt der Wind, den auch der Wetterverlauf beeinflusst. Das geschieht lokal auf den Clientfiguren. Unter einem Hut, bei kurzem Haar und bei festgesteckten Knoten bleibt die Form stabil. Die Simulation nähert die Lage am Kragen an, einzelne Strähnen kollidieren nicht miteinander.

`check3d styles` erzeugt 24 Vergleichsbilder aller Schnitte und Bärte mit beiden Grundkörpern. `check3d hair_picker` prüft beide Kataloge im Salon und bei der Erstellung in zwei Fenstergrößen.

### Haare färben

Unter **Haare** steht neben den neun Naturfarben die **Färbung** mit den 128 Farben der [gemeinsamen Palette](../games/linden/palette.lua) in 16 Gruppen. **Verlauf** legt eine zweite Farbe auf die unteren Längen, etwa Schwarz unter Blau. Unter **Bart & Brauen** lassen sich beide ebenfalls frei färben. Ohne eigene Farbe folgt der Bart dem gefärbten Haar, die Brauen behalten die Naturfarbe. Wer danach eine Naturfarbe wählt, wäscht die Färbung heraus. Der Verlauf bleibt. Die Vorlage Hagebutte kombiniert gefärbtes Haar mit dunklen Brauen.

[dyes.lua](../games/linden/character/dyes.lua) bestimmt die vier Farben einer Figur. Für den Verlauf braucht der [Haarshader](../shaders/hair.glsl) die Länge des Schnitts ab dem Scheitel. Trage neue Frisuren, die unter den Nacken reichen, in `Hair.reach` im [Katalog](../games/linden/character/hair_catalog.lua) ein.

### Bärte

Unter **Bart & Brauen** öffnet **F** den [Bartkatalog](../games/linden/character/beard_catalog.lua). Er wird genauso bedient wie der Frisurenkatalog. Zur Wahl stehen rasiert und 31 Bärte in den Stilen Stoppeln, Schnurrbart, Kinnbart, Backenbart und Vollbart, zum Beispiel Zwirbelbart, Kinnriemen, Van Dyck und Rauschebart. Alle Formen stehen beiden Grundkörpern offen.

Zum Anpassen an ein Gesicht folgen die Haarwurzeln Kinn, Kiefer, Wangen, Lippen und Alter. Beim Sprechen bewegt sich der Bart mit. Lange Bärte liegen auf der Brust auf. Eine Maske verdeckt den Bart im Spiel. In der Anprobe wird sie dafür abgenommen.

Neue Frisuren und Bärte kommen ans Ende ihres Katalogs, weil ihre Position gespeichert wird. Die Form dazu entsteht im Generator für [Frisuren](../scripts/characters/salon) oder [Bärte](../scripts/characters/barber). Der [Test](../tests/beards.lua) prüft, ob beide Körper alle Formen mitbringen und jede Bartauswahl erhalten bleibt.

## Körperhaare

Im Haarreiter wechselt **Q/E** zwischen Kopf, Rumpf, Armen, Beinen und Intim. Brust und Bauch, Rücken, Oberarme, Unterarme, Beine, Po und Intimbereich haben je eine Form, eine Länge und eine Farbe. Die [Auswahl](../games/linden/character/body_hair.lua) steht beiden Grundkörpern offen, bei der Erstellung und beim Friseur. Neue Figuren beginnen glatt rasiert. Wer eine Form wählt, sieht sie zuerst in mittlerer Länge.

Zu den Formen gehören natürlicher Wuchs, Teppich, Glückspfad und Pelzhose. Dazu kommen Muster: Herz, Blitz, Pfeil, Ringe und Streifen, stehen gelassen oder ausrasiert, außerdem ein ausrasiertes Sixpack und Engelsflügel. An der Kante eines Musters sind die Haare kürzer, damit es klar bleibt. Sechs Längen reichen von 3,5 Millimetern bis 12 Zentimeter. Neben den Haarfarben gibt es Weiß, Pink, Türkis, Grün, Blau und Orange.

Unter **Intim** stehen auch die beiden Einstellungen für den ganzen Körper. Die Kräuselung reicht von glatt bis kraus. **Abstehen** bestimmt, wie die Haare fallen: natürlich, anliegend, abstehend oder zerzaust. Lange Haare hängen bei den ersten beiden nach unten.

Die Vorschau legt die Oberbekleidung ab, die Unterwäsche bleibt immer an. Intimhaare sind deshalb nur neben und über dem Slip zu sehen, abhängig von seinem Schnitt.

Der Client pflanzt die Haare in [C++](../native/graphics/body_hair.cpp) auf die Haut des fertigen Outfits. Wo Stoff anliegt, wächst nichts. Unter weiter Kleidung bleiben die Haare kurz und schauen höchstens am Bündchen heraus. Strümpfe verdecken sie, Netzstrümpfe lassen sie durch. Der [Haarshader](../shaders/hair.glsl) zeichnet pro Büschel fünf einzelne Haare. Ab sieben Metern genügt ein Drittel der Büschel, zwischen 11 und 14 Metern blenden sie aus. Die Formen stehen in [hair_forms.hpp](../native/graphics/hair_forms.hpp). Neue Formen, Längen und Farben kommen ans Ende ihrer Liste, weil ihre Position gespeichert wird.

`check3d body_hair` erzeugt unter `build/` Vergleichsbilder aller Formen, Längen und Lagen. `check3d body_hair_cost` misst zwölf gleich gekleidete Figuren mit und ohne Haare aus der Nähe. Auf einer Intel HD 630 dauerte ein Bild in 1280 × 800 ohne Haare 113 Millisekunden, mit natürlichem Wuchs am ganzen Körper 161 und mit der größten Länge 271. Das Einpflanzen kostete je Figur einmal pro Outfit etwa 20 Millisekunden, erst sobald sie näher als 14 Meter ist.

Der [Test](../tests/body_hair.lua) prüft das Speicherformat, die Vorschau und ob jede Form in Lua und C++ existiert.
