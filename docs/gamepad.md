# Gamepad

Das Spiel erkennt ein Gamepad beim Anstecken und während der Runde. Sobald du es benutzt, zeigen Hinweise und Handbuch
seine Knöpfe. Eine Taste oder eine Mausbewegung schaltet zurück. Beides funktioniert auch gleichzeitig.

Die Namen folgen Xbox. Auf einem PlayStation-Gamepad liegt Kreuz auf A, Kreis auf B, Quadrat auf X und Dreieck auf Y.

| Knopf | Zu Fuß | Am Steuer |
| --- | --- | --- |
| **Linker Stick** | Gehen | Lenken, stufenlos |
| **Rechter Stick** | Umsehen | Umsehen. Losgelassen kehrt der Blick hinter den Wagen zurück. |
| **RT** | Rennen | Gas, stufenlos |
| **LT** | Joggen, im Wasser abtauchen | Bremse, im Stand rückwärts |
| **A** | Springen | Handbremse |
| **B** | Aufheben, abstellen | Tanken, laden, reparieren, Pannenhilfe |
| **X** | Tür, Sitz, einsteigen, mitfahren | Aussteigen |
| **Y** | Perspektive | Perspektive |
| **LB** halten | Sprechen | Sprechen |
| **RB** | Gesten | Lachgas |
| **Linken Stick drücken** | Joggen | |
| **Rechten Stick drücken** | Fallen lassen, aufstehen | |
| **Steuerkreuz hoch** | Smartphone | Smartphone |
| **Steuerkreuz runter** | Tablet | [Umbau](autos.md#umbauten-durch-die-werkstatt) |
| **Steuerkreuz links** | Kleidung | Tablet |
| **Steuerkreuz rechts** | Buslinien | Cabriodach |
| **Zurück** | Karte | Karte |
| **Start** | Einstellungen | Einstellungen |

In Menüs wandert die Auswahl mit dem Steuerkreuz, **A** bestätigt und **B** schließt. Der linke Stick bewegt den
Mauszeiger, dann klickt **A**. Der rechte Stick blättert.

Das Gamepad vibriert bei Stößen, rutschenden Reifen und Lachgas. **O → Steuerung → Gamepad-Vibration** schaltet das ab.
Texte brauchen weiterhin eine Tastatur.

## Aufbau

[gamepad.cpp](../native/gpu/gamepad.cpp) liest das Gerät über SDL3 und meldet jeden Knopf als Taste. Deshalb kennen
HUD, Geräte und Spielregeln kein Gamepad. [layouts.lua](../games/linden/gamepad/layouts.lua) legt fest, welcher Knopf in
welcher Lage für welche Taste steht. [gamepad.lua](../games/linden/gamepad.lua) rechnet Sticks und Trigger in Wege um,
[rumble.lua](../games/linden/gamepad/rumble.lua) die Fahrt in Vibration.

`./roleplaycity test gamepad` prüft Belegung, Totzone, Lenkkurve und Vibration ohne Gerät. Die native Schicht lief mit
einem virtuellen SDL-Gamepad. Mit einem echten Gerät ist sie noch nicht geprüft.
