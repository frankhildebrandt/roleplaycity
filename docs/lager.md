# Garagen und Container mieten

Die Stadt vermietet auch Platz für deine Sachen: **20 Garagen auf Lindenholm** und **24 Container auf dem Frachthof in Cinder Works**. Auch eine zweite [Wohnung](klint-wohnen.md#wohnung-mieten) taugt als Lager. Jede Figur kann bis zu sechs Verträge gleichzeitig haben.

| | Garage | Container | Wohnung |
| --- | --- | --- | --- |
| Ort | Lindenholm | Klint, Cinder Works | Klint |
| Miete für 30 Tage | 145 EUR | 90 EUR | ab 155 EUR |
| Platz | 2 Regale und ein Auto | 4 Regale | ein Schrank je Schlafzimmer und die Küche |
| Zugang | durch das Tor | von außen an der Tür | durch die Wohnungstür |

Jedes Regal und jeder Schrank hat 128 Felder und trägt 96 kg. Die Miete geht an die [Stadtkasse](geldkreislauf.md#stadtkasse). Die Projektleitung kann die Preise [ändern](geldkreislauf.md#einen-betrag-ändern), die Tabelle nennt die zu Beginn.

**Finden und mieten.** Die App **Wohnen** zeigt unter **Lager** alle freien Garagen und Container, die nächsten zuerst. Ein Tipp öffnet die Karte. Vor einer freien Garage oder einem freien Container nennt ein Hinweis Größe und Miete. Öffne dort **Wohnen** und bestätige. Verlängern, Schlüssel geben, Erinnerungen und Ablauf funktionieren wie bei einer Wohnung. Unter **Gemietet** stehen alle deine Verträge.

## Garage

**Tor.** Freie Garagen stehen offen. Nach dem Mieten bewegst du das Tor mit **E**, von draußen und von drinnen. Ein geschlossenes Tor ist abgeschlossen. Nur wer einen Schlüssel hat, kann es schließen oder von außen öffnen. Von innen öffnet es jeder, auch mit Handschellen. Nur wer hinter dem Rücken gefesselt ist, kann es nicht, solange eine Polizeikraft im Dienst daneben steht. Sonst ist niemand eingesperrt. Solange jemand oder etwas im Tor steht, bleibt es offen.

**Regale.** Weiter hinten in der Garage öffnet **E** die Regale. Alle mit einem Schlüssel benutzen sie.

**Auto.** Stell dein eigenes Auto hinein, steig aus und schließ das Tor von draußen. Es steht dann sicher hinter dem Tor und ist nach einem Neustart des Servers noch da. Öffnest du das Tor, steht es wieder in der Garage. Pkw, Zweiräder, Geländewagen, Pick-up und Minivan passen hinein, Lkw und Bus nicht.

- Steht beim Schließen noch jemand in der Garage, bleibt auch der Wagen sichtbar stehen.
- Zwei Zweiräder passen nebeneinander hinein und stehen nach dem Öffnen wieder an ihrem Platz. Reicht der Platz nicht, kommt zuerst das Fahrzeug, für das du selbst einen Schlüssel hast.
- Leihwagen, Dienstwagen und andere Autos der Stadt bleiben draußen. Solange eines in der Garage steht, schließt das Tor nicht.
- Für den Wagen brauchst du wie immer auch den Autoschlüssel.
- Die App **Berth** zeigt den Wagen mit der Adresse der Garage und holt ihn dort für den [normalen Preis](autos.md#überführung) ab. Zurück in die Garage fährst du ihn selbst.
- Hat niemand mehr Schlüssel für Garage und Wagen zugleich, stellt Berth ihn kostenlos auf seinen nächsten Parkplatz. Das gilt auch für fremde Autos hinter einem geschlossenen Tor. Sitzt noch jemand darin, wartet Berth, bis der Wagen leer ist. Das passiert nach dem Ende des Vertrags, nach einem Verkauf oder wenn ein Schlüssel zurückgegeben wird. Du bekommst eine Nachricht.

## Container

Zur Miete stehen die geschlossenen Container unten an der Ladegasse. Stell dich vor die Tür und drücke **E**. Man geht nicht hinein. Die Nummer in der App nennt die Lage: `NW3` ist der dritte von Norden im nördlichen Feld auf der Westseite der Gasse.

## Nach dem Vertrag

Deine Sachen gehen nicht verloren. Jeder Schrank und jedes Regal wartet für sich am Schalter der **Klint City Hall**. Die nächste Person findet leere Regale vor. Mietest du denselben Platz noch einmal, liegt das, was du nicht abgeholt hast, wieder dort.

Stirbt eine Figur, [enden alle ihre Verträge](charaktertod.md#was-bleibt-und-wie-es-weitergeht).

## Im Code

- [`containers.lua`](../games/linden/tenancy/containers.lua) leitet die Container aus den Stapeln des Frachthofs ab, [`boxes.lua`](../games/linden/tenancy/boxes.lua) die Garagen aus dem [Garagenplan](../games/linden/island/gardens/garages.lua). Zur Miete steht jede offene Box einer Zeile, die dort mit `let` eine Kennung und eine Adresse hat. Kennungen wie `stadtring/1` stehen in Verträgen und Dateien und dürfen sich nie ändern.
- [`units.lua`](../games/linden/tenancy/units.lua) fasst Wohnungen, Garagen und Container zusammen. Verträge, Miete und App fragen nur dort.
- [`shutters.lua`](../games/linden/tenancy/shutters.lua) entscheidet über die Tore. Ein offenes Tor ist ein Schalter in `world.open`, wie eine Hebebühne. Die Bewegung zeichnet [`doors.lua`](../games/linden/scenery/gardens/doors.lua).
- [`shelter.lua`](../games/linden/ownership/shelter.lua) stellt den Wagen hinter das Tor und holt ihn zurück. Einmal je Sekunde prüft es, ob noch jemand an jeden Wagen herankommt.

| Befehl | Prüft |
| --- | --- |
| `./build/roleplaycity test storage` | alle Garagen und Container, mehrere Verträge, getrennte Schränke, Tor, Auto, Ablauf und Abholung |
| `./build/roleplaycity test fate` | was nach einem Tod mit Verträgen, Regalen und Auto geschieht |
| `./build/roleplaycity check3d storage` | Bilder unter `build/lager-*.png` |
