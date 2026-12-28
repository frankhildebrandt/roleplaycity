local Options = {tabs = {"Grafik", "Effekte", "Licht", "Maus", "Sprache", "Ton"}}
local strength = {"Aus", "Dezent", "Mittel", "Stark"}
local switch = {"Aus", "Ein"}
local volume = {"Aus", "12,5 %", "25 %", "37,5 %", "50 %", "62,5 %", "75 %", "87,5 %", "100 %"}

Options.pages = {
    {
        {"range", "Sichtweite", {"2,2 km", "3,3 km", "4,3 km"}, 2, "Gelände, Gebäude und Vegetation"},
        {"detail", "Geometriedetails", {"Niedrig", "Mittel", "Hoch"}, 2, "Modelle, Materialien, Lampenschatten"},
        {"reflections", "Spiegelungen", switch, 2, "Spiegelbilder auf nassen Straßen"},
        {"fov", "Sichtfeld", {"48°", "53°", "58°", "63°", "68°", "73°"}, 3, "Vertikaler Öffnungswinkel der Kamera"},
        {"limit", "Bildrate", {"30", "60", "90", "120", "Unbegrenzt"}, 2, "Maximale Bilder pro Sekunde"},
    }, {
        {"rays", "Kontaktschatten", {"Aus", "Normal", "Fein"}, 2, "Feine Schatten an Kanten und Füßen"},
        {"motion", "Bewegungsunschärfe", strength, 2, "Bei Kamerabewegungen"},
        {"focus", "Tiefenunschärfe", strength, 1, "Autofokus auf Personen und Objekte"},
    }, {
        {"hdr", "Bildaufbau", {"Effizient", "HDR"}, 2, "Effizient schaltet Schein, Stimmung und Kegel ab"},
        {"glow", "Leuchten", {"Aus", "Flächen", "Mit Lichtschein"}, 3, "Schilder, Displays und Lampen bei Dunkelheit"},
        {"grading", "Farbstimmung", switch, 2, "Nach Tageszeit, Wetter und Ort"},
        {"shafts", "Lichtkegel", switch, 2, "Laternen, Scheinwerfer und Leuchtturm"},
        {"polish", "Oberflächenglanz", switch, 2, "Glanzlichter auf trockenen Materialien"},
    }, {
        {"capture", "Maus einfangen", switch, 1, "Mit L umschalten, mit Esc freigeben"},
        {"sensitivity", "Empfindlichkeit", {"50 %", "75 %", "100 %", "125 %", "150 %"}, 3, "Tempo beim Umsehen"},
        {"invert", "Y-Achse umkehren", switch, 1, "Vertikale Mausbewegung umkehren"},
    }, {
        {"voice", "Mikrofon", {"Taste V", "Sprachaktivierung", "Stumm"}, 1, "Automatik sendet, sobald du sprichst"},
        {"threshold", "Empfindlichkeit", {"Sehr gering", "Gering", "Normal", "Hoch", "Sehr hoch"}, 3,
         "Hoch erkennt auch leises Sprechen"},
    }, {
        {"volume", "Spielgeräusche", volume, 7, "Gesamtlautstärke des Spiels ohne Sprachchat"},
        {"ambience", "Insel & Wetter", volume, 6, "Wind, Regen und Brandung"},
        {"footsteps", "Schritte", volume, 7, "Eigene Schritte, Landungen und Personen in der Nähe"},
        {"traffic", "Fahrzeuge", volume, 6, "Motoren, Fahrbahn, Bremsen und Autotüren"},
        {"interaction", "Aktionen", volume, 7, "Türen, Gegenstände und Inventar"},
    },
}

-- Saved digits keep their places forever. Append new pages here, wherever the menu shows them.
local saved = {1, 2, 4, 5, 3, 6}
local legacy = {[13] = true, [18] = true}

local function each(visit)
    for _, page in ipairs(saved) do
        for _, row in ipairs(Options.pages[page]) do visit(row) end
    end
end

function Options.pack(values)
    local digits = {}
    each(function(row) digits[#digits+1] = values[row[1]] end)
    return table.concat(digits)
end

-- Reject an entire corrupt profile so a shifted digit can never enable the microphone.
-- Known shorter profiles inherit only the appended light and sound defaults.
function Options.read(code)
    local values, i, valid = {}, 0, true
    if type(code) ~= "string" then code = "" end
    each(function(row)
        i = i + 1
        local n = tonumber(code:sub(i, i))
        if legacy[#code] and i > #code then n = row[4] end
        if not n or not row[3][n] then valid = false end
        values[row[1]] = n
    end)
    if not valid or (#code ~= i and not legacy[#code]) then each(function(row) values[row[1]] = row[4] end) end
    return values
end

function Options.graphics(values)
    return {
        range = values.range, detail = values.detail, reflections = values.reflections == 2,
        fov = 43 + values.fov * 5, limit = ({30, 60, 90, 120, 0})[values.limit],
        motion = ({0, 0.35, 0.60, 0.92})[values.motion], focus = ({0, 0.33, 0.56, 0.87})[values.focus],
        rays = values.rays - 1,
        film = {hdr = values.hdr == 2, emission = values.glow > 1, bloom = values.glow == 3,
                grading = values.grading == 2, shafts = values.shafts == 2, polish = values.polish == 2},
    }
end

return Options
