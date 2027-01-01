# Relief an Fassaden und Wegen

[Ziegel und Putz](../shaders/recipes_walls.glsl) wiederholen sich auf 2 m.
Das Fugenraster der Ziegel misst 25 × 8,3 cm. Wo die dunkle, glatte Brennhaut
am Rand abplatzt, kommt hellerer, rauer Ton zum Vorschein. Die Körnung des
Mörtels läuft über die Steingrenzen hinweg.

Die Kelle glättet den Putz und schiebt einen feinen Grat auf. Mitgezogene
Körner hinterlassen kurze Rillen. In den rund 16 cm breiten Brettern folgt
das Relief der Faser. Der glatte Nagelkopf sitzt in einer Mulde.

Beim [Beton](../shaders/recipes_street.glsl) teilen sich Lunker und seltene
Ausbrüche ein Zellmuster. Wo die Zementhaut dünn ist, liegen einzelne Körner
frei. Die Plattenfugen setzt weiterhin die Szene. Bei `WEAR` bleibt der dritte
Kanal der Reliefkarte dem Steinwert für [Straßenschäden](../shaders/wear.glsl)
vorbehalten.

Lackierter Stahl liegt in der Schicht `STEEL`. Alles mit dem Material `iron`
liest daraus Lackton, Abplatzer und die feine Kante des Rosts. Wo Rost und
Schäden auftreten, bestimmt erst die Szene ([facade.glsl](../shaders/facade.glsl)).
Abplatzer und Rost gibt es nur, wo Regen hinkommt. Unter einem Vordach behält der
Lack ein schwächeres Korn, in Räumen ohne Blick zum Himmel bleibt er glatt. Clients ohne diese Schicht zeigen den Lack ohne Korn.

## Vergleich nach dem gemeinsamen Shader-Build

- `check3d materials` zeigt Beton, Putz, Ziegel und Bretter in den Bildern
  07, 08, 09 und 11. Die Fugen sollen durchlaufen, der Putz matt bleiben
  und die Nagelköpfe bei Streiflicht schwach glänzen.
- `check3d relief` prüft die Tiefenverschiebung bei Ziegeln und Pflaster.
  Beton, Bretter und Putz behalten ihre Position. `check3d chipped` prüft
  auch feine Plattenfugen auf schwarze Punkte.
- In `check3d scenes kanal 3` Ziegel und Betonabdeckung vergleichen, in
  `wohnviertel` Putz und Holz. Am selben Kamerastand in `kai-abend` und
  `kai-regen` sollen Platten und Asphalt unterscheidbar bleiben. Beim
  Zurückgehen dürfen Fugen und Fasern weder flimmern noch Kacheln verraten.
