# RoleplayCity

Lua steuert die Engine und die Spielregeln. Wenn Lua einen Engpass verursacht,
miss die betroffene Arbeit mit einer reproduzierbaren Szene. Verlege die heiße
Schleife oder Datenverarbeitung nach C++ und rufe sie aus Lua über eine kleine,
gebündelte Schnittstelle auf. Vergleiche Laufzeit und Ergebnis vor und nach
der Änderung mit denselben Eingabedaten.
