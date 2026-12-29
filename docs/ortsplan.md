# Stadtleben und ungewöhnliche Orte auf Lindenholm

Die [Übersicht](https://github.com/frankhildebrandt/roleplaycity/issues/52) ordnet die Spielideen sechs offenen Meilensteinen zu. Der [Ortsplan](https://github.com/frankhildebrandt/roleplaycity/issues/51) verbindet die 22 Vorschläge mit konkreten Begegnungen und Bauprüfungen. Kein Vorschlag erscheint automatisch auf der Spielerkarte oder reserviert Land.

## Erster Bauabschnitt

Am Alten Markt beginnt die erste Runde mit zwei Mietständen und einem Lieferzugang. Eine Botin holt die Zeitung ab, ein Hof liefert eine Kiste, zwei Kunden fragen nach dem letzten Stück. An dieser einen Szene lassen sich Übergaben, Besitz, Preise und Kollisionen prüfen. Danach bieten sich Büro und Rathaus für die nächste Verabredung an. Für den Abend reichen zunächst Tanzschule und Bühne. Parkdeck, Stollen und die Inselerweiterung brauchen jeweils eigene Tests für Höhe und Anreise.

## Karte selbst erzeugen

Im Projektordner mit LuaJIT und einem vorhandenen Ausgabeordner ausführen.

```sh
mkdir -p out
luajit scripts/island/plan/export.lua out/Ortsplan.html
```

Die HTML-Datei läuft offline. Die Vorschläge in [sites.lua](../scripts/island/plan/sites.lua) liegen außerhalb von Spiel und Server. Mit den Schaltflächen für Altstadt, Südhafen und Insel lässt sich der Maßstab wechseln. Auswahl, Pfeile und farbige Punkte führen zu Maßen, Spielidee und zugehörigem GitHub-Issue. Die Inselübersicht fasst die 13 Orte im Stadtkern und die drei im Südhafen zusammen.

## Entwurfsmaße

X und Z geben die Mitte der vorgeschlagenen Türschwelle in Metern an. Das Modell wächst vom Eingang entlang der lokalen negativen Z-Achse nach innen. Die Drehung der Front steht in Grad in der Quelldatei. Bei einer Anreise zu Fuß von vorn blickt die Kamera mit `-math.rad(yaw)` zum Eingang. Zum Test etwas vor der Tür starten. Breite und Tiefe sind Außenmaße.

| Nr. | Entwurf | X / Z in m | Breite × Tiefe in m | Ansatz |
|---|---|---:|---:|---|
| [S01](https://github.com/frankhildebrandt/roleplaycity/issues/7) | Rathaus Gezeiten | -13 / -144,5 | 20 × 17 | Umnutzung |
| [S02](https://github.com/frankhildebrandt/roleplaycity/issues/19) | Amtsgericht & Kanzlei Siegelhof | 147 / -144,5 | 20 × 17 | Umnutzung |
| [S03](https://github.com/frankhildebrandt/roleplaycity/issues/20) | Hafenblick · Redaktion & Druck | -76 / -144,5 | 20 × 17 | Umnutzung |
| [S04](https://github.com/frankhildebrandt/roleplaycity/issues/21) | Pfandhaus Nachschlag | 390 / 3505 | 26 × 18 | Umnutzung |
| [S05](https://github.com/frankhildebrandt/roleplaycity/issues/12) | Haus & Holm | -168 / -79,5 | 20 × 17 | Umnutzung |
| [S06](https://github.com/frankhildebrandt/roleplaycity/issues/22) | Fitnessstudio Gegengewicht | 139 / 34,5 | 20 × 17 | Umnutzung |
| [S07](https://github.com/frankhildebrandt/roleplaycity/issues/23) | Tanzschule Taktwechsel | 72 / 97,5 | 20 × 17 | Umnutzung |
| [S08](https://github.com/frankhildebrandt/roleplaycity/issues/24) | Letzte Kugel · Bowling & Billard | 286 / 23 | 46 × 26 | Neubau |
| [S09](https://github.com/frankhildebrandt/roleplaycity/issues/25) | Comedy-Keller Unter Deck | -79 / 34,5 | 20 × 17 | Umnutzung |
| [S10](https://github.com/frankhildebrandt/roleplaycity/issues/26) | Escape-Room Kammer 19 | 11 / 97,5 | 20 × 17 | Umnutzung |
| [S11](https://github.com/frankhildebrandt/roleplaycity/issues/27) | Parkdeck Morgenrot | 329 / -24 | 44 × 36 | Neubau |
| [S12](https://github.com/frankhildebrandt/roleplaycity/issues/28) | Markthalle am Uhrturm | 6 / -82 | 24 × 18 | Umnutzung |
| [U01](https://github.com/frankhildebrandt/roleplaycity/issues/32) | Vergnügungspark Landunter | 2660 / -1432 | 86 × 66 | Neubau |
| [U02](https://github.com/frankhildebrandt/roleplaycity/issues/33) | Kanalgang | -80 / 97,5 | 20 × 17 | Portal |
| [U03](https://github.com/frankhildebrandt/roleplaycity/issues/34) | Stadtbad Mosaik | -476 / 26 | 52 × 40 | Neubau |
| [U04](https://github.com/frankhildebrandt/roleplaycity/issues/35) | Ehemalige Klinik Farnhöhe | -2411 / -1925 | 42 × 38 | Neubau |
| [U05](https://github.com/frankhildebrandt/roleplaycity/issues/36) | Hinterzimmer Nachtschalter | 67 / 34,5 | 20 × 17 | Umnutzung |
| [U06](https://github.com/frankhildebrandt/roleplaycity/issues/37) | Bergwerksstollen Flöz 8 | -2720 / -4722 | 12 × 6 | Stollen |
| [U07](https://github.com/frankhildebrandt/roleplaycity/issues/38) | Inselgefängnis Riffwacht | 453 / 3583 | 26 × 14 | Anleger |
| [U08](https://github.com/frankhildebrandt/roleplaycity/issues/39) | Grandhotel Salzpalast | 2948 / -2120 | 52 × 36 | Neubau |
| [U09](https://github.com/frankhildebrandt/roleplaycity/issues/40) | Containerdorf Kistenkai | 442 / 3264 | 56 × 48 | Neubau |
| [U10](https://github.com/frankhildebrandt/roleplaycity/issues/41) | Militäranlage Peilwerk Nord | -1042 / -6174 | 52 × 48 | Neubau |

## Was vor Ort noch zu prüfen ist

Der Export prüft auf dem örtlichen Spielstand drei parallele Spuren mit je 16 Stichproben zwischen 0,875 und 5 m vor jeder Schwelle. Der Radius stammt aus dem Spiel. Die acht Spielerflächen und alle Entwurfsflächen müssen auch mit gedrehtem Begrenzungsrechteck frei von Überschneidungen bleiben. Für Umbauten müssen bestehende Hülle, Maße und Front passen. Auf dem Meterraster im Baufeld werden Höhenunterschied, Kollisionen, Wasser und Straßen geprüft. Kollisionen mit den bestehenden Kulissen und mit Vegetation sind zu erwarten.

- Vor dem Bau vom nächsten Gehweg bis zur Tür durchgehen. Zwei Personen, eine geöffnete Tür, Lieferweg, Licht, Dachkamera und mindestens 2,08 m Kopffreiheit prüfen. Neubauten brauchen je nach Standort Fundamente, Stufen und lokale Aussparungen für Vegetation.
- Hülle und starre Kollision gemeinsam ersetzen. Türen, bewegliche Teile und Sitzplätze erhalten eigene Kennungen. Für jedes Blender-Objekt einfache Kollisionen und Detailstufen getrennt liefern. Bilder pro Sekunde, Bildzeit und Zahl sichtbarer Objekte vor und nach dem Ausbau mit demselben Kameraweg messen.
- U02 und U06 beschreiben nur die Zugänge. Für Gänge und Keller erst den Geländeschnitt, die zweite Route, die akustische Trennung und die Rückkehr nach Neustart prüfen.
- U07 ist der bestehende Terminal. Das mögliche Inselgebiet um X 1780 / Z 5450 liegt südlich des heutigen Kartenausschnitts. Suchraum etwa 320 × 240 m. Vor jeder Freigabe Grenzen, Wasserweg und Rückfahrt separat planen und die Anfahrten nach Sandö und Klint freihalten.
