# Lindwurm-Apotheke am Nordwall

Auf der [Inselkarte](insel.md#gebäude-auf-lindenholm) führt **M → Gebäude →
Lindwurm-Apotheke** an die Ecke von Nordwall und Marktgasse. Die schräge Ecktür
liegt zwischen zwei Zitrusbäumen unter dem Erker mit der Kupferhaube.

Mit **E** öffnest du die Türen und setzt dich auf die Bank, den Hocker oder den
Bürostuhl. An der Theke vor der Schubladenwand öffnet **E** den
[Einkauf](wirtschaft.md): Verband, Wundsalbe und Wasser, dazu vier Schmerzmittel
und Antibiotikum auf [Rezept der Klinik](erste-hilfe.md#rezepte). Was sie
bewirken, steht unter [Verletzungen versorgen](waffen.md#verletzungen-versorgen).
Auf Klint verkauft sie [Tansy Drugs](klint-orte.md#geschäfte-und-werkstätten).

| Raum | Nutzung |
| --- | --- |
| Verkaufsraum | Theke, Schubladenwand mit Kräutern, Auslagen und Wartebank |
| Rezeptur | Arbeitstisch mit Waage und Mörser, vom Laden durch eine Scheibe zu sehen |
| Lager | Ziehschränke, Kühlschrank und Hintertür zur Gasse |
| Nachtdienst | Bett, Schreibtisch und ein Fenster zur Marktgasse |

Alle Räume sind für das Rollenspiel offen. Die Obergeschosse gehören zur
Stadtkulisse.

## Nachtklappe

![Nachtklappe der Lindwurm-Apotheke](lindwurm/nachtklappe.jpg)

Von **22 bis 6 Uhr Inselzeit** ist die Apotheke abgeschlossen. Der Verkauf läuft
dann über die beleuchtete Klappe in der Marktgasse, mit demselben Angebot wie an
der Theke. Tags ist ihr Rollladen zu. Bei Tansy Drugs sitzt die Klappe links im
Schaufenster, die Zeiten sind dieselben.

Wer beim Abschließen noch im Laden ist, kommt jederzeit hinaus. Steht jemand in
der Tür, wird erst danach abgeschlossen. Ein Job mit
[Recht an der Tür](jobs.md#türen) kann auch nachts aufschließen. Ist die
Eingangstür offen, bleibt die Klappe bis zum nächsten Abend zu. Eine
[aufgebrochene Tür](polizeiarbeit.md#aufgebrochene-türen) bleibt offen, bis sie
jemand repariert oder die Polizei sie versiegelt.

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

Die [Nachtzeiten](../games/linden/doors/night.lua) gelten für beide Apotheken. Der
Server schließt ihre Türen mit dem vorhandenen [Türschloss](../games/linden/jobs/locks.lua)
ab. Daran erkennen Server und Clients, ob die
[Klappe](../games/linden/scenery/hatches.lua) offen ist.

## Bauen und prüfen

Der Generator verwendet Python mit den
[Modellbaupaketen](../examples/shop/requirements.txt) und schreibt die
Modelle samt Manifest nach `assets/objects`. IDs als Argumente bauen nur diese Modelle.

```sh
python3 examples/lindwurm/build.py
./build/roleplaycity test lindwurm
./build/roleplaycity test combat
./build/roleplaycity test economy
./build/roleplaycity test night_hatch
./build/roleplaycity check3d lindwurm
```

Der [Laufwegtest](../tests/lindwurm.lua) prüft die vier Räume im 10-cm-Raster,
Pflaster, Türen, Sitzplätze, Kasse und Detailstufen. Der
[Heilungstest](../tests/combat/care.lua) prüft Wirkung, Dauer, Abbruch durch
einen Treffer, Rezepte und gescheitertes Speichern. Der
[Nachttest](../tests/night_hatch.lua) prüft Abschließen, Ausgang und Verkauf an
beiden Klappen. Der
[Grafiktest](../tests/lindwurm_graphics.lua) speichert 21 Spielansichten unter
`build/lindwurm`.
