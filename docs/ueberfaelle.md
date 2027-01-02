# Überfälle

Zivilpersonen können sich gegenseitig fesseln, durchsuchen und bestehlen. Das geht auch, wenn niemand von der Polizei online ist. Es geht nur mit jemandem, der sich ergibt, bewusstlos ist oder schon gefesselt wurde. Ein Überfall verletzt und tötet niemanden. Die [Regeln](../cmd/gateway/web/terms.html) sagen, was eine faire Szene ausmacht.

## Wenn du überfallen wirst

- **Ergeben:** Öffne mit **J** die Gesten und wähle **Hände hoch**. Die Arme bleiben oben, bis du **X** drückst, rennst oder etwas in die Hand nimmst. Erst damit erlaubst du anderen, dich zu fesseln und zu durchsuchen. Ohne diese Geste kann dir bei Bewusstsein niemand etwas nehmen.
- **Stopp:** **Z** und dann **Stopp, Szene beenden** ist sofort wirksam. Die Fesseln fallen ab, alle lassen von dir ab, und 30 Minuten lang kann dich niemand überfallen. So lange überfällst auch du niemanden. Das geht mit erhobenen Händen, gefesselt und bis zwei Minuten nach dem letzten Schritt. Am Steuer schaltet **Z** die Zündung, steig dafür also zuerst aus. Auch bewusstlos reichen **Z** und **Enter**, am Gamepad **X** und **A**.
- **Losmachen:** Gefesselt drückst du **F** und brauchst 30 Sekunden. Andere befreien dich in vier. Spätestens nach zehn Minuten lösen sich die Fesseln von selbst, auch wenn du nicht online bist.
- **Hilfe rufen:** Mit gefesselten Händen erreichst du kein Telefon. Andere können den Notruf für dich wählen, und nach dem Befreien geht es auch selbst.
- **Was verloren geht:** Jeder Gegenstand, der dir genommen wird, steht auf dem Bildschirm und danach im Telefon unter **Überfall**. Was weg ist, während deine Verbindung fehlt, erfährst du beim nächsten Anmelden.

Nicht zu holen sind Geld auf dem Bankkonto, der Inhalt des Schließfachs, Kleidung am Körper und dein Auto. An Bargeld verlierst du höchstens 500 €, egal wie viele Leute dich bestehlen. Erst 30 Minuten nach dem letzten geraubten Geld zählt ein neuer Überfall.

Neue Figuren sind in ihren ersten fünf Stunden im Spiel geschützt. Sie können nicht überfallen werden und selbst niemanden überfallen. Befreien dürfen sie andere trotzdem.

## Wenn du jemanden überfällst

Stell dich zu Fuß und mit freien Händen direkt vor die Person. Steht dort **Z · Person ergibt sich**, öffnet **Z** das Menü. Auf einer amerikanischen Tastatur ist das **Y**.

| Auswahl | Dauer | Wirkung |
| --- | ---: | --- |
| Fesseln mit Kabelbinder oder Seil | 4 s | Verbraucht ein Stück aus deinen Taschen. Waffe, Telefon, Taschen und Steuer sind für die Person gesperrt. Was sie in den Händen hält, wandert in ihre Taschen. |
| Durchsuchen | 5 s | Zeigt Bargeld, Hosentaschen, Hände, Holster und jede Tasche samt Inhalt |
| Nehmen | 3 s | **Enter** in der Liste nimmt Bargeld, alles von einer Sorte aus einer Tasche oder eine ganze Tasche. Es landet direkt bei dir. |
| Fesseln lösen | 4 s | Befreit die Person. Das darf jeder. |

Eine [tote Figur](charaktertod.md) kann niemand ausrauben. Ihre Sachen bleiben bei ihr.

Was du beim Durchsuchen gefunden hast, gilt für diese eine Person, solange du in ihrer Nähe bleibst, und höchstens bis zwei Minuten nach dem letzten Schritt. Danach durchsuchst du sie erneut. [Pakete mit Auftrag](auslieferung.md) kannst du mitnehmen und selbst abgeben.

**F** bricht ab, ebenso Weggehen. Haben deine Taschen keinen Platz, bleibt alles bei der Person. Pistolen behalten ihre Seriennummer, das [Register](polizeiarbeit.md#register-und-erlaubnisse) nennt danach dich.

Kabelbinder und Seil verkauft [Thornvane](waffen.md) auf Klint. Das Seil gibt es auch in der alten Seilerei im [Gängeviertel](gaengeviertel.md).

Gelöste Fesseln hinterlassen einen Rest am Boden, den die Polizei als [Spur](polizeiarbeit.md#spuren-und-asservate) sichert. Wer im Dienst festnehmen darf, überfällt niemanden. Die Polizei schneidet Gefesselte los oder legt ihnen an Stelle der Fesseln Handschellen an.

## Verbindung verloren

Wer mitten in einem Überfall die Verbindung verliert, bleibt bis zu zwei Minuten in der Welt stehen, solange jemand im Umkreis von 25 Metern ist. Das gilt für beide Seiten. Die Szene läuft weiter. Nur die Zeit der Figur steht still: Sie wird nicht hungriger, und wer bewusstlos ist, wacht weder auf noch stirbt er. Wer zurückkommt, macht am selben Ort weiter, mit erhobenen Händen oder Fesseln, und auch die Durchsuchung gilt noch. Nur ein eigener Schritt, der gerade lief, bricht ab und beginnt von vorn. Nach einem **Stopp** dürfen alle sofort gehen.

Jede genommene Sache wechselt in einem einzigen Schritt von einer Figur zur anderen. Sie ist danach auf genau einer Seite, auch bei einem Abbruch oder Neustart.

## Aufbau und Prüfung

Die Regeln liegen in [games/linden/robbery](../games/linden/robbery). [service.lua](../games/linden/robbery/service.lua) enthält die Schritte mit ihren Zeiten, [ledger.lua](../games/linden/robbery/ledger.lua) Höchstbetrag und Ruhe nach dem Stopp, [newcomers.lua](../games/linden/robbery/newcomers.lua) den Schutz am Anfang, [ties.lua](../games/linden/robbery/ties.lua) die Fesseln. Abstand, Durchsuchung und Spuren prüft der Code der [Polizeiarbeit](polizeiarbeit.md). Fesseln, geraubte Beträge und Onlinezeit stehen in der [Datenbank](betrieb.md#datenbank). Ohne Datenbank gilt niemand als neu.

Nach jeder gespeicherten Wegnahme ruft der Server [account.lua](../games/linden/handover/account.lua) mit Zeit, Ort, Beteiligten und der vollständigen Liste auf. Diese Angaben verlassen den Server nicht in Richtung der Clients.

`build/roleplaycity-server test robbery` prüft die Regeln, `build/roleplaycity test robbery` zusätzlich Menü und Hinweise, `test database` mit `RPC_TEST_DATABASE` den Neustart. `build/roleplaycity check3d ueberfall` legt Bilder in `build/ueberfall` ab.
