local Presets = require("games.linden.settings.presets")
local Driving = require("games.linden.settings.driving")
local Options = {tabs = {"Grafik", "Effekte", "Licht", "Welt", "Steuerung", "Sprache", "Ton"}}
local strength = {"Aus", "Dezent", "Mittel", "Stark", "Maximal"}
local switch = {"Aus", "Ein"}
local volume = {"Aus", "12,5 %", "25 %", "37,5 %", "50 %", "62,5 %", "75 %", "87,5 %", "100 %"}

Options.pages = {
    {
        {"profile", "Grafikprofil", Presets.names, 2, "Ultra zeigt die ganze Insel und benötigt viel Grafikspeicher"},
        {"range", "Sichtweite", {"2,2 km", "3,3 km", "4,3 km", "7 km", "12 km"}, 2, "Gelände, Gebäude und Vegetation"},
        {"detail", "Geometriedetails", {"Niedrig", "Mittel", "Hoch", "Ultra"}, 2, "Modelle, Materialien, Lampenschatten"},
        {"lod", "Detaildistanz (LOD)", {"75 %", "100 %", "125 %", "150 %", "175 %", "200 %", "225 %", "250 %", "275 %"}, 2,
         "Höher hält feine Modelle länger sichtbar und braucht mehr Leistung"},
        {"grass", "Dichtes Gras", switch, 2, "Halme rund um die Figur auf Wiesen, Feldern und im Wald"},
        {"reflections", "Spiegelungen", {"Aus", "Normal", "Hoch", "Ultra"}, 2, "Wandspiegel und nasse Straßen mit bis zu 1920 Pixeln Breite"},
        {"fov", "Sichtfeld", {"48°", "53°", "58°", "63°", "68°", "73°", "78°", "83°", "88°"}, 3, "Vertikaler Öffnungswinkel der Kamera"},
        {"limit", "Bildrate", {"30", "60", "90", "120", "144", "165", "180", "240", "Unbegrenzt"}, 2, "Maximale Bilder pro Sekunde"},
        {"driving", "Grafik am Steuer", Driving.names, 2, "Performance senkt Auflösung und Effekte, solange du fährst"},
        {"scale", "Renderauflösung", {"67 %", "77 %", "100 %", "150 %"}, 3, "Weniger ist schneller, am besten mit TAA"},
        {"bareTorso", "Oberkörper ohne Kleidung", {"Stilisiert", "Standard", "Natürlich"}, 2,
            "Ohne Oberteil oder BH: Standard zeigt Typ A natürlich und Typ B abgedeckt"},
    }, {
        {"antialias", "Kantenglättung", {"Aus", "FXAA", "SMAA", "TAA"}, 2, "SMAA hält Kanten am schärfsten, TAA steht am ruhigsten"},
        {"rays", "Kontaktschatten", {"Aus", "Normal", "Fein", "Ultra"}, 2, "Feine Schatten an Kanten und Füßen"},
        {"occlusion", "Umgebungsschatten", switch, 2, "Tiefe in Ecken, Falten und Nischen. Braucht HDR."},
        {"chipped", "Bestoßene Kanten", switch, 2, "Stein, Ziegel und Putz sind abgenutzt und angeschlagen. Braucht HDR."},
        {"relief", "Tiefe in Stein und Kies", switch, 2, "Fugen und Steine verdecken sich aus der Nähe gegenseitig"},
        {"folds", "Falten in Kleidung", switch, 2, "Stoff staucht sich an gebeugten Armen, Beinen und am Bauch"},
        {"runoff", "Regen läuft ab", switch, 2, "Tropft von Dächern und Markisen und fließt im Rinnstein zum Gully"},
        {"motion", "Bewegungsunschärfe", strength, 2, "Bei Kamerabewegungen"},
        {"focus", "Tiefenunschärfe", strength, 1, "Deine Figur bleibt in der Außenansicht scharf"},
        {"wakes", "Ringe und Gischt im Wasser", switch, 2, "Wer watet, schwimmt oder ins Wasser springt, schlägt Wellen"},
        {"transition", "LOD-Übergang", {"Sofort", "Kurz", "Weich", "Langsam", "Sehr weich"}, 3, "Detailwechsel von Gelände, Häusern und Grün"},
        {"flashes", "Blitzlicht", {"Gedämpft", "Voll"}, 2, "Gedämpft zeigt bei Gewitter ein ruhiges Glimmen statt Blitzen"},
        {"vision", "Rauschwirkung", {"Reduziert", "Voll"}, 2, "Reduziert zeigt nur Farben ohne Bewegung"},
    }, {
        {"hdr", "Bildaufbau", {"Effizient", "HDR"}, 2, "Effizient schaltet Schein, Stimmung und Kegel ab"},
        {"highlights", "Lichter heller als Weiß", switch, 1, "Lampen, Sonne und Glanz auf HDR-Displays. Braucht Bildaufbau HDR."},
        {"glow", "Leuchten", {"Aus", "Flächen", "Mit Lichtschein", "Ultra"}, 3, "Schilder, Displays und Lampen bei Dunkelheit"},
        {"grading", "Farbstimmung", switch, 2, "Nach Tageszeit, Wetter und Ort"},
        {"shafts", "Lichtkegel", switch, 2, "Laternen, Scheinwerfer und Leuchtturm"},
        {"iris", "Belichtung anpassen", switch, 2, "Die Augen gewöhnen sich an dunkle Räume. Braucht HDR."},
        {"bounce", "Farbiges Abpralllicht", switch, 2, "Eine rote Wand färbt den Boden daneben. Braucht HDR."},
        {"mirrors", "Glas und Lack spiegeln", switch, 2, "Spiegelt die sichtbare Umgebung auf glatten Flächen. Braucht HDR."},
        {"skyline", "Lichter in der Ferne", switch, 2, "Zeigt nachts den Lichtschein ferner Orte. Braucht HDR."},
        {"penumbra", "Weiche Sonnenschatten", switch, 2, "Schatten werden mit dem Abstand zu Baum, Mast und Dach weicher"},
        {"windows", "Licht von Fenster und Neon", switch, 2, "Beleuchtete Fenster und Leuchtreklame werfen abends Licht auf Gehweg, Autos und Personen"},
        {"daylight", "Tageslicht in Räumen", switch, 2, "Fenster erhellen den Raum mit Himmel und Sonne, Lampen treten dabei zurück"},
        {"casts", "Menschen im Lampenlicht", switch, 2, "Personen und Autos werfen auch unter Laternen und in Räumen Schatten"},
        {"shadow", "Sonnenschatten", {"1024 px", "2048 px", "3072 px", "4096 px"}, 2, "Auflösung der drei Schattenkarten"},
    }, {
        {"clouds", "Wolkenschatten", switch, 2, "Ziehen mit den Wolken über Straßen und Felder"},
        {"fronts", "Wetter in der Ferne", switch, 2, "Zeigt Schauer, Nebelbänke und nasse Straßen dort, wo sie sind"},
        {"rainbow", "Regenbogen", switch, 2, "Gegenüber der Sonne im Schauer. Braucht Wetter in der Ferne."},
        {"milkyway", "Milchstraße", switch, 2, "In klaren, mondlosen Nächten fern der Städte"},
        {"moods", "Wechselnde Lichtstimmung", switch, 2, "Jeder Tag und jeder Sonnenuntergang hat eigene Farben und Schleierwolken"},
        {"billows", "Wolken mit Volumen", switch, 2, "Helle Ränder und dunkle Unterseiten. Braucht HDR."},
        {"sunrays", "Sonnenstrahlen", switch, 2, "Zwischen Bäumen, Häusern und Wolken. Braucht HDR."},
        {"steam", "Dampf und Rauch", switch, 2, "Steigt aus Schornsteinen und Gullys auf. Braucht HDR."},
        {"tracks", "Spuren am Boden", switch, 2, "Fußabdrücke, nasse Schritte und Reifen. Braucht HDR."},
        {"grime", "Nasse und schmutzige Autos", switch, 2, "Regen läuft über Lack und Blech, Straßen hinterlassen Staub und Spritzer"},
        {"raindrops", "Regen auf Scheiben", switch, 2, "Tropfen laufen über Autofenster, Schaufenster und Türen"},
        {"drift", "Laub und Pollen", switch, 2, "Fallende Blätter, loses Papier und Staub im Gegenlicht"},
        {"heat", "Hitzeflimmern", switch, 2, "Über heißem Asphalt, Auspuffen und Schornsteinen flirrt die Luft"},
        {"textures", "Materialauflösung", {"Automatisch", "256 px", "512 px", "1024 px", "2048 px"}, 1, "Automatisch folgt den Geometriedetails"},
        {"skin", "Hautlicht", switch, 2, "Licht streut in der Haut, Ohren leuchten im Gegenlicht"},
        {"polish", "Oberflächenglanz", switch, 2, "Glanzlichter auf trockenen Materialien, Haut und Stoff"},
    }, {
        {"capture", "Maus einfangen", switch, 1, "Mit F7 umschalten, im Pausenmenü immer frei"},
        {"sensitivity", "Empfindlichkeit", {"50 %", "75 %", "100 %", "125 %", "150 %"}, 3, "Tempo beim Umsehen mit Maus und Gamepad"},
        {"invert", "Y-Achse umkehren", switch, 1, "Beim Umsehen mit Maus und Gamepad"},
        {"rumble", "Gamepad-Vibration", switch, 2, "Rutschende Reifen, NOS und Aufprall spüren"},
    }, {
        {"voice", "Mikrofon", {"Taste V", "Sprachaktivierung", "Stumm"}, 1, "Automatik sendet, sobald du sprichst"},
        {"threshold", "Empfindlichkeit", {"Sehr gering", "Gering", "Normal", "Hoch", "Sehr hoch"}, 3,
         "Hoch erkennt auch leises Sprechen"},
    }, {
        {"volume", "Spielgeräusche", volume, 7, "Alle Spielgeräusche außer Sprachchat, Telefon und Funk"},
        {"ambience", "Insel & Wetter", volume, 6, "Wind, Regen und Brandung"},
        {"footsteps", "Schritte", volume, 7, "Eigene Schritte, Landungen und Personen in der Nähe"},
        {"traffic", "Fahrzeuge", volume, 6, "Motoren, Fahrbahn, Bremsen und Autotüren"},
        {"interaction", "Aktionen", volume, 7, "Türen, Gegenstände und Inventar"},
        {"nearVolume", "Sprachchat in der Nähe", volume, 9, "So laut hörst du andere Personen in deiner Umgebung"},
        {"callVolume", "Telefon und Funk", volume, 9, "So laut hörst du Stimmen aus Telefon und Funkgerät"},
        {"spatial", "Stimmen im Raum", {"3D-Kopfhörer", "Lautsprecher"}, 1,
         "3D gibt Richtung und Höhe wieder. Telefon und Funk bleiben am Gerät."},
    },
}

