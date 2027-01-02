# Pakete ausliefern

Die Spedition **Bulkhead Freight** sucht immer jemanden, der Pakete austrägt. Dafür brauchst du weder einen [Job](jobs.md) noch eine Bewerbung. Das Auftragsbrett steht auf Klint direkt vor dem Ausgang des Terminals von Ironhook Field. Wer ohne Job auf den Vorplatz kommt, erfährt davon einmal auf dem Telefon.

## Ein Paket wegbringen

1. Stell dich vor das Brett und drücke **E**. Es nennt vier Empfänger mit Entfernung. Wähle einen mit der Maus oder mit **↑ ↓** und **Enter**.
2. Du hast das Paket sofort in der Hand. Zwei passen in deine Hände, weitere in einen Rucksack, Koffer oder eine Sporttasche.
3. Oben im Bild stehen Empfänger und Entfernung. **M** zeigt den nächsten Empfänger auf der Karte, solange dort kein geteilter Standort markiert ist.
4. Geh zum Empfang oder an die Theke und drücke **F**. Du bekommst **36 € bar** je Paket.

Zu Fuß sind es 0,9 bis 1,8 km, gerannt also drei bis gut fünf Minuten. Ein Auto darfst du auch nehmen, zum Übergeben steigst du aus. Schnellreise, Bus und Fähre nehmen dich mit einem Paket nicht mit. Leg es vorher ab oder gib es am Brett zurück.

Mit dem [Gamepad](gamepad.md) öffnet **X** das Brett und **B** übergibt das Paket.

## Zu wem es geht

Oben hängen die Orte, an denen gerade etwas los ist: zuerst KCPD, East Cut Medical Center und Tiefgang 12, sobald dort jemand im Dienst vor Ort ist. Das Brett zeigt dann „Gerade besetzt“, und die Leute dort hören höchstens alle fünf Minuten, dass ein Paket kommt. Danach folgen Orte mit anderen Spielern in der Nähe und schließlich die, die am längsten nichts bekommen haben. Ist die Vordertür einer Wache, der Klinik oder der Werkstatt abgeschlossen, gibt es keine Pakete dorthin. Auch Morrow's, Three Tides Pawn, Ruby Rooms, Aftercut, Velvet Finch, Thornvane und Saltlight bekommen Pakete.

## Zusammen ausliefern

Ein Paket gehört niemandem. Du kannst es [ablegen](wirtschaft.md#taschen-und-hände), und jemand anderes hebt es mit **F** auf und bringt es weg. Das Geld bekommt, wer es übergibt. Für wen ein Paket ist, steht in der [Tasche](wirtschaft.md#taschen-und-hände) bei den Angaben zum Paket. Telefonieren darfst du beim Annehmen und Übergeben. Aufheben geht währenddessen nur über das Inventar. Wie ihr teilt, macht ihr unter euch aus. Gib deshalb nicht jedem dein Paket.

## Was du wissen solltest

- **Drei Pakete je halbe Stunde:** Mehr gibt dir das Brett nicht, auch nicht nach einer neuen Anmeldung oder mit einer anderen Figur.
- **30 Minuten Zeit:** Danach ist das Paket zurück im Lager, egal wo es gerade liegt. Geld gibt es dafür nicht.
- **Abbrechen:** Am Brett gibst du deine Pakete mit **Pakete zurückgeben** ab. Sie zählen dann nicht mit.
- **Verbindung verloren:** Dein Paket ist nach der Anmeldung noch da, und die Zeit läuft weiter.
- **Neustart des Servers:** Alle Aufträge enden, und die Pakete verschwinden. Am Brett bekommst du sofort neue.
- **Öffnen geht nicht:** Ein Paket ist zugeklebt, und der Pfandleiher nimmt es nicht.
- **Sichergestellt:** Nimmt dir die Polizei ein Paket ab, geht es zurück ins Lager. In die Asservatenkammer kommt es nicht.

## Technik

Der Server führt die Aufträge nur im Arbeitsspeicher, siehe [service.lua](../games/linden/errands/service.lua). Jeder gehört zum Namen eines Pakets. Bei der Übergabe verlassen die Pakete das Inventar, und das Geld kommt in derselben Buchung dazu. Schlägt das Speichern fehl, bleibt beides, wie es war. Ein Paket ohne Auftrag ist wertlos und wird entfernt: bei Personen samt Taschen und Schließfach, am Boden beim Laden und danach alle zehn Sekunden.

Die Startwerte für Lohn, Anzahl und Zeit stehen in [terms.lua](../games/linden/errands/terms.lua), die Empfänger in [goals.lua](../games/linden/errands/goals.lua). Drei Pakete bringen 108 € je halbe Stunde zusätzlich zum Grundgehalt von 100 €. Damit sich eine feste Anstellung mehr lohnt, sollte der [Lohn](jobs.md#gehalt) eines Jobs für eine halbe Stunde im Dienst darüber liegen, oder die Projektleitung ändert Lohn und Anzahl der Pakete unter [Wirtschaft](geldkreislauf.md#einen-betrag-ändern).

```bash
build/roleplaycity test errands
build/roleplaycity-server test errands
build/roleplaycity check3d auftragsbrett
build/roleplaycity check3d errands
```
