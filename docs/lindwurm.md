# Lindwurm-Apotheke am Nordwall

Auf der [Inselkarte](insel.md#gebäude-auf-lindenholm) führt **M → Gebäude →
Lindwurm-Apotheke** an die Ecke von Nordwall und Marktgasse. Die schräge Ecktür
liegt zwischen zwei Zitrusbäumen unter dem Erker mit der Kupferhaube.

Mit **E** öffnest du die Türen und setzt dich auf die Bank, den Hocker oder den
Bürostuhl. An der Theke vor der Schubladenwand öffnet **E** den
[Einkauf](wirtschaft.md): Verband, Wundsalbe und Wasser. Beide Mittel
[beschleunigen die Heilung](waffen.md#verletzungen-versorgen). Auf Klint verkauft
sie [Tansy Drugs](klint-orte.md#geschäfte-und-werkstätten).

| Raum | Nutzung |
| --- | --- |
| Verkaufsraum | Theke, Schubladenwand mit Kräutern, Auslagen und Wartebank |
| Rezeptur | Arbeitstisch mit Waage und Mörser, vom Laden durch eine Scheibe zu sehen |
| Lager | Ziehschränke, Kühlschrank und Hintertür zur Gasse |
| Nachtdienst | Bett, Schreibtisch und ein Fenster zur Marktgasse |

Alle Räume sind für das Rollenspiel offen. Die Obergeschosse gehören zur
Stadtkulisse. Nachtklappe und Rezepte gibt es noch nicht.

## Einbau und Quellen

Das [Kartenziel](../games/linden/island/venues.lua) ersetzt zwei Kulissenfassaden.
Optik Lenz steht jetzt auf der anderen Seite der Marktgasse. Der Ursprung des
Ziels ist die Schwelle der Ecktür mit einer Drehung von 135 Grad. `house` nennt
den rechtwinkligen Rahmen des Gebäudes, auf den sich Möbel und Kasse beziehen.

Der [Aufbau](../games/linden/placements/lindwurm/init.lua) stellt den
[Verkaufsraum](../games/linden/placements/lindwurm/sales.lua) und die
[Nebenräume](../games/linden/placements/lindwurm/rooms.lua) fest auf die Insel.
Positive Tiefe im [Gebäudeplan](../examples/lindwurm/shell.py) entspricht
negativem lokalem Z im Spiel. Die drei Innentüren fahren in Wandtaschen.

Die 18 Modelle sind einzeln im Objektkatalog verfügbar. Der
[Generator](../examples/lindwurm/build.py) zeichnet auch
[Zeichen und Schriftzug](../examples/lindwurm/brand.py) selbst.

| Teil | Objekt-IDs |
| --- | --- |
| Hülle und Schiebetür | `lindwurm_haus`, `lindwurm_tuer` |
| Schilder | `lindwurm_schriftzug`, `lindwurm_ausleger` |
| Verkaufsraum | `lindwurm_theke`, `lindwurm_schubladen`, `lindwurm_regal`, `lindwurm_podest`, `lindwurm_auslage`, `lindwurm_matte`, `lindwurm_kugelleuchte` |
| Rezeptur und Lager | `lindwurm_rezeptur`, `lindwurm_ziehschrank`, `lindwurm_waage`, `lindwurm_moerser`, `lindwurm_flaschen` |
| Ware | `lindwurm_verband`, `lindwurm_salbe` |

## Bauen und prüfen

Der Generator verwendet Python mit den
[Modellbaupaketen](../examples/shop/requirements.txt) und schreibt die
Modelle samt Manifest nach `assets/objects`. IDs als Argumente bauen nur diese Modelle.

```sh
python3 examples/lindwurm/build.py
./build/roleplaycity test lindwurm
./build/roleplaycity test combat
./build/roleplaycity test economy
./build/roleplaycity check3d lindwurm
```

Der [Laufwegtest](../tests/lindwurm.lua) prüft die vier Räume im 10-cm-Raster,
Pflaster, Türen, Sitzplätze, Kasse und Detailstufen. Der
[Heilungstest](../tests/combat/care.lua) prüft Wirkung, Dauer, Abbruch durch
einen Treffer und gescheitertes Speichern. Der
[Grafiktest](../tests/lindwurm_graphics.lua) speichert 18 Spielansichten unter
`build/lindwurm`.
