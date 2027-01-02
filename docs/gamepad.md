# Gamepad

Das Spiel erkennt ein Gamepad beim Anstecken und während der Runde. Sobald du es benutzt, zeigen Hinweise und Handbuch
seine Knöpfe. Eine Taste oder eine Mausbewegung schaltet zurück. Beides funktioniert auch gleichzeitig.

Die Namen folgen Xbox. Auf einem PlayStation-Gamepad liegt Kreuz auf A, Kreis auf B, Quadrat auf X und Dreieck auf Y.

| Knopf | Zu Fuß | Am Steuer |
| --- | --- | --- |
| **Linker Stick** | Gehen | Lenken, stufenlos |
| **Rechter Stick** | Umsehen | Umsehen. Losgelassen kehrt der Blick hinter den Wagen zurück. |
| **RT** | Rennen, mit gehobener Waffe angreifen | Gas, stufenlos |
| **LT** | Joggen, im Wasser abtauchen, mit Waffe in der Hand heben | Bremse, im Stand rückwärts |
| **A** | Springen, klettern | Handbremse |
| **B** | Einsteigen, mitfahren, aufheben, abstellen | Aussteigen |
| **X** | Tür, Sitz, Laden, Schalter, Trage | Tanken, laden, reparieren, Pannenhilfe |
| **Y** | Perspektive | Perspektive |
| **LB** halten | Sprechen | Sprechen |
| **RB** | Gesten | Lachgas |
| **Linken Stick drücken** | Joggen | Blinker links |
| **Rechten Stick drücken** | Gesten abbrechen, aufstehen | Blinker rechts |
| **Beide Sticks drücken** | | Warnblinker |
| **Steuerkreuz hoch** | Smartphone | Smartphone |
| **Steuerkreuz runter** | Tablet | [Umbau](autos.md#umbauten-durch-die-werkstatt) |
| **Steuerkreuz links** | Taschen und Geld | Tablet |
| **Steuerkreuz rechts** | Nächste Waffe, an der Haltestelle Buslinien | Cabriodach, Blaulicht und Martinshorn |
| **Zurück** | Karte | Karte |
| **Start** | [Pausenmenü](pausenmenue.md) | Pausenmenü |

**Steuerkreuz rechts** geht die [Waffen](waffen.md) auf der [Schnellleiste](wirtschaft.md#schnellleiste) der Reihe nach
durch. Nach der letzten sind die Hände wieder leer. An der Haltestelle öffnet der Knopf die Buslinien, solange du keine
Waffe in der Hand hältst. Mit gehobener Waffe schaust du dich langsamer um, damit du genauer zielst.

Beim [Tanzen](tanzen.md#tasten-beim-tanzen) wechselt das Steuerkreuz Tanz und Stil. **A** setzt einen Akzent, **B** tanzt jemanden an, der
gedrückte linke Stick tanzt mit.

In Menüs wandert die Auswahl mit dem Steuerkreuz, **A** bestätigt und **B** schließt. Das Pausenmenü schließt auch **Start**. Der linke Stick bewegt den
Mauszeiger, dann klickt **A**. Der rechte Stick blättert.

Das Gamepad vibriert bei Stößen, rutschenden Reifen und Lachgas. **O → Steuerung → Gamepad-Vibration** schaltet das ab.
Texte, Zündung und Türschloss brauchen weiterhin eine Tastatur.

## Aufbau

[gamepad.cpp](../native/gpu/gamepad.cpp) liest das Gerät über SDL3 und meldet jeden Knopf als Taste oder Maustaste.
Deshalb kennen HUD, Geräte und Spielregeln kein Gamepad. [layouts.lua](../games/linden/gamepad/layouts.lua) legt fest,
welcher Knopf in welcher Lage für welche Taste steht. [gamepad.lua](../games/linden/gamepad.lua) rechnet Sticks und
Trigger in Wege um, [rumble.lua](../games/linden/gamepad/rumble.lua) die Fahrt in Vibration. Nur die Blinker liest
[signals.lua](../games/linden/gamepad/signals.lua) direkt, weil ein Druck kurz auf den zweiten Stick wartet.

`./roleplaycity test gamepad` prüft Belegung, Totzone, Lenkkurve und Vibration ohne Gerät. Die native Schicht lief mit
einem virtuellen SDL-Gamepad. Mit einem echten Gerät ist sie noch nicht geprüft.
