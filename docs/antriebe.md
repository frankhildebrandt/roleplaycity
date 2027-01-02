# Antriebe in Lindenholm

Der Lindenkai 4 zieht beim Anfahren kräftig und nimmt beim Hochschalten kurz das Gas weg.
Der elektrische Vesper beschleunigt ohne Schaltpause. Beim Bus lohnen sich mehr Anlauf und
ein früherer Bremspunkt. [Bedienung und Standorte](autos.md) gelten für die gesamte Flotte.

## Fahrzeugdaten

Die IDs entsprechen `car.kind` im [Modellkatalog](../games/linden/vehicles/catalog.lua).
Die [Profile](../games/linden/vehicles/power/profiles.lua) sind Auslegungswerte für die
fiktiven Fahrzeuge. Die Masse enthält 75 kg für die fahrende Person. Zum Beispiel wiegt
das Fahrrad allein 15 kg, der E-Scooter 22 kg. Für den Lkw sind 4.805 kg mit Kofferaufbau
und 1.600 kg Ladung angesetzt. Füllstand und Umbauten ändern die Masse im Spiel nicht.

| ID | Modell | kg | Antrieb | Tank oder Akku | Vorwärtsgänge | Achsübersetzung |
|---:|---|---:|---|---:|---:|---:|
| 1 | Lindenkai 4 | 1.190 | Benzin | 43 l | 5 | 4,11 |
| 2 | Reetwerft Luv S | 1.120 | Benzin | 40 l | 6 | 4,23 |
| 3 | Sielwerk Vesper | 1.860 | Elektro | 71 kWh | 1 | 9,16 |
| 4 | Sielwerk Förde | 1.710 | Diesel | 58 l | 6 | 3,63 |
| 5 | Kliffwerk Skar | 2.290 | Elektro | 87 kWh | 1 | 9,73 |
| 6 | Riffwerft Kapp | 2.240 | Diesel | 78 l | 6 | 3,91 |
| 7 | Sielwerk Tide | 1.850 | Benzin | 62 l | 6 | 4,06 |
| 8 | Boddengut 72 | 6.480 | Diesel | 135 l | 6 | 4,30 |
| 9 | Dünensprung 86 | 8.920 | Diesel | 180 l | 6 | 5,29 |
| 10 | Sielbrand | 1.260 | Benzin | 48 l | 6 | 4,30 |
| 11 | Strandhafer | 1.480 | Benzin | 52 l | 6 | 4,08 |
| 12 | Sielwind Sprint | 90 | Muskelkraft | – | 1 | 0,40 |
| 13 | Kaimücke | 97 | Elektro | 0,48 kWh | 1 | 1,00 |
| 14 | Fährliebe 50 | 178 | Benzin | 5,5 l | 3 | 8,92 |
| 15 | Wattfalke 72 | 272 | Benzin | 16 l | 6 | 5,32 |
| 16 | Kliffwerk Orkan | 1.420 | Benzin | 72 l | 6 | 3,44 |
| 17 | Boddengut 72 R | 5.150 | Diesel | 120 l | 6 | 3,91 |
| 18 | Tordalk Säbler | 1.610 | Benzin | 70 l | 6 | 3,31 |
| 19 | Tordalk Sterntaucher | 1.365 | Benzin | 62 l | 6 | 3,72 |
| 20 | Tordalk Skua | 1.290 | Benzin | 74 l | 6 | 3,38 |

Bei den Zweirädern fasst die letzte Spalte die festen Antriebsstufen zusammen. Beim
Fahrrad dreht sich das Rad pro Kurbelumdrehung 2,5-mal. Der E-Scooter hat einen Radnabenmotor.

## Drehzahl und Zugkraft

Die [Automatik](../games/linden/vehicles/power/gearbox.lua) berechnet die Drehzahl aus
`|v| × 60 / (2π × Radradius) × Gangübersetzung × Achsübersetzung`. Bei 13 m/s im zweiten
Gang dreht der Lindenkai 4 mit 0,325 m Radradius und 2,05 × 4,11 rund 3.218 U/min.
Beim Anfahren hält eine vereinfachte Kupplung mindestens die Leerlaufdrehzahl.
Unter Teillast schaltet die Automatik früher hoch. Die niedrigere Rückschaltdrehzahl
verhindert Pendeln. Bei Vollgas wählt sie den Gang mit der größten Zugkraft. Am Berg muss der nächste Gang nach der Schaltpause noch genügend
Zugkraft liefern. Die Pause dauert je nach Modell 0,10 bis 0,29 Sekunden.

