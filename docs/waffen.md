# Waffen und Verletzungen

Bei **Thornvane** in 17 Chain Street auf Klint gibt es Arbeitsmesser, Baseballschläger, Brechstange, Pistole und ein Waffenholster. Reise über **M → Klint** hin und geh rechts an die Kasse. Der Einkauf läuft wie in jedem anderen Laden über [Taschen & Geld](wirtschaft.md#einkaufen).

## Ziehen, heben, zuschlagen

1. Lege die Waffe auf eine Taste der [Schnellleiste](wirtschaft.md#schnellleiste). Die Taste zieht sie und steckt sie wieder weg. Im Inventar geht das auch über Rechtsklick.
2. Halte die **rechte Maustaste**, um die Waffe zu heben. Die Figur folgt dann deinem Blick. Bei der Pistole rückt die Kamera über die rechte Schulter und das Fadenkreuz erscheint.
3. Drücke die **linke Maustaste** zum Zustechen, Zuschlagen oder Schießen. Die Pistole schießt nur, wenn sie gehoben ist.

**0** zieht die nächste Waffe auf der Schnellleiste und steckt die letzte wieder weg. Mit dem [Gamepad](gamepad.md) ziehst du mit **Steuerkreuz rechts**, hebst mit **LT** und greifst mit **RT** an.

Für eine Waffe brauchst du beide Hände und festen Stand. Halten deine Hände etwas anderes, erscheint ein Hinweis und die Waffe bleibt stecken. Eine Waffe, die du schon in der Hand trägst, zählt dabei nicht als Hindernis. Beim Tragen, Sitzen, Klettern, Schwimmen, Fahren, Telefonieren und bei Bewusstlosigkeit steckt die Figur sie weg. Dasselbe passiert, sobald du die Waffe nicht mehr bei dir hast. Sie darf in den Hosentaschen, in einer Hand und in jeder getragenen Tasche liegen.

Das **Waffenholster** von Thornvane kommt an die Hüfte und nimmt Pistole und Arbeitsmesser auf. Schläger und Brechstange sind zu lang. Die Taste der Schnellleiste zieht die Waffe auch aus dem Holster. Die Werte stehen in der [Taschentabelle](wirtschaft.md#taschen-und-hände).

| Waffe | Preis | Schaden | Reichweite | Zeit bis zum Treffer | Nächster Angriff nach | Tempo beim Zielen |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Arbeitsmesser | 49 € | 35 | 1,35 m | 0,26 s | 0,72 s | 3,25 m/s |
| Baseballschläger | 69 € | 30 | 1,80 m | 0,38 s | 1,10 s | 3,25 m/s |
| Brechstange | 39 € | 35 | 1,65 m | 0,46 s | 1,25 s | 3,25 m/s |
| Pistole | 890 € | 50 | 60 m | sofort | 0,50 s | 1,55 m/s |

## Was ein Treffer bewirkt

Die Figur zuckt zusammen und ein eigener Schlag bricht ab, solange er noch nicht getroffen hat. Der Schaden zählt zusammen und heilt mit einem halben Punkt pro Sekunde.

| Schaden | Folge |
| ---: | --- |
| ab 30 | Angeschlagen. Die Figur hält sich krumm und kommt höchstens auf 3,25 m/s. |
| ab 60 | Schwer verletzt. Sie kann nur noch gehen. |
| 100 | Bewusstlos für **zwei Minuten Onlinezeit**, wie bei [Hunger und Durst](wirtschaft.md#bedürfnisse-und-wirkung). |

Niemand stirbt, und Geld, Kleidung und Gegenstände bleiben bei der Figur, solange die Polizei sie nicht sicherstellt. Wer bewusstlos am Boden liegt, taucht oder im Auto sitzt, wird nicht getroffen. Verletzungen gelten bis zum Verlassen des Servers. Die Bewusstlosigkeit steht im Profil und läuft nach dem Wiederbeitritt weiter.

## Verletzungen versorgen

Die [Lindwurm-Apotheke](lindwurm.md) am Nordwall und Tansy Drugs in 23 Civic Avenue auf Klint verkaufen zwei Mittel. Du benutzt sie im Inventar oder über die Schnellleiste. Sie schließen keine Wunde sofort, sondern beschleunigen für eine Weile die Heilung.

| Mittel | Preis | Wirkung | Zusätzlich geheilt |
| --- | ---: | --- | ---: |
| Verband | 6,90 € | 30 Sekunden lang viermal so schnell | 45 Punkte |
| Wundsalbe | 11,50 € | 2 Minuten lang doppelt so schnell | 60 Punkte |

Ein neuer Treffer beendet die Behandlung. Solange sie wirkt, lässt sich keine zweite beginnen. Ohne Verletzung oder während einer laufenden Behandlung behältst du den Artikel. Beim Verlassen des Servers endet die Wirkung zusammen mit der Verletzung. Die Werte stehen in [goods.lua](../games/linden/economy/goods.lua), der Ablauf in [care.lua](../games/linden/combat/care.lua).

## Regeln

Treffer wirken überall und ohne vorherige Zustimmung. Es gibt keine Schutzzonen. Verstöße gegen die Spielregeln klärt die [Spielleitung](admin.md).

Die Polizei kann gefesselte und bewusstlose Figuren [durchsuchen und ihnen Waffen abnehmen](polizeiarbeit.md#festnehmen). Mit der Brechstange lassen sich [abgeschlossene Türen aufbrechen](polizeiarbeit.md#aufgebrochene-türen). Munition und beschädigte Fahrzeuge sind nicht umgesetzt. Schläge und Schüsse treffen nur Figuren auf derselben Etage.

## Regeln und Übertragung

- [weapons.lua](../games/linden/combat/weapons.lua) enthält Schaden, Zeiten und Reichweiten. Die Reihenfolge geht über das Netz. Neue Waffen gehören deshalb ans Ende. Artikel und Preis stehen in [goods.lua](../games/linden/economy/goods.lua).
- [Der Server](../games/linden/combat/init.lua) prüft Besitz, Haltung und Pause zwischen den Angriffen. Der Client meldet nur Blickrichtung und Tastendruck. Wen es trifft, entscheidet [target.lua](../games/linden/combat/target.lua) im Moment des Aufpralls anhand von Abstand, Winkel und freier Sichtlinie.
- Der öffentliche [Figurenzustand](../games/linden/posture.lua) bekommt zwei Zeichen für die Waffe und die Neigung beim Zielen. Er setzt [Protokoll 35](../engine/protocol.lua) voraus. Schwung, Schuss, Mündungsfeuer und Klang leitet jeder Client daraus ab.
- [wounds.lua](../games/linden/combat/wounds.lua) zählt den Schaden. Der krumme Gang ist ein Eintrag im [Katalog der Körperzustände](../games/linden/influence/catalog.lua) und überdeckt einen laufenden [Rausch](rausch.md).

## Bewegungen und Vorbilder

Die [Haltungen](../games/linden/combat/stances.lua) sind eigene Schlüsselbilder. Ihre Zeiten folgen frei zugänglichen Aufnahmen bei Mixkit:

| Bewegung | Aufnahme | Beobachtung |
| --- | --- | --- |
| Baseballschläger | [49607](https://mixkit.co/free-stock-video/a-woman-destroys-an-old-tv-with-a-baseball-bat-49607/) | Beide Hände neben dem Kopf, 0,17 bis 0,25 s vom Schwungbeginn bis zum Aufprall, der Rumpf beugt sich mit vor |
| Brechstange | [11568](https://mixkit.co/free-stock-video/woman-swinging-a-hammer-11568/) | Ein Hammerschlag von oben. Heben etwa 0,6 s, abwärts 0,35 bis 0,4 s, Knie und Rumpf geben nach |
| Messer | [36754](https://mixkit.co/free-stock-video/fencer-practicing-basic-attack-movements-36754/) | Ein Fechtstoß. Der Arm streckt sich in 0,17 bis 0,25 s, die Schulter führt, der andere Arm geht zurück |
| Pistole | [41474](https://mixkit.co/free-stock-video/mobster-aiming-his-pistol-in-an-old-fashioned-setting-41474/) | Von der Hüfte zur Augenlinie in etwa 0,3 s, der Ellbogen bleibt leicht gebeugt |
| Pistole, beidhändig | [41796](https://mixkit.co/free-stock-video/armed-man-is-attacked-by-a-zombie-41796/) | Beide Arme fast gestreckt auf Schulterhöhe |

Für einen Schlag mit einer Brechstange, einen Messerstoß in Ganzkörperansicht und das Zusammenzucken nach einem Treffer fehlt eine passende Aufnahme.

## Prüfung

`roleplaycity-server test combat` prüft Übertragung, Besitz, Reichweite, Sichtlinie, Schaden und Heilung. Dazu gehört ein Schusswechsel zwischen zwei Clients über eine lokale Netzwerkverbindung. `roleplaycity test combat` ergänzt Steuerung, Kamera und Körperhaltung. `roleplaycity check3d waffen` legt Bilder aller Haltungen in `build/waffen` ab, mit `knife`, `bat`, `crowbar` oder `pistol` nur die einer Waffe. `roleplaycity check3d klint build/klint vanefront,vaneroom,vanetill,vanerack,vaneroof` zeigt den Laden und die Dachreklame.
