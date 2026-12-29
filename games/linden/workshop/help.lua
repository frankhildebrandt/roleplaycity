local shortcuts = {
    {"W A S D", "Kamera bewegen, Shift beschleunigt"},
    {"Rechte Maus", "Kamera drehen und neigen"},
    {"Mausrad", "Zoom oder Modellliste scrollen"},
    {"Linke Maus", "Platzieren oder Auswahl versetzen"},
    {"Q / E", "15° drehen, mit Shift 1°"},
    {"T / 0", "Höhe am Mauszeiger übernehmen / Boden"},
    {"R / F", "10 cm höher / tiefer, mit Shift 1 cm"},
    {"G / F3", "0,5-m-Raster / Kollisionen einblenden"},
    {"Entf / Rückschritt", "Ausgewähltes Objekt entfernen"},
    {"Z / Y", "Rückgängig / Wiederholen"},
    {"Tab", "Auf der Insel zu einem Ziel springen"},
    {"F5", "Modelle oder Lua-Paket neu laden"},
    {"M", "Lokalen MCP verbinden oder trennen"},
    {"Eingabe / X", "Paketmenü testen / Vorschau stoppen"},
    {"Strg / Cmd + S", "Bauplan als Lua speichern"},
    {"Strg / Cmd + C", "Lua in die Zwischenablage kopieren"},
    {"Esc", "Abbrechen oder Bauansicht schließen"},
}

return function(fonts)
    local w, h = window.size()
    local x, y = w / 2 - 285, math.max(10, (h - 556) / 2)
    local height = math.min(h - 20, 556)
    overlay.rect(0, 0, w, h, 0, 0x950b171c)
    overlay.rect(x, y, 570, height, 18, 0xfc13282f)
    fonts.serif:draw("Bauansicht", x + 24, y + 18, 30, 0xfff9ef, 0)
    fonts.bold:draw("H  ·  Schließen", x + 417, y + 24, 17, 0x88dfc0, 0)
    for i, row in ipairs(shortcuts) do
        local top = y + 69 + (i - 1) * (height - 127) / #shortcuts
        fonts.bold:draw(row[1], x + 24, top, 17, 0xffcf88, 0)
        fonts.body:draw(row[2], x + 204, top, 17, 0xf7f9f3, 0)
    end
    fonts.body:draw("Auswahl bearbeitet den Bauplan. Feste Lua-Gruppen bleiben erhalten.",
                    x + 24, y + height - 38, 16, 0xb9c9cb, 0)
end
