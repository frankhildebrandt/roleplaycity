# Kleidung kaufen und schneidern lassen

Name, Marke, Farben, Muster, Stoff, Blickdichte und Futter gehören fest zum
gekauften Stück. Du entscheidest weiterhin selbst, ob du die Jacke offen
oder geschlossen trägst oder die Ärmel hochkrempelst.

## Einkaufen

**K** öffnet im Laden die Ständer. Wähle neben deiner Figur einen Platz und klicke
ein Teil an, um es anzuprobieren. An der Kasse siehst du Preis, Kontostand und
Bargeld. **Eingabe** bezahlt den ganzen Korb auf einmal.

| Laden | Stil | Preislage |
| --- | --- | --- |
| Zweitfaden | Klassiker und Poolmode aus zweiter Hand | sehr günstig |
| Fundstück | Laut, mit Leder, Nieten und Bandshirts | günstig |
| Wind und Wetter | Draußen, Werft und Strand | mittel |
| Saum & Seide | Hemden, Anzughosen und Abendkleider | gehoben |
| Atelier Havn | Korsagen, Roben und Brautmode | teuer |

Auf Klint gibt es eigene Marken. Mehrere teilen sich einen Laden, jede hat ihre
eigene Preislage.

| Laden | Marken |
| --- | --- |
| Cutler & Pike, Gilt Terrace | Cutler & Pike (Business) |
| Cutler & Pike, Flughafen Ironhook Field | Mercer Marine (Sommer), Plainfare (Alltag) |
| Stoopline, Slate Row | Stoopline (Street), Strobelle (Club), Penny Loom (Retro) |
| Offgrain, Spindle Yard | Offgrain (Avantgarde), Ironhook Athletic (Sport), Kilnhand (Arbeit) |
| Corvane, 25 Chain Street | Wäsche, Bodys und Nachtmode |
| Seradine, 27 Chain Street | Seradine (Abend), Kreidehaus, Sielmond |
| Pechdraht, 3 Civic Avenue | Jacken und Masken mit Leder und Nieten, dazu Stiefel |
| Klangbeton, 35 Civic Avenue | Sneaker, Jacken und Masken für den Club |

**G** zeigt in Klinter Läden mit Set-Angebot fertige **Sets**. Ein Set kostet rund ein Zehntel
weniger als seine Teile. Was du davon schon besitzt, wird nicht berechnet. Danach
liegen die Teile einzeln in deinem Schrank.

Einige Stücke hängen nur zu ihrer Jahreszeit am Ständer. Gekaufte Teile bleiben
auch danach in deinem Schrank.

## Beim Schneider

Im Nähzimmer hinter dem Zweitfaden arbeitet **Nadelöhr**, auf Klint schneidert
**Thimble & Tweed** in 29 Civic Avenue zu denselben Preisen. **K** öffnet das
Zeichenbrett. Dort entsteht immer ein neues Stück. Vorhandene Kleidung ändert der
Schneider nicht.

- Ein Schnitt hat bis zu vier Bereiche: Stoff, Besatz, Akzent und Beschläge.
  Jeder bekommt eine Farbe und ein Material, der Stoff zusätzlich ein Muster.
  Das Zeichenbrett zeigt nur Bereiche, die der Schnitt wirklich hat.
- An Brust links, Brust rechts, Vorderkante und Rücken nimmt der Schneider die
  ursprüngliche Applikation ab oder näht eine andere auf. Links und rechts sind
  aus Sicht der Person gemeint, die das Teil trägt. Taschen, Knöpfe und
  Reißverschlüsse gehören zum Schnitt.
- **X** wechselt zwischen Bereichen und Plätzen, **F** zeigt alle Möglichkeiten.
- Zum Schluss bekommt das Stück einen Namen. Der Vorschlag lässt sich ändern.

Für Corvane berechnet Nadelöhr den dreifachen Ladenpreis des jeweiligen
Stücks. Für alle anderen Schnitte gilt der dreifache Grundpreis der Kategorie.
Für jeden geänderten Bereich kommen einmal 15 € dazu. Änderst du im selben
Bereich Stoff, Blickdichte und Futter, bleibt es bei 15 €. Jede Applikation
kostet weitere 15 €. Ein Corvane-Stück für 29 € kostet beim Schneider 87 €
und mit den drei Änderungen am Hauptstoff insgesamt 102 €.

## Kleiderschrank

**I** öffnet überall deinen Kleiderschrank. Er zeigt Bild, Name und Marke der
Stücke, die dir gehören. Neue Figuren suchen sich zu Beginn eine schlichte
Ausstattung von **Grundton** aus.

