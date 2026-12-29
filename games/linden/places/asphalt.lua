-- Fit six rings of arrivals across the eight-metre public approaches.
local spacing = 0.7
return {
    {id = "gleishaken", name = "Gleishaken", description = "Boxring im alten Betriebshof am Osttor",
        x = 664, z = -120, spacing = spacing, yaw = 0},
    {id = "betonbucht", name = "Betonbucht", description = "Skatepark mit Rampen und Tribüne am Osttor",
        x = 972, z = 18, spacing = spacing, yaw = math.pi},
    {id = "tiefgang", name = "Tiefgang 12", description = "Autotreff mit Fotowand und Schraubergrube am Osttor",
        x = 1184, z = 0, spacing = spacing, yaw = 0},
    {id = "spruehwerft", name = "Sprühwerft", description = "Legaler Graffiti-Hof am Osttor",
        x = 826, z = -56, spacing = spacing, yaw = 0},
    {id = "reststrom", name = "Reststrom", description = "Punk-Club im alten Trafohaus an der Uferallee",
        x = 1836, z = -440, spacing = spacing, yaw = math.pi / 2},
}