-- Saved digits keep their places forever. Append new pages here, wherever the menu shows them.
local saved = {
    "range", "detail", "reflections", "fov", "limit", "rays", "motion", "focus",
    "capture", "sensitivity", "invert", "voice", "threshold", "hdr", "glow", "grading", "shafts", "polish",
    "volume", "ambience", "footsteps", "traffic", "interaction", "lod", "transition", "vision", "textures", "shadow",
    "occlusion", "clouds", "antialias", "scale", "skin", "bounce", "spatial",
    "mirrors", "skyline", "steam", "iris", "billows",
    "sunrays", "flashes", "grass", "relief", "tracks", "highlights",
    "nearVolume", "callVolume", "fronts", "chipped", "moods", "penumbra", "windows",
    "grime", "rainbow", "milkyway", "raindrops", "drift", "heat", "daylight", "folds", "wakes", "runoff", "driving", "rumble", "casts", "bareTorso",
}

-- A new format starts with U. Accept only the old ranges in unmarked profiles so
-- an invalid legacy setting cannot accidentally switch on voice activation.
local lengths = {[13]=true, [18]=true, [23]=true, [25]=true, [26]=true}
local limits = {range=3, detail=3, reflections=2, fov=6, limit=5, rays=3,
                motion=4, focus=4, glow=3, shafts=2, lod=6, transition=4}