Bei einem angelegten BH wechselst du unter **Wäsche oben** durch Klicks auf
**Halt** und **Form** die Passform. Bei einer Korsage wählst du unter
**Oberteil** die **Schnürung**. Diese Einstellungen sind kostenlos. Stoff,
Blickdichte und Futter bleiben am gekauften Stück.

Bei älteren Spielständen bleibt das zuletzt getragene Outfit unverändert und
liegt als einzelne Stücke im Schrank. Unter Dienstkleidung zählt das private
Outfit. Der übrige frühere Kleidungsbesitz entfällt. Aussehen, Geld und Taschen
bleiben erhalten.

## Für Entwickler

Ein [Stück](../games/linden/closet/piece.lua) besteht aus Inhalt, Hersteller und
Namen. Der Inhalt führt Schnitt, Farben und eine
[Ausführung](../games/linden/closet/finish.lua) mit Bereichen und Plätzen. Der
[Schrank](../games/linden/closet/init.lua) speichert die Stücke einer Figur. Der
Server prüft beim [Kauf](../games/linden/closet/purchase.lua) und beim
[Auftrag](../games/linden/closet/commission.lua) Ort, Preis, Saison, Kombination,
Namen und Kontostand. Jeder Vorgang nennt den erwarteten Kontostand der letzten
Buchung. Eine doppelt gesendete Anfrage läuft deshalb ins Leere.

| Aufgabe | Datei |
| --- | --- |
| Läden, Marken und Stil | [houses.lua](../games/linden/closet/catalog/houses.lua) |
| Inselschnitte der Läden in Lindenholm | [island.lua](../games/linden/closet/catalog/island.lua) |
| Sets | [sets.lua](../games/linden/closet/catalog/sets.lua) |
| Saisonware | [seasonal.lua](../games/linden/closet/catalog/seasonal.lua) |
| Preise | [prices.lua](../games/linden/closet/catalog/prices.lua) |
| Hersteller | [makers.lua](../games/linden/closet/makers.lua) |
| Materialien | [cloths.lua](../games/linden/character/cloths.lua) |
| Motive und ihre Zeichnungen | [motifs.lua](../games/linden/closet/motifs.lua), [motifs](../games/linden/character/motifs) |
| Ursprüngliche Applikationen der Schnitte | [ornaments.lua](../games/linden/closet/ornaments.lua) |

Nummern von Schnitten, Materialien, Motiven, Läden und Herstellerschlüsseln stehen
in Spielständen. Hänge Neues hinten an. Nach neuen oder geänderten Modellen
berechnet `./build/roleplaycity test zones write` die Tabellen mit Bereichen und
Applikationsplätzen neu. Ein Platz zählt, wenn beide Körper dort glatten Stoff
ohne Tasche oder Reißverschluss haben.

Die [Applikation](../native/graphics/applique.cpp) entsteht beim Anziehen aus
einer flachen Zeichnung. Sie übernimmt Gelenkgewichte, Falten und Körperformen
des Stoffs darunter und gehört danach zum Kleidungsmodell. Es gibt weder
vorgefertigte Kombinationen noch einen weiteren Zeichenaufruf.

## Kosten im Bild

`check3d crowd 128` zeichnet 128 Figuren in 2560 × 1600. Je drei Läufe vor und nach
dem Umbau, abwechselnd auf demselben Rechner:

| Messwert | Vorher | Nachher |
| --- | ---: | ---: |
| CPU-Zeit je Bild, Mittel | 9,5 ms | 9,3 ms |
| Höchster Speicherbedarf | 3,05 GB | 3,07 GB |

Beide Unterschiede liegen in der Streuung. Die Wartezeit auf die GPU lag vorher bei
155 bis 195 ms und nachher bei 104 bis 163 ms. Sie ist nicht belastbar, weil andere
Programme mitgezeichnet haben. Tragen alle 128 Figuren ein eigenes Stück mit
Applikationen, kostet das im Mittel weitere 1,9 ms CPU-Zeit gegenüber denselben
Schnitten ohne Ausführung. Der Speicherbedarf stieg dabei in einem Lauf von 3,17 auf
3,52 GB, im zweiten blieb er bei 3,18 GB.

```sh
./build/roleplaycity check3d crowd 128
./build/roleplaycity check3d crowd 128 tailored
./build/roleplaycity check3d crowd 128 tailored plain
```

## Prüfen

```sh
./build/roleplaycity test zones
./build/roleplaycity test closet_shops
./build/roleplaycity check3d appliques 1
./build/roleplaycity check3d tailor_zones 1 appliques back
./build/roleplaycity check3d combinations screens
./build/roleplaycity check3d sets
```
