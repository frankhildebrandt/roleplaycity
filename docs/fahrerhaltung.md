# Fahrerhaltung auf Zweirädern

| Fahrzeug | Haltung | Kontakt am Fuß |
| --- | --- | --- |
| Fahrrad | Auf dem Sattel, Oberkörper nach vorn geneigt | Die Ballen folgen den Pedalen. Beim Abwärtstreten hebt sich die Ferse und der Vorfuß bleibt flach. |
| E-Scooter | Aufrecht mit leicht gebeugten Knien | Beide Sohlen stehen auf dem Trittbrett, der linke Fuß vorn und der rechte hinten. |
| Motorroller | Aufrecht auf der Sitzbank | Die Schuhe stehen nebeneinander auf dem Bodenbrett. |
| Motorrad | Nach vorn über den Tank gebeugt | Die Knie liegen seitlich am Tank, die Ballen auf den Fußrasten. |

Beim Lenken drehen sich die Schultern mit. Kleinere Figuren rücken auf der Sitzbank ein Stück vor, damit beide Hände auch bei vollem Einschlag die Griffe erreichen. Für das Telefon löst sich die rechte Hand, für das Tablet auch die linke. Nach dem Verstauen greifen die Hände wieder zu.

## Einbindung

Für `spec.cycle` läuft die [Fahrerpose](../games/linden/vehicles/rider/init.lua) einmal nach `Motion:apply`, schon während des Aufsteigens. Der Aufruf erfolgt vor der Abfrage des Sitzfortschritts für Autos. Für einen weichen Übergang beim Absteigen kann die Darstellung das letzte Zweirad weitergeben, solange `motion.seated > 0` ist.

```lua
local ride = require("games.linden.vehicles.rider")
ride(fleet, car, motion, spec, pitch, roll)
```

Die [Hände](../games/linden/vehicles/rider/grip.lua) und [Füße](../games/linden/vehicles/rider/feet.lua) verwenden Fahrzeugkoordinaten in Metern. Rechts ist positives X, vorn negatives Z. Der Lenker dreht sich an der Hochachse bei `spec.handleZ` um den Winkel `-car.steer`. Die Pedalstellung folgt direkt `car.crank`. Der Winkel nimmt bei Vorwärtsfahrt ab. Die Schuhsohle liegt 12 mm über der Pedalmitte.

Sattel und Sitzbank liegen 46 cm über `spec.seatY`. Beim E-Scooter ist `spec.seatY` die Höhe des Trittbretts. Die Pose gleicht dort die Sitzbewegung der Grundanimation aus. Erst nach der Berechnung von Armen und Beinen kippt die Figur mit dem Fahrzeug. In `roll` ist die Kurvenneigung schon enthalten.

Für die Ich-Perspektive liefern `motion.eyeX` und `motion.eyeZ` die Weltposition zwischen den Augen. Die Augenhöhe ist `motion.ground + motion.eyeY`.

## Prüfen

`./build/roleplaycity check3d rider` läuft mit unsichtbarem Fenster ohne Spielwelt. Der [Kontakttest](../tests/rider.lua) misst an beiden Skeletten in je neun Größen pro Fahrzeug 73 Stellungen mit wechselndem Lenkeinschlag, Steigung und Schräglage. Er prüft Finger und Daumen auf gegenüberliegenden Seiten des Griffs, die Stellung der Knie, die Fußauflagen und den Augenmittelpunkt. Für die Abweichung der gemessenen Kontaktpunkte vom Soll gilt eine Toleranz von einem Millimeter.

Der [Übergangstest](../tests/rider_transition.lua) verfolgt die Gelenke beim Auf- und Absteigen und beim Wechsel zwischen Telefon, Tablet und Lenker. Die [Grafikprobe](../tests/rider_graphics.lua) schreibt 14 Bilder nach `build/rider-*.png`. Sie zeigt jedes Fahrzeug seitlich, beim Lenken und in Schräglage sowie am Fahrrad je eine Nahaufnahme von Griff und Pedal.
