# Handeln und Zustecken

Was du bei dir trägst, kannst du anderen auf zwei Wegen geben. Beim **Handeln** sehen beide, was den Besitzer wechselt, und stimmen zu. Beim **Zustecken** merkt die andere Person zunächst nichts.

## Handeln

1. Stell dich höchstens zwei Meter vor jemanden, ohne Wand dazwischen. Öffne mit **Tab** das Inventar. **Rechtsklick → Handeln ...** auf einen Gegenstand fragt an und legt ihn gleich auf den Tisch. **H** oder der Knopf **Handeln** fragt ohne Gegenstand. Sind mehrere Leute da, wählst du aus, wen du meinst.
2. Die andere Person sieht 20 Sekunden lang, wer fragt. **J** nimmt an, **N** lehnt ab. Mit **N** ziehst du deine eigene Anfrage auch zurück. Wer nicht in deinen Kontakten steht, erscheint ohne Namen, zum Beispiel als „Person vor dir“.
3. Im Handelsfenster liegen links deine Taschen, rechts daneben deine Seite und die Seite der anderen Person. Alles, was jemand hineinlegt, sehen beide sofort. Passt der Inhalt einer Tasche nicht in die Zeile, zeigt ihn der Zeiger vollständig an.
4. Gefällt beiden der Tausch, drücken beide **Bestätigen**. Erst dann wechselt alles auf einmal den Besitzer.

| Im Fenster | Wirkung |
| --- | --- |
| Klick, Doppelklick oder Ziehen | Legt den Gegenstand, den ganzen Stapel oder eine Tasche samt Inhalt auf den Tisch |
| Rechtsklick | Alles, die Hälfte oder ein Stück |
| Klick auf die eigene Zeile | Nimmt sie wieder zurück |
| Ziffern, dann **Enter** | Bargeld aus der Geldbörse |
| **Esc** | Bricht ab, und alles bleibt, wo es war |

Jede Änderung hebt beide Bestätigungen auf. Geänderte Zeilen leuchten orange, und **Bestätigen** ist danach eine Sekunde gesperrt. So kann niemand im letzten Moment etwas austauschen. Eine Seite darf leer bleiben, dann ist es ein Geschenk. Auf jede Seite passen zwölf Zeilen. Hat jemand keinen Platz für alles, sagt das Fenster, wessen Taschen voll sind.

Der Handel endet ohne Tausch, wenn sich jemand entfernt, ein Auto besteigt, bewusstlos wird, gefesselt wird oder die Verbindung verliert. Geld auf dem Bankkonto und Sachen in Schließfach, Schrank oder [Lager](lager.md) gehören nicht dazu. Überweisungen gehen über die [Bank](wirtschaft.md#geld-und-zahlungen).

Pistolen behalten ihre Seriennummer. Nach dem Handel nennt das [Register der Polizei](polizeiarbeit.md#register-und-erlaubnisse) die neue Person.

## Zustecken

**Rechtsklick → Zustecken ...** schiebt jemandem heimlich etwas in die Taschen. Du musst dafür auf Armlänge herankommen, also auf anderthalb Meter mit freier Sicht.

- Die andere Person bekommt keine Meldung und keinen Ton. Sie findet den Gegenstand, wenn sie in ihre Taschen sieht oder durchsucht wird. Von wem er kommt, erfährt sie nicht.
- Umstehende sehen höchstens eine kurze Handbewegung.
- Es geht mit einem Gegenstand oder einem Teil eines Stapels. Ganze Taschen wechseln nur beim Handeln.
- Was du in der Hand hältst oder offen im Holster trägst, sieht jeder. Steck es vorher in eine Tasche und eine gezogene Waffe weg.
- Passt nichts mehr hinein, behältst du alles und nur du erfährst davon.
- Zwischen zwei Versuchen liegen zehn Sekunden.
- Gefesselt kannst du nichts zustecken, dir aber schon. Bei einer Person, die gerade handelt, geht es nicht.

Eine zugesteckte Pistole bleibt im Register auf dich eingetragen, denn niemand hat sie wissentlich übernommen. Eine Hülse aus dieser Waffe führt die Polizei also zu dir.

## Aufbau und Prüfung

[handover/transfer.lua](../games/linden/handover/transfer.lua) bucht beide Seiten zusammen. Handel, Zustecken und [Überfälle](ueberfaelle.md) benutzen dieselben Schritte, deshalb gibt es jede Sache und jeden Cent immer genau einmal. [trade/service.lua](../games/linden/trade/service.lua) führt den Tisch, [slip/service.lua](../games/linden/slip/service.lua) das Zustecken. Nach dem Handel zeigt [handover/motion.lua](../games/linden/handover/motion.lua), wie sich die Hände treffen. Die Bewegung ändert am Besitz nichts mehr.

Nach jedem gespeicherten Zustecken ruft der Server [account.lua](../games/linden/handover/account.lua) mit Zeit, Ort, Beteiligten und Gegenstand auf. Kein Client bekommt diese Angaben.

`test handover`, `test trade` und `test slip` prüfen die Regeln mit `build/roleplaycity-server` und mit `build/roleplaycity` zusätzlich Fenster und Menüs. `build/roleplaycity check3d handel` legt Bilder in `build/handel` ab, `check3d uebergabe` rendert die Bewegung.