Die [Längsdynamik](../games/linden/vehicles/power.lua) interpoliert die Drehmomentkurve
der Verbrenner in Nm. Bei E-Motoren begrenzt zunächst das Drehmoment, dann die Leistung
den Vortrieb. Beim Fahrrad gilt dasselbe Prinzip für die Tretleistung im Sprint.
Das Motormoment mal Gesamtübersetzung und Wirkungsgrad, geteilt durch den Radradius,
ergibt die Radkraft in Newton. Diese Kraft geteilt durch die Masse ergibt die Beschleunigung.
Bei Autos begrenzt die Haftung der Antriebsachse den Vortrieb, siehe [Fahrphysik](fahrphysik.md).
Bei Zweirädern gilt der Katalogwert `acceleration`. Die Gegentaste bremst zunächst bis zum
Stillstand, danach beginnt die Gegenfahrt. Rückwärts gelten höchstens 12 m/s, bei Zweirädern 1,3 m/s.

## Energie und Schäden

Der [Verbrauch](../games/linden/vehicles/power/energy.lua) folgt der tatsächlich am Rad
geleisteten Arbeit. Für Benzin gelten 8,0 MJ und für Diesel 11,4 MJ nutzbare Radarbeit
pro Liter. Dazu kommt der profilspezifische Leerlaufverbrauch. Im Schub oberhalb der
1,35-fachen Leerlaufdrehzahl setzt die Einspritzung aus.

E-Antriebe entnehmen dem Akku die Radarbeit bei 87 % Gesamtwirkungsgrad. Beim Gaswegnehmen
und Bremsen gelangen 70 % des rückgewinnbaren Anteils in den Akku. Diesen Anteil begrenzen
die tatsächliche Bremsarbeit, maximal 2,4 m/s² Verzögerung und die Ladeleistung des Modells.
Die mechanische Bremse übernimmt den Rest, auch bei vollem Akku. Ein vollständig leerer
Speicher bleibt bis zum Tanken oder Laden ohne Vortrieb. Das Fahrrad braucht keinen Speicher.

Schäden mindern bei Autos den Vortrieb mit dem Faktor `1 − 0,55 × Schaden²`, eine eingedrückte
Front kostet bis zu 25 % zusätzlich. Bei Zweirädern gilt `1 − 0,70 × Schaden²`. Bei Totalschaden bleibt das Fahrzeug bis zur Pannenhilfe stehen.

## Schnittstelle und Prüfung

`Power.spec(car)` liefert ein schreibgeschütztes Profil. `mass` ist in kg angegeben,
`kind` ist `petrol`, `diesel`, `electric` oder `pedal`. `capacity` zählt Liter bzw. kWh.
`gears` gibt die Zahl der Vorwärtsgänge an. `ratios[gang]`, `final`, `idle`, `redline`
und `torque(rpm)` liefern die Übersetzungen, Drehzahlgrenzen und das Motormoment.

`Power.step(car, gas, brake, speedLimit, dt, grade, wind)` liest `car.speed` und liefert
die neue Geschwindigkeit in m/s für die anschließende Kollisionsprüfung. `gas` reicht von
−1 bis 1, `brake` hat Vorrang. `speedLimit` ist in m/s angegeben und `dt` in Sekunden.
`grade` ist der Höhengewinn pro horizontalem Meter nach vorn. `wind` ist die gesamte
Längskraft der Luft in Newton, positiv zur Fahrzeugfront. Der Aufrufer setzt `car.speed`.

Der Antrieb schreibt `car.gear` (−1 rückwärts, 0 neutral), `car.rpm`, `car.energy`
(Anteil von 0 bis 1, anfangs voll) und `car.shift` (Restzeit in Sekunden oder `nil`).
Für die Fortsetzung einer laufenden Schaltung ist die Restzeit erforderlich.

`luajit tests/vehicle_power.lua` prüft alle Profile, Fahrtrichtungen, Schaltzeiten,
Steigungen, Windkräfte, Umbauten, Schäden und Energiebilanzen. Die Vergleichsfahrt
verwendet 60 Schritte pro Sekunde und auf ebener Strecke eine Luftkraft von `−0,4 × v²` N.
