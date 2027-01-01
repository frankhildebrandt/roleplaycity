# Gang und Sicht unter Rausch

Alle acht Rauschmittel sind erfunden. Du kaufst und benutzt sie wie andere Artikel über das [Inventar](wirtschaft.md#bedürfnisse-und-wirkung). Seeruh, Windstille und Tiefblau sind [Schmerzmittel](waffen.md#mittel-auf-rezept), die Apotheken nur auf [Rezept](erste-hilfe.md#rezepte) verkaufen. Dauer, Tempogrenze und Bewusstlosigkeit bei einer zweiten Dosis gelten unverändert. Neu ist, dass alle in der Nähe den Rausch am Gang erkennen und du selbst anders siehst.

| Artikel | Dauer | Gang | Eigene Sicht |
| --- | ---: | --- | --- |
| Kaigold · Pils | 2:00 min | breit und locker, leichtes Schlenkern | warmes Licht, kaum merkliches Schwanken |
| Roter Priel · Likör | 3:00 min | kurze, breite Schritte, schwerer Oberkörper | Doppelbilder, Neigung, dunkler Rand |
| Hafennebel | 2:30 min | flache, schleppende Schritte, Kopf im Nacken | blasser Dunst, langsame Bewegung |
| Leuchtstaub | 3:30 min | aufrecht, kurze Schritte, angewinkelte Arme | grelle Farben, Farbsäume, enger Rand |
| Mondflut | 3:00 min | lange, hohe Schritte wie im Wasser | bläuliches Bild in sanften Wellen |
| Seeruh | 3:00 min | weiche Knie, lockerer Nacken | leichter goldener Dunst |
| Windstille | 4:00 min | schleppende Füße, gesenkter Oberkörper, nickender Kopf | matte Farben, enger dunkler Rand |
| Tiefblau | 5:00 min | breite, unsichere Schritte, weites Schwanken | tiefblaues Bild, doppelt und in Wellen |

![Sicht am Lindenkai, oben nüchtern, Kaigold und Roter Priel, unten Hafennebel, Leuchtstaub und Mondflut](rausch-sicht.jpg)

![Gang von vorn, Zeilen von oben: nüchtern, Kaigold, Roter Priel, Hafennebel, Leuchtstaub, Mondflut](rausch-gang.jpg)

![Sicht unter Seeruh, Windstille und Tiefblau](rausch-schmerzmittel.jpg)

## Verlauf

Die Wirkung steigt zehn Sekunden lang an. In den letzten 20 Sekunden klingt sie ab, danach sind Gang und Bild wieder normal. Wirst du bewusstlos, übernimmt die Falldarstellung sofort und die Sicht klingt währenddessen ab. Wer einer Runde mitten im Rausch beitritt oder in Sichtweite kommt, sieht ihn gleich in voller Stärke.

Zu Fuß schwankt der Körper bis zu zehn Zentimeter um seinen Weg. Position, Kollision und Steuerung bleiben gerade, auch die Kamera folgt dem geraden Weg. Beim Sitzen, Liegen, Fahren und Klettern sowie beim Tragen, Telefonieren und bei Gesten behält die Figur ihre genaue Haltung. Dann wirkt nur die Sicht. Der gewählte Gangstil und die Absatzhöhe bleiben erkennbar.

## Reduzierte Darstellung

**O → Effekte → Rauschwirkung: Reduziert** zeigt nur Farbton, Dunst und Rand. Neigung, Doppelbilder, Wellen und Farbsäume entfallen. In beiden Stufen bleibt die Helligkeit über die Zeit gleich, es gibt weder Blitze noch Pulsieren. Anzeigen, Menüs und Telefon liegen über dem Effekt und bleiben scharf. Schilder in der Welt verzerren mit.

## Aufbau

- [catalog.lua](../games/linden/influence/catalog.lua) enthält alle Werte für Gang, Körper und Sicht. Der sechste Eintrag beschreibt den Gang bei [Verletzungen](waffen.md#was-ein-treffer-bewirkt). Die Reihenfolge der Einträge geht über das Netz. Neue Einträge gehören deshalb ans Ende. Mehr als neun passen nicht in das Zeichen, das sich Rausch und Gangstil beim [Tauchen](tauchen.md) teilen.
- [init.lua](../games/linden/influence/init.lua) entscheidet auf dem Server, ob ein Rausch sichtbar ist, und blendet ihn auf dem Client ein und aus.
- [stagger.lua](../games/linden/influence/stagger.lua) lässt den Körper schwanken. Die Schrittwerte mischt [tempo.lua](../games/linden/character/animation/tempo.lua) in den gewählten Gangstil.
- [vision.lua](../games/linden/influence/vision.lua) übergibt die Sicht der eigenen Figur für ein Bild an `renderer:trance`. [post_trance.glsl](../shaders/post_trance.glsl) rechnet sie im vorhandenen Nachbearbeitungsschritt mit. Nüchtern entfällt der Aufruf.

Der Server hängt an die [Haltung](../games/linden/posture.lua) ein Zeichen für die Art des Rauschs an. Pro Rausch ändert es sich zweimal. Restzeit, Bestand und Bedürfnisse bleiben privat. Die Erweiterung ist ab Protokoll 23 enthalten. Client und Server brauchen denselben Protokollstand.

## Prüfung

`roleplaycity-server test influence` prüft Übertragung, Verlauf, Abbruch und Ablauf auf dem Server. `roleplaycity test influence` ergänzt Einblenden, Gang, Haltungen und die Rückkehr zur nüchternen Pose. `roleplaycity check3d rausch` legt Vergleichsbilder in `build/rausch` ab. `check3d gait NAME view=front influence=1` filmt einen Gang, die Zahl ist der Platz im Katalog.

`check3d rausch zeit gross` misst ganze Bilder bei 2.560 × 1.600 Pixeln. Angegeben ist der Median auf einem M5 Pro mit Metal:

| Szene | Nüchtern | Mit Rausch |
| --- | ---: | ---: |
| Lindenkai am Mittag | 5,10 ms | 4,98 bis 5,13 ms |
| Straße bei Nacht | 4,22 ms | 4,42 bis 4,55 ms |
| Café | 4,73 ms | 4,80 bis 4,88 ms |

Auf dem Rechner liefen dabei andere Programme. Unterschiede unter 0,1 ms sind nicht belastbar.

## Grenzen

- Jeder Client berechnet das Schwanken selbst. Zwei Beobachter können die Figur kurz in leicht unterschiedlicher Neigung sehen.
- Die Tempogrenze endet weiterhin schlagartig mit dem Rausch.
- Klang und Sprachchat verändern sich nicht.
- Windows mit Vulkan und die OpenGL-Referenz sind mit diesem Effekt noch nicht geprüft.
