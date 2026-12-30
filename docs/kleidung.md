# Kleidung kaufen und schneidern lassen

Jedes Kleidungsstück hat einen Namen, eine Marke, Farben und Stoffe. Daran
ändert sich nach dem Kauf nichts mehr. Offen oder geschlossen, hochgekrempelt
oder lang getragen entscheidest du weiterhin selbst.

## Einkaufen

**K** öffnet im Laden die Ständer. Wähle neben deiner Figur einen Platz und klicke
ein Teil an, um es anzuprobieren. An der Kasse siehst du Preis, Kontostand und
Bargeld. **Eingabe** bezahlt den ganzen Korb auf einmal.

| Laden | Stil | Preislage |
| --- | --- | --- |
| Zweitfaden | Retro und Poolmode aus zweiter Hand | sehr günstig |
| Fundstück | Street und Club | günstig |
| Wind und Wetter | Sport, Arbeit und Strand | mittel |
| airwear am Flughafen Klint | Alltag und Sommer | mittel |
| Cutler & Pike auf Klint | Business | gehoben |
| Saum & Seide | Abendmode und schlichte Schnitte | gehoben |
| Atelier Havn | Avantgarde | teuer |

Einige Stücke hängen nur zu ihrer Jahreszeit am Ständer. Gekaufte Teile bleiben
auch danach in deinem Schrank.

## Beim Schneider

Im Nähzimmer hinter dem Zweitfaden arbeitet **Nadelöhr**. **K** öffnet das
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

Maßarbeit kostet das Dreifache des Grundpreises. Jeder geänderte Bereich und jede
Applikation kosten weitere 15 €.

## Kleiderschrank

**I** öffnet überall deinen Kleiderschrank. Er zeigt Bild, Name und Marke der
Stücke, die dir gehören. Neue Figuren suchen sich zu Beginn eine schlichte
Ausstattung von **Grundton** aus.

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

```sh
./build/roleplaycity test zones
./build/roleplaycity test closet_shops
./build/roleplaycity check3d appliques 1
./build/roleplaycity check3d tailor_zones 1 appliques back
./build/roleplaycity check3d combinations screens
```