local fields = {}
for _, page in ipairs(Options.pages) do
    for _, row in ipairs(page) do fields[row[1]] = row end
end

-- Preserve the previous format when all settings fit. Unlimited used to follow 120 Hz.
function Options.pack(values)
    local digits, old = {}, true
    for i, key in ipairs(saved) do
        local n = values[key]
        local fits = n <= (limits[key] or 9)
        if key == "limit" then fits = n <= 4 or n == 9 end
        if i > 26 then fits = n == fields[key][4] end
        old, digits[i] = old and fits, n
    end
    if not old then return "U" .. table.concat(digits) end
    if values.limit == 9 then digits[5] = 5 end
    return table.concat(digits, "", 1, 26)
end

local function defaults()
    local values = {}
    for _, key in ipairs(saved) do values[key] = fields[key][4] end
    return values
end

-- A low profile from before an effect must not start it. The effects since 2026.12.46 follow the digit for voices.
local function keepLow(values, known)
    for i = math.max(known, 35) + 1, #saved do
        values[saved[i]] = Presets.lowest(saved[i]) or values[saved[i]]
    end
end

-- Light cones once had a third step at full resolution. It looked the same, so a saved three now means on.
function Options.read(code)
    local values = defaults()
    if type(code) ~= "string" then return values end
    local extended = code:sub(1,1) == "U"
    if extended then
        code = code:sub(2)
        -- U originally had 27 digits. Any appended fields keep their defaults.
        if #code < 27 or #code > #saved then return values end
    elseif not lengths[#code] then return values end
    for i = 1, #code do
        local key, n = saved[i], tonumber(code:sub(i,i))
        if extended and key == "shafts" and n == 3 then n = 2 end
        if not fields[key][3][n] or not extended and limits[key] and n > limits[key] then return defaults() end
        if not extended and key == "limit" and n == 5 then n = 9 end
        values[key] = n
    end
    if extended and values.hdr == 1 and values.detail == 1 then keepLow(values, #code) end
    return values
end

-- Say why this display cannot use an option. A saved choice stays for the next display.
function Options.blocked(key)
    return key == "highlights" and window.headroom() <= 1 and "Kein HDR-Display" or nil
end

function Options.textureSize(values)
    local level = values.textures == 1 and values.detail or values.textures - 1
    return ({256, 512, 1024, 2048})[level]
end

function Options.graphics(values)
    return {
        range = values.range, detail = values.detail,
        grain = Options.textureSize(values),
        shadowSize = values.shadow * 1024,
        reflections = values.reflections > 1, mirror = ({0,640,1280,1920})[values.reflections],
        lod = 0.5 + values.lod * 0.25, transition = ({0, 0.16, 0.32, 0.55, 0.85})[values.transition],
        fov = 43 + values.fov * 5, limit = ({30,60,90,120,144,165,180,240,0})[values.limit],
        motion = ({0, 0.35, 0.60, 0.92, 1})[values.motion], focus = ({0, 0.33, 0.56, 0.87, 1})[values.focus],
        rays = values.rays - 1, antialias = values.antialias - 1,
        scale = ({0.67, 0.77, 1, 1.5})[values.scale], calm = values.vision == 1, dim = values.flashes == 1, grass = values.grass == 2,
        fronts = values.fronts == 2, moods = values.moods == 2, rainbow = values.rainbow == 2,
        grime = values.grime == 2, milkyway = values.milkyway == 2, drift = values.drift == 2,
        heat = values.heat == 2, wakes = values.wakes == 2, runoff = values.runoff == 2, casts = values.casts == 2,
        film = {hdr = values.hdr == 2, emission = values.glow > 1, bloom = values.glow >= 3,
                grading = values.grading == 2, shafts = values.shafts == 2, polish = values.polish == 2,
                occlusion = values.occlusion == 2, clouds = values.clouds == 2,
                scatter = values.skin == 2, bounce = values.bounce == 2, mirrors = values.mirrors == 2,
                skyline = values.skyline == 2, steam = values.steam == 2, iris = values.iris == 2,
                billows = values.billows == 2, sunrays = values.sunrays == 2, relief = values.relief == 2,
                tracks = values.tracks == 2, chipped = values.chipped == 2, penumbra = values.penumbra == 2, windows = values.windows == 2,
                raindrops = values.raindrops == 2, daylight = values.daylight == 2, folds = values.folds == 2, highlights = values.highlights == 2,
                fineBloom = values.glow == 4},
    }
end

return Options
