# Federung und Radlasten in Lindenholm

Beim Beschleunigen hebt sich die Front, beim Bremsen taucht sie ein. In einer
Rechtskurve tragen die linken Räder mehr Gewicht. Ein einzelner Reifen kann
auf den Bordstein steigen, während die übrigen noch auf der Straße laufen.
Der Aufbau schwingt nach. Ein Rad über einem Loch federt bis zum Anschlag aus
und verliert bei fehlendem Bodenkontakt seinen Kontaktschatten.

## Einbindung

Die [Federung](../games/linden/vehicles/suspension.lua) erhält nach jedem
Bewegungsschritt den endgültigen Ort und die Ausrichtung des Fahrzeugs.

```lua
local ride = Suspension.step(world, car, dt, Power.spec(car).mass, acceleration, sideways)
```

Die Zeit steht in Sekunden, die fahrfertige Masse in Kilogramm. Die beiden
Beschleunigungen stehen in m/s². Vorwärts und rechts sind positiv. In die
Querbeschleunigung geht auch der Seitenwind ein. Bei gleichbleibender Fahrt
oder im Stand können beide Werte null sein.

Pro Zeitschritt gibt es genau einen Aufruf. Beim selbst gefahrenen Wagen
erfolgt er in der Bewegung, bei einem fremden Wagen nach Übernahme der neuen
Position. Die Bestätigung einer bereits vorhergesagten Bewegung löst keinen
zweiten Schritt aus. Zum Ausschwingen läuft das Fahrwerk auch bei Tempo null.
Ein Aufruf mit `dt = 0` initialisiert den Wagen in Ruhe. Große Orts- und
Richtungssprünge setzen das Fahrwerk neu auf. Mit `car.suspension = nil` lässt
sich der Zustand beispielsweise beim Versetzen auf einen Stellplatz verwerfen.

`car.y` bleibt die Bodenhöhe für Fahrweg und Kollision. Der zurückgegebene
Zustand liegt lokal in `car.suspension`. Die Darstellung liest ihn nur.

| Zugriff | Bedeutung |
| --- | --- |
| `Chassis.bodyY(car)` | Absolute Höhe des Aufbaus für Karosserie und Verfolgerkamera, beim ungefederten Vorschaumodell `car.y` |
| `slope(fleet, car)` | Nicken und Wanken in Radiant einschließlich Straßenneigung |
| `Chassis.mount(car, pitch, roll, x, y, z)` | Weltposition eines festen Anbauteils oder des Sitzes einschließlich Hub |
| `Chassis.hub(car, pitch, roll, x, z)` | Weltposition der Radnabe einschließlich Federweg |
| `ride.wheels` | Vorne links, hinten links, vorne rechts, hinten rechts. Bei Zweirädern vorne und hinten |

Je Rad stehen `ground` für die abgetastete Fahrbahn und `y` für die Unterkante
des Reifens in Metern. Positives `travel` bedeutet Einfedern, negatives
Ausfedern. `contact` kennzeichnet Bodenkontakt, `load` die Radlast in Newton.
In der Luft ist die Radlast null.

Die Fahrerpose dreht das gesamte Skelett um den Sitz. In der Ich-Perspektive
folgt der Blick der sitzenden Figur. Schatten, Spiegelung und Farbpass teilen
sich den Zustand. Bei Autos bis 25 m Entfernung bewegen sich die Räder in
allen drei Durchgängen einzeln. Weiter entfernt teilen sie sich aus
Leistungsgründen ein Netz mit dem Aufbau. Der optionale Aufruf
`fleet.drawDamage(renderer, car, pitch, roll, level, shadow)` folgt direkt
auf die Karosserie und kann dieselben Montagepunkte verwenden.

## Kräfte und Grenzen

Der [Löser](../games/linden/vehicles/suspension/dynamics.lua) verteilt 12 %
der Masse auf die Räder. Die übrigen 88 % bilden den starren Aufbau mit Hub,
Nick- und Wankbewegung. Die Vorspannung jeder Feder trägt ihren Anteil am
Aufbaugewicht bei 9,81 m/s². Dazu kommen die Federkraft aus dem Weg und die
Dämpferkraft aus der Relativgeschwindigkeit zwischen Rad und Aufbau. Die
Radmassen bewegen sich beim Abheben unabhängig weiter.

Die [Abstimmung](../games/linden/vehicles/suspension/setup.lua) gibt je
Garagenmodell Federrate in N/m, Dämpfung in N·s/m, wirksame Hebelhöhe sowie
Ein- und Ausfederweg in Metern vor. Eine größere Masse erhöht bei derselben
Beschleunigung das Nick- oder Wankmoment. Die Federrate bleibt dabei gleich.
Der Kleinwagen federt kürzer als der Bus. Beim Fahrrad und E-Scooter bleiben
die Wege im Millimeterbereich, damit die Radnaben in Gabel und Rahmen bleiben.
Sport- und Gewindefahrwerke aus der [Werkstatt](fahrphysik.md#teile) setzen den Aufbau 20 oder
35 mm tiefer und machen Federn und Dämpfer härter.
Das [Gewicht der Insassen](fahrphysik.md#insassen-und-gewicht) drückt den Aufbau zusätzlich
ein und neigt ihn zu der Seite, auf der mehr Last sitzt.
Zweiräder neigen sich gedämpft in die Kurve. Zwei zusätzliche Bodenproben
neben der Spur liefern dafür die Querneigung der Straße.

Ab 78 % des Einfederwegs greift ein zusätzlicher Anschlag. Das gemeinsame
Lastwechselmoment ist durch Gewicht und verfügbaren Ausfederweg begrenzt.
Ein Hügel kann ein Rad dennoch vom Boden abheben. Die Federung verändert
weder Fahrtrichtung noch Kollisionsvolumen und simuliert keinen Überschlag.

Ein Aufruf verarbeitet höchstens 0,25 s in Teilschritten von maximal 1/240 s.
Die Fahrbahnhöhen werden je Bewegung einmal abgefragt und dazwischen linear
interpoliert. Die Dämpfung des frei beweglichen Rades wird implizit gelöst.

## Prüfen

`luajit tests/suspension.lua` prüft alle 16 Modelle, die Summe der Radlasten,
Masseänderung, Lastwechsel, eine einseitige 115-mm-Kante, Kontaktverlust,
Anschläge und das Ausschwingen. Auf derselben welligen Strecke vergleicht der
Test 30, 60, 120 und 144 Hz mit 240 Hz. Die größte zulässige Abweichung bei
Hub und Achshöhen beträgt 0,5 mm. Die [Renderprüfung](../tests/suspension_render.lua)
kontrolliert auch den Schadensaufruf und die unveränderte Pose über alle Pässe.

Der [unsichtbare Grafiktest](../tests/suspension_graphics.lua) fährt am
Lindenkai und am Autohaus. Er misst die Handpositionen am Lenkrad und schreibt
sieben Bilder nach `build/suspension-*.png`. Die Aufnahmen unter Gas und beim
Bremsen verwenden denselben Blickwinkel. Die Nahaufnahme am Bordstein zeigt
den Federweg vorne rechts.
