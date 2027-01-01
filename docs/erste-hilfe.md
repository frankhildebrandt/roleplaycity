# Erste Hilfe

Wer bewusstlos am Boden liegt oder verletzt humpelt, braucht Hilfe. Geh nah heran, schau die Person an und drücke **F**. Deine Figur kniet sich hin und untersucht sie zwei Sekunden lang. Danach siehst du, was ihr fehlt und was du tun kannst.

![Untersuchung mit den möglichen Maßnahmen](erste-hilfe/untersuchung.png)

## Was du tun kannst

| Maßnahme | Wer | Dauer | Material | Wirkung |
| --- | --- | ---: | --- | --- |
| Blutung stillen | Alle | 4 s | Keins | Die Wunde hört auf zu bluten und kann heilen |
| Verband anlegen | Alle | 6 s | Ein Verband | Stoppt die Blutung, die Wunden heilen doppelt so schnell |
| Wiederbeleben | Klinik im Dienst | 8 s | Defibrillator, bleibt erhalten | Die Person kommt sofort zu sich |
| Überdosis behandeln | Klinik im Dienst | 8 s | Keins | Beendet den Rausch und die Bewusstlosigkeit |
| Wunden versorgen | Klinik im Dienst | 15 s | Nur in einer der beiden Kliniken | Heilt alle Verletzungen |

Ein Schritt, ein Treffer, das Telefon oder ein zweiter Druck auf **F** bricht die Hilfe ab. Ein Verband ist erst verbraucht, wenn er sitzt. Pro Person hilft immer nur eine andere.

Dich selbst verbindest du über **Tab** oder eine Taste der [Schnellleiste](wirtschaft.md#schnellleiste). Bleib dabei stehen.

**Verband** (12 €) und **Defibrillator** (390 €) gibt es am Empfang des Krankenhauses in Lindenholm und des East Cut Medical Center auf Klint.

## Was die Untersuchung zeigt

Alle erkennen, wie schwer jemand verletzt ist, ob die Wunde blutet und ob ein Verband sitzt. Wer für die [Klinik im Dienst](dienst.md) ist, sieht zusätzlich die Zahl der Schusswunden, Stichwunden und Prellungen sowie die Ursache einer Bewusstlosigkeit: Verletzungen, Überdosis oder Erschöpfung. Die Klinik erkennt auch Berauschte am Gang und kann sie untersuchen. Den Namen der Person nennt die Untersuchung nicht.

## Bewusstlos

Ist niemand von der Klinik im Dienst und bei Bewusstsein, wachst du wie bisher nach **zwei Minuten** auf.

Ist jemand im Dienst, bleibst du bis zu **zehn Minuten** liegen, damit Hilfe kommen kann. Nach zwei Minuten kannst du mit **E** selbst aufstehen. Es zählt die Zeit, die du online bist. Auf dem Bildschirm steht, was gerade möglich ist.

Warst du durch Verletzungen bewusstlos, bist du danach noch **schwer verletzt** und kannst nur gehen. Ein Teil der Verletzung bleibt, bis die Klinik dich versorgt, längstens 15 Minuten. Nach einer Überdosis oder Erschöpfung bleibt nichts zurück.

Die Klinik erfährt nicht von selbst, dass jemand bewusstlos ist. Ruft für andere die [Hotline](jobs.md#hotline) an.

## Noch nicht umgesetzt

Trage, Rettungswagen, Rollstuhl, Rezepte, Blutproben und entnommene Kugeln gibt es noch nicht. Ein Verband ist an der Figur nicht zu sehen. Die Klinik bezahlt ihr Material bisher aus der eigenen Tasche.

## Regeln und Übertragung

- [measures.lua](../games/linden/aid/measures.lua) enthält Dauer, Material und Berechtigung jeder Maßnahme.
- [Der Server](../games/linden/aid/init.lua) prüft bei Beginn und am Ende, ob die Maßnahme möglich ist, und währenddessen Abstand, Etage und Sichtlinie. Die Ursache und die Art der Wunden schickt er nur an die Klinik. Der [Hinweis auf dem Bildschirm](../games/linden/aid/prompt.lua) nutzt dieselbe [Reichweitenprüfung](../games/linden/aid/reach.lua).
- Blutung, Verband und bleibende Verletzung stehen in [wounds.lua](../games/linden/combat/wounds.lua). Sie gelten wie der [Schaden](waffen.md#was-ein-treffer-bewirkt) bis zum Verlassen des Servers.
- Die Haltung beim Helfen nutzt im [Figurenzustand](../games/linden/posture.lua) zwei bisher freie Werte des Felds für Betten und Lasten. Sie setzt [Protokoll 46](../engine/protocol.lua) voraus.

## Prüfung

`roleplaycity-server test aid` prüft Reichweite, Material, Abbruch, Heilung, beide Fristen und eine Wiederbelebung zwischen zwei Clients über eine lokale Netzwerkverbindung. `roleplaycity test aid` ergänzt Menü, Hinweise und Tasten. `roleplaycity check3d erste-hilfe` legt Bilder der Haltungen und Anzeigen in `build/erste-hilfe` ab.
